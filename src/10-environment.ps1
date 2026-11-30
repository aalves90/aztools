# --- PREPARACAO DO AMBIENTE ---
# Forca o uso do protocolo TLS 1.2 para todas as conexoes web
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
# Desempenho: a barra de progresso do PowerShell 5.1 torna Invoke-WebRequest/Install-Module muito mais lentos
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName Microsoft.VisualBasic, System.Windows.Forms, System.Drawing, System.Web, System.Collections

# Adiciona codigo C# para interagir com a API do Windows
$csharpDwmApi = @"
using System;
using System.Runtime.InteropServices;
public class DwmApi {
    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);
}
"@
Add-Type -TypeDefinition $csharpDwmApi -ErrorAction SilentlyContinue

# --- Bloco de Verificacao de Compatibilidade ---
if ($PSVersionTable.PSVersion.Major -lt 5) {
    [System.Windows.Forms.MessageBox]::Show("ERRO: Este script requer PowerShell 5.1 ou superior.`nSua versão atual é: $($PSVersionTable.PSVersion.Major).", "Versão Incompatível", "OK", "Error")
    exit
}
if ([System.Environment]::OSVersion.Version.Major -lt 10) {
    [System.Windows.Forms.MessageBox]::Show("ERRO: Este script é compatível apenas com Windows 10 e Windows 11.`nSistema operacional não suportado.", "OS Incompatível", "OK", "Error")
    exit
}

$csharpCode = @"
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
Add-Type -TypeDefinition $csharpCode -ErrorAction SilentlyContinue

$user32Source = @"
using System;
using System.Runtime.InteropServices;
public class User32 {
    [DllImport("user32.dll")]
    public static extern bool SetProcessDPIAware();
}
"@
Add-Type -TypeDefinition $user32Source -ErrorAction SilentlyContinue
[User32]::SetProcessDPIAware() | Out-Null

# --- Tipos auxiliares: lista com botao "Executar" por item e WebClient com timeout ---
if (-not ('AZRunListBox' -as [type])) {
    $azTypesCode = @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Net;
using System.Windows.Forms;

// Janela sem borda do sistema, mas redimensionavel pelas bordas e cantos (WM_NCHITTEST)
public class AZForm : Form {
    public int GripSize = 7;
    public void SetMax(Rectangle r) { this.MaximizedBounds = r; }   // MaximizedBounds nao e acessivel direto pelo PowerShell
    protected override void WndProc(ref Message m) {
        if (m.Msg == 0x0084 && this.WindowState == FormWindowState.Normal) {   // WM_NCHITTEST
            int lp = unchecked((int)(long)m.LParam);
            Point p = this.PointToClient(new Point((short)(lp & 0xFFFF), (short)((lp >> 16) & 0xFFFF)));
            int g = GripSize; bool l = p.X <= g, r = p.X >= this.ClientSize.Width - g, t = p.Y <= g, b = p.Y >= this.ClientSize.Height - g;
            if (t && l) { m.Result = (IntPtr)13; return; }
            if (t && r) { m.Result = (IntPtr)14; return; }
            if (b && l) { m.Result = (IntPtr)16; return; }
            if (b && r) { m.Result = (IntPtr)17; return; }
            if (l) { m.Result = (IntPtr)10; return; }
            if (r) { m.Result = (IntPtr)11; return; }
            if (t) { m.Result = (IntPtr)12; return; }
            if (b) { m.Result = (IntPtr)15; return; }
        }
        base.WndProc(ref m);
    }
}

public class AZWebClient : WebClient {
    public int TimeoutMs = 20000;
    protected override WebRequest GetWebRequest(Uri address) {
        WebRequest r = base.GetWebRequest(address);
        if (r != null) { r.Timeout = TimeoutMs; HttpWebRequest h = r as HttpWebRequest; if (h != null) h.ReadWriteTimeout = TimeoutMs; }
        return r;
    }
}

// Botao da Home: titulo grande em negrito + subtitulo menor logo abaixo (o icone e a cor vem do tema)
public class AZHomeButton : Button {
    public string Title = "";
    public string Subtitle = "";
    static Font titleFont = new Font("Segoe UI", 11.5f, FontStyle.Bold);
    static Font subFont = new Font("Segoe UI", 8.5f, FontStyle.Regular);
    protected override void OnPaint(PaintEventArgs e) {
        base.OnPaint(e);   // Text fica vazio: desenha fundo, borda, hover e o icone
        int x = (Image != null ? Padding.Left + Image.Width + 14 : Padding.Left + 8);
        int w = Math.Max(20, Width - x - 10);
        Color fore = Enabled ? ForeColor : Color.Gray;
        TextFormatFlags tf = TextFormatFlags.Left | TextFormatFlags.Top | TextFormatFlags.NoPrefix | TextFormatFlags.EndEllipsis | TextFormatFlags.SingleLine | TextFormatFlags.NoPadding;
        TextFormatFlags sf = TextFormatFlags.Left | TextFormatFlags.Top | TextFormatFlags.NoPrefix | TextFormatFlags.EndEllipsis | TextFormatFlags.WordBreak | TextFormatFlags.NoPadding;
        Size ts = TextRenderer.MeasureText(e.Graphics, Title, titleFont, new Size(w, 1000), tf);
        int maxSub = Math.Max(10, Height - ts.Height - 16);
        Size ss = string.IsNullOrEmpty(Subtitle) ? Size.Empty : TextRenderer.MeasureText(e.Graphics, Subtitle, subFont, new Size(w, maxSub), sf);
        if (ss.Height > maxSub) ss.Height = maxSub;
        int total = ts.Height + (ss.Height > 0 ? 4 + ss.Height : 0);
        int top = Math.Max(4, (Height - total) / 2);
        TextRenderer.DrawText(e.Graphics, Title, titleFont, new Rectangle(x, top, w, ts.Height), fore, tf);
        if (ss.Height > 0) TextRenderer.DrawText(e.Graphics, Subtitle, subFont, new Rectangle(x, top + ts.Height + 4, w, ss.Height), fore, sf);
    }
}

public class AZProgressBar : Control {
    public Color FillColor = Color.FromArgb(109, 0, 239);
    public Color TrackColor = Color.FromArgb(62, 62, 66);
    public Color FillText = Color.White;
    public Color BorderColor = Color.FromArgb(85, 85, 85);
    public string Caption = "";
    public bool Failed = false;
    public bool Busy = false;          // ha uma tarefa em andamento (anima a faixa)
    public int SliceEnd = 0;           // % ate onde a tarefa atual vai preencher a barra
    int phase = 0;
    int val = 0;
    public int Value { get { return val; } set { int v = Math.Max(0, Math.Min(100, value)); if (v != val) { val = v; Invalidate(); } } }
    public AZProgressBar() {
        SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
        Height = 24;
    }
    public void Animate() { phase = (phase + 3) % 100; Invalidate(); }
    protected override void OnPaint(PaintEventArgs e) {
        Graphics g = e.Graphics;
        Rectangle all = new Rectangle(0, 0, Width - 1, Height - 1);
        using (SolidBrush t = new SolidBrush(TrackColor)) g.FillRectangle(t, all);
        int fw = (int)Math.Round((Width - 2) * (val / 100.0));
        Rectangle fill = new Rectangle(1, 1, fw, Height - 2);
        Color fc = Failed ? Color.FromArgb(198, 40, 57) : FillColor;
        if (fw > 0) using (SolidBrush f = new SolidBrush(fc)) g.FillRectangle(f, fill);
        if (Busy && !Failed) {
            int sliceEndPx = 1 + (int)Math.Round((Width - 2) * (Math.Max(val, SliceEnd) / 100.0));
            Rectangle zone = new Rectangle(1, 1, Math.Max(0, sliceEndPx - 1), Height - 2);
            if (zone.Width > 0) {
                // parte que a tarefa em andamento ainda vai preencher: tinta suave
                if (sliceEndPx > 1 + fw) using (SolidBrush s = new SolidBrush(Color.FromArgb(55, fc))) g.FillRectangle(s, new Rectangle(1 + fw, 1, sliceEndPx - 1 - fw, Height - 2));
                // faixa de brilho deslizando (mostra que o programa esta trabalhando)
                int bandW = 80; int travel = zone.Width + bandW;
                int bx = zone.X - bandW + (int)(travel * (phase / 100.0));
                Region oldClip = g.Clip;
                g.SetClip(zone);
                using (LinearGradientBrush lg = new LinearGradientBrush(new Rectangle(bx, zone.Y, bandW, zone.Height), Color.Transparent, Color.Transparent, LinearGradientMode.Horizontal)) {
                    ColorBlend cb = new ColorBlend();
                    cb.Colors = new Color[] { Color.FromArgb(0, 255, 255, 255), Color.FromArgb(95, 255, 255, 255), Color.FromArgb(0, 255, 255, 255) };
                    cb.Positions = new float[] { 0f, 0.5f, 1f };
                    lg.InterpolationColors = cb;
                    g.FillRectangle(lg, new Rectangle(bx, zone.Y, bandW, zone.Height));
                }
                g.Clip = oldClip;
            }
        }
        using (Pen p = new Pen(BorderColor)) g.DrawRectangle(p, all);
        string text = val + "%" + (string.IsNullOrEmpty(Caption) ? "" : "   -   " + Caption);
        Rectangle tr = new Rectangle(8, 0, Math.Max(10, Width - 16), Height);
        TextFormatFlags fl = TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
        // texto desenhado duas vezes: parte sobre a barra cheia usa FillText; parte sobre o fundo usa ForeColor
        Region old = g.Clip;
        g.SetClip(fill);
        TextRenderer.DrawText(g, text, Font, tr, FillText, fl);
        g.SetClip(new Rectangle(1 + fw, 1, Math.Max(0, Width - 2 - fw), Height - 2));
        TextRenderer.DrawText(g, text, Font, tr, ForeColor, fl);
        g.Clip = old;
    }
}

// TabControl que pinta de novo, na cor do tema, a faixa das abas e a borda da pagina (o Windows deixava cinza-claro/branco nos temas escuros)
public class AZTabControl : TabControl {
    public Color StripColor = Color.FromArgb(45, 45, 48);
    protected override void WndProc(ref Message m) {
        base.WndProc(ref m);
        // WM_PAINT (tela) e WM_PRINTCLIENT (captura/impressao da janela)
        if ((m.Msg == 0x000F || m.Msg == 0x0318) && IsHandleCreated && TabCount > 0) {
            try {
                using (Graphics g = (m.Msg == 0x0318 && m.WParam != IntPtr.Zero) ? Graphics.FromHdc(m.WParam) : Graphics.FromHwnd(Handle))
                using (Region r = new Region(ClientRectangle))
                using (SolidBrush b = new SolidBrush(StripColor)) {
                    for (int i = 0; i < TabCount; i++) r.Exclude(GetTabRect(i));
                    r.Exclude(DisplayRectangle);
                    g.FillRegion(b, r);
                }
            } catch { }
        }
    }
}

public class AZRunListBox : CheckedListBox {
    public Color BtnBack = Color.FromArgb(109, 0, 239);
    public Color BtnFore = Color.White;
    public int RunIndex = -1;
    public event EventHandler RunItem;
    public AZRunListBox() { this.DoubleBuffered = true; }

    Rectangle ButtonRect(Rectangle r) { return new Rectangle(r.X + 22, r.Y + 1, 32, Math.Max(10, r.Height - 2)); }

    protected override void OnDrawItem(DrawItemEventArgs e) {
        if (e.Index < 0 || e.Index >= Items.Count) return;
        bool sel = (e.State & DrawItemState.Selected) != 0;
        Color back = sel ? Color.FromArgb((BackColor.R * 2 + BtnBack.R) / 3, (BackColor.G * 2 + BtnBack.G) / 3, (BackColor.B * 2 + BtnBack.B) / 3) : BackColor;
        using (SolidBrush b = new SolidBrush(back)) e.Graphics.FillRectangle(b, e.Bounds);
        Point cp = new Point(e.Bounds.X + 4, e.Bounds.Y + (e.Bounds.Height - 13) / 2);
        CheckBoxRenderer.DrawCheckBox(e.Graphics, cp, GetItemChecked(e.Index) ? System.Windows.Forms.VisualStyles.CheckBoxState.CheckedNormal : System.Windows.Forms.VisualStyles.CheckBoxState.UncheckedNormal);
        Rectangle br = ButtonRect(e.Bounds);
        e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
        using (GraphicsPath gp = RoundRect(br, 3))
        using (SolidBrush bb = new SolidBrush(this.Enabled ? BtnBack : Color.Gray)) e.Graphics.FillPath(bb, gp);
        using (Font f = new Font("Segoe UI Symbol", 7f, FontStyle.Bold))
        using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
        using (SolidBrush fb = new SolidBrush(BtnFore)) e.Graphics.DrawString("▶", f, fb, br, sf);
        Rectangle tr = new Rectangle(br.Right + 8, e.Bounds.Y, Math.Max(10, e.Bounds.Width - br.Right - 10), e.Bounds.Height);
        TextRenderer.DrawText(e.Graphics, Convert.ToString(Items[e.Index]), this.Font, tr, this.ForeColor, TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
    }

    static GraphicsPath RoundRect(Rectangle r, int rad) {
        int d = rad * 2; GraphicsPath p = new GraphicsPath();
        p.AddArc(r.X, r.Y, d, d, 180, 90); p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90); p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure(); return p;
    }

    protected override void OnMouseDown(MouseEventArgs e) {
        int i = IndexFromPoint(e.Location);
        if (e.Button == MouseButtons.Left && i >= 0 && i < Items.Count && ButtonRect(GetItemRectangle(i)).Contains(e.Location)) {
            RunIndex = i;
            if (RunItem != null) RunItem(this, EventArgs.Empty);
            return;   // clique no botao nao marca/seleciona o item
        }
        base.OnMouseDown(e);
    }

    protected override void OnMouseMove(MouseEventArgs e) {
        int i = IndexFromPoint(e.Location);
        bool over = (i >= 0 && i < Items.Count && ButtonRect(GetItemRectangle(i)).Contains(e.Location));
        this.Cursor = over ? Cursors.Hand : Cursors.Default;
        base.OnMouseMove(e);
    }
}
"@
    Add-Type -TypeDefinition $azTypesCode -ReferencedAssemblies System.Windows.Forms, System.Drawing -ErrorAction SilentlyContinue
}


$tokenPrivScript = @"
using System;
using System.Runtime.InteropServices;
public class TokenPrivileges {
    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool OpenProcessToken(IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    public static extern bool LookupPrivilegeValue(string lpSystemName, string lpName, out long lpLuid);
    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool AdjustTokenPrivileges(IntPtr TokenHandle, bool DisableAllPrivileges, ref TOKEN_PRIVILEGES NewState, uint BufferLength, IntPtr PreviousState, IntPtr ReturnLength);
    [StructLayout(LayoutKind.Sequential)]
    public struct TOKEN_PRIVILEGES {
        public uint PrivilegeCount;
        public long Luid;
        public uint Attributes;
    }
    public static bool EnablePrivilege(string privilege) {
        IntPtr hToken;
        if (!OpenProcessToken(System.Diagnostics.Process.GetCurrentProcess().Handle, 0x0020 | 0x0008, out hToken)) return false;
        TOKEN_PRIVILEGES tp = new TOKEN_PRIVILEGES();
        tp.PrivilegeCount = 1;
        tp.Attributes = 0x00000002;
        if (!LookupPrivilegeValue(null, privilege, out tp.Luid)) return false;
        return AdjustTokenPrivileges(hToken, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
    }
}
"@
Add-Type -TypeDefinition $tokenPrivScript -ErrorAction SilentlyContinue

# --- Bloco de Verificacao de Administrador (ROBUSTO) ---
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]"Administrator")) {
    # Pega o caminho correto do script, mesmo se tiver espacos ou for executado via ISE
    $scriptPath = if ($PSCommandPath) { $PSCommandPath } else { $MyInvocation.MyCommand.Definition }
    
    if (-not $scriptPath) {
        [System.Windows.Forms.MessageBox]::Show("Salve o script antes de executar para permitir a elevação automática.", "Erro", "OK", "Error")
        exit
    }

    # Monta os argumentos garantindo as aspas para caminhos com espaco
    $pArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
    
    # Inicia o novo processo elevado e fecha este
    Start-Process powershell.exe -ArgumentList $pArgs -Verb RunAs
    exit
}

# --- Tema e Variaveis Globais ---
$script:themeColors = @{
    FormBackground      = [System.Drawing.Color]::FromArgb(45, 45, 48)
    ControlBackground   = [System.Drawing.Color]::FromArgb(62, 62, 66)
    ControlBorder       = [System.Drawing.Color]::FromArgb(85, 85, 85)
    Foreground          = [System.Drawing.Color]::FromArgb(241, 241, 241)
    Accent              = [System.Drawing.Color]::FromArgb(109, 0, 239)
    ForegroundButton    = [System.Drawing.Color]::White
}

