# AZTools || CDW

Ferramenta em PowerShell (WinForms) da AZCorp Tech para limpeza, manutencao do Windows e instalacao de apps.
Distribuida de duas formas: **instalavel (AZTools.msi / AZTools.exe)** ou o **launcher.ps1** de sempre.

## Como funciona a atualizacao
`AZTools.exe` (launcher) a cada abertura:
1. le o `AZTools-main.ps1.sha256` publicado neste repositorio (a "versao" e o proprio hash);
2. se for novo, baixa o `AZTools-main.ps1`, **confere o SHA256 (fail closed)** e guarda em `C:\ProgramData\AZTools\app\v-<hash>`
   (pasta so gravavel por SYSTEM/Administradores; mantem as 2 ultimas versoes para rollback);
3. sem rede ou com download invalido, usa a ultima copia local valida;
4. executa o script com o Windows PowerShell. Log: `%LOCALAPPDATA%\AZTools\Logs\launcher.log`.

Diagnostico de travamentos: o AZTools registra em `%LOCALAPPDATA%\AZTools\Logs\ui-stalls.log` quando a janela fica mais de 4 s sem responder (com a atividade em andamento).

Opcoes: `AZTools.exe --check` (baixa/valida sem abrir), `--offline`, `--version`.
A TI pode apontar outro endereco com `C:\ProgramData\AZTools\launcher.json` -> `{"BaseUrl":"https://..."}` (somente https).

## Estrutura do repositorio
| Pasta / arquivo | Para que serve |
|---|---|
| `src/*.ps1` | **Codigo-fonte** em modulos (ordem alfabetica = ordem de execucao) |
| `AZTools-main.ps1` + `.sha256` | Arquivo de release **gerado** a partir de `src/` (nao edite a mao) |
| `build/Build-AZTools.ps1` | Gera `AZTools-main.ps1` + hash. `-Check` confere se estao em dia (CI) |
| `build/Build-Launcher.ps1` | Compila `AZTools.exe` (csc do .NET Framework, nada para instalar). `-TestBuild` = versao de teste |
| `build/Build-Installer.ps1` | Gera o exe e (com WiX) o `AZTools.msi` |
| `launcher/` | Codigo C# do `AZTools.exe` |
| `installer/AZTools.wxs` | Definicao do MSI (WiX) |
| `.github/workflows/` | `ci.yml` (confere build) e `release.yml` (gera exe + MSI na tag `v*`) |
| `launcher.ps1` | Launcher em PowerShell (modo antigo, continua funcionando) |
| `shared-config.json` | Configuracao compartilhada (softwares/links/regras/admins), publicada pelo proprio AZTools |

## Fluxo de desenvolvimento
```powershell
# 1) edite os arquivos em src\
# 2) gere o arquivo de release e o hash
.\build\Build-AZTools.ps1
# 3) commit de src\, AZTools-main.ps1 e AZTools-main.ps1.sha256 e push em main
```
Todos os usuarios (launcher.ps1 e AZTools.exe) recebem a nova versao na proxima abertura.

## Gerar o executavel e o instalador
```powershell
.\build\Build-Installer.ps1          # dist\AZTools.exe  (+ dist\AZTools.msi se o WiX estiver instalado)
```
Release automatica: `git tag v2.2.0 && git push origin v2.2.0` -> o GitHub Actions publica `AZTools.msi`, `AZTools.exe` e o script na Release.
Sem certificado de code signing os arquivos nao sao assinados (SmartScreen/antivirus podem reclamar). Para assinar, cadastre os segredos `CODESIGN_PFX_BASE64` e `CODESIGN_PFX_PASSWORD`.

## Implantacao (Intune / GPO)
Veja `installer/README.md`.