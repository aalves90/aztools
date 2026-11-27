// AZTools.exe - launcher/atualizador.
//
// Fluxo (a cada abertura):
//   1. Le o SHA256 publicado no GitHub (AZTools-main.ps1.sha256) - a "versao" e o proprio hash.
//   2. Se essa versao ja esta em cache (ProgramData\AZTools\app\v-<hash>), usa-a; senao baixa o script,
//      CONFERE o SHA256 (fail closed: hash diferente = descartado) e guarda em uma pasta nova.
//   3. Sem rede / download invalido: usa a copia local valida mais recente.
//   4. Executa o script com o PowerShell (janela de console oculta) e devolve o codigo de saida.
//   5. Mantem as ultimas 2 versoes (rollback) e apaga as demais.
//
// Seguranca: pasta de cache so gravavel por SYSTEM/Administradores; TLS 1.2; sem override por
// variavel de ambiente na versao de producao (apenas no build de teste: TEST_BUILD).
//
// Opcoes:  --check (baixa/valida e NAO abre o app)   --offline (nao consulta a rede)   --version
// Compila com o csc do .NET Framework 4 (C# 5): sem interpolacao de string nem operador ?.

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.AccessControl;
using System.Security.Cryptography;
using System.Security.Principal;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;

namespace AZTools.Launcher
{
    internal static class Program
    {
        const string DefaultBaseUrl = "https://raw.githubusercontent.com/aalves90/aztools/main";
        const string ScriptName = "AZTools-main.ps1";
        const string HashName = "AZTools-main.ps1.sha256";
        const string VersionDirPrefix = "v-";
        const int KeepVersions = 2;

        static TextWriter stdout = TextWriter.Null;
        static string logFile;

        [DllImport("kernel32.dll")]
        static extern bool AttachConsole(int dwProcessId);

        [STAThread]
        static int Main(string[] args)
        {
            bool check = Has(args, "--check");
            bool offline = Has(args, "--offline");
            bool version = Has(args, "--version");

            if (check || version)
            {
                try { AttachConsole(-1); } catch { }
                try { stdout = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)) { AutoFlush = true }; } catch { }
            }
            InitLog();

            if (version)
            {
                stdout.WriteLine("AZTools Launcher " + Assembly.GetExecutingAssembly().GetName().Version);
                return 0;
            }

            try
            {
                return Run(check, offline);
            }
            catch (Exception ex)
            {
                Log("ERRO: " + ex);
                if (check) { stdout.WriteLine("ERRO: " + ex.Message); }
                else
                {
                    MessageBox.Show("Nao foi possivel iniciar o AZTools.\n\n" + ex.Message + "\n\nLog: " + logFile,
                        "AZTools", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                return 1;
            }
        }

        static int Run(bool check, bool offline)
        {
            string root = GetAppRoot();
            EnsureSecureDirectory(root);
            string baseUrl = GetBaseUrl();
            Log("Inicio. Pasta de cache: " + root + " | origem: " + baseUrl + (offline ? " | OFFLINE" : ""));

            string chosen = null;
            string netProblem = null;

            if (!offline)
            {
                try
                {
                    string remoteHash = FetchRemoteHash(baseUrl);
                    string dir = Path.Combine(root, VersionDirPrefix + remoteHash.Substring(0, 16));
                    if (!IsValidVersionDir(dir, remoteHash))
                    {
                        Log("Nova versao disponivel (" + remoteHash.Substring(0, 12) + "). Baixando...");
                        DownloadVersion(baseUrl, root, remoteHash);
                    }
                    else { Log("Versao " + remoteHash.Substring(0, 12) + " ja esta em cache."); }
                    if (IsValidVersionDir(dir, remoteHash)) chosen = dir;
                }
                catch (Exception ex)
                {
                    netProblem = ex.Message;
                    Log("Falha ao atualizar (vai usar a copia local): " + ex.Message);
                }
            }

            if (chosen == null) chosen = NewestValidCachedVersion(root);
            if (chosen == null)
            {
                throw new InvalidOperationException(
                    "Sem copia local valida do AZTools" + (netProblem != null ? " e a atualizacao falhou: " + netProblem : " (modo offline)") +
                    ".\nConecte-se a internet e abra novamente.");
            }

            Prune(root, chosen);
            string script = Path.Combine(chosen, ScriptName);
            string shortHash = Path.GetFileName(chosen).Substring(VersionDirPrefix.Length);
            Log("Versao a executar: " + shortHash + (netProblem != null ? " (copia local; sem rede)" : ""));

            if (check)
            {
                stdout.WriteLine("OK versao=" + shortHash + " origem=" + (netProblem != null ? "cache-local" : (offline ? "cache-offline" : "github")) + " script=" + script);
                return 0;
            }
            return Launch(script, chosen);
        }

        // ---------------------------------------------------------------- rede
        static string FetchRemoteHash(string baseUrl)
        {
            byte[] data = HttpGet(baseUrl + "/" + HashName, 10000);
            string text = Encoding.UTF8.GetString(data).TrimStart('﻿').Trim();
            string h = text.Split(new[] { ' ', '\t', '\r', '\n', '*' }, StringSplitOptions.RemoveEmptyEntries)[0].ToLowerInvariant();
            if (!Regex.IsMatch(h, "^[0-9a-f]{64}$")) throw new InvalidDataException("Arquivo de hash publicado e invalido.");
            return h;
        }

        static void DownloadVersion(string baseUrl, string root, string expectedHash)
        {
            string tmp = Path.Combine(root, "dl-" + Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(tmp);
            try
            {
                byte[] data = HttpGet(baseUrl + "/" + ScriptName, 60000);
                string actual = Sha256Hex(data);
                if (actual != expectedHash)
                    throw new InvalidDataException("O hash do script baixado nao confere (esperado " + expectedHash.Substring(0, 12) + ", obtido " + actual.Substring(0, 12) + "). Download descartado.");
                File.WriteAllBytes(Path.Combine(tmp, ScriptName), data);
                File.WriteAllText(Path.Combine(tmp, HashName), expectedHash + "\n", new UTF8Encoding(false));
                string dest = Path.Combine(root, VersionDirPrefix + expectedHash.Substring(0, 16));
                if (Directory.Exists(dest)) Directory.Delete(dest, true);
                Directory.Move(tmp, dest);
                Log("Versao " + expectedHash.Substring(0, 12) + " instalada em cache.");
            }
            finally
            {
                try { if (Directory.Exists(tmp)) Directory.Delete(tmp, true); } catch { }
            }
        }

        static byte[] HttpGet(string url, int timeoutMs)
        {
            ServicePointManager.SecurityProtocol = ServicePointManager.SecurityProtocol | (SecurityProtocolType)3072; // TLS 1.2
            string sep = url.Contains("?") ? "&" : "?";
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create(url + sep + "v=" + Guid.NewGuid().ToString("N"));
            req.Timeout = timeoutMs;
            req.ReadWriteTimeout = timeoutMs;
            req.UserAgent = "AZTools-Launcher/" + Assembly.GetExecutingAssembly().GetName().Version;
            req.Headers[HttpRequestHeader.CacheControl] = "no-cache";
            req.Proxy = WebRequest.GetSystemWebProxy();
            req.Proxy.Credentials = CredentialCache.DefaultCredentials;
            using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
            using (Stream s = resp.GetResponseStream())
            using (MemoryStream ms = new MemoryStream())
            {
                s.CopyTo(ms);
                return ms.ToArray();
            }
        }

        // ---------------------------------------------------------------- cache local
        static bool IsValidVersionDir(string dir, string expectedHash)
        {
            try
            {
                string script = Path.Combine(dir, ScriptName);
                if (!File.Exists(script)) return false;
                string actual = Sha256Hex(File.ReadAllBytes(script));
                if (expectedHash != null) return actual == expectedHash;
                // sem hash esperado (offline): o nome da pasta e o hash gravado precisam bater com o arquivo
                string name = Path.GetFileName(dir);
                string recorded = File.ReadAllText(Path.Combine(dir, HashName)).Trim().ToLowerInvariant();
                return recorded == actual && name == VersionDirPrefix + actual.Substring(0, 16);
            }
            catch { return false; }
        }

        static string NewestValidCachedVersion(string root)
        {
            List<DirectoryInfo> dirs = new List<DirectoryInfo>();
            foreach (string d in Directory.GetDirectories(root, VersionDirPrefix + "*")) dirs.Add(new DirectoryInfo(d));
            dirs.Sort(delegate (DirectoryInfo a, DirectoryInfo b) { return b.LastWriteTimeUtc.CompareTo(a.LastWriteTimeUtc); });
            foreach (DirectoryInfo di in dirs)
            {
                if (IsValidVersionDir(di.FullName, null)) return di.FullName;
                Log("Copia local invalida ignorada: " + di.Name);
            }
            return null;
        }

        static void Prune(string root, string keep)
        {
            try
            {
                List<DirectoryInfo> dirs = new List<DirectoryInfo>();
                foreach (string d in Directory.GetDirectories(root, VersionDirPrefix + "*")) dirs.Add(new DirectoryInfo(d));
                dirs.Sort(delegate (DirectoryInfo a, DirectoryInfo b) { return b.LastWriteTimeUtc.CompareTo(a.LastWriteTimeUtc); });
                int kept = 0;
                foreach (DirectoryInfo di in dirs)
                {
                    bool isKeep = string.Equals(di.FullName, keep, StringComparison.OrdinalIgnoreCase);
                    if (isKeep || kept < KeepVersions) { kept++; continue; }
                    try { di.Delete(true); Log("Versao antiga removida: " + di.Name); } catch { }
                }
                foreach (string d in Directory.GetDirectories(root, "dl-*"))
                {
                    try { Directory.Delete(d, true); } catch { }
                }
            }
            catch { }
        }

        // ---------------------------------------------------------------- execucao
        static int Launch(string script, string workDir)
        {
            string ps = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), @"WindowsPowerShell\v1.0\powershell.exe");
            if (!File.Exists(ps)) throw new FileNotFoundException("Windows PowerShell nao encontrado em " + ps);
            ProcessStartInfo psi = new ProcessStartInfo(ps, "-NoProfile -ExecutionPolicy Bypass -File \"" + script + "\"");
            psi.UseShellExecute = false;
            psi.CreateNoWindow = true;
            psi.WorkingDirectory = workDir;
            psi.EnvironmentVariables["AZTOOLS_LAUNCHER"] = "exe";
            psi.EnvironmentVariables["AZTOOLS_EXE"] = Assembly.GetExecutingAssembly().Location;
            Log("Iniciando: " + ps + " " + psi.Arguments);
            using (Process p = Process.Start(psi))
            {
                p.WaitForExit();
                Log("AZTools finalizado (codigo " + p.ExitCode + ").");
                return p.ExitCode;
            }
        }

        // ---------------------------------------------------------------- pastas / seguranca
        static string GetAppRoot()
        {
#if TEST_BUILD
            string t = Environment.GetEnvironmentVariable("AZTOOLS_TEST_ROOT");
            if (!string.IsNullOrEmpty(t)) return t;
#endif
            return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData), @"AZTools\app");
        }

        static string GetBaseUrl()
        {
#if TEST_BUILD
            string t = Environment.GetEnvironmentVariable("AZTOOLS_TEST_BASEURL");
            if (!string.IsNullOrEmpty(t)) return t.TrimEnd('/');
#endif
            // Override opcional pela TI (arquivo so gravavel por administradores): {"BaseUrl":"https://..."}
            try
            {
                string cfg = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData), @"AZTools\launcher.json");
                if (File.Exists(cfg))
                {
                    Match m = Regex.Match(File.ReadAllText(cfg), "\"BaseUrl\"\\s*:\\s*\"(https://[^\"]+)\"");
                    if (m.Success) return m.Groups[1].Value.TrimEnd('/');
                }
            }
            catch { }
            return DefaultBaseUrl;
        }

        static void EnsureSecureDirectory(string path)
        {
            bool existed = Directory.Exists(path);
            Directory.CreateDirectory(path);
            if (existed) return;
#if TEST_BUILD
            return;   // build de teste roda sem elevacao: a ACL restrita bloquearia o proprio usuario
#endif
            try
            {
                // SYSTEM e Administradores: controle total; Usuarios: somente leitura/execucao
                DirectorySecurity sec = new DirectorySecurity();
                sec.SetAccessRuleProtection(true, false);
                InheritanceFlags inh = InheritanceFlags.ContainerInherit | InheritanceFlags.ObjectInherit;
                sec.AddAccessRule(new FileSystemAccessRule(new SecurityIdentifier(WellKnownSidType.LocalSystemSid, null), FileSystemRights.FullControl, inh, PropagationFlags.None, AccessControlType.Allow));
                sec.AddAccessRule(new FileSystemAccessRule(new SecurityIdentifier(WellKnownSidType.BuiltinAdministratorsSid, null), FileSystemRights.FullControl, inh, PropagationFlags.None, AccessControlType.Allow));
                sec.AddAccessRule(new FileSystemAccessRule(new SecurityIdentifier(WellKnownSidType.BuiltinUsersSid, null), FileSystemRights.ReadAndExecute, inh, PropagationFlags.None, AccessControlType.Allow));
                new DirectoryInfo(path).SetAccessControl(sec);
            }
            catch (Exception ex) { Log("AVISO: nao foi possivel restringir a ACL de " + path + ": " + ex.Message); }
        }

        // ---------------------------------------------------------------- utilitarios
        static bool Has(string[] args, string name)
        {
            foreach (string a in args) if (string.Equals(a, name, StringComparison.OrdinalIgnoreCase)) return true;
            return false;
        }

        static string Sha256Hex(byte[] data)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] h = sha.ComputeHash(data);
                StringBuilder sb = new StringBuilder(64);
                foreach (byte b in h) sb.Append(b.ToString("x2"));
                return sb.ToString();
            }
        }

        static void InitLog()
        {
            try
            {
                string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"AZTools\Logs");
                Directory.CreateDirectory(dir);
                logFile = Path.Combine(dir, "launcher.log");
                FileInfo fi = new FileInfo(logFile);
                if (fi.Exists && fi.Length > 512 * 1024) File.Delete(logFile);
            }
            catch { logFile = null; }
        }

        static void Log(string msg)
        {
            try
            {
                if (logFile == null) return;
                File.AppendAllText(logFile, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + msg + Environment.NewLine);
            }
            catch { }
        }
    }
}
