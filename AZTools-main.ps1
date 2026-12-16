# ===================================================================================
# Automacoes para Windows
# Criado pensando em facilitar a vida na AZCorp Tech
# ===================================================================================

# --- BLOCO DE CONFIGURACAO CENTRAL ---
$script:config = @{
	LogoUrl               = "https://i.postimg.cc/mgwTK81L/favicon-48x48.png"
	WallpapersUrl         = "https://azcorp.tech/Imagens/Wallpaper-pc/"
    WallpapersFallback    = @(
        '01_AZCorp_BG-Wallpaper.png', '01_AZCorp_Wallpaper.png', '02_AZCorp_BG-Wallpaper.png', '02_AZCorp_Wallpaper.png',
        '03_AZCorp_BG-Wallpaper.png', '03_AZCorp_Wallpaper.png', '04_AZCorp_BG-Wallpaper.png', '04_AZCorp_Wallpaper.png')   # plano B se a pasta nao permitir listar (403)
    TeamsBackgroundsFallback = @(
        'Roxo Claro  - Conectando ideias.png', 'Ano novo - conectando.png', 'Ano novo - futuro.png', 'Clean (2).png', 'Clean (3).png', 'Clean.png',
        'natal verde - conectando.png', 'natal verde - futuro.png', 'natal vermelho - conectando.png', 'natal vermelho - futuro.png',
        'Preto - Conectando ideias.png', 'Preto - Inovação.png', 'Preto - Não vendemos tecnologia.png', 'Preto - O futuro começa agora.png',
        'Roxo - Conectando ideias.png', 'Roxo - Inovação.png', 'Roxo - Não vendemos tecnologia.png', 'Roxo - O futuro começa agora.png',
        'Roxo Claro - Inovação.png', 'Roxo Claro - Não vendemos tecnologia.png', 'Roxo Claro - O futuro começa agora.png')
    TeamsBackgroundsUrl   = "https://azcorp.tech/Imagens/Wallpaper-teams/"
    OneDriveUrl           = "https://go.microsoft.com/fwlink/p/?linkid=844652"
    TargetReleaseVersion  = "25H2"
    UpdateBaseUrl         = "https://raw.githubusercontent.com/aalves90/aztools/main"

    Softphone = @{
        InstallerUrl    = "https://github.com/foriptecnologia/softphone/releases/download/v1.0.9/softphone.Setup.1.0.9.exe"
        Executable      = "softphone.exe"
    }
    
    # Aplicativos padrao recomendados pela AZCorp
    RecommendedApps = @(
		@{ Name = "softphone 1.0.9";       			ChocoPackage = "softphone-interno";               Executable = "softphone.exe" },
		@{ Name = "7-Zip";                           ChocoPackage = "7zip";                           Executable = "7zFM.exe" },
        @{ Name = "Microsoft Edge";                  ChocoPackage = "microsoft-edge";                 Executable = "msedge.exe" },
		@{ Name = "Microsoft Teams";                 ChocoPackage = "microsoft-teams-new-bootstrapper"; Executable = "ms-teams.exe" },
        @{ Name = "Power BI Desktop";                ChocoPackage = "powerbi-desktop";                Executable = "PBIDesktop.exe" },
        @{ Name = "Zoom";                            ChocoPackage = "zoom";                           Executable = "Zoom.exe" },
        @{ Name = "AnyDesk";                         ChocoPackage = "anydesk.install";                Executable = "AnyDesk.exe" },
        @{ Name = "TeamViewer";                      ChocoPackage = "teamviewer";                     Executable = "TeamViewer.exe" },
        @{ Name = "Adobe Acrobat Reader";            ChocoPackage = "adobereader";                    Executable = "AcroRd32.exe" },
        @{ Name = "Notepad++";                       ChocoPackage = "notepadplusplus.install";        Executable = "notepad++.exe" }
    )

# NOVO: Aplicativos de acesso remoto (para usuarios de TI e suporte)
    RemoteAccessApps = @(
        @{ Name = "AnyDesk";                         ChocoPackage = "anydesk.install";                Executable = "AnyDesk.exe" },
        @{ Name = "TeamViewer";                      ChocoPackage = "teamviewer";                     Executable = "TeamViewer.exe" },
        @{ Name = "PuTTY";               ChocoPackage = "putty" },
		@{ Name = "WinSCP";                          ChocoPackage = "winscp";                         Executable = "WinSCP.exe" },
        @{ Name = "RustDesk";                        ChocoPackage = "rustdesk";                       Executable = "rustdesk.exe" },
        @{ Name = "mRemoteNG";                       ChocoPackage = "mremoteng";                      Executable = "mRemoteNG.exe" },
        @{ Name = "MobaXterm";                       ChocoPackage = "mobaxterm";                      Executable = "MobaXterm.exe" },
        @{ Name = "FileZilla";                       ChocoPackage = "filezilla";                      Executable = "filezilla.exe" },
        @{ Name = "Advanced IP Scanner";             ChocoPackage = "advanced-ip-scanner";            Executable = "advanced_ip_scanner.exe" },
        @{ Name = "Nmap";                            ChocoPackage = "nmap" }
    )

    # Aplicativos opcionais para usuarios avancados, desenvolvedores, etc.
    OptionalApps = @(
        @{ Name = "Google Chrome";                   ChocoPackage = "googlechrome";                   Executable = "chrome.exe" },
        @{ Name = "Visual Studio Code";  ChocoPackage = "vscode"; Executable = "code.exe" },
        @{ Name = "Git";                 ChocoPackage = "git" },
        @{ Name = "Node.js LTS";         ChocoPackage = "nodejs-lts" },
        @{ Name = "Python 3";            ChocoPackage = "python" },
        @{ Name = "OpenJDK (Java)";      ChocoPackage = "openjdk" },
        @{ Name = "Docker Desktop";      ChocoPackage = "docker-desktop" },
        @{ Name = "Postman";             ChocoPackage = "postman" },
        @{ Name = "Windows Terminal";    ChocoPackage = "microsoft-windows-terminal" },
        @{ Name = "LibreOffice";         ChocoPackage = "libreoffice-fresh" },
        @{ Name = "Microsoft PowerToys"; ChocoPackage = "powertoys" },
        @{ Name = "VLC Media Player";    ChocoPackage = "vlc" },
        @{ Name = "Spotify";             ChocoPackage = "spotify" },
        @{ Name = "GIMP";                ChocoPackage = "gimp" },
        @{ Name = "OBS Studio";          ChocoPackage = "obs-studio" },
        @{ Name = "TreeSize Free";       ChocoPackage = "treesizefree" },
        @{ Name = "WinDirStat";          ChocoPackage = "windirstat" },
        @{ Name = "Greenshot";           ChocoPackage = "greenshot" },
        @{ Name = "Mozilla Firefox";     ChocoPackage = "firefox";              Executable = "firefox.exe" },
        @{ Name = "Brave Browser";       ChocoPackage = "brave";                Executable = "brave.exe" },
        @{ Name = "PowerShell 7";        ChocoPackage = "powershell-core" },
        @{ Name = "Sysinternals Suite";  ChocoPackage = "sysinternals" },
        @{ Name = "Everything (Busca)";  ChocoPackage = "everything";           Executable = "Everything.exe" },
        @{ Name = "SumatraPDF";          ChocoPackage = "sumatrapdf.install";   Executable = "SumatraPDF.exe" },
        @{ Name = "ShareX";              ChocoPackage = "sharex";               Executable = "ShareX.exe" },
        @{ Name = "Bitwarden";           ChocoPackage = "bitwarden";            Executable = "Bitwarden.exe" },
        @{ Name = "Slack";               ChocoPackage = "slack";                Executable = "slack.exe" },
        @{ Name = "Wireshark";           ChocoPackage = "wireshark";            Executable = "Wireshark.exe" },
        @{ Name = "HWiNFO";              ChocoPackage = "hwinfo";               Executable = "HWiNFO64.exe" },
        @{ Name = "CPU-Z";               ChocoPackage = "cpu-z";                Executable = "cpuz.exe" },
        @{ Name = "CrystalDiskInfo";     ChocoPackage = "crystaldiskinfo";      Executable = "DiskInfo64.exe" },
        @{ Name = "Rufus";               ChocoPackage = "rufus";                Executable = "rufus.exe" },
        @{ Name = "draw.io";             ChocoPackage = "drawio";               Executable = "draw.io.exe" },
        @{ Name = "GitHub CLI";          ChocoPackage = "gh" },
        @{ Name = "Azure CLI";           ChocoPackage = "azure-cli" }
    )

    WebShortcuts = @(
        @{ Name = "Outlook Web"; Url = "https://outlook.office.com/" },
        @{ Name = "Atender AZCorp"; Url = "https://atender.azcorp.tech/" }
    )
    
    CacheDatabase = @{
        # ==========================================================
        # NAVEGADORES (Base Chromium, Gecko e Legacy)
        # ==========================================================
"Microsoft Edge" = @{
    # Adicionado msedgewebview2 e processos de extensao
    Processes = @("msedge", "msedge_proxy", "pwahelper", "msedgewebview2", "MicrosoftEdgeSH");
    
    "Cache de Internet (Geral)" = @{ 
        Type = "FolderContent"; 
        Path = @(
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Cache", 
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Network\Cache",
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Media Cache"
        ) 
    }
    "Code Cache (JS Compilado)" = @{ 
        Type = "FolderContent"; 
        Path = @("$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Code Cache") 
    }
    "Service Worker (CacheStorage)" = @{ 
        Type = "FolderContent"; 
        Path = @(
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Service Worker\CacheStorage", 
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Service Worker\ScriptCache",
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Service Worker\Database"
        ) 
    }
    "GPU & Shader Cache" = @{ 
        Type = "FolderContent"; 
        Path = @(
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\GPUCache", 
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\ShaderCache",
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\GrShaderCache"
        ) 
    }
    # Cookies e Historico agora limpam apenas arquivos seguros, removendo Web Data que quebra perfis
    "Cookies e Histórico" = @{ 
        Type = "File"; 
        Path = @(
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\Network\Cookies*", 
            "$env:LOCALAPPDATA\Microsoft\Edge\User Data\*\History*"
        ) 
    }
}
        "Google Chrome" = @{
            Processes = @("chrome");
            "Cache de Internet (Geral)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Google\Chrome\User Data\*\Cache", "$env:LOCALAPPDATA\Google\Chrome\User Data\*\Network\Cache") }
            "Code Cache (JS Compilado)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Google\Chrome\User Data\*\Code Cache") }
            "Service Worker (Apps/Sites)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Google\Chrome\User Data\*\Service Worker\CacheStorage", "$env:LOCALAPPDATA\Google\Chrome\User Data\*\Service Worker\ScriptCache") }
            "GPU & Shader Cache" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Google\Chrome\User Data\*\GPUCache", "$env:LOCALAPPDATA\Google\Chrome\User Data\ShaderCache") }
            "Cookies e Histórico" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\Google\Chrome\User Data\*\Network\Cookies", "$env:LOCALAPPDATA\Google\Chrome\User Data\*\History") }
        }
        "Opera Stable" = @{ 
            Processes = @("opera", "opera_crashreporter");
            # Opera as vezes usa 'Opera Stable' ou apenas 'Opera' dependendo da versao
            "Cache de Navegação" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Opera Software\Opera Stable\Cache", "$env:LOCALAPPDATA\Opera Software\Opera Stable\Default\Cache", "$env:LOCALAPPDATA\Opera Software\Opera Stable\*\Cache", "$env:LOCALAPPDATA\Opera Software\Opera Stable\*\Code Cache") }
            "Service Worker" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Opera Software\Opera Stable\Default\Service Worker\CacheStorage", "$env:LOCALAPPDATA\Opera Software\Opera Stable\Service Worker\CacheStorage") }
            "GPU Cache" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Opera Software\Opera Stable\GPUCache", "$env:LOCALAPPDATA\Opera Software\Opera Stable\Default\GPUCache") }
        }
        "Internet Explorer (Legacy)" = @{
            Processes = @("iexplore");
            "Arquivos Temp. Internet" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Windows\INetCache\IE", "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\Low\IE") }
            "Cookies" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Windows\INetCookies", "$env:APPDATA\Microsoft\Windows\Cookies") }
            "Histórico" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Windows\History") }
        }
        "Mozilla Firefox" = @{
            Processes = @("firefox");
            "Cache de Navegação" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Mozilla\Firefox\Profiles\*\cache2", "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles\*\startupCache") }
            "Crash Reports" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Mozilla\Firefox\Crash Reports") }
        }
        "Brave Browser" = @{
            Processes = @("brave");
            "Cache de Navegação" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default\Cache") }
        }
        "Vivaldi" = @{
            Processes = @("vivaldi");
            "Cache de Navegação" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Vivaldi\User Data\Default\Cache") }
        }

        # ==========================================================
        # COMUNICACAO E REUNIOES
        # ==========================================================
        "Microsoft Teams (Novo)" = @{
            Processes = @("ms-teams", "msteams");
            "Cache Geral" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams") }
            "Logs de Diagnóstico" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams\Logs") }
        }
        "Microsoft Teams (Clássico)" = @{
            Processes = @("Teams");
            "Cache Geral" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Microsoft\Teams\Cache", "$env:APPDATA\Microsoft\Teams\Code Cache", "$env:APPDATA\Microsoft\Teams\GPUCache", "$env:APPDATA\Microsoft\Teams\blob_storage", "$env:APPDATA\Microsoft\Teams\databases", "$env:APPDATA\Microsoft\Teams\IndexedDB", "$env:APPDATA\Microsoft\Teams\Local Storage", "$env:APPDATA\Microsoft\Teams\tmp") }
            "Logs Antigos" = @{ Type = "File"; Path = @("$env:APPDATA\Microsoft\Teams\logs.txt") }
        }
        "Discord" = @{
            Processes = @("Discord");
            "Cache Geral" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\discord\Cache", "$env:APPDATA\discord\Code Cache", "$env:APPDATA\discord\GPUCache") }
        }
        "Slack" = @{
            Processes = @("slack");
            "Cache de Dados" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Slack\Cache", "$env:APPDATA\Slack\Code Cache", "$env:APPDATA\Slack\GPUCache") }
        }
        "WhatsApp" = @{
            Processes = @("WhatsApp");
            "Cache de Mídia/Dados" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\WhatsApp\Cache", "$env:APPDATA\WhatsApp\Code Cache", "$env:APPDATA\WhatsApp\GPUCache") }
            "Service Worker" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\WhatsApp\Service Worker\CacheStorage") }
        }
        "Telegram" = @{
            Processes = @("Telegram");
            "Cache de Imagens/Temp" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Telegram Desktop\tdata\user_data\cache", "$env:APPDATA\Telegram Desktop\tdata\temp") }
        }
        "Zoom" = @{
            Processes = @("Zoom");
            "Logs de Reunião" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Zoom\logs") }
            "Cache de Dados" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Zoom\data") }
        }
        "Skype" = @{
            Processes = @("Skype");
            "Cache de Navegador Interno" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Microsoft\Skype for Desktop\Cache", "$env:APPDATA\Microsoft\Skype for Desktop\Code Cache") }
        }
        "Cisco Webex" = @{
            Processes = @("CiscoCollabHost");
            "Cache e Logs" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\CiscoSpark") }
        }

        # ==========================================================
        # PRODUTIVIDADE E ESCRITORIO
        # ==========================================================
        "Microsoft Office 365" = @{
            Processes = @("winword", "excel", "powerpnt", "outlook");
            "Office File Cache (FSD)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache") }
            "Cache de Soluções (Add-ins)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Office\SolutionPackages") }
            "Logs de Telemetria" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\Office\16.0\Telemetry") }
            "Arquivos Temporários do Word" = @{ Type = "File"; Path = @("$env:APPDATA\Microsoft\Word\*.tmp", "$env:APPDATA\Microsoft\Word\~*.*") }
        }
        "Adobe Acrobat Reader" = @{
            Processes = @("AcroRd32", "Acrobat");
            "Cache de Visualização (ACR)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Adobe\Acrobat\*\Cache") }
            "Arquivos de Instalação (Setup)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Adobe\Setup") }
        }
        "Adobe Creative Cloud" = @{
            Processes = @("Adobe Desktop Service", "CCXProcess");
            "Media Cache (Common)" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Adobe\Common\Media Cache Files", "$env:APPDATA\Adobe\Common\Media Cache") }
            "Logs de Instalação" = @{ Type = "File"; Path = @("$env:ProgramFiles(x86)\Common Files\Adobe\Installers\*.log.gz") }
        }
        "LibreOffice" = @{
            Processes = @("soffice", "swriter", "scalc");
            "Cache de Usuário" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\LibreOffice\4\user\cache") }
            "Backups Temporários" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\LibreOffice\4\user\backup") }
        }
        "Notepad++" = @{
            Processes = @("notepad++");
            "Backups Não Salvos" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Notepad++\backup") }
        }

        # ==========================================================
        # FERRAMENTAS DE TI, ACESSO REMOTO E DEV
        # ==========================================================
		"Remote Desktop (RDP)" = @{
            Processes = @("mstsc");
            # O wildcard *.bin pega o cache de bitmap que ocupa centenas de MB
            "Cache de Bitmap (Imagens)" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\Microsoft\Terminal Server Client\Cache\*.bin", "$env:LOCALAPPDATA\Microsoft\Terminal Server Client\Cache\*.bmc") }
            "Cache de Banco de Dados" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\Microsoft\Terminal Server Client\Cache\*.db") }
        }
        "AnyDesk" = @{
            Processes = @("AnyDesk");
            "Logs de Conexão" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\AnyDesk\ad_logs", "$env:PROGRAMDATA\AnyDesk\ad_logs") }
            "Trace Files" = @{ Type = "File"; Path = @("$env:APPDATA\AnyDesk\*.trace") }
        }
        "TeamViewer" = @{
            Processes = @("TeamViewer");
            "Logs de Sessão" = @{ Type = "File"; Path = @("$env:APPDATA\TeamViewer\Connections*.txt") }
        }
        "Visual Studio Code" = @{
            Processes = @("Code");
            "Cache de Código" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\Code\Cache", "$env:APPDATA\Code\CachedData", "$env:APPDATA\Code\GPUCache", "$env:APPDATA\Code\Service Worker\CacheStorage") }
        }
        "Visual Studio (IDE)" = @{
            Processes = @("devenv");
            "Component Cache" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\VisualStudio\*\ComponentModelCache") }
            "Arquivos Temporários" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Microsoft\VisualStudio\*\*.tmp") }
        }
        "WinRAR" = @{
            Processes = @("WinRAR");
            "Arquivos Temporários (Drag-Drop)" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\WinRAR\Temp") }
        }
        "7-Zip" = @{
            Processes = @("7zFM");
            "Pastas Temporárias Esquecidas" = @{ Type = "FolderContent"; Path = @("$env:TEMP\7z*") }
        }

        # ==========================================================
        # MULTIMIDIA E JOGOS
        # ==========================================================
        "Spotify" = @{
            Processes = @("Spotify");
            "Cache de Mídia (Storage)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Spotify\Data", "$env:LOCALAPPDATA\Spotify\Storage") }
            "Browser Cache" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Spotify\Browser\Cache") }
        }
        "VLC Media Player" = @{
            Processes = @("vlc");
            "Cache de Capas de Album (Art)" = @{ Type = "FolderContent"; Path = @("$env:APPDATA\vlc\art") }
        }
        "Steam" = @{
            Processes = @("steam");
            "Browser Cache (Loja)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Steam\htmlcache", "$env:ProgramFiles(x86)\Steam\appcache\httpcache") }
        }
        "NVIDIA" = @{
            Processes = @();
            "Cache de Instalador (Downloader)" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\NVIDIA Corporation\Downloader") }
            "Cache de Shader (GLCache)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\NVIDIA\GLCache") }
        }
        "AMD" = @{
            Processes = @();
            "Cache de Shader (DX)" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\AMD\DxCache") }
        }

        # ==========================================================
        # ANTIVIRUS E SEGURANCA (LOGS)
        # ==========================================================
        "McAfee" = @{
            Processes = @();
            "Logs de Escaneamento" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\McAfee\DesktopProtection\Logs") }
        }
        "Symantec / Norton" = @{
            Processes = @();
            "Logs e Histórico" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\Norton\{0C55C096-0F1D-4F28-AAA2-85EF591126E7}\SRTSP\Logs") } # GUID pode variar
        }
        "Java (Sun)" = @{
            Processes = @("java", "javaw");
            "Cache de Applets" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\Sun\Java\Deployment\cache") }
        }
    }
	
	
    BloatwareApps = [ordered]@{
        "Microsoft.549981C3F5F10"                  = @{ FriendlyName = "Cortana (Assistente)";                  WingetId = "9N2L52R72P9D" }
        "Microsoft.WindowsStore"                  = @{ FriendlyName = "Microsoft Store (Loja)";                WingetId = "9WZDNCRFJBMP" }
        "Microsoft.WindowsFeedbackHub"            = @{ FriendlyName = "Hub de Feedback";                       WingetId = "9NBLGGH4R32N" }
        "Microsoft.GetHelp"                       = @{ FriendlyName = "Obter Ajuda";                           WingetId = "9PKB9M2G2GC6" }
        "Microsoft.Getstarted"                    = @{ FriendlyName = "Introdução (Dicas)";                    WingetId = "9NBLGGH4V3X3" }
        "Microsoft.MicrosoftSolitaireCollection"    = @{ FriendlyName = "Paciência (Coleção de Jogos)";        WingetId = "9WZDNCRFHWD2" }
        "Microsoft.People"                        = @{ FriendlyName = "Pessoas (Contatos)";                    WingetId = "9NBLGGH10PG8" }
        "Microsoft.Wallet"                        = @{ FriendlyName = "Carteira";                              WingetId = "9NBLGGH62K36" }
        "Microsoft.WindowsAlarms"                 = @{ FriendlyName = "Alarmes e Relogio";                     WingetId = "9WZDNCRFBLM0" }
        "Microsoft.WindowsCamera"                 = @{ FriendlyName = "Camera";                                WingetId = "9WZDNCRFJBBG" }
        "microsoft.windowscommunicationsapps"     = @{ FriendlyName = "Email e Calendário";                    WingetId = "9WZDNCRFHVQM" }
        "Microsoft.WindowsMaps"                   = @{ FriendlyName = "Mapas";                                 WingetId = "9WZDNCRDTBVB" }
        "Microsoft.WindowsSoundRecorder"          = @{ FriendlyName = "Gravador de Voz";                       WingetId = "9WZDNCRFHWKN" }
        "Microsoft.Xbox.TCUI"                     = @{ FriendlyName = "Interface de Jogo Xbox";                WingetId = "9NTN0S632258" } 
        "Microsoft.XboxApp"                       = @{ FriendlyName = "Aplicativo Xbox";                       WingetId = "9MV0B5HZVK9Z" }
        "Microsoft.XboxGameOverlay"               = @{ FriendlyName = "Barra de Jogo Xbox";                    WingetId = "9N0P1P2327D5" }
        "Microsoft.XboxGamingOverlay"             = @{ FriendlyName = "Overlay de Jogo Xbox";                  WingetId = "9N0P1P2327D5" }
        "Microsoft.XboxSpeechToTextOverlay"       = @{ FriendlyName = "Legendas de Jogo Xbox";                 WingetId = "9N138V43T07Z" }
        "Microsoft.YourPhone"                     = @{ FriendlyName = "Vincular ao Celular";                   WingetId = "9NMPJ99VBFV3" }
        "Microsoft.ZuneMusic"                     = @{ FriendlyName = "Groove Música";                         WingetId = "9WZDNCRFJ3PT" }
        "Microsoft.ZuneVideo"                     = @{ FriendlyName = "Filmes e TV";                           WingetId = "9WZDNCRFJ3P2" }
        "Microsoft.MixedReality.Portal"           = @{ FriendlyName = "Portal de Realidade Mista";             WingetId = "9NG1H8B3ZC7M" }
        "Microsoft.BingWeather"                   = @{ FriendlyName = "Clima";                                 WingetId = "9WZDNCRFJ3Q2" }
        "Microsoft.BingNews"                      = @{ FriendlyName = "Notícias";                              WingetId = "9WZDNCRFHVFW" }
    }
	# URLs para o instalador automatico do Winget (se necessario)
    VCLibsUrl           = "https://aka.ms/Microsoft.VCLibs.x64.14.00.Desktop.appx"
    WingetInstallerUrl  = "https://github.com/microsoft/winget-cli/releases/download/v1.7.11132/Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle"
}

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

# ===================================================================================
# CONFIGURADOR: configuracoes persistentes (tema, cores, logo, favicon, inicio com o
# Windows e sons). Arquivo: %APPDATA%\AZTools\settings.json
# ===================================================================================
$script:settingsDir  = Join-Path $env:APPDATA "AZTools"
$script:settingsFile = Join-Path $script:settingsDir "settings.json"
$script:startupTaskName = "AZTools"
$script:startupDir      = Join-Path $env:ProgramData "AZTools"

$script:themePresets = [ordered]@{
    "Roxo (Padrão)"   = @{ FormBackground = "#2D2D30"; ControlBackground = "#3E3E42"; ControlBorder = "#555555"; Foreground = "#F1F1F1"; Accent = "#6D00EF" }
    "Azul Escuro"     = @{ FormBackground = "#1B2430"; ControlBackground = "#273244"; ControlBorder = "#3D4B63"; Foreground = "#EAF0F8"; Accent = "#1E6FD9" }
    "Verde Escuro"    = @{ FormBackground = "#1E2A24"; ControlBackground = "#2B3B33"; ControlBorder = "#46594F"; Foreground = "#ECF5EF"; Accent = "#1F9D55" }
    "Vermelho Escuro" = @{ FormBackground = "#2B1F21"; ControlBackground = "#3D2C2F"; ControlBorder = "#5C4246"; Foreground = "#F7EDEE"; Accent = "#C62839" }
    "Claro"           = @{ FormBackground = "#F3F3F3"; ControlBackground = "#FFFFFF"; ControlBorder = "#BDBDBD"; Foreground = "#1F1F1F"; Accent = "#0067C0" }
    "Alto Contraste"  = @{ FormBackground = "#000000"; ControlBackground = "#111111"; ControlBorder = "#FFFFFF"; Foreground = "#FFFFFF"; Accent = "#FFD600" }
}

function Get-AZDefaultSettings {
    $d = $script:themePresets["Roxo (Padrão)"]
    return @{
        Theme = "Roxo (Padrão)"
        FormBackground = $d.FormBackground; ControlBackground = $d.ControlBackground; ControlBorder = $d.ControlBorder
        Foreground = $d.Foreground; Accent = $d.Accent
        LogoPath = ""; FaviconPath = ""
        StartWithWindows = $false
        SoundsEnabled = $true
        SoundOpen = "None"; SoundStart = "System:Asterisk"; SoundSuccess = "System:Asterisk"; SoundError = "System:Hand"
        Layout = "Clássico"
        AutoAnalyze = $false
        RepoPath = ""
        AlwaysOnTop = $true
        WindowW = 0; WindowH = 0; WindowMax = $false           # tamanho da janela lembrado entre aberturas (0 = padrao)
        # Compartilhamento via git (editaveis em Configuracoes > Repositorio Git)
        SharedBaseUrl = ""                                     # vazio = usa o endereco de atualizacao padrao
        GitRemoteUrl = "git@github.com:aalves90/aztools.git"
        GitBranch = "main"
        GitSshKeyPath = ""                                     # so o CAMINHO do arquivo da chave; nunca o conteudo
        GitAuthorName = ""
        GitAuthorEmail = ""
        ActionTemplates = @()                                  # templates de acao do usuario (aba Home)
        HomeIcons = @{}                                        # icone (emoji) escolhido por item da Home ("tpl|Nome" / "quick|Titulo")
        HomeHidden = @()                                       # itens da Home que o usuario escondeu ("tpl|Nome" / "quick|Titulo")
        ComplianceLists = @()                                  # checklists de conformidade do usuario (aba Conformidade)
        ComplianceActive = ""                                  # checklist selecionado
        CustomApps = @()
    }
}

# Modelos de layout disponiveis (nome -> descricao exibida no Configurador)
$script:layoutModels = [ordered]@{
    "Clássico"                 = "Abas no topo e log de execução embaixo (layout original)."
    "Log Lateral"              = "Abas ocupam a área principal e o log fica em uma coluna a direita."
    "Log Compacto"             = "Abas ocupam quase toda a janela; o log vira uma faixa baixa embaixo."
    "Abas Laterais"            = "Menu de abas na lateral esquerda, com o log em faixa embaixo."
}

function ConvertTo-AZPlain([string]$s) {
    # texto sem acentos e em minusculas: compara nomes de itens/temas/layouts independente de acentuacao
    if ($null -eq $s) { return "" }
    return ([regex]::Replace($s.Normalize([System.Text.NormalizationForm]::FormD), '\p{M}', '')).ToLowerInvariant()
}

function Load-AZSettings {
    $s = Get-AZDefaultSettings
    try {
        if (Test-Path -LiteralPath $script:settingsFile) {
            $json = Get-Content -LiteralPath $script:settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($k in @($s.Keys)) {
                if ($null -ne $json.PSObject.Properties[$k]) { $s[$k] = $json.$k }
            }
        }
    } catch {
        Write-Host "AVISO: não foi possível ler settings.json: $($_.Exception.Message)" -ForegroundColor Yellow
        # Arquivo corrompido: guarda uma copia para diagnostico e segue com os padroes
        try { Copy-Item -LiteralPath $script:settingsFile -Destination "$($script:settingsFile).corrompido" -Force -ErrorAction SilentlyContinue } catch {}
    }
    # Normaliza CustomApps (JSON -> lista de hashtables validadas)
    $normalized = New-Object System.Collections.Generic.List[object]
    foreach ($ca in @($s.CustomApps)) {
        if ($null -eq $ca) { continue }
        $h = @{}
        foreach ($p in $ca.PSObject.Properties) { $h[$p.Name] = $p.Value }
        if ($h.Name -and $h.Kind -in @('choco', 'url', 'web')) { $normalized.Add($h) }
    }
    $s.CustomApps = $normalized.ToArray()
    # Normaliza ActionTemplates (JSON -> lista de hashtables validadas)
    $tpls = New-Object System.Collections.Generic.List[object]
    foreach ($t in @($s.ActionTemplates)) {
        if ($null -eq $t) { continue }
        $h = @{}; foreach ($p in $t.PSObject.Properties) { $h[$p.Name] = $p.Value }
        $nm = ("$($h.Name)" -replace '[\x00-\x1F]', '').Trim()
        $tk = @(@($h.Tasks) | Where-Object { "$_" -match '^[a-z]+\|.{1,200}$' } | ForEach-Object { "$_" } | Select-Object -First 80)
        if ($nm.Length -ge 2 -and $nm.Length -le 40 -and $tk.Count -gt 0) {
            $ic = "$($h.Icon)"; if ($ic.Length -gt 8 -or $ic -match '[\x00-\x1F]') { $ic = '' }
            $tpls.Add(@{ Name = $nm; Description = (("$($h.Description)" -replace '[\x00-\x1F]', '').Trim()); Icon = $ic; Tasks = $tk })
        }
    }
    $s.ActionTemplates = $tpls.ToArray()
    # Normaliza checklists de conformidade (JSON -> hashtables validadas)
    $cl = New-Object System.Collections.Generic.List[object]
    foreach ($l in @($s.ComplianceLists)) {
        if ($null -eq $l) { continue }
        $nm = ("$($l.Name)" -replace '[\x00-\x1F]', '').Trim()
        if ($nm.Length -lt 2 -or $nm.Length -gt 40) { continue }
        $ids = @(@($l.Items) | Where-Object { "$_" -match '^(app|sys):[a-z0-9]+$' } | ForEach-Object { "$_" })
        $cus = @(@($l.Custom) | Where-Object { $_ -and "$($_.Name)" } | Select-Object -First 100 | ForEach-Object { @{ Name = "$($_.Name)"; Match = "$($_.Match)"; MinVersion = "$($_.MinVersion)"; Choco = "$($_.Choco)" } })
        $cl.Add(@{ Name = $nm; Items = $ids; Custom = $cus })
    }
    $s.ComplianceLists = $cl.ToArray()
    $hi = @{}
    $rawIcons = $s.HomeIcons
    $pairs = if ($rawIcons -is [System.Collections.IDictionary]) { $rawIcons.Keys | ForEach-Object { @{ N = "$_"; V = $rawIcons[$_] } } } elseif ($rawIcons) { $rawIcons.PSObject.Properties | ForEach-Object { @{ N = $_.Name; V = $_.Value } } } else { @() }
    foreach ($pr in $pairs) { $v = "$($pr.V)"; if ($pr.N -match '^(tpl|quick)\|.{1,60}$' -and $v.Length -ge 1 -and $v.Length -le 8 -and $v -notmatch '[\x00-\x1F]') { $hi[$pr.N] = $v } }
    $s.HomeIcons = $hi
    $s.HomeHidden = @(@($s.HomeHidden) | Where-Object { "$_" -match '^(tpl|quick)\|.{1,60}$' } | ForEach-Object { "$_" } | Select-Object -First 200)
    # nomes salvos antes da revisao de portugues (sem acento) continuam valendo
    foreach ($pair in @(@('Layout', $script:layoutModels), @('Theme', $script:themePresets))) {
        $cur = "$($s[$pair[0]])"
        if ($cur -and -not $pair[1].Contains($cur)) { foreach ($k in $pair[1].Keys) { if ((ConvertTo-AZPlain $k) -eq (ConvertTo-AZPlain $cur)) { $s[$pair[0]] = $k; break } } }
    }
    if (-not $script:layoutModels.Contains("$($s.Layout)")) { $s.Layout = "Clássico" }
    # Valida cores (hex #RRGGBB); valor invalido volta ao padrao
    $def = Get-AZDefaultSettings
    foreach ($c in 'FormBackground','ControlBackground','ControlBorder','Foreground','Accent') {
        if ("$($s[$c])" -notmatch '^#[0-9A-Fa-f]{6}$') { $s[$c] = $def[$c] }
    }
    $script:settings = $s
}

function Save-AZSettings {
    try {
        if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
        $json = ([pscustomobject]$script:settings) | ConvertTo-Json -Depth 6
        # Escrita atomica: grava em arquivo temporario e troca, evitando settings.json truncado se o processo for interrompido
        $tmp = "$($script:settingsFile).tmp"
        [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $script:settingsFile) {
            $bak = "$($script:settingsFile).bak"
            [System.IO.File]::Replace($tmp, $script:settingsFile, $bak)   # backup nao pode ser $null (vira caminho vazio e falha)
            Remove-Item -LiteralPath $bak -Force -ErrorAction SilentlyContinue
        } else { [System.IO.File]::Move($tmp, $script:settingsFile) }
        return $true
    } catch {
        Update-Status "ERRO ao salvar configurações: $($_.Exception.Message)"
        return $false
    }
}

function Get-ContrastTextColor([System.Drawing.Color]$bg) {
    $lum = (0.299 * $bg.R + 0.587 * $bg.G + 0.114 * $bg.B)
    if ($lum -gt 150) { return [System.Drawing.Color]::Black } else { return [System.Drawing.Color]::White }
}

function Test-AZLightTheme {
    $bg = $script:themeColors.ControlBackground
    return ((0.299 * $bg.R + 0.587 * $bg.G + 0.114 * $bg.B) -gt 150)
}

function Get-AZSemanticColor([string]$Kind) {
    # Cores de status que continuam legiveis em temas claros E escuros.
    # (LightGreen/Khaki/Salmon/White sobre fundo claro simplesmente somem.)
    $light = Test-AZLightTheme
    switch ($Kind) {
        'Ok'    { if ($light) { return [System.Drawing.Color]::FromArgb(20, 120, 50) }  else { return [System.Drawing.Color]::LightGreen } }
        'Warn'  { if ($light) { return [System.Drawing.Color]::FromArgb(190, 90, 0) }   else { return [System.Drawing.Color]::Orange } }
        'Bad'   { if ($light) { return [System.Drawing.Color]::FromArgb(176, 32, 32) }  else { return [System.Drawing.Color]::Salmon } }
        'Info'  { if ($light) { return [System.Drawing.Color]::FromArgb(120, 90, 0) }   else { return [System.Drawing.Color]::Khaki } }
        'Muted' { if ($light) { return [System.Drawing.Color]::FromArgb(100, 100, 100) } else { return [System.Drawing.Color]::DarkGray } }
        default { return $script:themeColors.Foreground }
    }
}

function Set-AZThemeColorsFromSettings {
    $conv = [System.Drawing.ColorTranslator]
    $script:themeColors.FormBackground    = $conv::FromHtml($script:settings.FormBackground)
    $script:themeColors.ControlBackground = $conv::FromHtml($script:settings.ControlBackground)
    $script:themeColors.ControlBorder     = $conv::FromHtml($script:settings.ControlBorder)
    $script:themeColors.Foreground        = $conv::FromHtml($script:settings.Foreground)
    $script:themeColors.Accent            = $conv::FromHtml($script:settings.Accent)
    $script:themeColors.ForegroundButton  = Get-ContrastTextColor $script:themeColors.Accent
}

function Import-AZImage([string]$SourcePath, [string]$Kind) {
    # Copia o arquivo escolhido para a pasta de configuracoes e retorna o caminho da copia.
    if (-not (Test-Path -LiteralPath $SourcePath)) { throw "Arquivo não encontrado: $SourcePath" }
    $ext = [System.IO.Path]::GetExtension($SourcePath).ToLower()
    if ($ext -notin @('.png', '.jpg', '.jpeg', '.bmp', '.gif', '.ico')) { throw "Formato não suportado ($ext). Use PNG, JPG, BMP, GIF ou ICO." }
    if ((Get-Item -LiteralPath $SourcePath).Length -gt 5MB) { throw "Arquivo muito grande (máximo 5 MB)." }
    # Valida que o arquivo e realmente uma imagem
    if ($ext -eq '.ico') { $t = New-Object System.Drawing.Icon($SourcePath); $t.Dispose() }
    else { $img = [System.Drawing.Image]::FromFile($SourcePath); $img.Dispose() }
    if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
    $dest = Join-Path $script:settingsDir ("$Kind$ext")
    Get-ChildItem -LiteralPath $script:settingsDir -Filter "$Kind.*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath $SourcePath -Destination $dest -Force
    return $dest
}

function Get-AZImageFromFile([string]$Path) {
    # Le o arquivo para a memoria (nao deixa o arquivo bloqueado)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $ms = New-Object System.IO.MemoryStream(, $bytes)
    return [System.Drawing.Image]::FromStream($ms)
}

function Set-AZLogo {
    # Logo da barra de titulo: personalizada (arquivo) ou padrao (URL)
    try {
        if ($script:settings.LogoPath -and (Test-Path -LiteralPath $script:settings.LogoPath)) {
            $ext = [System.IO.Path]::GetExtension($script:settings.LogoPath).ToLower()
            if ($ext -eq '.ico') { $titleIcon.Image = (New-Object System.Drawing.Icon($script:settings.LogoPath, 32, 32)).ToBitmap() }
            else { $titleIcon.Image = Get-AZImageFromFile $script:settings.LogoPath }
            return
        }
        # Logo padrao: usa copia em cache (abertura instantanea). Sem cache, baixa em SEGUNDO PLANO
        # (antes o download sincrono, sem timeout, travava a abertura da janela em rede lenta).
        $cache = Join-Path $script:settingsDir "logo-default.img"
        if (Test-Path -LiteralPath $cache) {
            $titleIcon.Image = Get-AZImageFromFile $cache
            return
        }
        Start-AZAsync -ArgumentList @($script:config.LogoUrl, $cache, $script:settingsDir) -Work {
            param($url, $cachePath, $dir)
            try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.UserAgent = "Mozilla/5.0"; $req.Timeout = 8000; $req.ReadWriteTimeout = 8000
            $resp = $req.GetResponse()
            try {
                $ms = New-Object System.IO.MemoryStream
                $resp.GetResponseStream().CopyTo($ms)
                if ($ms.Length -gt 0 -and $ms.Length -lt 2MB) {
                    if (-not (Test-Path -LiteralPath $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
                    [System.IO.File]::WriteAllBytes($cachePath, $ms.ToArray())
                    return $cachePath
                }
            } finally { $resp.Close() }
        } -OnDone {
            param($r)
            try { if ($r -and $r.Count -gt 0 -and (Test-Path -LiteralPath "$($r[0])")) { $titleIcon.Image = Get-AZImageFromFile "$($r[0])" } } catch { }
        } -OnError { param($m) }
    } catch { }  # falha no logo e aceitavel
}

function Set-AZFavicon {
    # Icone da janela / barra de tarefas
    try {
        if ($script:settings.FaviconPath -and (Test-Path -LiteralPath $script:settings.FaviconPath)) {
            $ext = [System.IO.Path]::GetExtension($script:settings.FaviconPath).ToLower()
            if ($ext -eq '.ico') { $form.Icon = New-Object System.Drawing.Icon($script:settings.FaviconPath) }
            else {
                $bmp = New-Object System.Drawing.Bitmap((Get-AZImageFromFile $script:settings.FaviconPath), 32, 32)
                $form.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
            }
        } elseif ($script:defaultFormIcon) {
            $form.Icon = $script:defaultFormIcon
        }
    } catch { Update-Status "AVISO: não foi possível aplicar o favicon: $($_.Exception.Message)" }
}

# --- Fixar janela na frente (TopMost) ou tratar como janela normal ---
function Update-AZPinButton {
    if (-not $pinButton) { return }
    if ($null -eq $script:hasMdl2) {
        $script:hasMdl2 = [bool]((New-Object System.Drawing.Text.InstalledFontCollection).Families | Where-Object { $_.Name -eq 'Segoe MDL2 Assets' })
    }
    $on = [bool]$form.TopMost
    if ($script:hasMdl2) {
        $pinButton.Font = New-Object System.Drawing.Font("Segoe MDL2 Assets", 11)
        $pinButton.Text = if ($on) { [string][char]0xE718 } else { [string][char]0xE77A }   # Pin / UnPin
        $pinButton.Width = 40
    } else {
        $pinButton.Font = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
        $pinButton.Text = if ($on) { "Fixa" } else { "Livre" }
        $pinButton.Width = 48
    }
    $toolTipAccess.SetToolTip($pinButton, $(if ($on) { "Janela FIXA na frente das outras. Clique para tratar como janela normal." } else { "Janela normal. Clique para fixar na frente das outras." }))
}

function Set-AZTopMost([bool]$On, [bool]$Save = $true) {
    $form.TopMost = $On
    $script:settings.AlwaysOnTop = $On
    Update-AZPinButton
    if ($Save) { [void](Save-AZSettings) }
    Update-Status $(if ($On) { "Janela fixada na frente das outras." } else { "Janela tratada como normal (pode ficar atrás de outras)." })
}

# --- Icones das abas (glifos Segoe MDL2 Assets desenhados em bitmaps; sem arquivos externos) ---
function Set-AZTabIcons {
    if (-not $tabControl -or $tabControl.TabPages.Count -eq 0) { return }
    try {
        $fonts = (New-Object System.Drawing.Text.InstalledFontCollection).Families | ForEach-Object { $_.Name }
        $useMdl2 = $fonts -contains 'Segoe MDL2 Assets'
        $fontName = if ($useMdl2) { 'Segoe MDL2 Assets' } else { 'Segoe UI Symbol' }
        # Ordem = ordem das abas. (MDL2 / alternativa Unicode caso a fonte nao exista)
        $mdl2 = @(0xE80F, 0xE713, 0xE74D, 0xE71D, 0xE772, 0xE73E, 0xE945, 0xEA18, 0xE734, 0xE712, 0xE771, 0xE8FD)
        $uni  = @(0x2302, 0x2699, 0x2702, 0x25A3, 0x2328, 0x2714, 0x26A1, 0x26E8, 0x2605, 0x22EE, 0x270E, 0x2630)
        $codes = if ($useMdl2) { $mdl2 } else { $uni }
        $script:tabGlyphs = @($codes | ForEach-Object { [string][char]$_ })
        $script:tabGlyphFontName = $fontName

        # No modo normal o cabecalho da aba e desenhado pelo Windows (fundo claro): usa o destaque, escurecido se for claro demais
        $c = $script:themeColors.Accent
        if ((0.299 * $c.R + 0.587 * $c.G + 0.114 * $c.B) -gt 170) { $c = [System.Windows.Forms.ControlPaint]::Dark($c) }
        $il = New-Object System.Windows.Forms.ImageList
        $il.ColorDepth = [System.Windows.Forms.ColorDepth]::Depth32Bit
        $il.ImageSize = New-Object System.Drawing.Size(20, 20)
        $font = New-Object System.Drawing.Font($fontName, 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $brush = New-Object System.Drawing.SolidBrush($c)
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = [System.Drawing.StringAlignment]::Center; $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        foreach ($g in $script:tabGlyphs) {
            $bmp = New-Object System.Drawing.Bitmap(20, 20, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $gfx = [System.Drawing.Graphics]::FromImage($bmp)
            $gfx.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
            $gfx.DrawString($g, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, 20, 20)), $sf)
            $gfx.Dispose()
            [void]$il.Images.Add($bmp)
        }
        $font.Dispose(); $brush.Dispose(); $sf.Dispose()
        $old = $tabControl.ImageList
        $tabControl.ImageList = $il
        for ($i = 0; $i -lt $tabControl.TabPages.Count -and $i -lt $il.Images.Count; $i++) { $tabControl.TabPages[$i].ImageIndex = $(if ($tabControl.TabPages[$i].Tag -eq "AZSep") { -1 } else { $i }) }
        if ($old) { $old.Dispose() }
    } catch { Write-Host "AVISO: ícones das abas indisponíveis: $($_.Exception.Message)" -ForegroundColor Yellow }
}

function Apply-AZTheme {
    # Reaplica o tema a interface inteira, ao vivo
    Set-AZThemeColorsFromSettings
    $form.SuspendLayout()
    try { Apply-DarkTheme -Control $form } finally { $form.ResumeLayout($true) }
    Set-AZTabIcons
    Set-AZTreeRunIcons
    try { Build-AZHome } catch { }   # recolore os icones da Home
    try { if ($script:drvInstalled.Count -gt 0) { Update-AZDriversList } } catch { }
    # Cores de status (instalado/atualizacao) dependem do tema: reaplica nas listas ja carregadas
    try {
        $warn = Get-AZSemanticColor 'Warn'
        foreach ($it in $chocoUpdatesListView.Items) { $it.ForeColor = $warn }
        if ($script:softwaresTabHasBeenAnalyzed) { Populate-AppsTreeView }
    } catch { }
    try { Set-FormTitleBarColor -Form $form -TitleBarBackgroundColor $script:themeColors.Accent -TitleBarTextColor $script:themeColors.ForegroundButton } catch {}
    $form.Refresh()
}

function Apply-AZLayout {
    # Aplica o modelo de layout escolhido (reposiciona abas e log) sem recriar controles
    if (-not $form -or -not $tabControl -or -not $statusGroup -or -not $mainAreaPanel) { return }
    $name = "$($script:settings.Layout)"
    $form.SuspendLayout(); $mainAreaPanel.SuspendLayout()
    try {
        # Estado base (Classico)
        $tabControl.Alignment = 'Top'
        $tabControl.SizeMode = 'Normal'
        $tabControl.DrawMode = 'Normal'
        $tabControl.ItemSize = New-Object System.Drawing.Size(0, 0)
        switch ($name) {
            "Log Lateral" {
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Right'; $statusGroup.Width = 380
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)   # controle Fill precisa ser o ultimo a ser encaixado
            }
            "Log Compacto" {
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 130
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
            "Abas Laterais" {
                $tabControl.Alignment = 'Left'
                $tabControl.SizeMode = 'Fixed'
                $tabControl.ItemSize = New-Object System.Drawing.Size(42, 190)
                $tabControl.DrawMode = 'OwnerDrawFixed'
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 150
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
            default {
                # Classico: abas ocupam o espaco todo (antes: altura fixa de 400 px, que cortava a Home em tela cheia) e o log fica embaixo
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 230
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
        }
    } finally {
        $mainAreaPanel.ResumeLayout($true); $form.ResumeLayout($true)
    }
    $tabControl.Invalidate()
}

# --- Sons de execucao ---
function Play-AZSound([string]$EventName, [string]$SpecOverride = "", [switch]$Force) {
    # EventName: Open | Start | Success | Error. -SpecOverride/-Force: usados pelo botao "Testar" do configurador
    try {
        if (-not $Force -and (-not $script:settings -or -not $script:settings.SoundsEnabled)) { return }
        $spec = if ($SpecOverride) { $SpecOverride } else { "$($script:settings["Sound$EventName"])" }
        if ([string]::IsNullOrWhiteSpace($spec) -or $spec -eq "None") { return }
        if ($spec.StartsWith("System:")) {
            # Toca o WAV direto de Windows\Media (nao depende do esquema de sons do usuario, que muitas vezes esta mudo/igual para todos os eventos)
            $kind = $spec.Substring(7)
            $wavName = switch ($kind) {
                "Asterisk"    { "Windows Notify System Generic.wav" }
                "Beep"        { "Windows Ding.wav" }
                "Exclamation" { "Windows Exclamation.wav" }
                "Hand"        { "Windows Critical Stop.wav" }
                "Question"    { "Windows Notify.wav" }
                default       { "" }
            }
            $wavPath = if ($wavName) { Join-Path $env:windir "Media\$wavName" } else { "" }
            if ($wavPath -and (Test-Path -LiteralPath $wavPath)) {
                $script:soundPlayer = New-Object System.Media.SoundPlayer($wavPath)
                $script:soundPlayer.Play()
            } else {
                switch ($kind) {
                    "Asterisk"    { [System.Media.SystemSounds]::Asterisk.Play() }
                    "Beep"        { [System.Media.SystemSounds]::Beep.Play() }
                    "Exclamation" { [System.Media.SystemSounds]::Exclamation.Play() }
                    "Hand"        { [System.Media.SystemSounds]::Hand.Play() }
                    "Question"    { [System.Media.SystemSounds]::Question.Play() }
                }
            }
        } elseif ($spec.StartsWith("File:")) {
            $f = $spec.Substring(5)
            if ((Test-Path -LiteralPath $f) -and [System.IO.Path]::GetExtension($f).ToLower() -eq ".wav") {
                $script:soundPlayer = New-Object System.Media.SoundPlayer($f)
                $script:soundPlayer.Play()   # assincrono: nao trava a interface
            }
        }
    } catch { }
}

# --- Iniciar junto com o Windows (Tarefa Agendada com privilegios elevados) ---
function Test-AZStartupEnabled {
    try { return [bool](Get-ScheduledTask -TaskName $script:startupTaskName -ErrorAction SilentlyContinue) } catch { return $false }
}

function Set-AZStartup([bool]$Enable) {
    if (-not $Enable) {
        if (Test-AZStartupEnabled) { Unregister-ScheduledTask -TaskName $script:startupTaskName -Confirm:$false -ErrorAction Stop }
        return
    }
    # Pasta protegida (so SYSTEM e Administradores): guarda a copia local e o stub de inicializacao
    if (-not (Test-Path -LiteralPath $script:startupDir)) { New-Item -Path $script:startupDir -ItemType Directory -Force | Out-Null }
    & icacls.exe $script:startupDir /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" | Out-Null

    $localCopy = Join-Path $script:startupDir "AZTools-main.ps1"
    if ($PSCommandPath -and (Test-Path -LiteralPath $PSCommandPath)) { Copy-Item -LiteralPath $PSCommandPath -Destination $localCopy -Force }

    # Stub: baixa a versao mais recente e confere o SHA256; se offline/invalido, usa a copia local
    $stub = @'
# AZTools - stub de inicializacao (gerado pelo AZTools)
$base  = '__BASE__'
$local = '__LOCAL__'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
$run = $local
$dir = Join-Path $env:ProgramData ('AZTools\run\' + [guid]::NewGuid().ToString('N'))
try {
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    & icacls.exe $dir /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' | Out-Null
    $f = Join-Path $dir 'AZTools-main.ps1'
    Invoke-WebRequest -Uri "$base/AZTools-main.ps1?v=$(Get-Random)" -OutFile $f -UseBasicParsing
    Invoke-WebRequest -Uri "$base/AZTools-main.ps1.sha256?v=$(Get-Random)" -OutFile "$f.sha256" -UseBasicParsing
    $exp = ((Get-Content -LiteralPath "$f.sha256" -Raw) -split '\s+')[0].Trim().ToLower()
    if ($exp -match '^[0-9a-f]{64}$' -and $exp -eq (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()) { $run = $f }
} catch {}
if (Test-Path -LiteralPath $run) {
    Start-Process powershell.exe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + $run + '"') -Wait
}
if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue }
'@
    $stub = $stub.Replace('__BASE__', $script:config.UpdateBaseUrl).Replace('__LOCAL__', $localCopy)
    $stubPath = Join-Path $script:startupDir "startup.ps1"
    [System.IO.File]::WriteAllText($stubPath, $stub, (New-Object System.Text.UTF8Encoding($true)))

    $user = "$env:USERDOMAIN\$env:USERNAME"
    $action    = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File `"$stubPath`""
    $trigger   = New-ScheduledTaskTrigger -AtLogOn -User $user
    $trigger.Delay = "PT30S"
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
    $settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
    Register-ScheduledTask -TaskName $script:startupTaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Inicia o AZTools (AZCorp Tech) ao entrar no Windows" -Force | Out-Null
}

Load-AZSettings
Set-AZThemeColorsFromSettings

$script:logQueue = New-Object System.Collections.Concurrent.ConcurrentQueue[string]
$script:logJob = $null
$script:stopLogJob = $false
$script:taskResults = [ordered]@{}
$script:rebootRequired = $false
$script:hostname = [System.Net.Dns]::GetHostName()
$script:foundCaches = @{}
$script:isUpdatingChecks = $false
$script:dismRepairSuggested = $false
$script:cleanupTabHasBeenAnalyzed = $false   # Para a aba de Limpeza
$script:softwaresTabHasBeenAnalyzed = $false # Para a aba de Softwares
$script:debloatTabHasBeenAnalyzed = $false   # Para a aba de Bloatware
$script:initialScanTimer = New-Object System.Windows.Forms.Timer

$script:executionJob = $null
$script:loadingOverlay = $null
$script:progressTimer = New-Object System.Windows.Forms.Timer
$script:progressTimer.Interval = 250 # Verifica o progresso 4 vezes por segundo

# Cache para a lista de aplicativos instalados, para evitar re-scans desnecessarios
$script:cachedInstalledApps = $null

# NOVO: Cache para a lista de Recursos do Windows
$script:cachedWindowsFeatures = $null

# Variavel para armazenar o estado da ordenacao das tabelas
$script:listViewSortState = @{}

# --- Configuracao do Log ---
# O log fica em %LOCALAPPDATA%\AZTools\Logs (a pasta do script pode ser temporaria e apagada pelo launcher).
# Escrita direta e em-processo (StreamWriter com AutoFlush): o antigo Start-Job nao recebia as mensagens
# (a fila era serializada para outro processo) e custava um powershell.exe a mais. Falha de log nao encerra o app.
$script:logWriter = $null
$logDir  = Join-Path $env:LOCALAPPDATA "AZTools\Logs"
$logFile = Join-Path $logDir "AZTools-Install-Log_$($script:hostname).txt"
try {
    if (-not (Test-Path -LiteralPath $logDir)) { New-Item -Path $logDir -ItemType Directory -Force | Out-Null }
    # Rotacao simples: acima de 2 MB guarda uma copia .old e recomeca
    if ((Test-Path -LiteralPath $logFile) -and ((Get-Item -LiteralPath $logFile).Length -gt 2MB)) {
        Move-Item -LiteralPath $logFile -Destination "$logFile.old" -Force -ErrorAction SilentlyContinue
    }
    $fs = New-Object System.IO.FileStream($logFile, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
    $script:logWriter = New-Object System.IO.StreamWriter($fs, (New-Object System.Text.UTF8Encoding($false)))
    $script:logWriter.AutoFlush = $true
    $script:logWriter.WriteLine("--- Log de Execução AZTools - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ---")
} catch {
    Write-Host "AVISO: log em arquivo desativado ($($_.Exception.Message))." -ForegroundColor Yellow
    $script:logWriter = $null
}


# #############################################################################
# ####### INICIO DE TODAS AS DEFINICOES DE FUNCOES #######
# #############################################################################

# --- Funcoes Auxiliares de UI ---
function Add-ListViewColumns {
    param(
        [System.Windows.Forms.ListView]$ListView,
        [string[]]$Columns
    )
    $ListView.Columns.Clear()
    foreach ($col in $Columns) {
        $ListView.Columns.Add($col, -2) | Out-Null
    }
}

function Create-TitledControlPanel {
    param(
        [System.Windows.Forms.Control]$ParentControl,
        [string]$Title,
        [System.Windows.Forms.Control]$Control,
        [string]$ExtraButtonText = "",
        [scriptblock]$ExtraButtonAction = $null
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    
    $Control.Dock = "Fill"
    $Control.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    
    $buttonPanel = New-Object System.Windows.Forms.Panel; $buttonPanel.Height = 30; $buttonPanel.Dock = "Bottom"
      
    # Botao Marcar Todos
    $selectAllBtn = New-Object System.Windows.Forms.Button
    $selectAllBtn.Text = "Marcar Todos"
    $selectAllBtn.Dock = "Left"
    $selectAllBtn.AutoSize = $true
    $selectAllBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $selectAllBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0) # Espaco interno para beleza

    # Botao Desmarcar Todos
    $deselectAllBtn = New-Object System.Windows.Forms.Button
    $deselectAllBtn.Text = "Desmarcar Todos"
    $deselectAllBtn.Dock = "Left"
    $deselectAllBtn.AutoSize = $true
    $deselectAllBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $deselectAllBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0) # Espaco interno para beleza
    
    # ------------------------------------
    
    $selectAllBtn.Add_Click({ 
        $targetControl = $this.Parent.Parent.Controls | Where-Object { $_ -isnot [System.Windows.Forms.Panel] }
        if ($targetControl) { Set-CheckedStateOnControl -Control $targetControl -State $true }
    })
    $deselectAllBtn.Add_Click({ 
        $targetControl = $this.Parent.Parent.Controls | Where-Object { $_ -isnot [System.Windows.Forms.Panel] }
        if ($targetControl) { Set-CheckedStateOnControl -Control $targetControl -State $false }
    })
    
    # A ordem aqui importa para o Dock=Left. O primeiro adicionado fica na extrema esquerda.
    $buttonPanel.Controls.AddRange(@($deselectAllBtn, $selectAllBtn))

    if (-not [string]::IsNullOrWhiteSpace($ExtraButtonText) -and $ExtraButtonAction) {
        $extraBtn = New-Object System.Windows.Forms.Button
        $extraBtn.Text = $ExtraButtonText
        $extraBtn.Dock = "Right"
        # Aplicamos a mesma logica para o botao extra, caso ele exista
        $extraBtn.AutoSize = $true
        $extraBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
        $extraBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
        
        $extraBtn.Add_Click($ExtraButtonAction)
        $buttonPanel.Controls.Add($extraBtn)
    }

    $group.Controls.AddRange(@($Control, $buttonPanel))
    $ParentControl.Controls.Add($group)
    
    return $Control
}

function Create-ListViewManagementPanel {
    param(
        [string]$Title,
        [string]$AnalyzeButtonText,
        [string]$CleanButtonText
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    $listView = New-Object System.Windows.Forms.ListView; $listView.Dock = "Fill"; $listView.View = "Details"; $listView.CheckBoxes = $true
    
    $buttonPanel = New-Object System.Windows.Forms.Panel; $buttonPanel.Height = 30; $buttonPanel.Dock = "Bottom"
    
    # --- CORREcaO: AutoSize ---
    $analyzeButton = New-Object System.Windows.Forms.Button; $analyzeButton.Text = $AnalyzeButtonText; $analyzeButton.Dock = "Left"
    $analyzeButton.AutoSize = $true; $analyzeButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $analyzeButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
    
    $cleanButton = New-Object System.Windows.Forms.Button; $cleanButton.Text = $CleanButtonText; $cleanButton.Dock = "Right"; $cleanButton.Enabled = $false
    $cleanButton.AutoSize = $true; $cleanButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $cleanButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
    # --------------------------
    
    $buttonPanel.Controls.AddRange(@($analyzeButton, $cleanButton))
    $group.Controls.AddRange(@($listView, $buttonPanel))
    
    return @{
        Group = $group
        Control = $listView
        AnalyzeButton = $analyzeButton
        CleanButton = $cleanButton
    }
}

function Create-TreeViewAnalysisPanel {
    param(
        [string]$Title,
        [string]$AnalyzeButtonText
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    $treeView = New-Object System.Windows.Forms.TreeView; $treeView.Dock = "Fill"; $treeView.CheckBoxes = $true
    
    $summaryLabel = New-Object System.Windows.Forms.Label; $summaryLabel.Dock = "Bottom"; $summaryLabel.Text = "Total a ser limpo: 0 B"; $summaryLabel.TextAlign = "MiddleRight"
    
    # --- LAYOUT DE BOTOES (TableLayoutPanel) ---
    $buttonPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $buttonPanel.Height = 35; $buttonPanel.Dock = "Bottom"
    # Agora sao 6 colunas para caber o novo botao
    $buttonPanel.ColumnCount = 6
    $buttonPanel.RowCount = 1
    
    # Configuracao das Colunas:
    # 1. Analisar | 2. Filtro | 3. Vazio | 4. Segura (Select) | 5. Total (Select) | 6. Limpar Agora (Acao)
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 150)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))

    # 1. Botao Analisar
    $analyzeButton = New-Object System.Windows.Forms.Button; $analyzeButton.Text = $AnalyzeButtonText; $analyzeButton.Dock = "Fill"
    $analyzeButton.AutoSize = $true; $analyzeButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    
    # 2. Filtro de Ordenacao
    $cbFiltro = New-Object System.Windows.Forms.ComboBox
    $cbFiltro.Items.AddRange(@("Tamanho (Maior > Menor)", "Nome (A-Z)"))
    $cbFiltro.SelectedIndex = 0 
    $cbFiltro.DropDownStyle = "DropDownList"
    $cbFiltro.Dock = "Fill"
    $cbFiltro.Margin = New-Object System.Windows.Forms.Padding(0, 4, 0, 0)

    # 4. Botao Limpeza Segura (Apenas Seleciona)
    $simpleCleanButton = New-Object System.Windows.Forms.Button; $simpleCleanButton.Text = "Limpeza Segura"; $simpleCleanButton.Dock = "Fill"; $simpleCleanButton.Enabled = $false
    $simpleCleanButton.AutoSize = $true; $simpleCleanButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    $toolTip = New-Object System.Windows.Forms.ToolTip
    $toolTip.SetToolTip($simpleCleanButton, "Seleciona apenas itens seguros (cache, temp). Não apaga nada ainda.")

    # 5. Botao Limpeza Total (Apenas Seleciona)
    $deepCleanButton = New-Object System.Windows.Forms.Button; $deepCleanButton.Text = "Limpeza Total"; $deepCleanButton.Dock = "Fill"; $deepCleanButton.Enabled = $false
    $deepCleanButton.AutoSize = $true; $deepCleanButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    $deepCleanButton.BackColor = [System.Drawing.Color]::Salmon
    $deepCleanButton.ForeColor = [System.Drawing.Color]::White
    $toolTip.SetToolTip($deepCleanButton, "Seleciona TODOS os itens da lista. Não apaga nada ainda.")

    # 6. NOVO BOTAO: LIMPAR AGORA (Executa)
    $cleanNowButton = New-Object System.Windows.Forms.Button; 
	$cleanNowButton.Name = "CleanNowButton" 
	$cleanNowButton.Text = "Limpar Agora"; 
	$cleanNowButton.Dock = "Fill"; 
	$cleanNowButton.Enabled = $false
    $cleanNowButton.AutoSize = $true; $cleanNowButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    # Cor Hex #234f1e (Verde Floresta)
    $cleanNowButton.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#234f1e") 
    $cleanNowButton.ForeColor = [System.Drawing.Color]::White
    $cleanNowButton.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $toolTip.SetToolTip($cleanNowButton, "Executa a limpeza dos itens selecionados acima.")

    # Adiciona os controles nas celulas da tabela
    $buttonPanel.Controls.Add($analyzeButton, 0, 0)
    $buttonPanel.Controls.Add($cbFiltro, 1, 0)
    # Coluna 2 e vazia (Espaco flexivel)
    $buttonPanel.Controls.Add($simpleCleanButton, 3, 0)
    $buttonPanel.Controls.Add($deepCleanButton, 4, 0)
    $buttonPanel.Controls.Add($cleanNowButton, 5, 0) # Adiciona o novo botao na ponta
    
    $group.Controls.AddRange(@($treeView, $summaryLabel, $buttonPanel))
    
    return @{
        Group = $group
        Control = $treeView
        AnalyzeButton = $analyzeButton
        DeepCleanButton = $deepCleanButton
        SimpleCleanButton = $simpleCleanButton
        CleanNowButton = $cleanNowButton  # Retorna o novo botao
        SummaryLabel = $summaryLabel
        SortBox = $cbFiltro
    }
}
function Enable-FormDragging {
    param(
        [System.Windows.Forms.Control]$Control,
        [System.Windows.Forms.Form]$Form
    )
    $script:isMouseDown = $false
    $script:mouseOffset = $null

    $Control.add_MouseDown({
        param($sender, $e)
        if ($e.Button -eq 'Left') {
            $script:isMouseDown = $true
            $script:mouseOffset = $e.Location
        }
    })
    $Control.add_MouseMove({
        param($sender, $e)
        if ($script:isMouseDown) {
            $newLocation = New-Object System.Drawing.Point -ArgumentList @(
                ($Form.Location.X + $e.X - $script:mouseOffset.X),
                ($Form.Location.Y + $e.Y - $script:mouseOffset.Y)
            )
            $Form.Location = $newLocation
        }
    })
    $Control.add_MouseUp({
        $script:isMouseDown = $false
    })
}

# --- Barra de progresso principal (percentual geral da execucao) ---
$script:progBase = 0.0; $script:progSpan = 100.0; $script:progIdx = 0; $script:progBgTotal = 1; $script:progSub = 0; $script:progName = ""
$script:progText = ""; $script:progTaskSw = $null
function Get-AZProgCaption([string]$Text) {
    $el = if ($script:progTaskSw) { $script:progTaskSw.Elapsed } else { [TimeSpan]::Zero }
    $t = if ($el.TotalHours -ge 1) { $el.ToString('hh\:mm\:ss') } else { $el.ToString('mm\:ss') }
    return "$Text   |   $t"
}
$script:progAnimTimer = New-Object System.Windows.Forms.Timer
$script:progAnimTimer.Interval = 120
$script:progAnimTimer.Add_Tick({
    # Batimento: anima a faixa e atualiza o tempo da tarefa (prova visual de que nao travou)
    if (-not $script:progressBar -or -not $script:progressBar.Busy) { $script:progAnimTimer.Stop(); return }
    $script:progressBar.Caption = Get-AZProgCaption $script:progText
    $script:progressBar.Animate()
})

function Set-AZProgress {
    param([double]$Percent, [string]$Text = "", [bool]$Failed = $false, [bool]$Busy = $false, [double]$SliceEnd = 0)
    if (-not $script:progressBar) { return }
    try {
        $script:progText = $Text
        $script:progressBar.Failed = $Failed
        $script:progressBar.Busy = $Busy
        $script:progressBar.SliceEnd = [int][math]::Round([math]::Max(0, [math]::Min(100, $SliceEnd)))
        $script:progressBar.Caption = if ($Busy) { Get-AZProgCaption $Text } else { $Text }
        $script:progressBar.Value = [int][math]::Round([math]::Max(0, [math]::Min(100, $Percent)))
        $script:progressBar.Invalidate()
        if ($Busy) { if (-not $script:progAnimTimer.Enabled) { $script:progAnimTimer.Start() } } else { $script:progAnimTimer.Stop() }
    } catch { }
}

# Tarefas executadas na thread da interface (scans, tarefas interativas): bloqueia so os botoes principais
# (restaurando o estado anterior de cada um) e deixa o Update-Status "bombear" mensagens, para a janela repintar.
$script:isUiThread = $true
$script:uiBusyDepth = 0; $script:pumpUi = $false; $script:uiBusyPrev = @()
function Enter-AZUiBusy {
    $script:uiBusyDepth++
    if ($script:uiBusyDepth -eq 1) {
        $script:pumpUi = $true; $script:uiCancel = $false
        if ($script:progCancelButton) { $script:progCancelButton.Enabled = $true }
        $script:uiBusyPrev = @(@($tabControl, $runAllButton, $runCurrentTabButton) | Where-Object { $_ } | ForEach-Object { ,@($_, $_.Enabled) })
        foreach ($c in $script:uiBusyPrev) { try { $c[0].Enabled = $false } catch { } }
    }
}
function Exit-AZUiBusy {
    $script:uiBusyDepth = [math]::Max(0, $script:uiBusyDepth - 1)
    if ($script:uiBusyDepth -eq 0) {
        $script:pumpUi = $false; $script:uiCancel = $false
        if ($script:progCancelButton) { $script:progCancelButton.Enabled = (Test-AZRunsActive) }
        foreach ($c in $script:uiBusyPrev) { try { $c[0].Enabled = $c[1] } catch { } }
        $script:uiBusyPrev = @()
    }
}

function New-AZCheckedList {
    # Lista de tarefas com botao "Executar" na frente de cada item (cai para a lista comum se o tipo nao existir)
    if ('AZRunListBox' -as [type]) { return (New-Object AZRunListBox) }
    return (New-Object System.Windows.Forms.CheckedListBox)
}

function Apply-DarkTheme {
    param(
        [System.Windows.Forms.Control]$Control
    )
    $Control.BackColor = $script:themeColors.FormBackground
    $Control.ForeColor = $script:themeColors.Foreground

if ($Control -is [System.Windows.Forms.Button]) {
        $Control.FlatStyle = 'Flat'
        $Control.ForeColor = $script:themeColors.ForegroundButton
        $Control.FlatAppearance.BorderColor = $script:themeColors.ControlBorder
        $Control.FlatAppearance.BorderSize = 1

        # CORRECAO: Se for o botao verde, mantem a cor dele. Se nao, usa o roxo padrao.
        if ($Control.Name -eq "CleanNowButton") {
            $Control.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#234f1e")
            $Control.ForeColor = [System.Drawing.Color]::White
        } else {
            $Control.BackColor = $script:themeColors.Accent
        }
        # Hover/pressionado: sem isso o Windows usa um cinza-claro fixo que destoa do tema (e some o texto em temas escuros)
        if ($Control.Parent -and $Control.Parent.Name -eq "TitleBarPanel") {
            $Control.BackColor = $script:themeColors.FormBackground
            $Control.ForeColor = $script:themeColors.Foreground
            $Control.FlatAppearance.BorderSize = 0
            if ($Control.Text -eq "X") {
                $Control.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(232, 17, 35)
                $Control.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::FromArgb(180, 10, 25)
            } else {
                $Control.FlatAppearance.MouseOverBackColor = $script:themeColors.ControlBackground
                $Control.FlatAppearance.MouseDownBackColor = $script:themeColors.ControlBorder
            }
        } else {
            $base = $Control.BackColor
            $isLightBase = ((0.299 * $base.R + 0.587 * $base.G + 0.114 * $base.B) -gt 140)
            $Control.FlatAppearance.MouseOverBackColor = $(if ($isLightBase) { [System.Windows.Forms.ControlPaint]::Dark($base, 0.05) } else { [System.Windows.Forms.ControlPaint]::Light($base, 0.25) })
            $Control.FlatAppearance.MouseDownBackColor = $(if ($isLightBase) { [System.Windows.Forms.ControlPaint]::Dark($base, 0.15) } else { [System.Windows.Forms.ControlPaint]::Dark($base, 0.1) })
        }
        # Botao desabilitado: o texto cinza do Windows some sobre a cor de destaque (principalmente em temas claros).
        # Usa um fundo neutro enquanto desabilitado e restaura a cor ao habilitar.
        if (-not $Control.Enabled) { $Control.BackColor = $script:themeColors.ControlBackground }
        if (-not $script:azBtnHooked) { $script:azBtnHooked = New-Object System.Collections.Generic.HashSet[int] }
        $hid = [System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($Control)
        if ($script:azBtnHooked.Add($hid)) {
            $Control.Add_EnabledChanged({
                if ($this.Name -eq "CleanNowButton") { $on = [System.Drawing.ColorTranslator]::FromHtml("#234f1e") } else { $on = $script:themeColors.Accent }
                $this.BackColor = if ($this.Enabled) { $on } else { $script:themeColors.ControlBackground }
            })
            # Botao desabilitado: o Windows desenha o texto num cinza fixo que some em temas escuros; redesenha com cor legivel do tema
            if ($Control.GetType().Name -eq 'Button') {
                $Control.Add_Paint({
                    param($s, $pe)
                    if ($s.Enabled -or ($s.Parent -and $s.Parent.Name -eq "TitleBarPanel")) { return }
                    try {
                        $c = $script:themeColors
                        $mix = [System.Drawing.Color]::FromArgb([int](($c.Foreground.R * 0.6) + ($c.ControlBackground.R * 0.4)), [int](($c.Foreground.G * 0.6) + ($c.ControlBackground.G * 0.4)), [int](($c.Foreground.B * 0.6) + ($c.ControlBackground.B * 0.4)))
                        $rect = $s.ClientRectangle; $rect.Inflate(-1, -1)
                        $br = New-Object System.Drawing.SolidBrush($s.BackColor); $pe.Graphics.FillRectangle($br, $rect); $br.Dispose()
                        [System.Windows.Forms.TextRenderer]::DrawText($pe.Graphics, $s.Text, $s.Font, $s.ClientRectangle, $mix, ([System.Windows.Forms.TextFormatFlags]::HorizontalCenter -bor [System.Windows.Forms.TextFormatFlags]::VerticalCenter -bor [System.Windows.Forms.TextFormatFlags]::EndEllipsis))
                    } catch { }
                })
            }
        }
    }
    elseif ($Control -is [System.Windows.Forms.TextBox]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
        $Control.BorderStyle = 'FixedSingle'
    }
    elseif ($Control -is [System.Windows.Forms.ListView]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
    }
    elseif ($Control -is [System.Windows.Forms.TreeView] -or $Control -is [System.Windows.Forms.CheckedListBox]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
        $Control.BorderStyle = 'FixedSingle'
    }
    elseif ($Control -is [System.Windows.Forms.GroupBox]) {
        $Control.ForeColor = $script:themeColors.Foreground
    }
    elseif ($Control -is [System.Windows.Forms.TabControl]) {
        if ($Control.GetType().Name -eq 'AZTabControl') { $Control.StripColor = $script:themeColors.FormBackground; $Control.Invalidate() }
        foreach ($tabPage in $Control.TabPages) {
            Apply-DarkTheme -Control $tabPage
        }
    }

    if ($Control.GetType().Name -eq "AZProgressBar") {
        $Control.TrackColor = $script:themeColors.ControlBackground
        $Control.FillColor = $script:themeColors.Accent
        $Control.FillText = $script:themeColors.ForegroundButton
        $Control.BorderColor = $script:themeColors.ControlBorder
        $Control.Invalidate()
    }
    if ($Control.GetType().Name -eq "AZRunListBox") {
        $Control.BtnBack = $script:themeColors.Accent
        $Control.BtnFore = $script:themeColors.ForegroundButton
        $Control.Invalidate()
    }

    if ($Control.Controls.Count -gt 0) {
        foreach ($childControl in $Control.Controls) {
            Apply-DarkTheme -Control $childControl
        }
    }
}

function Set-FormTitleBarColor {
    param(
        [System.Windows.Forms.Form]$Form,
        [System.Drawing.Color]$TitleBarBackgroundColor,
        [System.Drawing.Color]$TitleBarTextColor
    )
    try {
        $darkModeValue = 1
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 20, [ref]$darkModeValue, 4) | Out-Null
        $bgColorRef = ($TitleBarBackgroundColor.B -shl 16) + ($TitleBarBackgroundColor.G -shl 8) + $TitleBarBackgroundColor.R
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 35, [ref]$bgColorRef, 4) | Out-Null
        $fgColorRef = ($TitleBarTextColor.B -shl 16) + ($TitleBarTextColor.G -shl 8) + $TitleBarTextColor.R
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 36, [ref]$fgColorRef, 4) | Out-Null
    } catch {
        Update-Status "AVISO: Não foi possível definir a cor da barra de título."
    }
}

# --- Cache local (%LOCALAPPDATA%\AZTools\cache): a tela abre na hora com os ultimos dados e so atualiza quando precisa ---
$script:cacheDir = Join-Path $env:LOCALAPPDATA "AZTools\cache"
function Get-AZCache([string]$Name) {
    try {
        $f = Join-Path $script:cacheDir "$Name.json"
        if (-not (Test-Path -LiteralPath $f)) { return $null }
        $o = [System.IO.File]::ReadAllText($f) | ConvertFrom-Json
        $t = [datetime]::Parse("$($o.Time)", [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::RoundtripKind)
        return @{ Time = $t; Data = $o.Data; AgeMinutes = ((Get-Date) - $t).TotalMinutes }
    } catch { return $null }
}
function Set-AZCache([string]$Name, $Data) {
    try {
        if (-not (Test-Path -LiteralPath $script:cacheDir)) { New-Item -Path $script:cacheDir -ItemType Directory -Force | Out-Null }
        $json = [pscustomobject]@{ Time = (Get-Date).ToString('o'); Data = $Data } | ConvertTo-Json -Depth 6 -Compress
        $f = Join-Path $script:cacheDir "$Name.json"; $tmp = "$f.tmp"
        [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
        Move-Item -LiteralPath $tmp -Destination $f -Force
    } catch { }
}
function Clear-AZCache { try { if (Test-Path -LiteralPath $script:cacheDir) { Remove-Item -LiteralPath (Join-Path $script:cacheDir '*.json') -Force -ErrorAction SilentlyContinue } } catch { } }
function Format-AZCacheTime($t) { return ([datetime]$t).ToString('dd/MM HH:mm') }

$script:consoleMirror = [bool]$env:AZTOOLS_DEBUG

# --- Execucoes em paralelo: cada execucao (template, item, aba) roda no proprio runspace e aparece na lista "Execucoes" ---
$script:runs = New-Object System.Collections.ArrayList
$script:runSeq = 0
$script:jobComplete = $false; $script:jobReboot = $false

function Test-AZRunsActive { return (@($script:runs | Where-Object { -not $_.Done }).Count -gt 0) }

function Read-AZRunQueue($run) {
    # Passa as mensagens da execucao (ConcurrentQueue) para a fila local da execucao
    $q = $run.Job.Queue; if (-not $q) { return }
    $m = $null
    while ($q.TryDequeue([ref]$m)) { $run.Msgs.Enqueue("$m") }
}

function Stop-AZRun($run) {
    $j = $run.Job; if (-not $j) { return }
    try { if (-not $j.Handle.IsCompleted) { [void]$j.Ps.BeginStop($null, $null) } else { $j.Ps.Dispose(); $j.Runspace.Dispose() } } catch { }
}

function Stop-AZAllRuns {
    foreach ($r in @($script:runs)) { Stop-AZRun $r }
    $script:runs.Clear()
}

function Get-AZTaskLocks($task) {
    # recursos que nao toleram duas execucoes simultaneas (Chocolatey tem trava propria; manutencao do Windows usa o mesmo servico)
    $def = $task.Definition
    $txt = "$($task.Name) " + $(if ($def -is [hashtable]) { "$($def.Action)" } else { "$def" })
    $l = @()
    if ($txt -match 'choco|Install-App|Install-DirectX|Install-VCRedist|Install-DotNet|Install-CustomUrlApp') { $l += 'Chocolatey/instaladores' }
    if ($txt -match 'WindowsUpdate|Force-WindowsUpdates|Run-DISM|Run-SFC|DISM|sfc\.exe|OptionalFeature') { $l += 'Windows Update / DISM / SFC' }
    return $l
}

function Get-AZRunConflicts($tasks) {
    # recursos que a nova execucao usa e que alguma execucao ativa ja esta usando
    $new = @(@($tasks) | ForEach-Object { Get-AZTaskLocks $_ } | Select-Object -Unique)
    if ($new.Count -eq 0) { return @() }
    $busy = @(@($script:runs | Where-Object { -not $_.Done } | ForEach-Object { $_.Locks }) | Select-Object -Unique)
    return @($new | Where-Object { $busy -contains $_ })
}

function Set-AZRunsPanelHeight {
    if (-not $script:runsPanel) { return }
    $n = $script:runs.Count
    if ($n -eq 0) { $script:runsPanel.Visible = $false; $script:runsPanel.Height = 0; return }
    $script:runsPanel.Height = [math]::Min(5, $n) * 19 + 28
    $script:runsPanel.Visible = $true
}

function Update-AZRunPercent($run) {
    $tot = [math]::Max(1, [int]$run.BgTotal)
    $f = ([math]::Max(0, $run.Idx - 1) + ($run.Sub / 100.0)) / $tot
    $run.Percent = $run.Base + $run.Span * $f
    $sub = if ($run.Sub -gt 0) { " ($($run.Sub)% da tarefa)" } else { "" }
    $run.StageText = "Tarefa $($run.Idx) de ${tot}: $($run.TaskName)$sub"
}

# --- Historico de duracao por tarefa (base da previsao de termino) ---
$script:taskTimes = $null
$script:uiCancel = $false; $script:uiCancelledNow = $false
function Get-AZTaskTimes {
    if ($null -eq $script:taskTimes) {
        $script:taskTimes = @{}
        $c = Get-AZCache 'taskTimes'
        if ($c -and $c.Data) { foreach ($p in $c.Data.PSObject.Properties) { try { $script:taskTimes[$p.Name] = [double]$p.Value } catch { } } }
    }
    return $script:taskTimes
}

function Add-AZTaskTime([string]$Name, [double]$Seconds) {
    # media movel: a duracao mais recente pesa 40%
    if (-not $Name -or $Seconds -lt 1) { return }
    $t = Get-AZTaskTimes
    $t[$Name] = if ($t.ContainsKey($Name)) { [math]::Round(0.6 * $t[$Name] + 0.4 * $Seconds, 1) } else { [math]::Round($Seconds, 1) }
    Set-AZCache 'taskTimes' $t
}

function Format-AZDuration([double]$Sec) {
    if ($Sec -lt 60) { return "{0} s" -f ([int]([math]::Ceiling($Sec / 5.0)) * 5) }
    $m = [int][math]::Round($Sec / 60)
    if ($m -lt 60) { return "$m min" }
    return "{0} h {1:00} min" -f [int][math]::Floor($m / 60), ($m % 60)
}

function Get-AZRunEta($run) {
    # segundos restantes, ou $null enquanto nao ha base para calcular. Usa o historico de cada tarefa;
    # sem historico, extrapola pelo andamento ja feito.
    if ($run.Done) { return 0 }
    $hist = Get-AZTaskTimes
    $names = @($run.TaskNames); $tot = $names.Count
    if ($run.Idx -ge 1 -and $tot -gt 0) {
        $curIdx = [math]::Min($tot, [math]::Max(1, $run.Idx))
        $known = @($names | Where-Object { $hist.ContainsKey($_) } | ForEach-Object { $hist[$_] })
        $avg = if ($known.Count -gt 0) { ($known | Measure-Object -Average).Average } else { $null }
        $rem = 0.0; $ok = $true
        $cn = $names[$curIdx - 1]; $te = if ($run.TaskSw) { $run.TaskSw.Elapsed.TotalSeconds } else { 0 }
        if ($run.Sub -gt 3) { $rem += $te * (100 - $run.Sub) / $run.Sub }
        elseif ($hist.ContainsKey($cn)) { $rem += [math]::Max($hist[$cn] - $te, [math]::Min(10, $hist[$cn] * 0.15)) }
        elseif ($null -ne $avg) { $rem += [math]::Max($avg - $te, 5) }
        else { $ok = $false }
        for ($i = $curIdx; $i -lt $tot; $i++) {
            if ($hist.ContainsKey($names[$i])) { $rem += $hist[$names[$i]] } elseif ($null -ne $avg) { $rem += $avg } else { $ok = $false }
        }
        if ($ok) { return $rem }
    }
    $elapsed = $run.Sw.Elapsed.TotalSeconds
    if ($run.Percent -ge 5 -and $elapsed -ge 10) { return ($elapsed * (100 - $run.Percent) / $run.Percent) }
    return $null
}

function Cancel-AZRun($run) {
    if (-not $run -or $run.Done) { return }
    Stop-AZRun $run
    $run.Done = $true; $run.DoneAt = Get-Date; $run.Failed = $true; $run.Sw.Stop(); $run.StageText = "Cancelada pelo usuário"; $run.StateText = "Cancelada"; $run.EtaText = ""
    Update-Status "Execução '$($run.Title)' cancelada pelo usuário."
    if (-not (Test-AZRunsActive)) { Set-AZProgress 100 "Cancelada" $true; $script:uiBeat.Activity = "" }
    Update-AZRunsUi
}

function Request-AZCancel {
    # botao "Cancelar" ao lado da barra de progresso (e na lista Execucoes)
    if ($script:pumpUi) {
        if (Confirm-Action "Cancelar a tarefa em andamento?`n`nEla é interrompida no próximo ponto seguro." "Cancelar") { Update-Status "Cancelamento solicitado..."; $script:uiCancel = $true }   # o aviso vem ANTES da bandeira (senao o proprio aviso consome o cancelamento)
        return
    }
    $active = @($script:runs | Where-Object { -not $_.Done })
    if ($active.Count -eq 0) { return }
    $sel = $script:runsList.SelectedItems | Select-Object -First 1
    $target = if ($sel) { $active | Where-Object { $_.Id -eq $sel.Tag } | Select-Object -First 1 } else { $null }
    if (-not $target -and $active.Count -eq 1) { $target = $active[0] }
    if ($target) {
        if (Confirm-Action "Cancelar a execução '$($target.Title)'?`n`nA tarefa em andamento é interrompida (um programa externo já iniciado, como um instalador, pode terminar sozinho)." "Cancelar execução") { Cancel-AZRun $target }
    } else {
        if (Confirm-Action "Cancelar TODAS as $($active.Count) execuções em andamento?`n`n(Para cancelar só uma, selecione-a na lista Execuções.)" "Cancelar execuções") { foreach ($r in $active) { Cancel-AZRun $r } }
    }
}

function Update-AZRunsUi {
    # lista de execucoes + barra geral (media das execucoes ativas) + previsao de termino
    $maxEta = $null; $anyUnknown = $false
    foreach ($r in @($script:runs)) {
        if (-not $r.Item) { continue }
        $el = $r.Sw.Elapsed
        $t = if ($el.TotalHours -ge 1) { $el.ToString('hh\:mm\:ss') } else { $el.ToString('mm\:ss') }
        if ($r.Done) { $r.EtaText = "" }
        else {
            $e = Get-AZRunEta $r
            if ($null -eq $e) { $r.EtaText = "calculando..."; $anyUnknown = $true } else { $r.EtaText = "~$(Format-AZDuration $e)"; if ($null -eq $maxEta -or $e -gt $maxEta) { $maxEta = $e } }
        }
        $si = $r.Item.SubItems
        $si[1].Text = "$($r.StageText)"; $si[2].Text = "$([int][math]::Round($r.Percent))%"; $si[3].Text = $t; $si[4].Text = "$($r.EtaText)"; $si[5].Text = "$($r.StateText)"
    }
    $active = @($script:runs | Where-Object { -not $_.Done })
    if ($script:progCancelButton) { $script:progCancelButton.Enabled = ($active.Count -gt 0 -or [bool]$script:pumpUi) }
    if ($active.Count -eq 0 -or $script:pumpUi) { return }
    $oldest = ($active | Sort-Object { $_.Sw.Elapsed } -Descending | Select-Object -First 1)
    $script:progTaskSw = $oldest.Sw
    $etaCaption = if ($anyUnknown -or $null -eq $maxEta) { "calculando previsão" } else { "restam ~$(Format-AZDuration $maxEta)" }
    if ($active.Count -eq 1) {
        $r = $active[0]
        Set-AZProgress $r.Percent "$($r.Title): $($r.StageText)  -  $etaCaption" $false $true ($r.Base + $r.Span * ([math]::Min($r.Idx, $r.BgTotal) / [math]::Max(1, $r.BgTotal)))
    } else {
        $avg = ($active | ForEach-Object { $_.Percent } | Measure-Object -Average).Average
        Set-AZProgress $avg "$($active.Count) execuções em andamento  -  $etaCaption" $false $true 0
    }
}

# --- Vigia da janela: registra em ui-stalls.log quando a interface fica sem responder (para diagnosticar travamentos) ---
$script:uiBeat = [hashtable]::Synchronized(@{ Beat = [DateTime]::UtcNow.Ticks; Activity = ""; Quit = $false })
$script:uiBeatTimer = New-Object System.Windows.Forms.Timer
$script:uiBeatTimer.Interval = 500
$script:uiBeatTimer.Add_Tick({ $script:uiBeat.Beat = [DateTime]::UtcNow.Ticks })
$script:uiWatchdog = $null
function Start-AZUiWatchdog {
    try {
        $logDir = Join-Path $env:LOCALAPPDATA "AZTools\Logs"
        New-Item -Path $logDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
        $script:uiBeatTimer.Start()
        $ps = [powershell]::Create()
        [void]$ps.AddScript({
            param($beat, $logFile, $procId)
            $reported = $false; $since = $null
            while (-not $beat.Quit) {
                Start-Sleep -Milliseconds 1000
                $age = ([DateTime]::UtcNow.Ticks - $beat.Beat) / 1e7
                if ($age -gt 4 -and -not $reported) {
                    $reported = $true; $since = Get-Date
                    $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
                    $kids = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$procId" -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) -join ','
                    $line = "{0:yyyy-MM-dd HH:mm:ss}  JANELA SEM RESPOSTA ha {1:N1}s | atividade: {2} | CPU {3:N0}s | memoria {4:N0} MB | processos filhos: {5}" -f (Get-Date), $age, $beat.Activity, $p.CPU, ($p.WorkingSet64 / 1MB), $kids
                    try { Add-Content -Path $logFile -Value $line -Encoding UTF8 } catch { }
                } elseif ($age -lt 1.5 -and $reported) {
                    $reported = $false
                    try { Add-Content -Path $logFile -Value ("{0:yyyy-MM-dd HH:mm:ss}  janela voltou a responder apos ~{1:N0}s (atividade: {2})" -f (Get-Date), ((Get-Date) - $since).TotalSeconds, $beat.Activity) -Encoding UTF8 } catch { }
                }
            }
        }).AddArgument($script:uiBeat).AddArgument((Join-Path $logDir "ui-stalls.log")).AddArgument($PID)
        [void]$ps.BeginInvoke()
        $script:uiWatchdog = $ps
    } catch { }
}

function Add-AZLogBatch([string[]]$Messages) {
    # Grava varias linhas de uma vez (um AppendText e um ScrollToCaret) - evita travar a janela com rajadas de log
    if (-not $Messages -or $Messages.Count -eq 0) { return }
    $ts = Get-Date -Format 'HH:mm:ss'
    $sbLog = New-Object System.Text.StringBuilder
    foreach ($m in $Messages) {
        if ([string]::IsNullOrWhiteSpace($m)) { continue }
        $line = "[$ts] $m"
        [void]$sbLog.Append($line).Append("`r`n")
        if ($script:logWriter) { try { $script:logWriter.WriteLine($line) } catch { } }
    }
    try {
        if ($form -and $form.IsHandleCreated -and -not $form.IsDisposed -and $sbLog.Length -gt 0) {
            if ($statusBox.TextLength -gt 60000) {
                $statusBox.Select(0, $statusBox.GetFirstCharIndexFromLine($statusBox.GetLineFromCharIndex(30000) + 1))
                $statusBox.SelectedText = ""
            }
            $statusBox.AppendText($sbLog.ToString()); $statusBox.ScrollToCaret()
        }
    } catch { }
}

function Update-Status($message) {
    if ([string]::IsNullOrWhiteSpace($message)) { return }
    $logLine = "[$(Get-Date -Format 'HH:mm:ss')] $message"
    
    # O espelho no console so liga com AZTOOLS_DEBUG=1: Write-Host em console oculto/pausado (selecao do mouse)
    # BLOQUEIA a thread da janela e o Windows mostra "nao esta respondendo".
    if ($script:consoleMirror) { Write-Host $logLine -ForegroundColor Cyan }

    try {
        if ($form -and $form.IsHandleCreated -and -not $form.IsDisposed) {
            $append = [Action]{
                # TextLength e O(1); Lines.Count percorre o texto inteiro a cada mensagem
                if ($statusBox.TextLength -gt 60000) {
                    $statusBox.Select(0, $statusBox.GetFirstCharIndexFromLine($statusBox.GetLineFromCharIndex(30000) + 1))
                    $statusBox.SelectedText = ""
                }
                $statusBox.AppendText("$logLine`r`n")
                $statusBox.ScrollToCaret()
            }
            # ($append e um delegate [Action]: invoca com .Invoke(); "& $append" nao funciona com delegate e o erro era engolido pelo catch)
            if ($form.InvokeRequired) { [void]$form.Invoke($append) } else { $append.Invoke() }
        }
    } catch { }   # janela fechando: nao deve derrubar a tarefa
    if ($script:logWriter) { try { $script:logWriter.WriteLine($logLine) } catch { } }
    if ($script:pumpUi) {
        try { [System.Windows.Forms.Application]::DoEvents() } catch { }   # repinta a janela/barra durante tarefas longas
        # botao Cancelar: interrompe a tarefa da janela no proximo log
        if ($script:uiCancel) { $script:uiCancel = $false; $script:uiCancelledNow = $true; throw "Cancelado pelo usuário." }
    }
}

# --- Versao do AZTools: confere se ha versao nova publicada (a cada abertura) e atualiza ---
$script:selfHash = ""; $script:updateAvailable = $false; $script:updateRemoteHash = ""
function Get-AZSelfPath { if ($PSCommandPath) { return $PSCommandPath } return $MyInvocation.MyCommand.Definition }

function Start-AZUpdateCheck {
    try {
        $p = Get-AZSelfPath
        if ($p -and (Test-Path -LiteralPath $p)) { $script:selfHash = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
    } catch { }
    # versao local imediata (sem rede) na barra de titulo; o commit exato vem do GitHub logo depois
    if ($script:selfHash) { $script:azVersionTag = "build $($script:selfHash.Substring(0, 7))"; try { Set-AZGreeting $script:userInfo $false } catch { } }
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $script:selfHash) -Work {
        param($base, $self)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $get = {
            param($url)
            $r = [System.Net.HttpWebRequest]::Create($url)
            $r.Timeout = 8000; $r.ReadWriteTimeout = 8000; $r.UserAgent = "AZTools-UpdateCheck"
            $resp = $r.GetResponse()
            try { return (New-Object System.IO.StreamReader($resp.GetResponseStream())).ReadToEnd() } finally { $resp.Close() }
        }
        $txt = & $get "$base/AZTools-main.ps1.sha256?v=$(Get-Random)"
        $h = ($txt.TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        if ($h -notmatch '^[0-9a-f]{64}$') { throw "arquivo de hash publicado inválido" }
        $info = @{ Hash = $h; Cur = $null; Newer = @(); Unknown = $false }
        # Descobre QUAL commit e a versao em uso e quantos commits novos existem, lendo versions.txt (hash do script|commit|data|assunto, mais novo primeiro)
        try {
            if ($self) {
                $vt = & $get "$base/versions.txt?v=$(Get-Random)"
                $fmt = {
                    param($line)
                    $p = $line.TrimStart([char]0xFEFF).Split('|', 4)
                    $when = ''; try { $when = ([datetimeoffset]::Parse($p[2], [Globalization.CultureInfo]::InvariantCulture)).LocalDateTime.ToString('dd/MM/yyyy HH:mm') } catch { }
                    @{ Hash = $p[0].Trim().ToLower(); Sha = $p[1]; When = $when; Subject = $p[3] }
                }
                $newer = New-Object System.Collections.ArrayList
                $found = $false
                foreach ($line in @($vt -split "`r?`n" | Where-Object { $_ -match '^﻿?[0-9a-fA-F]{64}\|' })) {
                    $e = & $fmt $line
                    if ($e.Hash -eq $self) { $info.Cur = $e; $found = $true; break }
                    [void]$newer.Add($e)
                }
                $info.Newer = @($newer); $info.Unknown = (-not $found)
            }
        } catch { }
        return $info
    } -OnDone {
        param($r)
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Hash') }) | Select-Object -First 1
        if (-not $o) { return }
        $remote = "$($o.Hash)"
        $script:updateRemoteHash = $remote
        $short = if ($script:selfHash) { $script:selfHash.Substring(0, 8) } else { "?" }
        if ($o.Cur) { $script:azVersionTag = "commit $($o.Cur.Sha)"; try { Set-AZGreeting $script:userInfo $false } catch { } }
        $curTxt = if ($o.Cur) { "commit $($o.Cur.Sha) de $($o.Cur.When) - $($o.Cur.Subject)" } else { "build $short" }
        if ($script:selfHash -and $remote -ne $script:selfHash) {
            $script:updateAvailable = $true
            $n = @($o.Newer).Count
            Update-Status "NOVA VERSÃO do AZTools disponível. Em uso: $curTxt. Publicada: build $($remote.Substring(0, 8)). Clique em 'Atualizar' na barra de título."
            foreach ($c in @($o.Newer | Select-Object -First 5)) { Update-Status "   + novo: commit $($c.Sha) ($($c.When)) - $($c.Subject)" }
            if ($updateButton) {
                $updateButton.Visible = $true
                if (-not $o.Unknown -and $n -gt 0) { $updateButton.Text = "Atualizar ($n)" }
                try { $toolTipAccess.SetToolTip($updateButton, "Há uma versão nova do AZTools.`n" + ((@($o.Newer | Select-Object -First 8) | ForEach-Object { "$($_.Sha) - $($_.Subject)" }) -join "`n")) } catch { }
            }
        } else {
            $script:updateAvailable = $false
            Update-Status "AZTools atualizado ($curTxt)."
            if ($updateButton) { $updateButton.Visible = $false }
        }
    } -OnError { param($m) Update-Status "AVISO: não foi possível verificar se há versão nova ($m)." }
}

# --- Atualiza o proprio AZTools.exe (ex.: icone novo) em instalacoes antigas, a partir do GitHub ---
# O launcher antigo so atualiza o script; por isso o script (que ele executa) troca o .exe: baixa launcher/AZTools.exe,
# confere o SHA256 publicado (fail closed) e troca o arquivo (o .exe em uso pode ser renomeado; vale na proxima abertura).
function Start-AZLauncherRefresh {
    if ("$env:AZTOOLS_LAUNCHER" -ne 'exe') { return }
    $exe = "$env:AZTOOLS_EXE"
    if (-not $exe -or -not (Test-Path -LiteralPath $exe)) { return }
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $exe) -Work {
        param($base, $exe)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        try { if (Test-Path -LiteralPath "$exe.old") { Remove-Item -LiteralPath "$exe.old" -Force -ErrorAction Stop } } catch { }
        $get = {
            param($url, $max)
            $r = [System.Net.HttpWebRequest]::Create("${url}?v=$(Get-Random)"); $r.Timeout = 15000; $r.ReadWriteTimeout = 30000; $r.UserAgent = "AZTools-LauncherRefresh"
            $resp = $r.GetResponse()
            try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms) } finally { $resp.Close() }
            if ($ms.Length -le 0 -or $ms.Length -gt $max) { throw "tamanho inesperado ($($ms.Length) bytes)" }
            return , $ms.ToArray()
        }
        $txt = [System.Text.Encoding]::UTF8.GetString((& $get "$base/launcher/AZTools.exe.sha256" 4096))
        $want = ($txt.TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        if ($want -notmatch '^[0-9a-f]{64}$') { throw "hash do launcher publicado inválido" }
        $have = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLower()
        if ($have -eq $want) { return 'igual' }
        $bytes = & $get "$base/launcher/AZTools.exe" 3MB
        $got = ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($got -ne $want) { throw "o launcher baixado não confere com o hash publicado" }
        if ($bytes.Length -lt 1024 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) { throw "o arquivo baixado não é um executável" }
        $new = "$exe.new"; $old = "$exe.old"
        [System.IO.File]::WriteAllBytes($new, $bytes)
        try {
            Move-Item -LiteralPath $exe -Destination $old -Force -ErrorAction Stop
            try { Move-Item -LiteralPath $new -Destination $exe -Force -ErrorAction Stop }
            catch { Move-Item -LiteralPath $old -Destination $exe -Force -ErrorAction SilentlyContinue; throw }
        } finally { if (Test-Path -LiteralPath $new) { Remove-Item -LiteralPath $new -Force -ErrorAction SilentlyContinue } }
        return 'atualizado'
    } -OnDone {
        param($r)
        if (@($r) -contains 'atualizado') {
            Update-Status "AZTools.exe (atualizador/ícone) atualizado a partir do GitHub; vale na próxima abertura."
            try { Start-Process -FilePath "$env:SystemRoot\System32\ie4uinit.exe" -ArgumentList '-show' -WindowStyle Hidden } catch { }
        }
    } -OnError { param($m) Update-Status "AVISO: não foi possível conferir o AZTools.exe ($m)." }
}

function Invoke-AZSelfUpdate {
    $mode = "$env:AZTOOLS_LAUNCHER"
    if ($mode -eq 'exe' -or $mode -eq 'ps1') {
        # Aberto pelo launcher: ele baixa/valida a versao nova a cada abertura; basta reiniciar
        if (-not (Confirm-Action "Há uma versão nova do AZTools.`n`nO AZTools será fechado e aberto de novo (o launcher baixa e valida a versão nova na abertura).`nSalve o que estiver fazendo. Continuar?" "Atualizar AZTools")) { return }
        try {
            if ($mode -eq 'exe' -and $env:AZTOOLS_EXE -and (Test-Path -LiteralPath $env:AZTOOLS_EXE)) {
                Start-Process -FilePath $env:AZTOOLS_EXE
            } else {
                [System.Windows.Forms.MessageBox]::Show($form, "Feche o AZTools e abra de novo pelo launcher para receber a versão nova.", "Atualizar AZTools", "OK", "Information") | Out-Null
                return
            }
        } catch { Update-Status "ERRO ao reabrir: $($_.Exception.Message)"; return }
        $form.Close(); return
    }
    # Aberto direto de um arquivo (ex.: pasta WinTools): baixa, confere o hash e troca o arquivo (com backup)
    $self = Get-AZSelfPath
    if (-not $self -or -not (Test-Path -LiteralPath $self)) { [System.Windows.Forms.MessageBox]::Show($form, "Não consegui localizar o arquivo do AZTools em uso.", "Atualizar AZTools", "OK", "Warning") | Out-Null; return }
    if (-not (Confirm-Action "Há uma versão nova do AZTools.`n`nSera baixada (com conferência SHA256), o arquivo atual vai para um backup na pasta 'Old' e o AZTools será reaberto.`n`nArquivo: $self`nContinuar?" "Atualizar AZTools")) { return }
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $script:updateRemoteHash) -Work {
        param($base, $expected)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $r = [System.Net.HttpWebRequest]::Create("$base/AZTools-main.ps1?v=$(Get-Random)"); $r.Timeout = 60000; $r.ReadWriteTimeout = 60000; $r.UserAgent = "AZTools-Update"
        $resp = $r.GetResponse()
        try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms) } finally { $resp.Close() }
        $bytes = $ms.ToArray()
        $actual = ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($actual -ne $expected) { throw "o hash do arquivo baixado não confere (esperado $($expected.Substring(0,12)), obtido $($actual.Substring(0,12)))." }
        $tmp = Join-Path $env:TEMP ("AZTools-main-" + [guid]::NewGuid().ToString("N") + ".ps1")
        [System.IO.File]::WriteAllBytes($tmp, $bytes)
        return $tmp
    } -OnDone {
        param($r)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        $tmp = "$($r[0])"; $self = Get-AZSelfPath
        try {
            $dir = Split-Path -Parent $self; $oldDir = Join-Path $dir "Old"
            New-Item -Path $oldDir -ItemType Directory -Force | Out-Null
            Copy-Item -LiteralPath $self -Destination (Join-Path $oldDir ("{0} ({1} - antes da atualização).ps1" -f [System.IO.Path]::GetFileNameWithoutExtension($self), (Get-Date -Format 'yyyyMMdd-HHmm'))) -Force
            Copy-Item -LiteralPath $tmp -Destination $self -Force
            $shaFile = "$self.sha256"; if (Test-Path -LiteralPath $shaFile) { [System.IO.File]::WriteAllText($shaFile, "$($script:updateRemoteHash)`n", (New-Object System.Text.UTF8Encoding($false))) }
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
            Update-Status "AZTools atualizado em $self. Reabrindo..."
            Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$self`""
            $form.Close()
        } catch {
            Update-Status "ERRO ao aplicar a atualização: $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível aplicar a atualização: $($_.Exception.Message)", "Atualizar AZTools", "OK", "Error") | Out-Null
        }
    } -OnError {
        param($m)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        Update-Status "ERRO ao baixar a atualização: $m"
        [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível baixar a atualização: $m", "Atualizar AZTools", "OK", "Error") | Out-Null
    }
}

# --- Execucao assincrona (runspace separado): trabalho pesado fora da thread da interface ---
# $Work deve ser AUTOSSUFICIENTE (roda em outro runspace: nao enxerga funcoes/variaveis do script).
# $OnDone/$OnError rodam na thread da interface (timer), entao podem mexer nos controles.
$script:asyncJobs  = New-Object System.Collections.ArrayList
$script:asyncTimer = New-Object System.Windows.Forms.Timer
$script:asyncTimer.Interval = 150
$script:asyncTimer.Add_Tick({
    foreach ($j in @($script:asyncJobs)) {
        if (-not $j.Handle.IsCompleted) { continue }
        [void]$script:asyncJobs.Remove($j)
        try {
            $res = $j.Ps.EndInvoke($j.Handle)
            if ($j.OnDone) { & $j.OnDone $res }
        } catch {
            $msg = $_.Exception.Message
            if ($j.OnError) { try { & $j.OnError $msg } catch { } } else { Update-Status "ERRO em tarefa de fundo: $msg" }
        } finally {
            try { $j.Ps.Dispose() } catch { }
        }
    }
    if ($script:asyncJobs.Count -eq 0) { $script:asyncTimer.Stop() }
})

function Start-AZAsync {
    param([scriptblock]$Work, [object[]]$ArgumentList = @(), [scriptblock]$OnDone, [scriptblock]$OnError)
    $ps = [powershell]::Create()
    [void]$ps.AddScript($Work.ToString())
    foreach ($a in $ArgumentList) { [void]$ps.AddArgument($a) }
    $job = @{ Ps = $ps; Handle = $ps.BeginInvoke(); OnDone = $OnDone; OnError = $OnError }
    [void]$script:asyncJobs.Add($job)
    if (-not $script:asyncTimer.Enabled) { $script:asyncTimer.Start() }
}

function Show-LoadingOverlay {
    param([string]$Message = "Processando...")
    
    # Evita criar duplicados
    if ($script:loadingOverlay -and $script:loadingOverlay.IsHandleCreated) { return }

    $script:loadingOverlay = New-Object System.Windows.Forms.Form
    $script:loadingOverlay.FormBorderStyle = 'None'
    $script:loadingOverlay.Size = New-Object System.Drawing.Size(450, 100)
    $script:loadingOverlay.BackColor = $script:themeColors.Accent
    $script:loadingOverlay.StartPosition = 'CenterParent'
    $script:loadingOverlay.Padding = New-Object System.Windows.Forms.Padding(2)

    $container = New-Object System.Windows.Forms.Panel
    $container.Dock = 'Fill'
    $container.BackColor = $script:themeColors.FormBackground
    
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Name = "LoadingLabel"
    $lbl.Text = $Message
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = $script:themeColors.Foreground
    $lbl.Dock = 'Top'
    $lbl.Height = 45
    $lbl.TextAlign = 'BottomCenter'
    
    $pb = New-Object System.Windows.Forms.ProgressBar
    $pb.Style = 'Marquee'
    $pb.MarqueeAnimationSpeed = 30
    $pb.Width = 350
    $pb.Height = 12
    $pb.Location = New-Object System.Drawing.Point(50, 65)
    $pb.ForeColor = $script:themeColors.Accent

    $container.Controls.AddRange(@($lbl, $pb))
    $script:loadingOverlay.Controls.Add($container)
    
    # Exibe o overlay vinculado ao formulario principal
    $script:loadingOverlay.Show($form)
    [System.Windows.Forms.Application]::DoEvents()
}

function Hide-LoadingOverlay {
    if ($script:loadingOverlay) {
        $script:loadingOverlay.Close()
        $script:loadingOverlay.Dispose()
        $script:loadingOverlay = $null
    }
    [System.Windows.Forms.Application]::DoEvents()
}

function Run-Task($description, $action) {
    $uiBusy = [bool]$script:isUiThread     # false dentro dos jobs (nao ha janela)
    if ($uiBusy) { Enter-AZUiBusy; $script:uiBeat.Activity = "tarefa na janela: $description" }
    try {
        Update-Status ">> Iniciando: $description..."
        try {
            # CORRECAO: Garante que a acao e executavel, limpando espacos que
            # podem ter sido adicionados durante a passagem para o processo de fundo.
            if ($action -is [string]) {
                $action = [scriptblock]::Create($action.Trim())
            }
            # Em tarefas de fundo, Update-Status emite "LOG:..." na saida. Antes tudo isso era capturado em $result e
            # PERDIDO (so apareciam "Iniciando" e "OK"). Agora as linhas LOG: seguem para o log e o resto vira o resultado.
            $result = $null
            & $action | ForEach-Object { if ($_ -is [string] -and $_.StartsWith('LOG:')) { $_ } else { $result = $_ } }
            if ($result -is [string] -and $result -eq "CANCELADO") {
                $script:taskResults[$description] = "CANCELADO"
                Update-Status "AVISO: A tarefa '$description' foi cancelada pelo usuário."
            }
            elseif ($result -is [string]) {
                $script:taskResults[$description] = $result.ToUpper()
                Update-Status "$($result.ToUpper()): $description."
            } else {
                $script:taskResults[$description] = "SUCESSO"
                Update-Status "OK: $description."
            }
        } catch {
            $script:taskResults[$description] = "FALHA"
            if ($script:uiCancelledNow) { Update-Status "Tarefa '$description' cancelada pelo usuário."; throw }   # cancelamento pedido no botao: sem o dump de erro
            $errorMessage = "ERRO em '$description': $($_.Exception.Message.Trim())"
            Update-Status $errorMessage
            
            # Este bloco garante o log maximo de detalhes para QUALQUER erro
            $errorDetails = "--- ERRO DETALHADO ---`n" + ($_ | Out-String) + "--- FIM DO ERRO ---`n"
            Update-Status $errorDetails
            throw
        }
    } finally { if ($uiBusy) { Exit-AZUiBusy; $script:uiBeat.Activity = "" } }
}

function Confirm-Action($message, $title = "Confirmação") {
    $result = [System.Windows.Forms.MessageBox]::Show($message, $title, [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
    return $result -eq [System.Windows.Forms.DialogResult]::Yes
}

function Stop-Process-AndWait {
    param([string]$processName, [int]$timeoutSeconds = 10)
    $allProcesses = Get-Process -Name $processName -ErrorAction SilentlyContinue
    if (-not $allProcesses) { return }
    Update-Status "... Tentando finalizar o(s) processo(s) '$processName'..."
    $allProcesses | Stop-Process -ErrorAction SilentlyContinue
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    while ($stopwatch.Elapsed.TotalSeconds -lt $timeoutSeconds) {
        if (-not (Get-Process -Name $processName -ErrorAction SilentlyContinue)) {
            $stopwatch.Stop()
            Update-Status "... Processo(s) '$processName' finalizado(s)."
            return
        }
        Start-Sleep -Seconds 1
    }
    Update-Status "AVISO: '$processName' não finalizou a tempo. Forçando o encerramento..."
    Get-Process -Name $processName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    if (Get-Process -Name $processName -ErrorAction SilentlyContinue) {
        Update-Status "ERRO CRÍTICO: Não foi possível finalizar '$processName' mesmo forçando."
    } else {
        Update-Status "... Processo(s) '$processName' forçado(s) a fechar com sucesso."
    }
}

# ==============================================================================
# [NOVO] FUNCOES DE CONTROLE DE PROCESSOS (KILL SWITCH)
# ==============================================================================

function Encerra-AplicativosBloqueadores {
    param([array]$NodesParaLimpar)

    # 1. Mapeamento Inteligente: Nome na Arvore (UI) -> Nome do Processo (Sistema)
    $MapaProcessos = @{
        "Google Chrome"    = "chrome"
        "Microsoft Edge"   = "msedge"
        "Opera"            = "opera"
        "Mozilla Firefox"  = "firefox"
        "Brave"            = "brave"
        "Internet Explorer"= "iexplore"
        "Teams"            = "Teams", "msteams", "ms-teams"
        "Discord"          = "Discord"
        "Spotify"          = "Spotify"
        "Steam"            = "steam"
        "OneDrive"         = "OneDrive"
        "WhatsApp"         = "WhatsApp"
    }

    $processosParaMatar = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    # 2. Varre o que o usuario marcou para limpar e descobre quais apps estao envolvidos
    foreach ($node in $NodesParaLimpar) {
        # Verifica pelo Nome do Grupo (Pai) ou Texto do Item
        $textoItem = if ($node.Parent) { $node.Parent.Text } else { $node.Text }
        
        foreach ($chave in $MapaProcessos.Keys) {
            if ($textoItem -like "*$chave*") {
                $procs = $MapaProcessos[$chave]
                if ($procs -is [string]) { $processosParaMatar.Add($procs) | Out-Null }
                else { $procs | ForEach-Object { $processosParaMatar.Add($_) | Out-Null } }
            }
        }
        
        # Verifica se o proprio node tem processos definidos no codigo (Tag.Processes)
        if ($node.Tag -is [System.Collections.IDictionary] -and $node.Tag.ContainsKey('Processes')) {
             $node.Tag['Processes'] | ForEach-Object { $processosParaMatar.Add($_) | Out-Null }
        }
    }

    if ($processosParaMatar.Count -eq 0) { return }

    # 3. Executa o Kill Switch
    $listaNomes = [string]::Join(", ", $processosParaMatar)
    if (Confirm-Action "Para uma limpeza profunda, os seguintes apps precisam ser fechados:`n`n$listaNomes`n`nDeseja fecha-los automaticamente agora?" "Modo de Limpeza Profunda") {
        Update-Status "Encerrando aplicativos para liberar arquivos..."
        foreach ($proc in $processosParaMatar) {
            Stop-Process-AndWait -processName $proc -timeoutSeconds 5
        }
        # Pausa vital para o Kernel do Windows liberar o handle do arquivo
        Start-Sleep -Seconds 2
    } else {
        Update-Status "AVISO: Você optou por manter apps abertos. A limpeza pode falhar em alguns arquivos."
    }
}

function Gerenciar-Explorer {
    param(
        [string]$Acao # "Fechar" ou "Restaurar"
    )
    if ($Acao -eq "Fechar") {
        Update-Status "Encerrando Windows Explorer para limpar caches de sistema..."
        # Mata o explorer e espera o sistema registrar a morte do processo
        Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2 
    }
    elseif ($Acao -eq "Restaurar") {
        Update-Status "Verificando status do Explorer..."
        
        # Se nao existir processo explorer, inicia
        if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
            Update-Status "Iniciando nova instância do Explorer..."
            Start-Process "explorer.exe"
        }

        # O PULO DO GATO: Verificacao de Seguranca (Double Check)
        Start-Sleep -Seconds 3 # Da tempo do Windows carregar a barra
        if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
            Update-Status "AVISO: O Explorer não voltou na primeira tentativa. Forçando via caminho absoluto..."
            Start-Process "$env:windir\explorer.exe"
        } else {
            Update-Status "Explorer restaurado com sucesso."
        }
    }
}

function Test-NetConnectionSafe($hostname = "8.8.8.8") {
    # Teste por TCP 443 (HTTPS): o ping (ICMP) e bloqueado em muitas redes corporativas e gerava falso "sem internet".
    $targets = @("github.com", "community.chocolatey.org", "1.1.1.1")
    foreach ($t in $targets) {
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $iar = $client.BeginConnect($t, 443, $null, $null)
            if ($iar.AsyncWaitHandle.WaitOne(3000, $false) -and $client.Connected) { $client.EndConnect($iar); return }
        } catch { } finally { $client.Close() }
    }
    # Ultimo recurso: ping no host informado
    if (-not (Test-Connection -ComputerName $hostname -Count 1 -Quiet -ErrorAction SilentlyContinue)) {
        throw "Sem conexão com a internet (HTTPS e ping falharam)."
    }
}



function Download-File-Robust {
    param(
        [string]$Url, 
        [string]$OutFile,
        [string]$RefererUrl = $null
    )
    
    $webClient = $null
    try {
        # Criamos a nossa nova ferramenta de download
        $webClient = if ('AZWebClient' -as [type]) { New-Object AZWebClient } else { New-Object System.Net.WebClient }   # com timeout de 20 s

        # Adicionamos os mesmos cabecalhos de navegador que estavamos usando antes
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36")
		$webClient.Headers.Add("Accept", "image/png,image/jpeg,image/apng,image/*,*/*;q=0.8")
        $webClient.Headers.Add("Accept-Language", "en-US,en;q=0.9,pt-BR;q=0.8,pt;q=0.7")

        if (-not [string]::IsNullOrWhiteSpace($RefererUrl)) {
            $webClient.Headers.Add("Referer", $RefererUrl)
        }

        # Usamos o metodo de download direto para arquivo.
        # Ele espera a conclusao e falha se houver um erro de rede (como 404, 403, etc.)
        $webClient.DownloadFile($Url, $OutFile)

    } catch {
        $errorMessage = "Falha no download (WebClient) de '$Url'. Motivo: $($_.Exception.Message.Trim())"
        Update-Status "ERRO: $errorMessage"
        throw $errorMessage
    } finally {
        # Garante que o objeto seja descartado para liberar recursos
        if ($webClient -ne $null) {
            $webClient.Dispose()
        }
    }
}

function Get-Image-List-From-Url {
    param([string]$Url, [string[]]$Fallback = @())
    Update-Status "... Lendo o conteúdo HTML de '$Url' (usando WebClient)..."

    $webClient = $null
    try {
        # --- ABORDAGEM FINAL: Usando WebClient para ler o HTML ---
        $webClient = if ('AZWebClient' -as [type]) { New-Object AZWebClient } else { New-Object System.Net.WebClient }
        
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36")
        $webClient.Headers.Add("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8")

        $htmlContent = $webClient.DownloadString($Url)

        $regex = [regex] 'href="([^"]+\.(png|jpg|jpeg|bmp|gif|webp))"'
        $matches = $regex.Matches($htmlContent)

        $fileList = $matches | ForEach-Object { $_.Groups[1].Value }

        if ($fileList.Count -eq 0) {
            throw "Nenhuma imagem encontrada na página. O HTML pode estar vazio ou o formato mudou."
        }
        
        Update-Status "... Encontradas $($fileList.Count) imagens via análise de HTML."
        return $fileList
    } catch {
         if (@($Fallback).Count -gt 0) {
             Update-Status "AVISO: a pasta não permite listar os arquivos ($($_.Exception.Message)). Usando a lista embutida ($(@($Fallback).Count) imagens)."
             return @($Fallback)
         }
         throw "Não foi possível analisar a página '$Url'. Erro: $($_.Exception.Message)"
    } finally {
        if ($webClient -ne $null) {
            $webClient.Dispose()
        }
    }
}

function Get-DownloadsPath {
    $userShellFoldersPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"
    $downloadsGuid = "{374DE290-123F-4565-9164-39C4925E467B}"
    $path = (Get-ItemProperty -Path $userShellFoldersPath -Name $downloadsGuid -ErrorAction SilentlyContinue).$downloadsGuid
    if ($path) { return [System.Environment]::ExpandEnvironmentVariables($path) }
    return [System.IO.Path]::Combine([System.Environment]::GetFolderPath('UserProfile'), 'Downloads')
}

function Get-And-Convert-ShortcutIcon {
    param([string]$IconUrl, [string]$ShortcutName, [string]$IconCachePath)
    $tempIconPath = Join-Path $env:TEMP "$($ShortcutName -replace '[^a-zA-Z0-9]', '_')_temp_download"
    $finalIconPath = Join-Path $IconCachePath "$($ShortcutName -replace '[^a-zA-Z0-9]', '_').ico"
    try {
        Update-Status "... Baixando ícone de '$IconUrl'."
		Download-File-Robust -Url $IconUrl -OutFile $tempIconPath -RefererUrl "$($uri.Scheme)://$($uri.Host)"    } catch {
        Update-Status "AVISO: Falha ao baixar o ícone de '$IconUrl'. Erro: $($_.Exception.Message.Trim())"
        return $null
    }
    try {
        $iconTest = New-Object System.Drawing.Icon($tempIconPath); [void]$iconTest.Dispose()
        Move-Item -Path $tempIconPath -Destination $finalIconPath -Force | Out-Null
        return $finalIconPath
    } catch { Update-Status "... O arquivo baixado não é um .ico. Tentando converter..." }
    try {
        Add-Type -AssemblyName System.Drawing
        $sourceImage = [System.Drawing.Image]::FromFile($tempIconPath)
        $newBitmap = New-Object System.Drawing.Bitmap($sourceImage, (New-Object System.Drawing.Size(32, 32))); [void]$sourceImage.Dispose()
        $iconHandle = $newBitmap.GetHicon(); $finalIcon = [System.Drawing.Icon]::FromHandle($iconHandle)
        $fileStream = New-Object System.IO.FileStream($finalIconPath, [System.IO.FileMode]::Create)
        [void]$finalIcon.Save($fileStream); [void]$fileStream.Close(); [void]$newBitmap.Dispose()
        Update-Status "... Conversão para .ico bem-sucedida."
        return $finalIconPath
    } catch {
        Update-Status "ERRO: Falha ao converter o arquivo de imagem para .ico. Detalhes: $($_.Exception.Message.Trim())"
        return $null
    } finally {
        if (Test-Path $tempIconPath) { Remove-Item $tempIconPath -Force }
    }
}

function Find-ExecutablePath {
    param ([string]$ExecutableName)
    $searchPaths = @( $env:ProgramFiles, ${env:ProgramFiles(x86)}, (Join-Path $env:LOCALAPPDATA "Programs") )
    foreach ($path in $searchPaths) {
        if (-not (Test-Path $path)) { continue }

        # arante que apenas o primeiro resultado (como string) seja retornado.
        $foundPath = Get-ChildItem -Path $path -Filter $ExecutableName -Recurse -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName -First 1
        if ($foundPath) {
		Update-Status "... Executável '$ExecutableName' encontrado em: $foundPath" | Out-Null
            return $foundPath
        }
    }
    Update-Status "AVISO: Não foi possível encontrar o executável '$ExecutableName' nas pastas padrão."
    return $null
}


function Ensure-ChocolateyIsInstalled {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (Test-Path $chocoExe) {
        return $true
    }
    
    Update-Status "AVISO: Chocolatey (gerenciador de pacotes) não está instalado. A instalação será iniciada automaticamente."
    try {
        Install-Chocolatey
        Update-Status "... Atualizando o PATH para a sessão atual."
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        if (Test-Path $chocoExe) {
            Update-Status "Chocolatey instalado com sucesso e pronto para uso."
            return $true
        } else { 
            throw "A instalação do Chocolatey parece ter falhado, o executável não foi encontrado após a instalação." 
        }
    } catch { 
        throw "ERRO CRÍTICO ao tentar instalar o Chocolatey: $($_.Exception.Message)" 
    }
    return $false
}

function Handle-Hostname {
    $currentHost = $script:hostname
    $newHost = [Microsoft.VisualBasic.Interaction]::InputBox("Valide ou altere o nome da máquina:", "Definir Hostname", $currentHost)
    if ($newHost) { $newHost = $newHost.Trim() }
    if ($newHost -and $newHost -ne $currentHost) {
        if ($newHost -notmatch '^(?!\d+$)[A-Za-z0-9](?:[A-Za-z0-9-]{0,13}[A-Za-z0-9])?$') {
            Update-Status "Hostname inválido: use até 15 caracteres (letras, números e hífen), sem iniciar/terminar com hífen e não só números. Hostname mantido."
            return
        }
        Rename-Computer -NewName $newHost -Force
        $script:hostname = $newHost
        $script:rebootRequired = $true
        Update-Status "Hostname alterado para '$newHost'. Reinicialização necessária."
    } else { Update-Status "Hostname '$currentHost' mantido." }
}

function Activate-Windows {
    $activationStatus = (Get-CimInstance SoftwareLicensingProduct -Filter "Name like 'Windows%' and LicenseStatus=1").LicenseStatus
    if ($activationStatus -eq 1) {
        Update-Status "O Windows já está ativado."
        [System.Windows.Forms.MessageBox]::Show("O Windows já se encontra ativado.", "Ativação do Windows", "OK", "Information")
        return "SUCESSO"
    }
    $productKey = [Microsoft.VisualBasic.Interaction]::InputBox("O Windows não está ativado.`nPor favor, insira a chave do produto (Product Key):", "Ativação do Windows")
    if ([string]::IsNullOrWhiteSpace($productKey)) {
        Update-Status "Nenhuma chave de produto inserida. Ativação cancelada."
        return "CANCELADO"
    }
    $productKey = $productKey.Trim().ToUpper()
    if ($productKey -notmatch '^[A-Z0-9]{5}(-[A-Z0-9]{5}){4}$') {
        Update-Status "Chave de produto em formato inválido (esperado XXXXX-XXXXX-XXXXX-XXXXX-XXXXX). Ativação cancelada."
        return "CANCELADO"
    }
    $maskedKey = "XXXXX-XXXXX-XXXXX-XXXXX-" + $productKey.Substring($productKey.Length - 5)
    Update-Status "... Instalando a chave de produto: $maskedKey"
    Start-Process "cscript.exe" -ArgumentList "//B //Nologo `"$env:windir\System32\slmgr.vbs`" /ipk $productKey" -Wait
    Update-Status "... Tentando ativar o Windows online..."
    Start-Process "cscript.exe" -ArgumentList "//B //Nologo C:\Windows\System32\slmgr.vbs /ato" -Wait
    Update-Status "Processo de ativação finalizado. Verifique o status da ativação nas configurações do Windows."
}

function Install-Chocolatey {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) {
        Update-Status "--> Verificando conexão com a internet..."
        Test-NetConnectionSafe
        Update-Status "--> Definindo política de execução e protocolo de segurança..."
        Set-ExecutionPolicy Bypass -Scope Process -Force
        
        Update-Status "--> Baixando e executando o script de instalação do Chocolatey..."
        try {
            Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
            Update-Status "--> Atualizando variáveis de ambiente..."
            & "$env:ProgramData\chocolatey\bin\refreshenv.cmd"
            Update-Status "--> Instalação do Chocolatey parece ter sido bem-sucedida."
        } catch {
            Update-Status "ERRO CRÍTICO DURANTE A INSTALAÇÃO DO CHOCOLATEY."
            $errorDetails = "--- ERRO DETALHADO (Chocolatey Install) ---`n" + ($_ | Out-String) + "--- FIM DO ERRO ---`n"
            Update-Status $errorDetails
            throw "Falha na instalação do Chocolatey."
        }
    } else {
        Update-Status "--> Chocolatey já está instalado."
    }
}

function Install-VCRedist {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar/atualizar os runtimes do Visual C++..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" upgrade vcredist140 -y
}

function Install-DotNetFX {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar/atualizar o .NET Framework..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" upgrade dotnetfx -y
}

function Install-DotNetFX35 {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o .NET Framework 3.5..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install dotnet3.5 -y
}

function Install-DotNetFX48 {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o .NET Framework 4.8..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install dotnet-4.8 -y
}

function Install-DirectX {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o DirectX..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install directx -y
}

function Ensure-WingetIsInstalled {
    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
        Update-Status "Winget (Gerenciador de Pacotes do Windows) já está instalado."
        return $true
    }
    
    Update-Status "AVISO: Winget (Gerenciador de Pacotes do Windows) não foi encontrado."
    Update-Status "Tentando instalar o Winget e suas dependências..."
    
    Test-NetConnectionSafe
    
    $tempDir = Join-Path $env:TEMP "WingetInstall"
    New-Item -Path $tempDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
    $vclibsPath = Join-Path $tempDir "VCLibs.appx"
    $wingetPath = Join-Path $tempDir "Winget.msixbundle"

    try {
        # 1. Baixar e Instalar a Dependencia (VCLibs)
        Update-Status "... Baixando VCLibs (Dependência)..."
        Download-File-Robust -Url $script:config.VCLibsUrl -OutFile $vclibsPath
        Update-Status "... Instalando VCLibs..."
        Add-AppxPackage -Path $vclibsPath -ErrorAction Stop
        
        # 2. Baixar e Instalar o Winget
        Update-Status "... Baixando Winget (DesktopAppInstaller)..."
        Download-File-Robust -Url $script:config.WingetInstallerUrl -OutFile $wingetPath
        Update-Status "... Instalando Winget..."
        Add-AppxPackage -Path $wingetPath -ErrorAction Stop

        # 3. Verificacao Final
        Update-Status "... Verificando a instalação..."
        if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
            Update-Status "Winget foi instalado com sucesso."
            return $true
        } else {
            throw "O Winget foi instalado, mas o comando 'winget.exe' ainda não foi encontrado. Tente reiniciar o script."
        }
    } catch {
        throw "ERRO CRÍTICO ao tentar instalar o Winget. As funções de Bloatware podem falhar. Erro: $($_.Exception.Message)"
    } finally {
        if (Test-Path $tempDir) {
            Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    return $false
}
function Get-AZEdgeProfileSearch {
    # Buscador padrao EFETIVO de cada perfil do Edge (o Edge grava no arquivo Preferences do perfil)
    $ud = Join-Path $env:LOCALAPPDATA "Microsoft\Edge\User Data"
    $out = @()
    if (-not (Test-Path -LiteralPath $ud)) { return $out }
    foreach ($d in @(Get-ChildItem -LiteralPath $ud -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' })) {
        $pf = Join-Path $d.FullName "Preferences"
        if (-not (Test-Path -LiteralPath $pf)) { continue }
        try {
            $t = (Get-Content -LiteralPath $pf -Raw -Encoding UTF8 | ConvertFrom-Json).default_search_provider_data.mirrored_template_url_data
            if ($t -and "$($t.short_name)") { $out += [pscustomobject]@{ Profile = $d.Name; Name = "$($t.short_name)"; Keyword = "$($t.keyword)" } }
        } catch { }
    }
    return $out
}

function Set-EdgeDefaultSearchGoogle {
    # Troca o buscador padrao do Edge (Bing) para o Google via POLITICA do Edge (a forma oficial para TI) e valida o resultado.
    $edgeExe = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $edgeExe) { throw "Microsoft Edge não encontrado neste computador." }

    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
    $want = [ordered]@{
        DefaultSearchProviderEnabled    = @{ Type = 'DWord';  Value = 1 }
        DefaultSearchProviderName       = @{ Type = 'String'; Value = 'Google' }
        DefaultSearchProviderKeyword    = @{ Type = 'String'; Value = 'google.com' }
        DefaultSearchProviderSearchURL  = @{ Type = 'String'; Value = 'https://www.google.com/search?q={searchTerms}' }
        DefaultSearchProviderSuggestURL = @{ Type = 'String'; Value = 'https://www.google.com/complete/search?output=chrome&q={searchTerms}' }
    }
    Update-Status "... Definindo o Google como buscador padrão do Edge (política do Edge no Registro)."
    try {
        if (-not (Test-Path -LiteralPath $pol)) { New-Item -Path $pol -Force -ErrorAction Stop | Out-Null }
        foreach ($k in $want.Keys) { Set-ItemProperty -Path $pol -Name $k -Value $want[$k].Value -Type $want[$k].Type -Force -ErrorAction Stop }
    } catch { throw "Não foi possível gravar a política do Edge (precisa de administrador). Detalhes: $($_.Exception.Message)" }

    # --- VALIDACAO 1: a politica foi gravada exatamente como esperado? ---
    $bad = @()
    $now = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
    foreach ($k in $want.Keys) { if ("$($now.$k)" -ne "$($want[$k].Value)") { $bad += $k } }
    if ($bad.Count -gt 0) { throw "VALIDAÇÃO FALHOU: a política não ficou como esperado ($($bad -join ', '))." }
    Update-Status "   OK (1/2) Política gravada e conferida: buscador = Google ($($want.DefaultSearchProviderSearchURL.Value))."

    # --- VALIDACAO 2: o Edge ja esta usando o Google? (so o Edge reiniciado aplica a politica) ---
    $effective = {
        $prof = @(Get-AZEdgeProfileSearch)
        [pscustomobject]@{ Profiles = $prof; AllGoogle = ($prof.Count -gt 0 -and @($prof | Where-Object { $_.Name -notmatch 'Google' }).Count -eq 0) }
    }
    $st = & $effective
    $running = @(Get-Process -Name msedge -ErrorAction SilentlyContinue)
    if ($st.AllGoogle) {
        Update-Status "   OK (2/2) Validado: todos os perfis do Edge já usam o Google ($(($st.Profiles | ForEach-Object { $_.Profile }) -join ', '))."
        return
    }
    if ($running.Count -gt 0) {
        $msg = "A política foi gravada, mas o Edge aberto só passa a usar o Google depois de reiniciar.`n`nFechar o Edge agora e reabri-lo para aplicar e validar?`n(As abas abertas costumam ser restauradas; salve o que estiver fazendo no navegador.)"
        if (-not (Confirm-Action $msg "Edge: buscador Google")) {
            Update-Status "AVISO: política gravada, mas ainda NÃO validada no Edge: feche e abra o Edge e rode esta tarefa de novo para validar."
            return
        }
        Update-Status "... Fechando o Edge para aplicar a política..."
        Get-Process -Name msedge, msedgewebview2 -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -eq 'msedge' } | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
    }
    Update-Status "... Abrindo o Edge para aplicar a política (aguarde até 45 s)..."
    $p = Start-Process -FilePath $edgeExe -ArgumentList "--restore-last-session" -PassThru
    $sw = [Diagnostics.Stopwatch]::StartNew(); $ok = $false
    while ($sw.Elapsed.TotalSeconds -lt 45) {
        Start-Sleep -Seconds 3
        $st = & $effective
        if ($st.AllGoogle) { $ok = $true; break }
    }
    if ($ok) {
        Update-Status "   OK (2/2) Validado: o Edge está usando o Google como buscador padrão ($(($st.Profiles | ForEach-Object { "$($_.Profile)=$($_.Name)" }) -join ', '))."
    } else {
        $seen = if ($st.Profiles.Count -gt 0) { ($st.Profiles | ForEach-Object { "$($_.Profile)=$($_.Name)" }) -join ', ' } else { 'sem dados nos perfis' }
        throw "VALIDAÇÃO FALHOU: a política está no Registro, mas o Edge ainda reporta: $seen. Abra edge://policy no Edge e confira se 'DefaultSearchProviderEnabled' aparece sem erro (GPO do domínio pode estar sobrescrevendo)."
    }
}

function Set-TargetReleaseVersion {
    # --- ETAPA 1: Definir Politicas de Registro (GPedit) ---
    $targetVersion = $script:config.TargetReleaseVersion
    if ([string]::IsNullOrWhiteSpace($targetVersion)) {
        throw "A versão de destino (TargetReleaseVersion) não está definida no bloco de configuração do script."
    }
    
    $regPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    Update-Status "... Definindo a versão de destino do Windows para '$targetVersion' (Registro)."
    
    try {
        if (-not (Test-Path $regPath)) {
            Update-Status "... Criando chave de registro para políticas do Windows Update."
            New-Item -Path $regPath -Force | Out-Null
        }
        # Habilita a politica de "Target Release Version"
        Set-ItemProperty -Path $regPath -Name "TargetReleaseVersion" -Value 1 -Type DWord -Force
        # Define qual e a versao (ex: 25H2)
        Set-ItemProperty -Path $regPath -Name "TargetReleaseVersionInfo" -Value $targetVersion -Type String -Force
        # Opcional: Define o Produto como Windows 11 para garantir
        Set-ItemProperty -Path $regPath -Name "ProductVersion" -Value "Windows 11" -Type String -Force 
    } catch {
        throw "ERRO ao definir a política de versão de destino. Detalhes: $($_.Exception.Message)"
    }

    # --- ETAPA 2: Instalar Pacote de Habilitacao (KB5054156) ---
    # Link fornecido manualmente para o Enablement Package
    $kbUrl = "https://catalog.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/fa84cc49-18b2-4c26-b389-90c96e6ae0d2/public/windows11.0-kb5054156-x64_a0c1638cbcf4cf33dbe9a5bef69db374b4786974.msu"
    $kbFileName = "windows11.0-kb5054156-x64.msu"
    $kbPath = Join-Path $env:TEMP $kbFileName

    try {
        Update-Status "--> Iniciando instalação do KB5054156 (Pacote de Habilitação 25H2)..."
        
        Update-Status "... Baixando KB5054156..."
        Download-File-Robust -Url $kbUrl -OutFile $kbPath

        Update-Status "... Instalando KB5054156 via WUSA (Isso pode levar alguns minutos)..."
        
        # Executa o instalador autônomo do Windows Update (wusa.exe)
        # /quiet = sem interface | /norestart = nao reinicia sozinho
        $process = Start-Process -FilePath "wusa.exe" -ArgumentList "`"$kbPath`" /quiet /norestart" -Wait -PassThru

        # Verificacao dos codigos de saida do WUSA
        switch ($process.ExitCode) {
            0 { 
                Update-Status "--> SUCESSO: KB5054156 instalado." 
                $script:rebootRequired = $true
            }
            3010 { 
                Update-Status "--> SUCESSO: KB5054156 instalado (Reinicialização pendente)." 
                $script:rebootRequired = $true
            }
            2359302 { 
                Update-Status "AVISO: O KB5054156 já está instalado neste computador." 
            }
            default { 
                Update-Status "AVISO: A instalação do KB retornou o código $($process.ExitCode). Verifique se o sistema é compatível." 
            }
        }

    } catch {
        Update-Status "ERRO ao tentar instalar o KB5054156. O script continuara apenas com o ajuste de registro. Erro: $($_.Exception.Message)"
    } finally {
        # Limpeza do arquivo temporario
        if (Test-Path $kbPath) { Remove-Item -Path $kbPath -Force -ErrorAction SilentlyContinue }
    }
}

function Configure-System-ThemeAndTaskbar {
    Update-Status "... Aplicando tema escuro."
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0 -Force
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0 -Force
    Update-Status "... Limpando ícones da Barra de Tarefas."
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $regPath -Name "SearchboxTaskbarMode" -Value 1 -Force
    Set-ItemProperty -Path $regPath -Name "ShowTaskViewButton" -Value 0 -Force
    Stop-Process-AndWait -processName "explorer"
}

function Configure-System-Wallpaper { 
    Update-Status "--> Verificando conexão com a internet..."
    Test-NetConnectionSafe
    
    $permanentWpPath = Join-Path ([Environment]::GetFolderPath('MyPictures')) "AZCorp Wallpapers"
    if (-not (Test-Path $permanentWpPath)) { New-Item -Path $permanentWpPath -ItemType Directory -Force | Out-Null }
    
    $tempThumbDir = Join-Path $env:TEMP "WallpaperThumbs_$(Get-Random)"
    New-Item -Path $tempThumbDir -ItemType Directory -Force | Out-Null
    
    try {
        $imageLinks = Get-Image-List-From-Url -Url $script:config.WallpapersUrl -Fallback @($script:config.WallpapersFallback)
        if ($imageLinks.Count -eq 0) { throw "Nenhum wallpaper foi encontrado." }
        
        $selectionForm = New-Object System.Windows.Forms.Form; $selectionForm.Text = "Selecione o Wallpaper (Clique na Imagem)"; $selectionForm.Size = New-Object System.Drawing.Size(640, 520); $selectionForm.StartPosition = "CenterParent"
        $flowLayoutPanel = New-Object System.Windows.Forms.FlowLayoutPanel; $flowLayoutPanel.Dock = "Fill"; $flowLayoutPanel.AutoScroll = $true
        $okButton = New-Object System.Windows.Forms.Button; $okButton.Text = "Aplicar Wallpaper Selecionado"; $okButton.Dock = "Bottom"
        $script:selectedWallpaperGroup = $null
        
        foreach ($imageFile in $imageLinks) { 
            if ([string]::IsNullOrWhiteSpace($imageFile)) { continue }
            $filename = $imageFile | Split-Path -Leaf
            $imageUrl = "$($script:config.WallpapersUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($filename))"
            $thumbPath = Join-Path $tempThumbDir $filename
            try {
                Download-File-Robust -Url $imageUrl -OutFile $thumbPath -RefererUrl $script:config.WallpapersUrl
                $imageBytes = [System.IO.File]::ReadAllBytes($thumbPath)
                $memoryStream = [System.IO.MemoryStream]::new($imageBytes)
                $groupBox = New-Object System.Windows.Forms.GroupBox; $groupBox.Size = New-Object System.Drawing.Size(180, 140); $groupBox.Tag = $filename; $groupBox.Text = ($filename -replace '\.(png|jpg|jpeg|bmp|gif|webp)$', '') -replace '[-_]', ' '
                $pictureBox = New-Object System.Windows.Forms.PictureBox; $pictureBox.Dock = "Fill"; $pictureBox.SizeMode = "Zoom"; $pictureBox.Image = [System.Drawing.Image]::FromStream($memoryStream)
                $onClick = {
                    param($sender, $e)
                    $clickedControl = $sender; $clickedGroup = if ($clickedControl -is [System.Windows.Forms.GroupBox]) { $clickedControl } else { $clickedControl.Parent }
                    if ($script:selectedWallpaperGroup) { $script:selectedWallpaperGroup.ForeColor = $script:themeColors.Foreground }
                    $clickedGroup.ForeColor = $script:themeColors.Accent; $script:selectedWallpaperGroup = $clickedGroup
                }
                $groupBox.Add_Click($onClick); $pictureBox.Add_Click($onClick)
                $groupBox.Controls.Add($pictureBox); $flowLayoutPanel.Controls.Add($groupBox) 
            } catch { Update-Status "AVISO: Falha ao carregar a miniatura para '$filename'. Pulando..." }
        }
        
        if ($flowLayoutPanel.Controls.Count -eq 0) { throw "Nenhuma imagem pode ser carregada para seleção." }
        $firstGroup = $flowLayoutPanel.Controls[0]; $firstGroup.ForeColor = $script:themeColors.Accent; $script:selectedWallpaperGroup = $firstGroup
        $okButton.Add_Click({ $selectionForm.DialogResult = [System.Windows.Forms.DialogResult]::OK; $selectionForm.Close() })
        $selectionForm.Controls.AddRange(@($flowLayoutPanel, $okButton)); $result = $selectionForm.ShowDialog(); $selectionForm.Dispose()
        
        if ($result -ne [System.Windows.Forms.DialogResult]::OK) { return "CANCELADO" }
        $selectedFilename = $script:selectedWallpaperGroup.Tag
        if (-not $selectedFilename) { return "CANCELADO" }
        
        Update-Status "--> Aplicando o wallpaper selecionado via processo isolado..."
        $finalImageUrl = "$($script:config.WallpapersUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($selectedFilename))"
        $downloadedImagePath = Join-Path $permanentWpPath $selectedFilename
        Download-File-Robust -Url $finalImageUrl -OutFile $downloadedImagePath -RefererUrl $script:config.WallpapersUrl
        $bmpPath = [System.IO.Path]::ChangeExtension($downloadedImagePath, ".bmp")
        $workerScriptPath = $null
        try {
            $image = [System.Drawing.Image]::FromFile($downloadedImagePath); $image.Save($bmpPath, [System.Drawing.Imaging.ImageFormat]::Bmp); $image.Dispose()

            # ESTE E O 'MINI-SCRIPT' MAIS COMPLETO E AGRESSIVO POSSIVEL
            $workerScriptContent = @'
            param([string]$ImagePath)
            
            try {
                $themesPath = "$env:APPDATA\Microsoft\Windows\Themes"
                $transcodedPath = Join-Path $themesPath "TranscodedWallpaper"
                $regPath = 'HKCU:\Control Panel\Desktop'
                $regName = 'Wallpaper'
                
                # 1. Ataque Duplo: Edita o registro E substitui o arquivo de cache do Windows
                Set-ItemProperty -Path $regPath -Name $regName -Value $ImagePath
                Set-ItemProperty -Path $regPath -Name WallpaperStyle -Value 2
                Set-ItemProperty -Path $regPath -Name TileWallpaper -Value 0
                Copy-Item -Path $ImagePath -Destination $transcodedPath -Force -ErrorAction SilentlyContinue
                
                # 2. Forca o Explorer a reiniciar
                Stop-Process -Name explorer -Force
                
                # 3. VERIFICACAO: Espera o Explorer voltar e confere se a mudanca 'pegou'
                Start-Sleep -Seconds 5 
                $currentWallpaper = Get-ItemProperty -Path $regPath -Name $regName -ErrorAction SilentlyContinue
                
                if ($currentWallpaper -and $currentWallpaper.Wallpaper -eq $ImagePath) {
                    exit 0 # Sucesso Verificado
                } else {
                    exit 1 # Falha na Verificacao
                }
            } catch {
                exit 1 # Qualquer outro erro tambem e falha
            }
'@
            $workerScriptPath = Join-Path $env:TEMP "set_wallpaper_worker.ps1"
            $workerScriptContent | Out-File -FilePath $workerScriptPath -Encoding utf8

            Update-Status "--> Disparando processo 'operario' com verificação..."
            $process = Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$workerScriptPath`" -ImagePath `"$bmpPath`"" -WindowStyle Hidden -Wait -PassThru
            
            # LOG MELHORADO: O sucesso agora depende do resultado da verificacao
            if ($process.ExitCode -eq 0) {
                Update-Status "--> SUCESSO VERIFICADO: Wallpaper atualizado com sucesso no registro."
            } else {
                throw "FALHA NA Verificação: O script foi executado, mas a alteração no registro não foi confirmada. O ambiente Windows esta bloqueando a mudanca."
            }

        } finally {
            if (Test-Path $downloadedImagePath) { Remove-Item -Path $downloadedImagePath -Force -EA SilentlyContinue }
            # O arquivo BMP nao e mais apagado, pois esta em uso pelo sistema
            if ($workerScriptPath -and (Test-Path $workerScriptPath)) { Remove-Item -Path $workerScriptPath -Force -EA SilentlyContinue }
        }

    } finally {
        if (Test-Path $tempThumbDir) { Remove-Item -Path $tempThumbDir -Recurse -Force -EA SilentlyContinue }
    }
}

function Add-TeamsBackgroundImage {
    # O Teams (classico e novo) so lista fundos personalizados no formato <GUID>.png + <GUID>_thumb.png (miniatura 280x158).
    # Qualquer outro nome e ignorado, por isso a imagem e convertida/renomeada aqui.
    param([string]$SourcePath, [string[]]$DestDirs)
    $bytes = [System.IO.File]::ReadAllBytes($SourcePath)             # le para memoria: nao trava o arquivo de origem
    $ms = New-Object System.IO.MemoryStream(, $bytes)
    $src = [System.Drawing.Image]::FromStream($ms)
    try {
        # Imagem principal: mantem a proporcao e limita a 1920 de largura
        $w = $src.Width; $h = $src.Height
        if ($w -gt 1920) { $h = [int][math]::Round($h * 1920 / $w); $w = 1920 }
        $main = New-Object System.Drawing.Bitmap($w, $h)
        $g = [System.Drawing.Graphics]::FromImage($main)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($src, 0, 0, $w, $h); $g.Dispose()

        # Miniatura 280x158: preenche (cover) com corte central
        $tw = 280; $th = 158
        $scale = [math]::Max($tw / $src.Width, $th / $src.Height)
        $dw = [int][math]::Ceiling($src.Width * $scale); $dh = [int][math]::Ceiling($src.Height * $scale)
        $thumb = New-Object System.Drawing.Bitmap($tw, $th)
        $g2 = [System.Drawing.Graphics]::FromImage($thumb)
        $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g2.DrawImage($src, [int](($tw - $dw) / 2), [int](($th - $dh) / 2), $dw, $dh); $g2.Dispose()

        $guid = [guid]::NewGuid().ToString()
        foreach ($dir in $DestDirs) {
            $main.Save((Join-Path $dir "$guid.png"), [System.Drawing.Imaging.ImageFormat]::Png)
            $thumb.Save((Join-Path $dir "${guid}_thumb.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        }
        $main.Dispose(); $thumb.Dispose()
        return $guid
    } finally { $src.Dispose(); $ms.Dispose() }
}

# --- Protecao dos fundos que a pessoa ja tinha no Teams: backup antes, conferencia depois e restauracao ---
function Backup-AZTeamsBackgrounds($Targets) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $root = Join-Path $env:LOCALAPPDATA "AZTools\TeamsBackgroundsBackup"
    $dir = Join-Path $root $stamp
    $items = New-Object System.Collections.Generic.List[object]
    $idx = 0
    foreach ($tg in @($Targets)) {
        $idx++
        if (-not (Test-Path -LiteralPath $tg)) { continue }
        $existing = @(Get-ChildItem -LiteralPath $tg -File -Force -ErrorAction SilentlyContinue)
        if ($existing.Count -eq 0) { continue }
        $dest = Join-Path $dir "t$idx"
        New-Item -Path $dest -ItemType Directory -Force | Out-Null
        foreach ($f in $existing) {
            Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
            $items.Add(@{ Target = $tg; Name = $f.Name; Backup = (Join-Path $dest $f.Name) })
        }
    }
    try { Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -Skip 5 | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue } catch { }   # guarda os 5 backups mais recentes
    return @{ Dir = $dir; Items = $items.ToArray() }
}

function Get-AZMissingTeamsBackgrounds($Backup) {
    return @(@($Backup.Items) | Where-Object { -not (Test-Path -LiteralPath (Join-Path $_.Target $_.Name)) })
}

function Restore-AZTeamsBackgrounds($Missing) {
    $n = 0
    foreach ($m in @($Missing)) {
        try {
            if (-not (Test-Path -LiteralPath $m.Target)) { New-Item -Path $m.Target -ItemType Directory -Force | Out-Null }
            Copy-Item -LiteralPath $m.Backup -Destination (Join-Path $m.Target $m.Name) -Force
            $n++
        } catch { Update-Status "ERRO ao restaurar '$($m.Name)': $($_.Exception.Message)" }
    }
    return $n
}

function Start-AZTeamsApp {
    # Reabre o Teams pelo shell do usuario (explorer): o Teams NAO deve rodar elevado como o AZTools.
    param([bool]$New, [bool]$Classic)
    try {
        if ($New) {
            $id = $null
            try { $id = (Get-StartApps -ErrorAction Stop | Where-Object { $_.AppID -like 'MSTeams_*!*' } | Select-Object -First 1).AppID } catch { }
            if (-not $id) { $pkg = Get-AppxPackage -Name "MSTeams" -ErrorAction SilentlyContinue | Select-Object -First 1; if ($pkg) { $id = "$($pkg.PackageFamilyName)!MSTeams" } }
            if ($id) { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "shell:AppsFolder\$id"; Update-Status "--> Teams (novo) reaberto." }
            else { Update-Status "AVISO: não encontrei o atalho do Teams novo para reabrir; abra-o manualmente." }
        }
        if ($Classic) {
            $exe = Join-Path $env:LOCALAPPDATA "Microsoft\Teams\current\Teams.exe"
            if (Test-Path -LiteralPath $exe) { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "`"$exe`""; Update-Status "--> Teams (clássico) reaberto." }
            else { Update-Status "AVISO: Teams clássico não encontrado para reabrir; abra-o manualmente." }
        }
    } catch { Update-Status "AVISO: não foi possível reabrir o Teams automaticamente: $($_.Exception.Message). Abra-o manualmente." }
}

function Configure-Teams-Backgrounds {
    Show-LoadingOverlay -Message "Preparando..."
    $closedTeams = $false; $ranNew = $false; $ranClassic = $false; $reopened = $false
    # --- Pastas de destino (Teams novo e/ou classico) ---
    $targets = New-Object System.Collections.Generic.List[string]
    $newPkg = Get-AppxPackage -Name "MSTeams" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($newPkg) { $targets.Add((Join-Path $env:LOCALAPPDATA "Packages\$($newPkg.PackageFamilyName)\LocalCache\Microsoft\MSTeams\Backgrounds\Uploads")) }
    if (Test-Path (Join-Path $env:APPDATA "Microsoft\Teams")) { $targets.Add((Join-Path $env:APPDATA "Microsoft\Teams\Backgrounds\Uploads")) }
    if ($targets.Count -eq 0) { Hide-LoadingOverlay; throw "Microsoft Teams não encontrado neste usuário (nem o novo, nem o clássico). Abra o Teams ao menos uma vez e tente de novo." }

    # --- Galeria online (opcional: sem rede ou sem lista, ainda e possivel usar imagens proprias) ---
    $items = New-Object System.Collections.Generic.List[object]   # @{ Name; Path }
    $tempDir = Join-Path $env:TEMP "TeamsThumbs_$(Get-Random)"; New-Item -Path $tempDir -ItemType Directory -Force | Out-Null
    try {
        try {
            $imageLinks = @(Get-Image-List-From-Url -Url $script:config.TeamsBackgroundsUrl -Fallback @($script:config.TeamsBackgroundsFallback))
            $n = 0
            foreach ($imageFile in $imageLinks) {
                if ([string]::IsNullOrWhiteSpace($imageFile)) { continue }
                $n++
                try { $script:loadingOverlay.Controls[0].Controls["LoadingLabel"].Text = "Baixando galeria: imagem $n de $($imageLinks.Count)..." } catch {}
                [System.Windows.Forms.Application]::DoEvents()
                $leaf = ($imageFile | Split-Path -Leaf)
                $decoded = [System.Web.HttpUtility]::UrlDecode($leaf)
                $imageUrl = "$($script:config.TeamsBackgroundsUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($decoded))"
                $local = Join-Path $tempDir ($decoded -replace '[\\/:*?"<>|]', '_')
                try { Download-File-Robust -Url $imageUrl -OutFile $local -RefererUrl $script:config.TeamsBackgroundsUrl } catch { continue }
                $items.Add(@{ Name = (($decoded -replace '\.(png|jpg|jpeg|bmp|gif|webp)$', '') -replace '[-_]', ' '); Path = $local })
            }
        } catch { Update-Status "AVISO: galeria online indisponível ($($_.Exception.Message)). Você ainda pode adicionar imagens próprias." }

        # --- Dialogo de selecao ---
        $dlg = New-Object System.Windows.Forms.Form
        $dlg.Text = "Fundos do Microsoft Teams"; $dlg.Size = New-Object System.Drawing.Size(700, 560); $dlg.StartPosition = "CenterScreen"; $dlg.TopMost = $true
        $flow = New-Object System.Windows.Forms.FlowLayoutPanel; $flow.Dock = "Fill"; $flow.AutoScroll = $true
        $bar = New-Object System.Windows.Forms.Panel; $bar.Height = 36; $bar.Dock = "Bottom"
        $btnOk = New-Object System.Windows.Forms.Button; $btnOk.Text = "Instalar Selecionados"; $btnOk.Dock = "Fill"
        $btnAll = New-Object System.Windows.Forms.Button; $btnAll.Text = "Marcar Todos"; $btnAll.Dock = "Left"; $btnAll.Width = 120
        $btnAdd = New-Object System.Windows.Forms.Button; $btnAdd.Text = "Adicionar minhas imagens..."; $btnAdd.Dock = "Left"; $btnAdd.Width = 200
        $bar.Controls.AddRange(@($btnOk, $btnAdd, $btnAll))
        $dlg.Controls.AddRange(@($flow, $bar))
        $script:teamsChecks = New-Object System.Collections.ArrayList
        $script:teamsFlow = $flow; $script:teamsStreams = New-Object System.Collections.ArrayList

        $script:teamsAddItem = {
            param($name, $path, [bool]$checked)
            try {
                $bytes = [System.IO.File]::ReadAllBytes($path)
                $st = New-Object System.IO.MemoryStream(, $bytes); [void]$script:teamsStreams.Add($st)
                $img = [System.Drawing.Image]::FromStream($st)
            } catch { return }
            $gb = New-Object System.Windows.Forms.GroupBox; $gb.Size = New-Object System.Drawing.Size(200, 150)
            $pb = New-Object System.Windows.Forms.PictureBox; $pb.Dock = "Fill"; $pb.SizeMode = "Zoom"; $pb.Image = $img
            $cb = New-Object System.Windows.Forms.CheckBox; $cb.Text = $name; $cb.Dock = "Bottom"; $cb.Tag = $path; $cb.Checked = $checked
            $gb.Controls.AddRange(@($pb, $cb)); $script:teamsFlow.Controls.Add($gb); [void]$script:teamsChecks.Add($cb)
        }
        foreach ($it in $items) { & $script:teamsAddItem $it.Name $it.Path $false }

        $btnAll.Add_Click({ foreach ($c in $script:teamsChecks) { $c.Checked = $true } })
        $btnAdd.Add_Click({
            $ofd = New-Object System.Windows.Forms.OpenFileDialog
            $ofd.Title = "Escolha as imagens de fundo"; $ofd.Multiselect = $true
            $ofd.Filter = "Imagens (*.png;*.jpg;*.jpeg;*.bmp;*.gif)|*.png;*.jpg;*.jpeg;*.bmp;*.gif"
            if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                foreach ($p in $ofd.FileNames) { & $script:teamsAddItem ([System.IO.Path]::GetFileNameWithoutExtension($p)) $p $true }
            }
        })
        $btnOk.Add_Click({ $fm = $this.FindForm(); $fm.DialogResult = [System.Windows.Forms.DialogResult]::OK; $fm.Close() })
        Apply-DarkTheme -Control $dlg
        Hide-LoadingOverlay
        $res = $dlg.ShowDialog($form)
        $selected = @($script:teamsChecks | Where-Object { $_.Checked } | ForEach-Object { @{ Name = $_.Text; Path = "$($_.Tag)" } })
        $dlg.Dispose()
        foreach ($s in $script:teamsStreams) { try { $s.Dispose() } catch {} }
        if ($res -ne [System.Windows.Forms.DialogResult]::OK -or $selected.Count -eq 0) { return "CANCELADO" }

        # --- Backup dos fundos que a pessoa JA tem (nada e apagado; so adicionamos arquivos novos) ---
        $backup = Backup-AZTeamsBackgrounds $targets
        $preexisting = @($backup.Items).Count
        if ($preexisting -gt 0) { Update-Status "Backup dos $preexisting arquivo(s) de fundo já existentes em: $($backup.Dir)" }
        $restored = 0; $lostAfterRestart = 0

        # --- Fechar o Teams SO se estiver aberto (e obrigatorio para ele recarregar os fundos); sera reaberto no final ---
        $ranNew = [bool](Get-Process -Name ms-teams, msteams -ErrorAction SilentlyContinue)
        $ranClassic = [bool](Get-Process -Name Teams -ErrorAction SilentlyContinue)
        if ($ranNew -or $ranClassic) {
            Show-LoadingOverlay -Message "Fechando o Teams (ele será reaberto ao final)..."
            Update-Status "Fechando o Teams para aplicar os fundos; ele será reaberto automaticamente..."
            $closedTeams = $true
            Stop-Process-AndWait -processName "msteams"; Stop-Process-AndWait -processName "ms-teams"; Stop-Process-AndWait -processName "Teams"
            Hide-LoadingOverlay
        }

        # --- Instalacao ---
        foreach ($tg in $targets) { New-Item -Path $tg -ItemType Directory -Force | Out-Null }
        Show-LoadingOverlay -Message "Instalando fundos no Teams..."
        Update-Status "Instalando $($selected.Count) imagem(ns) de fundo em $($targets.Count) pasta(s) do Teams..."
        $okCount = 0; $failed = New-Object System.Collections.Generic.List[string]; $i = 0
        foreach ($s in $selected) {
            $i++
            try { $script:loadingOverlay.Controls[0].Controls["LoadingLabel"].Text = "Instalando $i de $($selected.Count): $($s.Name)" } catch {}
            [System.Windows.Forms.Application]::DoEvents()
            try {
                $guid = Add-TeamsBackgroundImage -SourcePath $s.Path -DestDirs $targets.ToArray()
                # Confirma que os 2 arquivos (imagem + miniatura) realmente existem em todos os destinos
                $allThere = $true
                foreach ($tg in $targets) { if (-not ((Test-Path (Join-Path $tg "$guid.png")) -and (Test-Path (Join-Path $tg "${guid}_thumb.png")))) { $allThere = $false } }
                if ($allThere) { $okCount++; Update-Status "--> '$($s.Name)' instalado e verificado." } else { $failed.Add($s.Name); Update-Status "ERRO: '$($s.Name)': arquivos não encontrados após a copia." }
            } catch { $failed.Add($s.Name); Update-Status "ERRO: falha ao instalar '$($s.Name)': $($_.Exception.Message.Trim())" }
        }
        Hide-LoadingOverlay
        # Conferencia 1: tudo que ja existia continua la depois da copia?
        $missNow = Get-AZMissingTeamsBackgrounds $backup
        if ($missNow.Count -gt 0) { $restored += Restore-AZTeamsBackgrounds $missNow; Update-Status "AVISO: $($missNow.Count) fundo(s) anterior(es) sumiram durante a copia; restaurados do backup." }
        if ($closedTeams) { Start-AZTeamsApp -New $ranNew -Classic $ranClassic; $closedTeams = $false; $reopened = $true }
        # Conferencia 2: o Teams ao reabrir pode reorganizar a pasta. Acompanha por ate 35 s e oferece restaurar o que sumir.
        if ($reopened -and $preexisting -gt 0) {
            Show-LoadingOverlay -Message "Verificando se o Teams manteve seus fundos anteriores..."
            $vsw = [System.Diagnostics.Stopwatch]::StartNew(); $miss = @()
            while ($vsw.Elapsed.TotalSeconds -lt 35) {
                [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 500
                $miss = Get-AZMissingTeamsBackgrounds $backup
                if ($miss.Count -gt 0) { break }
            }
            Hide-LoadingOverlay
            if ($miss.Count -gt 0) {
                $lostAfterRestart = $miss.Count
                Update-Status "AVISO: o Teams removeu $($miss.Count) fundo(s) anterior(es) ao reabrir."
                if (Confirm-Action "O Teams removeu $($miss.Count) fundo(s) que a pessoa já tinha ao reabrir.`n`nRestaurar agora a partir do backup?`n($($backup.Dir))") {
                    Stop-Process-AndWait -processName "msteams"; Stop-Process-AndWait -processName "ms-teams"; Stop-Process-AndWait -processName "Teams"
                    $restored += Restore-AZTeamsBackgrounds $miss
                    Start-AZTeamsApp -New $ranNew -Classic $ranClassic
                    Update-Status "Fundos restaurados do backup: $restored."
                }
            }
        }
        $resumo = "Fundos do Teams: $okCount de $($selected.Count) instalado(s) e verificado(s) em:`n" + (($targets | ForEach-Object { "- $_" }) -join "`n")
        if ($failed.Count -gt 0) { $resumo += "`n`nFalharam: $($failed -join ', ')" }
        if ($preexisting -gt 0) {
            $kept = $preexisting - $lostAfterRestart + $restored
            $resumo += "`n`nFundos que a pessoa já tinha: $preexisting (todos mantidos; backup em $($backup.Dir))."
            if ($lostAfterRestart -gt 0) { $resumo += "`nO Teams removeu $lostAfterRestart ao reabrir; restaurados do backup: $restored." }
        }
        if ($reopened) { $resumo += "`n`nO Teams foi fechado e reaberto automaticamente." }
        if ($okCount -gt 0) { $resumo += "`n`nNo Teams: Efeitos de fundo > as imagens aparecem entre as personalizadas." }
        Update-Status ($resumo -replace "`n", " | ")
        [System.Windows.Forms.MessageBox]::Show($form, $resumo, "Fundos do Teams", "OK", $(if ($okCount -gt 0) { "Information" } else { "Error" })) | Out-Null
        if ($okCount -eq 0) { throw "Nenhuma imagem foi instalada." }
    } finally {
        Hide-LoadingOverlay
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        # Se fechamos o Teams e algo deu errado no meio, ele volta a abrir de qualquer forma
        if ($closedTeams) { Start-AZTeamsApp -New $ranNew -Classic $ranClassic }
    }
}

function Force-WindowsUpdates {
    Update-Status "Instalando/Verificando modulo 'PSWindowsUpdate'..."
    # A instalacao do modulo e rapida, pode ser feita diretamente.
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        try {
            # Tenta instalar o provedor NuGet se necessario
            if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
                Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Confirm:$false
            }
            Install-Module PSWindowsUpdate -Force -Confirm:$false -Scope AllUsers -ErrorAction Stop
        } catch {
            throw "Falha ao instalar o modulo PSWindowsUpdate. Verifique a conexão e tente novamente. Erro: $($_.Exception.Message)"
        }
    }
    
    # A busca e instalacao das atualizacoes e demorada, entao e executada em um processo separado para capturar o progresso.
    Update-Status "Iniciando processo de busca e instalação de TODAS as atualizações do Windows. Isso pode levar muito tempo..."
    
    # Comando a ser executado no novo processo PowerShell
    $command = "Import-Module PSWindowsUpdate -Force; Get-WindowsUpdate -Install -AcceptAll -ForceDownload -Verbose"
    
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "powershell.exe"
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -Command `"$command`""
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi
    $process.Start() | Out-Null

    # Loop para ler a saida em tempo real
    # Leitura assincrona linha a linha de stdout e stderr (sem deadlock e com progresso em tempo real).
    $outTask = $process.StandardOutput.ReadLineAsync()
    $errTask = $process.StandardError.ReadLineAsync()
    $outOpen = $true; $errOpen = $true
    while ($outOpen -or $errOpen) {
        $activity = $false
        if ($outOpen -and $outTask.IsCompleted) {
            $line = $outTask.Result
            if ($null -eq $line) { $outOpen = $false }
            else {
                if (-not [string]::IsNullOrWhiteSpace($line)) { Update-Status "Windows Update: $line" }
                $outTask = $process.StandardOutput.ReadLineAsync()
            }
            $activity = $true
        }
        if ($errOpen -and $errTask.IsCompleted) {
            $line = $errTask.Result
            if ($null -eq $line) { $errOpen = $false }
            else {
                if (-not [string]::IsNullOrWhiteSpace($line)) { Update-Status "Windows Update (ERRO): $line" }
                $errTask = $process.StandardError.ReadLineAsync()
            }
            $activity = $true
        }
        if (-not $activity) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 200 }
    }
    $process.WaitForExit()

    if ($process.ExitCode -ne 0) {
        throw "O processo do Windows Update finalizou com erros."
    }

    Update-Status "Processo de atualização do Windows finalizado."
    $script:rebootRequired = $true
}

# --- Versao do Windows: diagnostico, remocao de travas e atualizacao forcada para a ultima versao ---
function Get-AZWindowsVersionInfo {
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $prod = "$($cv.ProductName)"; if ([int]$cv.CurrentBuild -ge 22000) { $prod = $prod -replace 'Windows 10', 'Windows 11' }   # o registro mantem "Windows 10" no Windows 11
    return [pscustomobject]@{ Product = $prod; Display = "$($cv.DisplayVersion)"; Build = "$($cv.CurrentBuild).$($cv.UBR)"; BuildNum = [int]$cv.CurrentBuild }
}

function Show-WindowsUpdateStatus {
    $v = Get-AZWindowsVersionInfo
    Update-Status "--> Windows: $($v.Product) $($v.Display) (build $($v.Build))"
    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $names = @('TargetReleaseVersion', 'TargetReleaseVersionInfo', 'ProductVersion', 'DeferFeatureUpdates', 'DeferFeatureUpdatesPeriodInDays', 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'DisableOSUpgrade', 'WUServer', 'WUStatusServer')
    $found = 0
    if (Test-Path $pol) {
        $p = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
        foreach ($n in $names) { if ($null -ne $p.$n -and "$($p.$n)" -ne '') { $found++; Update-Status "    TRAVA (política): $n = $($p.$n)" } }
    }
    $ux = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' -ErrorAction SilentlyContinue
    foreach ($n in @('PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'PauseUpdatesExpiryTime')) { if ($ux -and $null -ne $ux.$n -and "$($ux.$n)" -ne '') { $found++; Update-Status "    PAUSA (configurações): $n = $($ux.$n)" } }
    if ($found -eq 0) { Update-Status "--> Nenhuma trava de versão/adiamento/pausa encontrada no registro." }
    else { Update-Status "--> $found item(ns) podem impedir a atualização de versão. Use 'Liberar versão do Windows'." }
    if (Test-Path $pol) {
        $p2 = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
        if ($p2.WUServer) { Update-Status "AVISO: este PC usa servidor WSUS ($($p2.WUServer)); as versões liberadas dependem do WSUS/TI." }
    }
    Update-Status "    Dica: se as travas voltarem após remover, uma GPO/Intune da empresa esta reaplicando."
}

function Remove-WindowsUpdateVersionLock {
    param([switch]$NoConfirm)
    if (-not $NoConfirm -and -not (Confirm-Action "Remover as travas de versão do Windows Update (versão de destino/25H2, adiamentos e pausa de atualizações de recurso)?`n`nIsso libera o PC para receber a versão mais recente.")) { return "CANCELADO" }
    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $names = @('TargetReleaseVersion', 'TargetReleaseVersionInfo', 'ProductVersion', 'DeferFeatureUpdates', 'DeferFeatureUpdatesPeriodInDays', 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'DisableOSUpgrade')
    $removed = 0
    if (Test-Path $pol) {
        foreach ($n in $names) {
            if ($null -ne (Get-ItemProperty -Path $pol -Name $n -ErrorAction SilentlyContinue).$n) {
                Remove-ItemProperty -Path $pol -Name $n -Force -ErrorAction Stop
                $removed++; Update-Status "    removido: $n"
            }
        }
    }
    $uxPath = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
    foreach ($n in @('PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime')) {
        if ((Test-Path $uxPath) -and $null -ne (Get-ItemProperty -Path $uxPath -Name $n -ErrorAction SilentlyContinue).$n) {
            Remove-ItemProperty -Path $uxPath -Name $n -Force -ErrorAction SilentlyContinue; $removed++; Update-Status "    removida pausa: $n"
        }
    }
    Update-Status "--> $removed trava(s) removida(s)."
    try { Restart-Service -Name wuauserv -Force -ErrorAction Stop } catch { Update-Status "AVISO: não foi possível reiniciar o serviço wuauserv: $($_.Exception.Message)" }
    # Confere se alguma politica reaplicou os valores
    $back = @(); if (Test-Path $pol) { $pp = Get-ItemProperty -Path $pol; foreach ($n in $names) { if ($null -ne $pp.$n) { $back += $n } } }
    if ($back.Count -gt 0) { Update-Status "AVISO: $($back -join ', ') voltou(aram): uma GPO/Intune esta aplicando a trava. Ajuste na origem (TI)." }
    $pp2 = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue; if ($pp2) { if ($pp2.WUServer) { Update-Status "AVISO: PC aponta para WSUS ($($pp2.WUServer)); a versão liberada depende do servidor." } }
}

function Install-LatestWindowsFeatureUpdate {
    $v = Get-AZWindowsVersionInfo
    if ($v.BuildNum -lt 22000) { throw "Esta opção e para Windows 11 (build atual: $($v.Build))." }
    if (-not (Confirm-Action "Atualizar para a ÚLTIMA versão do Windows 11 (versão atual: $($v.Display), build $($v.Build))?`n`nO AZTools vai remover travas de versão e usar o Assistente de Instalação oficial da Microsoft. Pode levar de 30 min a 2 h e o PC vai pedir para reiniciar.`n`nSalve seus trabalhos antes de continuar.")) { return "CANCELADO" }

    [void](Remove-WindowsUpdateVersionLock -NoConfirm)

    $freeGB = [math]::Round((Get-PSDrive -Name $env:SystemDrive.TrimEnd(':')).Free / 1GB, 1)
    if ($freeGB -lt 20) { throw "Espaço livre insuficiente em $($env:SystemDrive): $freeGB GB (mínimo recomendado: 20 GB). Libere espaço e tente novamente." }

    Test-NetConnectionSafe
    $dir = Join-Path $env:TEMP ("AZTools_W11UA_" + [guid]::NewGuid().ToString("N"))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $exe = Join-Path $dir "Windows11InstallationAssistant.exe"
    try {
        Update-Status "--> Baixando o Assistente de Instalação do Windows 11 (Microsoft)..."
        Download-File-Robust -Url "https://go.microsoft.com/fwlink/?linkid=2171764" -OutFile $exe
        if (-not (Test-Path $exe) -or (Get-Item $exe).Length -lt 1MB) { throw "Download do assistente incompleto." }
        $sig = Get-AuthenticodeSignature -FilePath $exe
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') {
            throw "Assinatura digital do assistente inválida (status: $($sig.Status)). Execução cancelada por segurança."
        }
        Update-Status "--> Assinatura digital da Microsoft verificada."
        # Executa fora do AZTools (o assistente tem o proprio processo e continua mesmo se a janela for fechada).
        # O arquivo fica na pasta temporaria enquanto o assistente roda; nao apagamos aqui.
        Start-Process -FilePath $exe -ArgumentList "/QuietInstall /SkipEULA /auto upgrade /NoRestartAutoReboot" | Out-Null
        $script:rebootRequired = $true
        Update-Status "--> Assistente iniciado em segundo plano. Ele baixa e prepara a última versão do Windows 11 e pede reinício ao terminar."
        Update-Status "    Acompanhe o progresso pelo Windows Update (Configurações > Windows Update) ou pela pasta $($env:SystemDrive)\`$WINDOWS.~BT."
        [System.Windows.Forms.MessageBox]::Show("Assistente de Instalação iniciado.`n`nEle roda em segundo plano (30 min a 2 h) e vai pedir reinício para concluir a atualização. Você pode continuar usando o PC.", "Atualização do Windows", "OK", "Information") | Out-Null
    } catch {
        Update-Status "ERRO no assistente: $($_.Exception.Message). Tentando pelo serviço do Windows Update (UsoClient)..."
        foreach ($c in 'StartScan', 'StartDownload', 'StartInstall') { try { & "$env:SystemRoot\System32\UsoClient.exe" $c } catch {} ; Start-Sleep -Seconds 2 }
        Update-Status "--> Busca/instalação solicitadas ao Windows Update. Verifique em Configurações > Windows Update."
        $script:rebootRequired = $true
    }
}

function Test-DirectoryIntegration {
    # Valida se a maquina e o usuario atual estao integrados ao Active Directory (local) e/ou ao Microsoft Entra ID (Azure AD)
    $cs = Get-CimInstance Win32_ComputerSystem
    $partOfDomain = [bool]$cs.PartOfDomain
    $domain = "$($cs.Domain)"

    # dsregcmd /status: fonte oficial do estado de ingresso no Entra ID
    $ds = @{}
    try {
        foreach ($line in @(& "$env:SystemRoot\System32\dsregcmd.exe" /status 2>$null)) {
            if ("$line" -match '^\s*([A-Za-z0-9 ]+?)\s*:\s*(.+?)\s*$') { if (-not $ds.ContainsKey($Matches[1])) { $ds[$Matches[1]] = $Matches[2] } }
        }
    } catch { Update-Status "AVISO: não foi possível executar dsregcmd: $($_.Exception.Message)" }
    $aadJoined = ($ds['AzureAdJoined'] -eq 'YES')
    $dsDomain  = ($ds['DomainJoined'] -eq 'YES')
    $workplace = ($ds['WorkplaceJoined'] -eq 'YES')
    $enterprise = ($ds['EnterpriseJoined'] -eq 'YES')

    if ($workplace -and -not $aadJoined) { Update-Status "    (WorkplaceJoined=YES: há uma conta de trabalho/escola registrada neste PC, sem ingresso completo)" }
    Update-Status "--> Máquina: $($env:COMPUTERNAME)"
    # --- Estado da maquina ---
    $mode = if ($partOfDomain -and $aadJoined) { "HÍBRIDO: ingressado no Active Directory local E no Entra ID (Hybrid Join)" }
            elseif ($partOfDomain)             { "ACTIVE DIRECTORY local (domain join) - domínio: $domain" }
            elseif ($aadJoined)                { "ENTRA ID (Azure AD Join, somente nuvem)" }
            elseif ($enterprise)               { "Enterprise Join (DRS local)" }
            elseif ($workplace)                { "Entra ID REGISTRADO (Workplace Join / dispositivo pessoal) - não é ingresso completo" }
            else                               { "NÃO INTEGRADA (grupo de trabalho: $domain)" }
    Update-Status "--> Integração da máquina: $mode"
    if ($partOfDomain) { Update-Status "    Domínio AD: $domain (dsregcmd DomainJoined=$($ds['DomainJoined']))" }
    if ($domain -match '^aadds\.' -or $domain -match '\.onmicrosoft\.com$') { Update-Status "    Observação: o nome do domínio sugere Microsoft Entra Domain Services (AD gerenciado pela Microsoft, sincronizado com o Entra ID)." }
    if (($aadJoined -or $workplace) -and ($ds['TenantName'] -or $ds['TenantId'])) {
        Update-Status "    Entra ID - Tenant: $($ds['TenantName']) | TenantId: $($ds['TenantId']) | DeviceId: $($ds['DeviceId'])"
        $prt = $ds['AzureAdPrt']
        if ($prt) { Update-Status "    Token SSO (PRT): $prt$(if ($prt -eq 'NO') { ' - o usuario atual nao tem SSO do Entra ID (entre novamente / verifique conectividade)' })" }
    }
    if ($ds['MdmUrl']) { Update-Status "    Gerenciamento de dispositivo (MDM/Intune): SIM ($($ds['MdmUrl']))" } else { Update-Status "    Gerenciamento de dispositivo (MDM/Intune): não detectado" }

    # --- Conectividade com o controlador de dominio (AD local) ---
    if ($partOfDomain) {
        try {
            $dc = @(& "$env:SystemRoot\System32\nltest.exe" "/dsgetdc:$domain" 2>$null) | Where-Object { $_ -match '^\s*DC:' } | Select-Object -First 1
            if ($dc) { Update-Status "    Controlador de domínio encontrado: $(($dc -replace '^\s*DC:\s*', '').Trim())" }
            else { Update-Status "AVISO: nenhum controlador de domínio respondeu (fora da rede da empresa/VPN desligada?)." }
        } catch { Update-Status "AVISO: nltest falhou: $($_.Exception.Message)" }
        try {
            if (Test-ComputerSecureChannel) { Update-Status "    Canal seguro com o domínio: OK" }
            else { Update-Status "AVISO: canal seguro com o domínio QUEBRADO (relação de confianca da máquina). Pode exigir Test-ComputerSecureChannel -Repair com credencial de domínio." }
        } catch { Update-Status "    Canal seguro: não verificado ($($_.Exception.Message))" }
    }

    # --- Usuario atual ---
    $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $sid = "$($id.User.Value)"
    $upn = ""
    try { $upn = (& "$env:SystemRoot\System32\whoami.exe" /upn 2>$null | Select-Object -First 1) } catch {}
    $userType = if ($sid -like 'S-1-12-1-*') { "ENTRA ID (conta da nuvem)" }
                elseif ($env:USERDOMAIN -and $env:USERDOMAIN -ne $env:COMPUTERNAME -and $partOfDomain) { "ACTIVE DIRECTORY (conta de domínio $($env:USERDOMAIN))" }
                elseif ($env:USERDOMAIN -eq 'AzureAD') { "ENTRA ID (conta da nuvem)" }
                else { "LOCAL (conta da própria máquina)" }
    Update-Status "--> Usuário atual: $($id.Name) | tipo: $userType$(if ($upn) { " | UPN: $upn" })"
    Update-Status "    SID: $sid"
    if ($ds['NgcSet']) { Update-Status "    Windows Hello for Business configurado: $($ds['NgcSet'])" }

    # --- Veredito ---
    if (-not $partOfDomain -and -not $aadJoined -and -not $workplace -and -not $enterprise) {
        Update-Status "=== RESULTADO: máquina e usuário NÃO estão integrados ao Active Directory nem ao Entra ID. ==="
    } elseif ($userType -like 'LOCAL*') {
        Update-Status "=== RESULTADO: máquina integrada ($mode), mas o usuário atual e LOCAL (não usa credencial corporativa). ==="
    } else {
        Update-Status "=== RESULTADO: máquina e usuário integrados ($userType). ==="
    }
}
# --- Saudacao: chama a pessoa pelo nome (AD, Entra ID ou conta local) ao abrir ---
# Coleta em runspace de fundo (AUTOSSUFICIENTE): consulta ao AD pode demorar fora da rede da empresa.
$script:userNameWork = {
    $user = $env:USERNAME; $dom = $env:USERDOMAIN; $comp = $env:COMPUTERNAME
    $sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $type = if ($sid -like 'S-1-12-1-*' -or $dom -eq 'AzureAD') { 'Entra' } elseif ($dom -and $dom -ne $comp) { 'AD' } else { 'Local' }
    $upn = ""; try { $upn = "$(& "$env:SystemRoot\System32\whoami.exe" /upn 2>$null | Select-Object -First 1)" } catch {}
    $display = ""; $given = ""
    if ($type -eq 'AD') {
        try {
            $s = New-Object System.DirectoryServices.DirectorySearcher
            $s.Filter = "(&(objectCategory=person)(sAMAccountName=$($user -replace '[\\*()\x00]', '')))"
            $s.ClientTimeout = [TimeSpan]::FromSeconds(4); $s.ServerPageTimeLimit = [TimeSpan]::FromSeconds(4)
            [void]$s.PropertiesToLoad.Add('displayname'); [void]$s.PropertiesToLoad.Add('givenname')
            $r = $s.FindOne()
            if ($r) { $display = "$($r.Properties['displayname'][0])"; $given = "$($r.Properties['givenname'][0])" }
        } catch { }
    } elseif ($type -eq 'Entra') {
        try {
            $k = "HKLM:\SOFTWARE\Microsoft\IdentityStore\Cache\$sid\IdentityCache\$sid"
            if (Test-Path $k) { $p = Get-ItemProperty $k; $display = "$($p.DisplayName)"; if (-not $upn) { $upn = "$($p.UserName)" } }
        } catch { }
    } else {
        try { $display = "$((Get-CimInstance Win32_UserAccount -Filter "Name='$user' AND Domain='$comp'" -ErrorAction Stop).FullName)" } catch { }
    }
    $ti = (Get-Culture).TextInfo
    $nameFromText = {
        param($txt)
        $txt = "$txt".Trim()
        if (-not $txt) { return "" }
        if ($txt -match ',') { $txt = ($txt -split ',', 2)[1].Trim() }          # "Sobrenome, Nome"
        $first = ($txt -split '[\s._\-]+' | Where-Object { $_ })[0]
        if ($first) { return $ti.ToTitleCase($first.ToLower()) } else { return "" }
    }
    $first = if ($given) { $ti.ToTitleCase($given.Split(' ')[0].ToLower()) } else { & $nameFromText $display }
    if (-not $first) { $first = & $nameFromText $(if ($upn) { ($upn -split '@')[0] } else { $user }) }
    if (-not $display) { $display = $first }
    return @{ Type = $type; Display = $display; First = $first; Upn = $upn }
}

function Set-AZGreeting($info, [bool]$Log = $true) {
    if (-not $info -or -not $info.First) { return }
    $script:userInfo = $info
    $hello = "Ol$([char]0xE1), $($info.First)"
    $titleLabel.Text = "$($form.Text)   |   $hello$(if ($script:azVersionTag) { "   |   $($script:azVersionTag)" })"
    $tipoTxt = switch ($info.Type) { 'AD' { 'conta Active Directory' } 'Entra' { 'conta Entra ID' } default { 'conta local' } }
    if ($Log) { Update-Status "$hello! ($tipoTxt$(if ($info.Upn) { ": $($info.Upn)" }))" }
}

function Show-AZGreeting {
    # 1) imediato, sem rede: nome derivado do login; 2) refinado em segundo plano com o nome real do AD/Entra
    $ti = (Get-Culture).TextInfo
    $quickFirst = ($env:USERNAME -split '[._\-\s]+' | Where-Object { $_ })[0]
    if ($quickFirst) { Set-AZGreeting @{ Type = 'Local'; Display = $quickFirst; First = $ti.ToTitleCase($quickFirst.ToLower()); Upn = "" } $false }
    Start-AZAsync -Work $script:userNameWork -OnDone {
        param($r)
        if ($r -and $r.Count -gt 0) { Set-AZGreeting $r[0] $true }
    } -OnError { param($m) Update-Status "AVISO: não foi possível obter o nome do usuário ($m)." }
}
function Create-SingleWebShortcut {
    param(
        [string]$ShortcutName
    )
    $sInfo = $script:config.WebShortcuts | Where-Object { $_.Name -eq $ShortcutName }
    if (-not $sInfo) { throw "Configuração para o atalho '$ShortcutName' não encontrada." }
    $edgePaths = @((Join-Path ${env:ProgramFiles} "Microsoft\Edge\Application\msedge.exe"), (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"))
    $edgePath = $edgePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $edgePath) { throw "Microsoft Edge não encontrado." }
    $desktopPath = [System.Environment]::GetFolderPath('Desktop'); $iconCachePath = Join-Path $env:LOCALAPPDATA "AZCorp\Icons"
    if (-not (Test-Path $iconCachePath)) { New-Item -Path $iconCachePath -ItemType Directory -Force | Out-Null }
    $shell = New-Object -ComObject WScript.Shell; $sUrl = $sInfo.Url; $sPath = Join-Path $desktopPath "$($sInfo.Name).lnk"
    $s = $shell.CreateShortcut($sPath); $s.TargetPath = $edgePath; $s.Arguments = "--app=$sUrl"; $s.IconLocation = "$edgePath,0"; [void]$s.Save()
    $iconUrl = $null; $uri = [System.Uri]$sUrl; $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add("User-Agent", "Mozilla/5.0")
    try {
        $rootFaviconUrl = "$($uri.Scheme)://$($uri.Host)/favicon.ico"; $webClient.DownloadData($rootFaviconUrl); $iconUrl = $rootFaviconUrl
    } catch {
        $ddgUrl = "https://icons.duckduckgo.com/ip3/$($uri.Host).ico"; try { $webClient.DownloadData($ddgUrl); $iconUrl = $ddgUrl } catch {}
    }
    if ($iconUrl) {
         $iconDestPath = Get-And-Convert-ShortcutIcon -IconUrl $iconUrl -ShortcutName $sInfo.Name -IconCachePath $iconCachePath
        if ($iconDestPath -is [string] -and (Test-Path $iconDestPath)) {
            $s = $shell.CreateShortcut($sPath); $s.IconLocation = $iconDestPath; [void]$s.Save()
        }
    }
}

function Install-App($appInfo) {
    Update-Status "--> Verificando instalação do Chocolatey..."
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "--> Verificando conexão com a internet..."
    Test-NetConnectionSafe
    Update-Status "--> Executando: choco install $($appInfo.ChocoPackage)..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install $appInfo.ChocoPackage -y
    # Antes a falha do choco passava como "sucesso": agora o codigo de saida e verificado (1641/3010 = ok, reinicio pendente)
    if ($LASTEXITCODE -in @(1641, 3010)) { $script:rebootRequired = $true }
    elseif ($LASTEXITCODE -ne 0) { throw "A instalação de '$($appInfo.ChocoPackage)' falhou (código $LASTEXITCODE)." }

    if ($appInfo.Executable -and (-not [string]::IsNullOrEmpty($appInfo.Executable))) {
        Update-Status "--> Aguardando 5 segundos antes de tentar iniciar o aplicativo..."
        Start-Sleep -Seconds 5
        $exePath = Find-ExecutablePath -ExecutableName $appInfo.Executable
if ($exePath) {
            try {
                # Garante que estamos pegando apenas o primeiro resultado
                $firstPath = $exePath | Select-Object -First 1
                Update-Status "--> Iniciando $($appInfo.Name) em: $firstPath"
                Start-Process -FilePath $firstPath
            } catch {
                throw "Falha ao tentar iniciar o executável '$exePath'. Erro: $($_.Exception.Message.Trim())"
            }
        } else {
            Update-Status "AVISO: Não foi possível encontrar o executável '$($appInfo.Executable)' para iniciar o aplicativo automaticamente."
        }
    }
}
function Install-Softphone {
    Test-NetConnectionSafe
    $softphone = $script:config.Softphone
    $installerPath = Join-Path $env:TEMP "softphone_installer.exe"
    
    Update-Status "--> Baixando instalador do Softphone..."
    Download-File-Robust -Url $softphone.InstallerUrl -OutFile $installerPath
    
    # [REMOVIDO] Bloco de Validacao de Hash
    
    Update-Status "--> Iniciando instalação silenciosa do Softphone..."
    
    # Inicia o processo e captura o objeto do processo (-PassThru)
    $process = Start-Process -FilePath $installerPath -ArgumentList "/S" -PassThru
    
    if ($process) {
        Update-Status "--> Processo de instalação iniciado (PID: $($process.Id)). Aguardando conclusão..."
        
        # Aguarda ate 2 minutos (120.000 ms) pelo termino. 
        $exited = $process.WaitForExit(120000) 
        
        if ($exited) {
            Update-Status "--> Instalação finalizada com sucesso."
        } else {
            Update-Status "AVISO: O instalador excedeu o tempo limite de espera (possivelmente abriu o app). Continuando fluxo..."
        }
    } else {
        # Fallback caso o processo execute rapido demais para ser capturado
        Start-Sleep -Seconds 10
    }

    if ($softphone.Executable) {
        Update-Status "--> Verificando instalação..."
        Start-Sleep -Seconds 2
        $exePath = Find-ExecutablePath -ExecutableName $softphone.Executable
        if ($exePath) {
            $firstPath = $exePath | Select-Object -First 1
            Update-Status "--> Softphone detectado em: $firstPath"
            
            # Opcional: Inicia o app se ele ainda nao estiver rodando
            if (-not (Get-Process -Name ($softphone.Executable -replace ".exe","") -ErrorAction SilentlyContinue)) {
                 Start-Process -FilePath $firstPath
            }
        } else {
            Update-Status "AVISO: Executável do Softphone não encontrado após a instalação."
        }
    }
    Update-Status "--> Tarefa de instalação do Softphone concluída."
}

function Install-OneDrive {
    if (Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue) { return "CANCELADO" }
    Test-NetConnectionSafe; $installerPath = Join-Path $env:TEMP "OneDriveSetup.exe"; Download-File-Robust -Url $script:config.OneDriveUrl -OutFile $installerPath
    Start-Process -FilePath $installerPath -Wait; Start-Process "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe" -ErrorAction SilentlyContinue
}

function Validate-And-Repair-OneDrive {
    function Test-OD { (Get-Process -Name "OneDrive" -EA SilentlyContinue) -and (Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue) }
    function Wait-OD($t) { $sw = [System.Diagnostics.Stopwatch]::StartNew(); while ($sw.Elapsed.TotalSeconds -lt $t) { if (Test-OD) { $sw.Stop(); return $true }; Start-Sleep -Seconds 10 }; $sw.Stop(); return $false }
    function Find-OD($t=30) { $paths = @("$env:LOCALAPPDATA\Microsoft\OneDrive", "$env:ProgramFiles\Microsoft OneDrive", "$env:ProgramFiles(x86)\Microsoft OneDrive"); $sw = [System.Diagnostics.Stopwatch]::StartNew(); while ($sw.Elapsed.TotalSeconds -lt $t) { $exe = Get-ChildItem -Path $paths -Filter "OneDrive.exe" -Recurse -EA SilentlyContinue | Select -First 1; if ($exe) { $sw.Stop(); return $exe.FullName }; Start-Sleep -Seconds 5 }; $sw.Stop(); return $null }
    function Clean-OD { try { "OneDrive", "WINWORD", "EXCEL", "POWERPNT", "explorer" | % { Stop-Process-AndWait -processName $_ }; Get-ScheduledTask | ? { $_.TaskPath -like "\OneDrive*" } | % { Unregister-ScheduledTask -TaskName $_.TaskName -Confirm:$false -EA SilentlyContinue }; $regPaths = "HKCU:\Software\Microsoft\OneDrive", "HKLM:\SOFTWARE\Microsoft\OneDrive", "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive"; $regPaths | ? { Test-Path $_ } | % { Remove-Item $_ -Recurse -Force -EA SilentlyContinue }; $runKeys = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; foreach ($k in $runKeys) { if (Test-Path $k) { $key = Get-Item -Path $k; ($key.GetValueNames()) | % { if (($key.GetValue($_)) -is [string] -and ($key.GetValue($_)) -like "*OneDrive*") { Remove-ItemProperty -Path $k -Name $_ -Force -EA SilentlyContinue } } } }; $filePaths = "$env:LOCALAPPDATA\Microsoft\OneDrive", "$env:PROGRAMDATA\Microsoft OneDrive", "$env:APPDATA\Microsoft\OneDrive", "$env:ProgramFiles\Microsoft OneDrive", "$env:ProgramFiles(x86)\Microsoft OneDrive"; $filePaths | ? { Test-Path $_ } | % { Remove-Item $_ -Recurse -Force -EA SilentlyContinue }; Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue | % { $bak = "$($_.Name)_BAK_$(Get-Date -f 'yyyyMMddHHmmss')"; try { Move-Item $_.FullName -Destination (Join-Path $env:USERPROFILE $bak) -Force -EA Stop } catch {} } } finally { if (-not (Get-Process -Name "explorer" -EA SilentlyContinue)) { Start-Process "explorer.exe" } } }
    if (Test-OD) { if (-not (Confirm-Action "O OneDrive parece estar funcional. Deseja mesmo assim executar a limpeza completa e reinstalar?")) { return "CANCELADO" } }
    Clean-OD; Start-Sleep -s 5; Test-NetConnectionSafe; $installerPath = Join-Path $env:TEMP "OneDriveSetup.exe"; Download-File-Robust -Url $script:config.OneDriveUrl -OutFile $installerPath; Start-Process -FilePath $installerPath -Wait
	$exePath = Find-OD; if (-not $exePath) { throw "OneDrive.exe não foi encontrado." }; Start-Process "explorer.exe" -ArgumentList "`"$exePath`""    if (-not (Wait-OD -t 120)) { $err = "Falha na validação pos-instalação."; if (-not (Get-Process -Name "OneDrive" -EA SilentlyContinue)) { $err += " Processo não ativo." }; if (-not (Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue)) { $err += " Pasta não criada." }; throw $err }
}

function Disable-Telemetry {
    Stop-Service DiagTrack -EA SilentlyContinue
    Set-Service DiagTrack -StartupType Disabled
    $p = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "AllowTelemetry" -Value 0 -Type DWord -Force
}
function Adjust-For-Performance {
    $p1 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Set-ItemProperty -Path $p1 -Name "VisualFXSetting" -Value 2 -Type DWord -Force
    $p2 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $p2 -Name "TaskbarAnimations" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path $p2 -Name "ListviewAlphaSelect" -Value 0 -Type DWord -Force
}

function Clean-Prefetch {
    $p = "$env:windir\Prefetch"
    if (Test-Path $p) {
        if (Get-ChildItem -Path $p -File) { Remove-Item -Path "$p\*" -Force -Recurse -EA SilentlyContinue }
    }
}

function Empty-RecycleBin {
    Clear-RecycleBin -Force -EA SilentlyContinue
}
function Disk-Cleanup {
    $p = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches"
    Get-ChildItem -Path $p | % { Set-ItemProperty -Path $_.PSPath -Name "StateFlags0001" -Value 2 -Type DWord -Force -EA SilentlyContinue }
    Start-Process "cleanmgr.exe" -ArgumentList "/sagerun:1" -Wait
}
function Clean-TempFiles {
    $files = @((Join-Path $env:TEMP "wallpaper.png"), (Join-Path $env:TEMP "softphone.exe"), (Join-Path $env:TEMP "OneDriveSetup.exe"))
    $files | % { if (Test-Path $_) { Remove-Item -Path $_ -Force -EA SilentlyContinue } }
}
function Install-TrendMicroAgent {
    param([string]$SubscriptionType, [string]$ActivationUrl)
    Start-Process $ActivationUrl
    $msg = "A página de download do Trend Micro foi aberta.`n`n1. Baixe o instalador (.msi) para a pasta de 'Downloads'.`n2. Aguarde o download ser concluído.`n3. Clique em 'OK' para continuar."
    [System.Windows.Forms.MessageBox]::Show($msg, "Ação Manual Necessária", "OK", "Information")
    $dlPath = Get-DownloadsPath
    $installer = Get-ChildItem -Path $dlPath -Filter "*.msi" | Sort-Object LastWriteTime -Descending | Select -First 1
    if (-not $installer) { throw "Nenhum .msi foi encontrado." }
    if (-not (Confirm-Action "Executar:`n$($installer.FullName)`n`nDeseja continuar?")) { throw "Cancelado." }
    Start-Process msiexec.exe -ArgumentList "/i `"$($installer.FullName)`" /qn" -Wait
}
function Get-InstalledApps { $apps = @{}; $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"); foreach ($p in $paths) { Get-ChildItem -Path $p -EA SilentlyContinue | % { $name = $_.GetValue("DisplayName"); if ($name -and -not $apps.ContainsKey($name) -and $_.GetValue("SystemComponent") -ne 1) { $apps[$name] = $_ } } }; return $apps.Keys | Sort-Object }

function Get-DirectorySize-Formatted {
    param($InputObject)
    $totalSize = 0
    
    # Calculo iterativo (pilha) em vez de recursao de funcoes PowerShell: bem mais rapido em arvores grandes
    # e nao segue junctions/symlinks (evita ciclos infinitos e contagem duplicada).
    function Get-Size-Recursive($targetPath) {
        $sizeSum = [long]0
        $stack = New-Object System.Collections.Generic.Stack[string]
        $stack.Push($targetPath)
        while ($stack.Count -gt 0) {
            $current = $stack.Pop()
            try {
                $dirInfo = New-Object System.IO.DirectoryInfo($current)
                foreach ($file in $dirInfo.EnumerateFiles()) { $sizeSum += $file.Length }
                foreach ($dir in $dirInfo.EnumerateDirectories()) {
                    if (-not ($dir.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) { $stack.Push($dir.FullName) }
                }
            } catch { }   # pasta bloqueada: ignora e segue
        }
        return $sizeSum
    }

    if ($InputObject -is [string] -or $InputObject -is [System.Management.Automation.PathInfo]) {
        $Path = [string]$InputObject
        
        # Suporte a wildcards no caminho raiz (ex: User Data\*\Cache)
        $resolvedPaths = $null
        try {
            $resolvedPaths = Resolve-Path $Path -ErrorAction SilentlyContinue
        } catch {}

        if ($resolvedPaths) {
            foreach ($rPath in $resolvedPaths) {
                if (Test-Path -LiteralPath $rPath.Path -PathType Container) {
                    $totalSize += Get-Size-Recursive -targetPath $rPath.Path
                } 
		elseif (Test-Path -LiteralPath $rPath.Path -PathType Leaf) {
                # CORREcaO: Adicionado '-ErrorAction Stop' para forcar o erro a cair no catch
                try { 
                    $totalSize += (Get-Item -LiteralPath $rPath.Path -ErrorAction Stop).Length 
                } catch {
                    # Arquivo sumiu ou esta bloqueado? Ignora e segue a vida.
                }
            }
        }
}
    }
    else { 
        $totalSize = $InputObject 
    }
	$sizeInBytes = [long]$totalSize
    if ($sizeInBytes -ge 1GB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} GB" -f ($sizeInBytes / 1GB) } }
    elseif ($sizeInBytes -ge 1MB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} MB" -f ($sizeInBytes / 1MB) } }
    elseif ($sizeInBytes -ge 1KB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} KB" -f ($sizeInBytes / 1KB) } }
    else { return @{ Bytes = $sizeInBytes; Formatted = "$sizeInBytes B" } }
}

function Select-SafeItemsOnly {
    param($TreeView)
    
    # Lista de termos que DEVEMOS LIMPAR na limpeza simples
    $safeKeywords = @("Cache", "Temp", "Temporary", "Lixeira", "Recycle", "Dump", "Relatorios", "Logs", "Download", "Shader", "GPU")
    
# Lista de termos que DEVEMOS EVITAR na limpeza simples (Protecao)
	$unsafeKeywords = @(
        "Cookies", "History", "Histórico", "Session", "Sessão", "Password", "Senha",
        "Backup", "Notepad\+\+", "LibreOffice", "Saved", "Salvo",
        "IconCache", "Miniaturas", "Explorer", "Fontes",
        "Form Data", "Login Data", "Web Data", "Local State", "Preferences"
    )
    $TreeView.BeginUpdate()
    
    # Funcao recursiva para percorrer os nos
    function Process-Nodes($nodes) {
        foreach ($node in $nodes) {
            $text = $node.Text
            $parentText = if ($node.Parent) { $node.Parent.Text } else { "" }
            
            # Verifica se e um no filho (item real)
            if ($node.Nodes.Count -eq 0) {
                $isSafe = $false
                
                # 1. Verifica se tem palavra-chave segura
                foreach ($safe in $safeKeywords) {
                    if ($text -match "(?i)$safe") { $isSafe = $true; break }
                }
                
                # 2. Verifica se tem palavra-chave PERIGOSA (Anula a seguranca)
                foreach ($unsafe in $unsafeKeywords) {
                    if ($text -match "(?i)$unsafe" -or $parentText -match "(?i)$unsafe") { 
                        $isSafe = $false; break 
                    }
                }
                
                # Regra especifica para Notepad++ Backup (Reforco)
                if ($parentText -match "Notepad\+\+" -and $text -match "Backup") { $isSafe = $false }

                $node.Checked = $isSafe
            }
            else {
                # Se for pasta pai, processa os filhos
                Process-Nodes $node.Nodes
                # Pai fica marcado apenas se todos os filhos estiverem
                if ($node.Nodes | Where-Object { $_.Checked }) { $node.Expand() }
            }
        }
    }

    Process-Nodes $TreeView.Nodes
    $TreeView.EndUpdate()
}
function Clean-SelectedFiles {
    # Desativa botoes
    $filesPanel.AnalyzeButton.Enabled = $false
    $filesPanel.SimpleCleanButton.Enabled = $false
    $filesPanel.DeepCleanButton.Enabled = $false
    $filesPanel.CleanNowButton.Enabled = $false

    $treeView = $filesPanel.Control

    function Get-CheckedChildNodes($nodeCollection) {
        foreach ($node in $nodeCollection) {
            if ($node.Nodes.Count -gt 0) { Get-CheckedChildNodes($node.Nodes) }
            elseif ($node.Checked) { $node }
        }
    }
    # Coleta apenas os objetos necessarios para o Job (Caminhos e Tipos)
    # Nao podemos passar TreeNodes para o Job, entao criamos uma lista de objetos simples
    $rawNodes = @(Get-CheckedChildNodes($treeView.Nodes))
    $cleanList = [System.Collections.ArrayList]::new()

    foreach ($node in $rawNodes) {
        if ($node.Tag -is [System.Collections.IDictionary]) {
            $details = $node.Tag
            $paths = if ($details.VerifiedPaths) { $details.VerifiedPaths } else { $details.Path }
            if ($paths) {
                $cleanList.Add(@{
                    Type = $details.Type
                    Paths = $paths
                    PreAction = if ($details.PreAction) { $details.PreAction.ToString() } else { $null }
                    PostAction = if ($details.PostAction) { $details.PostAction.ToString() } else { $null }
                    Action = if ($details.Action) { $details.Action.ToString() } else { $null }
                }) | Out-Null
            }
        }
    }

    if ($cleanList.Count -eq 0) { 
        Update-Status "Nenhum item selecionado."
        $filesPanel.AnalyzeButton.Enabled = $true; $filesPanel.SimpleCleanButton.Enabled = $true; $filesPanel.DeepCleanButton.Enabled = $true; $filesPanel.CleanNowButton.Enabled = $true
        return 
    }

    if (-not (Confirm-Action "Para apagar esses arquivos travados, o script fechara:`n- Navegadores`n- OneDrive e Office`n- Windows Explorer`n`nDeseja continuar?")) { 
        $filesPanel.AnalyzeButton.Enabled = $true; $filesPanel.SimpleCleanButton.Enabled = $true; $filesPanel.DeepCleanButton.Enabled = $true; $filesPanel.CleanNowButton.Enabled = $true
        return 
    }

    # ==============================================================================
    # PREPARACAO: Fechar Apps (Interface Principal)
    # ==============================================================================
    $appsToRestart = [System.Collections.Generic.HashSet[string]]::new()
    $criticalProcesses = @("OneDrive", "msedge", "chrome", "opera", "brave", "firefox", "Teams", "msteams", "Discord", "Spotify")
    
    foreach ($procName in $criticalProcesses) {
        $p = Get-Process -Name $procName -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($p -and $p.Path) { $appsToRestart.Add($p.Path) | Out-Null }
    }

    Update-Status "Finalizando processos e Explorer para liberar arquivos..."
    $edgeBlockers = @("msedge", "msedgewebview2", "MicrosoftEdgeSH", "SearchHost")
    foreach ($proc in $edgeBlockers) { Stop-Process -Name $proc -Force -ErrorAction SilentlyContinue }
    Stop-Service "FontCache" -Force -ErrorAction SilentlyContinue
    Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
    
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Seconds 2

    # ==============================================================================
    # EXECUCAO ASSINCRONA (JOB) PARA NAO TRAVAR A TELA
    # ==============================================================================
    Update-Status ">> Iniciando Limpeza em Segundo Plano..."
    
    $jobBlock = {
        param($ItemsToClean)
        
        function Log($msg) { Write-Output "LOG:$msg" }

        # Apaga arquivo a arquivo (sem Remove-Item -Recurse nem cmd): nunca segue atalhos/junctions, pula o que esta em uso,
        # informa o andamento a cada 3 s e guarda o MOTIVO de cada falha.
        $script:st = @{ Files = 0; Bytes = 0L; Fail = 0; Reasons = @{}; Sample = New-Object System.Collections.ArrayList; Last = [Diagnostics.Stopwatch]::StartNew() }
        function Add-Fail($path, $ex) {
            $e = if ($ex.InnerException) { $ex.InnerException } else { $ex }
            $why = if ($e -is [UnauthorizedAccessException]) { 'sem permissão' } elseif ($e -is [IO.IOException] -and $e.Message -match 'being used|sendo usado|outro processo|another process') { 'em uso por outro programa' } else { $e.Message.Trim() }
            $script:st.Fail++
            $script:st.Reasons[$why] = 1 + [int]$script:st.Reasons[$why]
            if ($script:st.Sample.Count -lt 8) { [void]$script:st.Sample.Add("$path -> $why") }
        }
        function Remove-OneFile($f) {
            try {
                $fi = New-Object IO.FileInfo($f)
                $len = $fi.Length
                if ($fi.IsReadOnly) { $fi.IsReadOnly = $false }
                $fi.Delete()
                $script:st.Files++; $script:st.Bytes += $len
            } catch { Add-Fail $f $_.Exception }
        }
        function Remove-AZTree($root) {
            $stack = New-Object System.Collections.Generic.Stack[string]; $stack.Push($root)
            $dirs = New-Object System.Collections.Generic.List[string]
            while ($stack.Count -gt 0) {
                $d = $stack.Pop()
                if ($script:st.Last.Elapsed.TotalSeconds -ge 3) {
                    Log ("     ... {0} arquivo(s) apagados ({1:N0} MB), {2} ignorado(s); em: {3}" -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail, $d)
                    $script:st.Last.Restart()
                }
                try { $entries = @((New-Object IO.DirectoryInfo($d)).GetFileSystemInfos()) } catch { Add-Fail $d $_.Exception; continue }
                foreach ($en in $entries) {
                    $isDir = [bool]($en.Attributes -band [IO.FileAttributes]::Directory)
                    if ($isDir) {
                        if ($en.Attributes -band [IO.FileAttributes]::ReparsePoint) { try { [IO.Directory]::Delete($en.FullName, $false) } catch { Add-Fail $en.FullName $_.Exception } }
                        else { $stack.Push($en.FullName); $dirs.Add($en.FullName) }
                    } else {
                        Remove-OneFile $en.FullName
                        if ($script:st.Last.Elapsed.TotalSeconds -ge 3) {
                            Log ("     ... {0} arquivo(s) apagados ({1:N0} MB), {2} ignorado(s); em: {3}" -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail, $d)
                            $script:st.Last.Restart()
                        }
                    }
                }
            }
            for ($i = $dirs.Count - 1; $i -ge 0; $i--) { try { [IO.Directory]::Delete($dirs[$i], $false) } catch { } }   # pasta com item em uso fica
        }

        foreach ($item in $ItemsToClean) {
            try {
                # Pre-Action
                if ($item.PreAction) { Invoke-Expression $item.PreAction }

                # File Removal
                if ($item.Paths) {
                    foreach ($p in $item.Paths) {
                        $targetPath = $ExecutionContext.InvokeCommand.ExpandString($p)
                        if (-not (Test-Path $targetPath)) { continue }

                        Log " ... Apagando: $targetPath"
                        $before = @{ F = $script:st.Files; B = $script:st.Bytes; X = $script:st.Fail }

                        if ($item.Type -eq "FolderContent" -and (Test-Path -LiteralPath $targetPath -PathType Container)) {
                            # Apaga somente o CONTEUDO: a pasta (e suas ACLs originais) e preservada.
                            Remove-AZTree $targetPath
                        } else {
                            # File/Action: o caminho pode conter curingas (ex.: Minidump\*), entao -Path e intencional.
                            foreach ($m in @(Get-Item -Path $targetPath -Force -ErrorAction SilentlyContinue)) {
                                if ($m.PSIsContainer) {
                                    if (-not ($m.Attributes -band [IO.FileAttributes]::ReparsePoint)) { Remove-AZTree $m.FullName }
                                    try { [IO.Directory]::Delete($m.FullName, $false) } catch { }
                                } else { Remove-OneFile $m.FullName }
                            }
                        }
                        Log ("     {0} arquivo(s) apagado(s), {1:N1} MB, {2} ignorado(s)." -f ($script:st.Files - $before.F), (($script:st.Bytes - $before.B) / 1MB), ($script:st.Fail - $before.X))
                    }
                }

                # Actions e Post-Actions
                if ($item.Action) { Invoke-Expression $item.Action }
                if ($item.PostAction) { Invoke-Expression $item.PostAction }

            } catch {
                Log "ERRO ao processar item: $($_.Exception.Message)"
            }
        }

        Log ("RESUMO: {0} arquivo(s) apagado(s), {1:N0} MB liberados, {2} não apagado(s)." -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail)
        if ($script:st.Fail -gt 0) {
            Log ("   Motivos: " + (($script:st.Reasons.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "$($_.Value)x $($_.Key)" }) -join ' | '))
            foreach ($s in $script:st.Sample) { Log "   ex.: $s" }
        }
    }

    $cleanupJob = Start-Job -ScriptBlock $jobBlock -ArgumentList (,$cleanList)
    
    # Loop de espera ativo que mantem a interface responsiva
    $silence = [Diagnostics.Stopwatch]::StartNew(); $nextWarn = 30; $lastLine = "iniciando"
    while ($cleanupJob.State -eq 'Running') {
        $results = Receive-Job -Job $cleanupJob
        if ($results) {
            foreach ($line in $results) {
                if ($line -like "LOG:*") { Update-Status $line.Substring(4); $lastLine = $line.Substring(4).Trim() }
            }
            $silence.Restart(); $nextWarn = 30
        } elseif ($silence.Elapsed.TotalSeconds -ge $nextWarn) {
            # sem novidade: diz onde parou (um arquivo/servico pode estar travando) e desiste depois de 10 min
            Update-Status "AVISO: sem resposta há $([int]$silence.Elapsed.TotalSeconds) s. Último passo: $lastLine"
            $nextWarn += 30
            if ($silence.Elapsed.TotalMinutes -ge 10) { Update-Status "ERRO: limpeza interrompida após 10 min sem resposta em: $lastLine"; Stop-Job -Job $cleanupJob; Start-Service wuauserv, DoSvc -ErrorAction SilentlyContinue; break }
        }
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 200
    }
    
    # Pega o restante dos logs
    Receive-Job -Job $cleanupJob | ForEach-Object { if ($_ -like "LOG:*") { Update-Status $_.Substring(4) } }
    Remove-Job $cleanupJob -Force

    # ==============================================================================
    # RESTAURACAO
    # ==============================================================================
    Update-Status "--> Etapa Final 1/3: Restaurando Explorer..."
    Gerenciar-Explorer -Acao "Restaurar"
    Start-Sleep -Seconds 3

    Update-Status "--> Etapa Final 2/3: Reabrindo aplicativos..."
    if ($appsToRestart.Count -gt 0) {
        foreach ($appPath in $appsToRestart) {
            $appName = $appPath | Split-Path -Leaf
            if ($appName -match "setup|update|helper") { continue }
            if ($appName -eq "OneDrive.exe") {
                Start-Process "explorer.exe" -ArgumentList "`"$appPath`"" -ErrorAction SilentlyContinue
            } else {
                Start-Process -FilePath $appPath -ErrorAction SilentlyContinue
            }
        }
    }

    Update-Status "--> Etapa Final 3/3: Re-calculando espaço..."
    Analyze-CleanableFiles
    Update-Status "--> Limpeza concluída com sucesso."
}

function Analyze-CleanableFiles {
    $filesPanel.AnalyzeButton.Enabled = $false
    
    # --- CORREcaO: Referência aos novos botoes ---
    $filesPanel.SimpleCleanButton.Enabled = $false
    $filesPanel.DeepCleanButton.Enabled = $false
    # ---------------------------------------------
    
    $filesPanel.Control.Nodes.Clear()

    Run-Task "Análise Profunda de Arquivos" {
        
        $filesPanel.Control.BeginUpdate()
        $foundItems = [System.Collections.Generic.List[object]]::new()
        
        try {
            # --- ETAPA 1: Itens do Sistema (Otimizado) ---
            $systemCleanOptions = [ordered]@{
                "Esvaziar Lixeira" = @{ Type = "Action"; Action = [scriptblock]{ Clear-RecycleBin -Force -ErrorAction SilentlyContinue }; GetSize = [scriptblock]{ try { return ((New-Object -ComObject Shell.Application).NameSpace(0x0a).Items() | Measure-Object -Property Size -Sum -ErrorAction Stop).Sum } catch { return 0 } } }
                
                "Arquivos Temporários do Sistema" = @{ Type = "FolderContent"; Path = @("$env:TEMP", "$env:windir\Temp") }
                
                "OneDrive (Arquivos de cache)" = @{ 
                    Type = "FolderContent"; 
                    Path = @("$env:LOCALAPPDATA\Microsoft\OneDrive\cache\qmlcache", "$env:LOCALAPPDATA\Microsoft\OneDrive\logs");
                    Processes = @("OneDrive") 
                }
                
                "Windows Update (Downloads Antigos)" = @{ Type = "FolderContent"; Path = @("$env:windir\SoftwareDistribution\Download"); PreAction = { Stop-Service wuauserv -Force -EA SilentlyContinue }; PostAction = { Start-Service wuauserv -EA SilentlyContinue } }
                
                "Relatorios de Erro (WER)" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\Microsoft\Windows\WER\ReportArchive", "$env:ProgramData\Microsoft\Windows\WER\ReportQueue", "$env:LOCALAPPDATA\Microsoft\Windows\WER\ReportArchive", "$env:LOCALAPPDATA\Microsoft\Windows\WER\ReportQueue") }
                
                "Despejos de Memória (Memory Dumps)" = @{ Type = "File"; Path = @("$env:windir\Minidump\*", "$env:windir\MEMORY.DMP") }
                
                "Cache do DirectX Shader" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\D3DSCache") }
                
                "Cache de Fontes do Windows" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\Microsoft\Windows\Fonts\*.dat"); PreAction = { Stop-Service FontCache -Force -EA SilentlyContinue }; PostAction = { Start-Service FontCache -EA SilentlyContinue } }
                
                "Cache de Miniaturas (IconCache)" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\IconCache.db"); PreAction = { Stop-Process -Name explorer -Force -EA SilentlyContinue }; PostAction = { Start-Process explorer } }
                
                "Cache DNS" = @{ Type = "Action"; Action = [scriptblock]{ ipconfig /flushdns }; GetSize = { return 0 } }
                
                "Cache de Otimização de Entrega" = @{ Type = "FolderContent"; Path = @("$env:windir\SoftwareDistribution\DeliveryOptimization"); PreAction = { Stop-Service DoSvc -Force -EA SilentlyContinue }; PostAction = { Start-Service DoSvc -EA SilentlyContinue } }
                
                # --- OTIMIZACAO AQUI: Uso de .NET puro em vez de wevtutil.exe ---
                "Registros de Eventos (Logs)" = @{ 
                    Type = "Action"; 
                    Action = [scriptblock]{ 
                        try {
                            $session = [System.Diagnostics.Eventing.Reader.EventLogSession]::GlobalSession
                            # O log de Seguranca e preservado (trilha de auditoria corporativa).
                            $session.GetLogNames() | Where-Object { $_ -ne "Security" } | ForEach-Object {
                                try { $session.ClearLog($_) } catch {}
                            }
                        } catch {}
                    }; 
                    GetSize = { try { return (Get-ChildItem -Path "$env:windir\System32\winevt\Logs" -Filter "*.evtx" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum } catch { return 0 } } 
                }
                # ----------------------------------------------------------------
                
                "Dados do Prefetch" = @{ Type = "FolderContent"; Path = @("$env:windir\Prefetch") }
                
                "Cache do Chocolatey" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\chocolatey\temp", "$env:ProgramData\chocolatey\downloads") }
            }

            # --- LOGICA DE PROGRESSO ---
            $db = $script:config.CacheDatabase
            $totalChecks = $systemCleanOptions.Count + $db.Count
            $checksDone = 0

            # Analise de Sistema
            foreach ($option in $systemCleanOptions.GetEnumerator()) {
                $checksDone++
                $percent = [int](($checksDone / $totalChecks) * 100)
                Update-Status "[$percent%] Analisando (Sistema): $($option.Name)..."

                $optionName = $option.Name; $optionDetails = $option.Value; $totalSize = 0
                
                $sysProcesses = if ($optionDetails.ContainsKey("Processes")) { $optionDetails.Processes } else { $null }

                if ($optionDetails.ContainsKey("GetSize")) { $totalSize = try { & $optionDetails.GetSize } catch { 0 } }
                elseif ($optionDetails.Path) {
                    foreach ($pathPattern in $optionDetails.Path) {
                        $resolvedPaths = try { $ExecutionContext.InvokeCommand.ExpandString($pathPattern) | ForEach-Object { Resolve-Path -Path $_ -ErrorAction SilentlyContinue } } catch { $null }
                        foreach ($path in $resolvedPaths) { 
                            if (Test-Path -LiteralPath $path) { 
                                $pathSize = Get-DirectorySize-Formatted $path
                                if ($pathSize.Bytes -gt 0) { $totalSize += $pathSize.Bytes }
                            } 
                        }
                    }
                }
                if ($totalSize -gt 0 -or $optionDetails.Type -eq "Action") {
                    $optionDetails.Size = $totalSize
                    $foundItems.Add([pscustomobject]@{ Group = "Sistema e Windows"; ItemName = $optionName; Details = $optionDetails; Processes = $sysProcesses })
                }
            }

            # --- ETAPA 2: Analise de Apps ---
            foreach ($appEntry in $db.GetEnumerator()) {
                $appName = $appEntry.Name
                $appData = $appEntry.Value
                $checksDone++
                $percent = [int](($checksDone / $totalChecks) * 100)
                Update-Status "[$percent%] Verificando vestigios: $appName..."

                $appProcesses = if ($appData.ContainsKey("Processes")) { $appData.Processes } else { @() }
                
                foreach ($cacheType in $appData.GetEnumerator()) {
                    if ($cacheType.Name -eq "Processes") { continue }
                    $details = $cacheType.Value; $totalCacheSize = 0
                    
                    $validPaths = [System.Collections.Generic.List[string]]::new()
                    if ($details.Path) {
                        foreach ($rawPath in $details.Path) {
                            try {
                                $expandedPath = $ExecutionContext.InvokeCommand.ExpandString($rawPath)
                                if (Test-Path $expandedPath) {
                                    $pathSize = Get-DirectorySize-Formatted $expandedPath
                                    if ($pathSize.Bytes -gt 0) {
                                        $totalCacheSize += $pathSize.Bytes
                                        $validPaths.Add($expandedPath) | Out-Null
                                    }
                                }
                            } catch {}
                        }
                    }

                    if ($totalCacheSize -gt 0) {
                        $details.Size = $totalCacheSize
                        $details.VerifiedPaths = $validPaths 
                        $foundItems.Add([pscustomobject]@{ Group = $appName; ItemName = $cacheType.Name; Details = $details; Processes = $appProcesses })
                    }
                }
            }

            # --- ETAPA 3: Popular a interface ---
            if ($foundItems.Count -eq 0) {
                Update-Status "Nenhum arquivo para limpeza foi encontrado."
} else {
                # --- [LOGICA DE ORDENACAO E EXIBICAO] ---
                # 1. Agrupa os itens brutos
                $groupedRaw = $foundItems | Group-Object -Property Group
				# 2. Calcula o tamanho total de CADA grupo antecipadamente
                # CORRECAO: Usamos ForEach-Object para extrair o valor antes de somar,
                # pois o Measure-Object nao le propriedades aninhadas (Details.Size) diretamente.
                $processedGroups = $groupedRaw | Select-Object *, @{
                    Name = 'GroupTotalSize';
                    Expression = { 
                        ($_.Group | ForEach-Object { 
                            if ($_.Details -and $_.Details.ContainsKey('Size')) { [long]$_.Details.Size } else { 0 } 
                        } | Measure-Object -Sum).Sum 
                    }
                }
                # 3. Aplica a Ordenacao Baseada no Filtro
                $sortMode = $filesPanel.SortBox.SelectedItem
                
                # Se nada estiver selecionado ou for o padrao, usa Tamanho
                if ([string]::IsNullOrWhiteSpace($sortMode) -or $sortMode -like "*Tamanho*") {
                    # MODO TAMANHO (Maior > Menor)
                    $groupedItems = $processedGroups | Sort-Object GroupTotalSize -Descending

                    # Ordena tambem os FILHOS (Maior > Menor)
                    foreach ($g in $groupedItems) {
                        $g.Group = $g.Group | Sort-Object -Property { $_.Details.Size } -Descending
                    }
                } else {
                    # MODO NOME (A-Z)
                    $groupedItems = $processedGroups | Sort-Object Name
                    
                    # Ordena os FILHOS (A-Z)
                    foreach ($g in $groupedItems) {
                        $g.Group = $g.Group | Sort-Object ItemName
                    }
                }
                
                # 4. Construcao da Arvore Visual
                foreach ($group in $groupedItems) {
                    # Formata o tamanho total do grupo para exibicao no Pai
                    $parentFormattedSize = (Get-DirectorySize-Formatted $group.GroupTotalSize).Formatted
                    
                    # Cria o no Pai com Nome + Tamanho
                    $parentNode = New-Object System.Windows.Forms.TreeNode("$($group.Name) ($parentFormattedSize)")
                    
                    # Preserva a tag de processos (Kill Switch) se existir no primeiro item
                    if ($group.Group[0].Processes) { $parentNode.Tag = $group.Group[0].Processes }
                    
                    foreach ($item in $group.Group) {
                        $childFormattedSize = (Get-DirectorySize-Formatted $item.Details.Size).Formatted
                        $childNode = New-Object System.Windows.Forms.TreeNode("$($item.ItemName) ($childFormattedSize)")
                        $childNode.Tag = $item.Details
                        
                        # Garante que os processos passem para o filho se necessario
                        if ($item.Processes) { 
                            if ($item.Details -is [System.Collections.IDictionary]) {
                                $item.Details['Processes'] = $item.Processes
                            }
                        }
                        
                        $parentNode.Nodes.Add($childNode) | Out-Null
                    }
                    $filesPanel.Control.Nodes.Add($parentNode) | Out-Null
                }
                
                Update-Status "$($filesPanel.Control.Nodes.Count) categorias com arquivos para limpeza encontradas."

				$filesPanel.SimpleCleanButton.Enabled = $true
                $filesPanel.DeepCleanButton.Enabled = $true
                $filesPanel.CleanNowButton.Enabled = $true  # Habilita o botao de acao                
				
                $filesPanel.Control.ExpandAll()
                # Marca tudo como padrao
                $filesPanel.Control.Nodes | ForEach-Object { $_.Checked = $true; $_.Nodes | ForEach-Object { $_.Checked = $true } }
                
                # Garante que o topo da lista esteja visivel
                if ($filesPanel.Control.Nodes.Count -gt 0) { $filesPanel.Control.Nodes[0].EnsureVisible() }
            }
        }
        catch { Update-Status "ERRO CRÍTICO durante a análise de arquivos: $($_.Exception.Message)" }
        finally { $filesPanel.Control.EndUpdate() }
    }
    $filesPanel.AnalyzeButton.Enabled = $true
}

function Run-SFC-Scan {
    Update-Status "Verificação SFC: Preparando para iniciar o processo..."
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "sfc.exe"
    $psi.Arguments = "/scannow"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8 # Garante a codificacao correta

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    # Cria blocos de acao para lidar com a saida em tempo real
    $outputAction = {
        if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) {
            $line = $EventArgs.Data
            if ($line -match '(\d+) percent complete') {
                $percent = $matches[1]
                Update-Status "Verificação SFC... $percent% concluída."
            } else {
                Update-Status "SFC: $line"
            }
        }
    }
    $errorAction = { if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) { Update-Status "SFC (ERRO): $($EventArgs.Data)" } }

    # Registra os eventos para capturar a saida
    $outputEvent = Register-ObjectEvent -InputObject $process -EventName "OutputDataReceived" -Action $outputAction
    $errorEvent = Register-ObjectEvent -InputObject $process -EventName "ErrorDataReceived" -Action $errorAction

    try {
        $process.Start() | Out-Null
        $process.BeginOutputReadLine()
        $process.BeginErrorReadLine()
        $process.WaitForExit()
    } finally {
        # Limpa os eventos registrados
        Unregister-Event -SubscriptionId $outputEvent.Id
        Unregister-Event -SubscriptionId $errorEvent.Id
    }

    if ($process.ExitCode -ne 0) {
        Update-Status "SFC encontrou problemas ou não pode ser executado. Verifique o log acima para detalhes."
        throw "SFC.exe finalizou com código de erro: $($process.ExitCode)"
    } else {
        Update-Status "Verificação SFC concluída sem erros de integridade."
    }
}
function Run-DISM-Repair {
    Test-NetConnectionSafe
    Update-Status "Reparo DISM: Preparando para iniciar o processo..."
    
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "dism.exe"
    $psi.Arguments = "/Online /Cleanup-Image /RestoreHealth"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    $outputAction = {
        if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) {
            $line = $EventArgs.Data
            if ($line -match '(\d{1,3}\.\d+)%') {
                $percent = $matches[1]
                Update-Status "Reparo DISM... $percent% concluído."
            } 
            elseif ($line -like '*[=]*' -or $line -like '*%*') {
                Update-Status "DISM: $line"
            }
        }
    }
    $errorAction = { if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) { Update-Status "DISM (ERRO): $($EventArgs.Data)" } }

    $outputEvent = Register-ObjectEvent -InputObject $process -EventName "OutputDataReceived" -Action $outputAction
    $errorEvent = Register-ObjectEvent -InputObject $process -EventName "ErrorDataReceived" -Action $errorAction

    try {
        $process.Start() | Out-Null
        $process.BeginOutputReadLine()
        $process.BeginErrorReadLine()
        $process.WaitForExit()
    } finally {
        Unregister-Event -SubscriptionId $outputEvent.Id
        Unregister-Event -SubscriptionId $errorEvent.Id
    }

    if ($process.ExitCode -ne 0) {
        Update-Status "DISM falhou ou encontrou erros. Verifique o log acima para detalhes."
        throw "DISM.exe finalizou com código de erro: $($process.ExitCode)"
    } else {
        Update-Status "Reparo DISM concluído com sucesso."
    }
}
function Run-Chkdsk {
    if (-not (Confirm-Action "Agendar verificação de disco na próxima reinicialização?")) { return "CANCELADO" }
    chkdsk C: /f /r
    fsutil dirty set C:
    $script:rebootRequired = $true
}
function Flush-DNS-Cache {
    ipconfig /flushdns
}
function Reset-Winsock {
    netsh winsock reset
    $script:rebootRequired = $true
}
# --- Chocolatey: consultas de versao (usadas pela UI e por tarefas em segundo plano) ---
function Invoke-NativeCapture {
    # Executa um programa externo capturando a saida, SEM travar a interface e com TIMEOUT
    # (um 'choco' preso por rede ruim nao congela mais o AZTools). Retorna {ExitCode, Lines}.
    param([string]$FilePath, [string[]]$Arguments = @(), [int]$TimeoutSec = 180, [hashtable]$Environment = @{})
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FilePath
    $psi.Arguments = (($Arguments | ForEach-Object { if ("$_" -eq '' -or "$_" -match '[\s"]') { '"' + ("$_" -replace '"', '\"') + '"' } else { "$_" } }) -join ' ')
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    foreach ($ek in $Environment.Keys) { $psi.EnvironmentVariables["$ek"] = "$($Environment[$ek])" }
    $p = [System.Diagnostics.Process]::Start($psi)
    $outTask = $p.StandardOutput.ReadToEndAsync()
    $errTask = $p.StandardError.ReadToEndAsync()
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while (-not $p.HasExited) {
        if ($sw.Elapsed.TotalSeconds -gt $TimeoutSec) {
            try { $p.Kill() } catch {}
            throw "Tempo limite excedido ($TimeoutSec s) executando '$([System.IO.Path]::GetFileName($FilePath)) $($Arguments -join ' ')'."
        }
        try { [System.Windows.Forms.Application]::DoEvents() } catch {}   # em job nao ha formulario: ignora
        Start-Sleep -Milliseconds 100
    }
    $p.WaitForExit()
    return [pscustomobject]@{ ExitCode = $p.ExitCode; Lines = @($outTask.Result -split "\r?\n" | Where-Object { $_ -ne '' }); ErrLines = @($errTask.Result -split "\r?\n" | Where-Object { $_ -ne '' }) }
}

function Get-ChocoOutdatedList {
    # Retorna objetos {Name, Current, Available} dos pacotes com versao nova disponivel.
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return @() }
    $list = New-Object System.Collections.Generic.List[object]
    try {
        $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('outdated', '-r', '--ignore-pinned') -TimeoutSec 240
        foreach ($line in $r.Lines) {
            $parts = "$line".Split('|')
            if ($parts.Count -ge 3 -and $parts[0] -and $parts[1] -match '^\d') {
                $list.Add([pscustomobject]@{ Name = $parts[0]; Current = $parts[1]; Available = $parts[2] })
            }
        }
    } catch { Update-Status "AVISO: falha ao consultar 'choco outdated': $($_.Exception.Message)" }
    return $list.ToArray()
}

function Get-ChocoInstalledMap {
    # Retorna hashtable pacote -> versao instalada (somente pacotes do Chocolatey).
    $map = @{}
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return $map }
    try {
        $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('list', '--local-only', '-r') -TimeoutSec 120
        foreach ($line in $r.Lines) {
            $p = "$line".Split('|')
            if ($p.Count -ge 2 -and $p[0]) { $map[$p[0].ToLower()] = $p[1] }
        }
    } catch { Update-Status "AVISO: falha ao listar pacotes do Chocolatey: $($_.Exception.Message)" }
    return $map
}

function Search-ChocoPackages {
    # Busca pacotes no repositorio do Chocolatey (usada no dialogo "Adicionar Software")
    param([string]$Term)
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { throw "Chocolatey não está instalado." }
    if ($Term -notmatch '^[\w\.\- ]{2,60}$') { throw "Termo de busca inválido." }
    $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('search', $Term, '-r', '--limit-output', '--page-size', '25') -TimeoutSec 60
    foreach ($line in $r.Lines) {
        $p = "$line".Split('|')
        if ($p.Count -ge 2 -and $p[0] -and $p[1] -match '^\d') { [pscustomobject]@{ Id = $p[0]; Version = $p[1] } }
    }
}

function Report-ChocoUpdates {
    Update-Status "--> Consultando novas versões no Chocolatey (pode levar alguns segundos)..."
    if (-not (Test-Path "$env:ProgramData\chocolatey\bin\choco.exe")) { throw "Chocolatey não está instalado." }
    $outdated = @(Get-ChocoOutdatedList)
    if ($outdated.Count -eq 0) {
        Update-Status "--> Todos os aplicativos gerenciados pelo Chocolatey estão atualizados."
        return
    }
    Update-Status "--> $($outdated.Count) aplicativo(s) com nova versão disponível:"
    foreach ($o in $outdated) { Update-Status "    - $($o.Name): $($o.Current) -> $($o.Available)" }
}

function Update-AllChocoApps {
    Ensure-ChocolateyIsInstalled | Out-Null
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    Update-Status "--> Executando: choco upgrade all (pode demorar)..."
    & $chocoExe upgrade all -y -r --ignore-pinned | ForEach-Object { if ($_) { Update-Status "    $_" } }
    # 0 = ok; 1641/3010 = ok com reinicializacao pendente
    if ($LASTEXITCODE -in @(1641, 3010)) { $script:rebootRequired = $true }
    elseif ($LASTEXITCODE -ne 0) { throw "choco upgrade all terminou com código $LASTEXITCODE." }
    Update-Status "--> Atualização de todos os aplicativos concluída."
}

function Set-ChocoScanResult($installedMap, $outdated) {
    # Aplica o resultado do 'choco list/outdated' na interface (thread da interface)
    $script:chocoInstalledMap = if ($installedMap) { $installedMap } else { @{} }
    $script:chocoOutdatedMap = @{}
    $outdated = @($outdated)
    $warn = Get-AZSemanticColor 'Warn'
    $chocoUpdatesListView.BeginUpdate()
    try {
        $chocoUpdatesListView.Items.Clear()
        $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
        $i = 1
        foreach ($o in $outdated) {
            $script:chocoOutdatedMap[$o.Name.ToLower()] = $o.Available
            $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
            [void]$item.SubItems.Add($o.Name); [void]$item.SubItems.Add($o.Current); [void]$item.SubItems.Add($o.Available)
            $item.ForeColor = $warn
            $item.Checked = $true
            $rows.Add($item)
            $i++
        }
        $chocoUpdatesListView.Items.AddRange($rows.ToArray())
    } finally { $chocoUpdatesListView.EndUpdate() }
    $chocoUpdatesListView.AutoResizeColumns(1)
    if ($outdated.Count -gt 0) {
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - $($outdated.Count) com nova versão"
        Update-Status "--> $($outdated.Count) aplicativo(s) com nova versão disponível (marcados para atualizar)."
        $updateAllChocoButton.Enabled = $true
    } else {
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - tudo atualizado"
        Update-Status "--> Todos os aplicativos gerenciados pelo Chocolatey estão atualizados."
    }
}

function Scan-OutdatedChocoApps {
    # Versao sincrona (usada por tarefas); botao e carregamento da aba usam a versao assincrona.
    $scanChocoButton.Enabled = $false
    $updateChocoButton.Enabled = $false
    $updateAllChocoButton.Enabled = $false
    Show-LoadingOverlay -Message "Verificando Atualizações Chocolatey..."
    try {
        $chocoUpdatesListView.Items.Clear()
        Run-Task "Verificar Desatualizados (Choco)" {
            if (-not (Test-Path "$env:ProgramData\chocolatey\bin\choco.exe")) {
                $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - Chocolatey não instalado"
                Update-Status "AVISO: Chocolatey não está instalado. Instale-o na aba 'Sistema e Manutenção'."
                return
            }
            Set-ChocoScanResult (Get-ChocoInstalledMap) @(Get-ChocoOutdatedList)
        }
    }
    catch { Update-Status "ERRO ao verificar atualizações do Chocolatey: $($_.Exception.Message)" }
    finally {
        Hide-LoadingOverlay
        $scanChocoButton.Enabled = $true
        $updateChocoButton.Enabled = ($chocoUpdatesListView.CheckedItems.Count -gt 0)
    }
}

# Consulta ao Chocolatey em runspace de fundo (AUTOSSUFICIENTE). Retorna um unico hashtable.
$script:chocoScanWork = {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return @{ Missing = $true } }
    $run = {
        param($exe, $argLine, $timeoutMs)
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $exe; $psi.Arguments = $argLine
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
        $p = [System.Diagnostics.Process]::Start($psi)
        $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($timeoutMs)) { try { $p.Kill() } catch {}; throw "Tempo limite excedido: choco $argLine" }
        $p.WaitForExit()
        @($o.Result -split "\r?\n" | Where-Object { $_ -ne '' })
    }
    $installed = @{}
    foreach ($line in (& $run $chocoExe 'list --local-only -r' 120000)) {
        $p = "$line".Split('|'); if ($p.Count -ge 2 -and $p[0]) { $installed[$p[0].ToLower()] = $p[1] }
    }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($line in (& $run $chocoExe 'outdated -r --ignore-pinned' 240000)) {
        $p = "$line".Split('|')
        if ($p.Count -ge 3 -and $p[0] -and $p[1] -match '^\d') { $out.Add([pscustomobject]@{ Name = $p[0]; Current = $p[1]; Available = $p[2] }) }
    }
    return @{ Missing = $false; Installed = $installed; Outdated = $out.ToArray() }
}

function Scan-OutdatedChocoAppsAsync {
    param([scriptblock]$OnDone, [scriptblock]$OnError)
    $scanChocoButton.Enabled = $false; $updateChocoButton.Enabled = $false; $updateAllChocoButton.Enabled = $false
    $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - verificando em segundo plano..."
    Update-Status "--> Consultando o Chocolatey em segundo plano (a janela continua livre)..."
    $script:chocoDoneCb = $OnDone; $script:chocoErrCb = $OnError
    Start-AZAsync -Work $script:chocoScanWork -OnDone {
        param($r)
        $scanChocoButton.Enabled = $true
        $res = if ($r -and $r.Count -gt 0) { $r[0] } else { $null }
        if (-not $res -or $res.Missing) {
            $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - Chocolatey não instalado"
            Update-Status "AVISO: Chocolatey não está instalado. Instale-o na aba 'Sistema e Manutenção'."
        } else {
            Set-ChocoScanResult $res.Installed $res.Outdated
            Set-AZCache 'choco' @{ Installed = $res.Installed; Outdated = @(@($res.Outdated) | ForEach-Object { @{ Name = "$($_.Name)"; Current = "$($_.Current)"; Available = "$($_.Available)" } }) }
        }
        $updateChocoButton.Enabled = ($chocoUpdatesListView.CheckedItems.Count -gt 0)
        if ($script:chocoDoneCb) { & $script:chocoDoneCb }
    } -OnError {
        param($m)
        $scanChocoButton.Enabled = $true
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - falha na consulta"
        Update-Status "ERRO ao consultar o Chocolatey: $m"
        if ($script:chocoErrCb) { & $script:chocoErrCb }
    }
}

# --- Funcoes de suporte (Sistema e Manutencao) ---
function Show-SystemSummary {
    $os   = Get-CimInstance Win32_OperatingSystem
    $cs   = Get-CimInstance Win32_ComputerSystem
    $bios = Get-CimInstance Win32_BIOS
    $up   = (Get-Date) - $os.LastBootUpTime
    Update-Status "--> Máquina: $($env:COMPUTERNAME) | Fabricante/Modelo: $($cs.Manufacturer) $($cs.Model) | Serial: $($bios.SerialNumber)"
    Update-Status "--> Windows: $($os.Caption) (build $($os.BuildNumber)) | Usuário: $($env:USERNAME)"
    Update-Status "--> RAM: $([math]::Round($cs.TotalPhysicalMemory/1GB,1)) GB | Uptime: $([int]$up.TotalDays)d $($up.Hours)h $($up.Minutes)m"
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
        Update-Status "--> Disco $($_.DeviceID) livre $([math]::Round($_.FreeSpace/1GB,1)) GB de $([math]::Round($_.Size/1GB,1)) GB"
    }
    if ($up.TotalDays -ge 14) { Update-Status "AVISO: a máquina esta ligada há mais de 14 dias; recomenda-se reiniciar." }
}

function Export-SoftwareInventory {
    $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*")
    $apps = Get-ItemProperty -Path $paths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and $_.SystemComponent -ne 1 } |
        Select-Object @{n='Nome';e={$_.DisplayName}}, @{n='Versão';e={$_.DisplayVersion}}, @{n='Fabricante';e={$_.Publisher}} |
        Sort-Object Nome -Unique
    $desktop = [Environment]::GetFolderPath('Desktop')
    $file = Join-Path $desktop ("Inventário-Softwares-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd'))
    $apps | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "--> Inventário com $(@($apps).Count) aplicativos salvo em: $file"
}

function Clear-PrintQueue {
    if (-not (Confirm-Action "Isso vai parar o serviço de impressão e APAGAR todos os documentos na fila de impressão. Deseja continuar?")) { return "CANCELADO" }
    Stop-Service -Name Spooler -Force -ErrorAction Stop
    $spool = Join-Path $env:windir "System32\spool\PRINTERS"
    Get-ChildItem -LiteralPath $spool -File -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Start-Service -Name Spooler -ErrorAction Stop
    Update-Status "--> Fila de impressão limpa e serviço Spooler reiniciado."
}

function Reset-StoreCache {
    Update-Status "--> Limpando cache da Microsoft Store (wsreset)..."
    Start-Process -FilePath "wsreset.exe" -WindowStyle Hidden -Wait
    Start-Sleep -Seconds 3
    Get-Process -Name "WinStore.App" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Update-Status "--> Cache da Microsoft Store redefinido."
}

function Update-RegisteredAppsList {
    # Versao sincrona (usada por botoes/tarefas); o carregamento da aba usa a versao assincrona.
    $data = @(& $script:installedAppsWork)
    Set-InstalledAppsData $data
}

# Coleta (registro + Microsoft Store). AUTOSSUFICIENTE: tambem roda em runspace de fundo.
# Desempenho: o manifesto de cada app da Store e lido direto do AppxManifest.xml (XmlReader) em vez de
# Get-AppxPackageManifest (cmdlet, ~50-100 ms por pacote).
$script:installedAppsWork = {
    $apps = @{}
    $list = New-Object System.Collections.Generic.List[object]
    $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
    foreach ($p in $paths) {
        Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
            $key = $_; $name = $key.GetValue("DisplayName"); $uninstallString = $key.GetValue("UninstallString")
            if ((-not [string]::IsNullOrWhiteSpace($name)) -and (-not [string]::IsNullOrWhiteSpace($uninstallString)) -and ($key.GetValue("SystemComponent") -ne 1)) {
                if (-not $apps.ContainsKey($name)) {
                    $apps[$name] = $true
                    $list.Add([pscustomobject]@{ Name = $name; Version = $key.GetValue("DisplayVersion"); Publisher = $key.GetValue("Publisher"); UninstallString = $uninstallString; Origin = "Windows" })
                }
            }
        }
    }
    try {
        Get-AppxPackage -PackageTypeFilter Main -ErrorAction SilentlyContinue | Where-Object { $_.SignatureKind -ne "System" -and -not $_.IsFramework -and -not $_.NonRemovable } | ForEach-Object {
            $app = $_
            $displayName = $null
            try {
                $mf = Join-Path $app.InstallLocation 'AppxManifest.xml'
                if ($app.InstallLocation -and (Test-Path -LiteralPath $mf)) {
                    $xr = [System.Xml.XmlReader]::Create($mf)
                    try { while ($xr.Read()) { if ($xr.NodeType -eq [System.Xml.XmlNodeType]::Element -and $xr.LocalName -eq 'DisplayName') { $displayName = $xr.ReadElementContentAsString(); break } } }
                    finally { $xr.Close() }
                }
            } catch { $displayName = $null }
            if ([string]::IsNullOrWhiteSpace($displayName) -or $displayName -like 'ms-resource:*') { $displayName = $app.Name }
            if ((-not [string]::IsNullOrWhiteSpace($displayName)) -and (-not $apps.ContainsKey($displayName))) {
                $apps[$displayName] = $true
                $list.Add([pscustomobject]@{ Name = $displayName; Version = "$($app.Version)"; Publisher = $app.Publisher; UninstallString = "winget uninstall $($app.PackageFamilyName)"; Origin = "Microsoft Store" })
            }
        }
    } catch { }
    $list.ToArray()
}

function Set-InstalledAppsData($data) {
    # Aplica o resultado da coleta: cache de nomes + ListView (thread da interface)
    $script:cachedInstalledApps = [ordered]@{}
    foreach ($a in @($data)) { if ($a -and $a.Name -and -not $script:cachedInstalledApps.Contains($a.Name)) { $script:cachedInstalledApps[$a.Name] = $a } }
    $sortedApps = @($script:cachedInstalledApps.Values | Sort-Object Name)
    $regUpdatesListView.BeginUpdate()
    try {
        $regUpdatesListView.Items.Clear()
        $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
        $i = 1
        foreach ($app in $sortedApps) {
            $item = New-Object System.Windows.Forms.ListViewItem($app.Origin)
            [void]$item.SubItems.Add($i.ToString()); [void]$item.SubItems.Add($app.Name)
            [void]$item.SubItems.Add($(if ($app.Version) { "$($app.Version)" } else { "N/D" }))
            [void]$item.SubItems.Add($(if ($app.Publisher) { "$($app.Publisher)" } else { "N/D" }))
            $item.Tag = $app.UninstallString
            $rows.Add($item)
            $i++
        }
        $regUpdatesListView.Items.AddRange($rows.ToArray())   # uma unica insercao em lote
    } finally { $regUpdatesListView.EndUpdate() }
    $regUpdatesListView.AutoResizeColumns(1)
}

function Update-RegisteredAppsListAsync {
    param([scriptblock]$OnDone, [scriptblock]$OnError)
    Update-Status "... Lendo aplicativos instalados em segundo plano (Registro e Microsoft Store)..."
    $script:installedAppsDoneCb = $OnDone
    Start-AZAsync -Work $script:installedAppsWork -OnDone {
        param($r)
        Set-InstalledAppsData @($r)
        Set-AZCache 'installedApps' @($script:cachedInstalledApps.Values | ForEach-Object { @{ Name = $_.Name; Version = "$($_.Version)"; Publisher = "$($_.Publisher)"; UninstallString = "$($_.UninstallString)"; Origin = "$($_.Origin)" } })
        Update-Status "... Aplicativos instalados carregados: $($script:cachedInstalledApps.Count)."
        if ($script:installedAppsDoneCb) { & $script:installedAppsDoneCb }
    } -OnError {
        param($m)
        Update-Status "AVISO: não foi possível listar os aplicativos instalados: $m"
        if ($script:installedAppsErrCb) { & $script:installedAppsErrCb }
    }
    $script:installedAppsErrCb = $OnError
}

function Update-SelectedChocoApps {
    $scanChocoButton.Enabled = $false
    $updateChocoButton.Enabled = $false
    $selectedItems = $chocoUpdatesListView.CheckedItems
    if ($selectedItems.Count -eq 0) {
        Update-Status "Nenhum aplicativo selecionado para atualizar."
        $scanChocoButton.Enabled = $true
        return
    }
    try {
        Ensure-ChocolateyIsInstalled | Out-Null
    } catch {
        Update-Status "ERRO: Chocolatey não está instalado ou falhou ao instalar. A atualização foi cancelada."
        $scanChocoButton.Enabled = $true
        $updateChocoButton.Enabled = $true
        return
    }
    $chocoExePath = "'$env:ProgramData\chocolatey\bin\choco.exe'"
$customTasksToRun = [System.Collections.ArrayList]::new()
$selectedItems | ForEach-Object {
    $appName = $_.SubItems[1].Text
    $actionBlock = [scriptblock]::Create("& $chocoExePath upgrade $appName -y -r")
    # --- CORRECAO APLICADA AQUI ---
    $customTasksToRun.Add(@{ Name = "Atualizando $appName (Choco)"; Definition = $actionBlock }) | Out-Null
}
    Start-Execution -CustomTasks $customTasksToRun
}
function Scan-RegistryApps {
    # Em segundo plano (antes rodava na thread da janela e a congelava por alguns segundos)
    $scanRegButton.Enabled = $false; $searchForUpdateButton.Enabled = $false; $uninstallRegButton.Enabled = $false
    $script:regScanEnable = { $scanRegButton.Enabled = $true; $searchForUpdateButton.Enabled = ($regUpdatesListView.SelectedItems.Count -gt 0); $uninstallRegButton.Enabled = ($regUpdatesListView.CheckedItems.Count -gt 0) }
    Update-RegisteredAppsListAsync -OnDone { & $script:regScanEnable; Populate-AppsTreeView } -OnError { & $script:regScanEnable }
}

function Uninstall-SelectedApps { 
    $uninstallRegButton.Enabled = $false
    $toUninstall = $regUpdatesListView.CheckedItems
    if ($toUninstall.Count -eq 0) { $uninstallRegButton.Enabled = $true; return }
    if (-not (Confirm-Action "Desinstalar $($toUninstall.Count) app(s)?")) { $uninstallRegButton.Enabled = $true; return }

    # Pausa o timer (Correto)
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)   # o tick ja zera o relogio enquanto ha execucao ativa; parar o timer aqui o deixava morto para sempre

    # --- INICIO DA CORRECAO ---
    
    # 1. Criar lista de tarefas para o Start-Execution
    $customTasksToRun = [System.Collections.ArrayList]::new()

    foreach ($item in $toUninstall) { 
        $appName = $item.SubItems[2].Text
        $unStr = $item.Tag

        # 2. Criar o scriptblock para cada desinstalacao.
        
		$actionBlock = [scriptblock]::Create(@"
            if ([string]::IsNullOrWhiteSpace('$unStr')) { throw "String de desinstalacao nao encontrada." }

            `$cmd = ""; `$args = "";
            `$uninstallString = '$unStr'.Trim('"')

            if (`$uninstallString -match '^(?i)choco uninstall') {
                `$cmd = "`$env:ProgramData\chocolatey\bin\choco.exe"
                `$packageName = `$uninstallString.Split(' ')[-1]
                `$args = "uninstall `$packageName -y"
                
                Update-Status "... Executando (Choco): `"`$cmd`" `$args"
                Start-Process -FilePath `$cmd -ArgumentList `$args -Wait -WindowStyle Hidden -ErrorAction Stop

            } 
            elseif (`$uninstallString -match '^(?i)winget uninstall') {
                `$cmd = "winget.exe"
                `$args = `$uninstallString.Replace('winget ', '') + ' --silent --disable-interactivity --accept-source-agreements'

                Update-Status "... Executando (Winget): `"`$cmd`" `$args"
                Start-Process -FilePath `$cmd -ArgumentList `$args -Wait -WindowStyle Hidden -ErrorAction Stop
            }
            else {
                if (`$uninstallString -match '^(?i)MsiExec.exe') {
                    `$cmd = "msiexec.exe"
                    `$args = `$uninstallString.Substring(11).Trim()
                } 
                elseif (`$uninstallString -match '^"([^"]+\.exe)"') {
                    `$cmd = `$matches[1]
                    `$args = `$uninstallString.Substring(`$matches[0].Length).Trim()
                }
                elseif (`$uninstallString -match '^([^"]+\.exe)') {
                    `$cmd = `$matches[1]
                    `$args = `$uninstallString.Substring(`$cmd.Length).Trim()
                }
                else {
                    throw "Nao foi possivel interpretar a string de desinstalacao: `$uninstallString"
                }
                
                `$silentArgs = ""
                if (`$cmd -match 'msiexec' -and `$args -notmatch '(/qn|/quiet)') {
                    `$args = `$args.Replace("/I", "/X").Trim()
                    `$silentArgs = "/qn /norestart"
                } elseif (`$cmd -notmatch 'msiexec' -and `$args -notmatch '(/S|/silent|/quiet)') {
                    `$silentArgs = "/S"
                }
                
                `$finalArgs = "`$args `$silentArgs".Trim()
                Update-Status "... Executando: `"`$cmd`" `$finalArgs"
                Start-Process -FilePath `$cmd -ArgumentList `$finalArgs -Wait -ErrorAction Stop
            }
"@) # Fim do scriptblock

        # 3. Adicionar a tarefa a lista
        $customTasksToRun.Add(@{ Name = "Desinstalar $appName"; Definition = $actionBlock }) | Out-Null
    }

    # 4. Chamar o Start-Execution, que cuidara do job em segundo plano,
   Start-Execution -CustomTasks $customTasksToRun
}
function Refresh-AppLists {
    Update-Status "Execução finalizada. Atualizando listas de aplicativos..."
    Run-Task "Atualizando lista de apps desatualizados (Choco)" { Scan-OutdatedChocoApps }
    Run-Task "Atualizando lista de todos os apps (Registro)" { Scan-RegistryApps }
    Run-Task "Atualizando status na arvore de softwares" { Populate-AppsTreeView }
    Update-Status "Listas de aplicativos atualizadas."
}

# Descricoes (pt-BR) dos Recursos Opcionais do Windows: nome exato primeiro, depois padroes (IIS-*, WCF-*...)
$script:azFeatureInfoExact = @{
    'Microsoft-Windows-Subsystem-Linux' = 'WSL: roda distribuições Linux (Ubuntu, Debian...) direto no Windows, sem máquina virtual completa.'
    'VirtualMachinePlatform' = 'Plataforma de máquina virtual: necessária para o WSL 2, o Windows Sandbox e o Android/WSA.'
    'HypervisorPlatform' = 'Permite que programas de terceiros (VirtualBox, VMware, emulador Android) usem a virtualização do Windows.'
    'Microsoft-Hyper-V-All' = 'Hyper-V completo: cria e executa máquinas virtuais (ferramentas de gerência + serviços).'
    'Microsoft-Hyper-V' = 'Serviços e plataforma do Hyper-V para executar máquinas virtuais.'
    'Microsoft-Hyper-V-Tools-All' = 'Ferramentas de gerência do Hyper-V (Gerenciador do Hyper-V e módulo PowerShell).'
    'Microsoft-Hyper-V-Management-Clients' = 'Console Gerenciador do Hyper-V para administrar máquinas virtuais.'
    'Microsoft-Hyper-V-Management-PowerShell' = 'Módulo PowerShell do Hyper-V (cmdlets para automatizar VMs).'
    'Microsoft-Hyper-V-Hypervisor' = 'O hipervisor do Hyper-V (camada que isola e executa as máquinas virtuais).'
    'Microsoft-Hyper-V-Services' = 'Serviços do Hyper-V (gerência de VMs e integração com o host).'
    'Containers-DisposableClientVM' = 'Windows Sandbox: ambiente descartável e isolado para testar programas suspeitos sem risco ao PC.'
    'Containers' = 'Suporte a contêineres do Windows (Docker).'
    'NetFx3' = '.NET Framework 3.5 (inclui 2.0 e 3.0): exigido por programas antigos.'
    'NetFx4-AdvSrvs' = '.NET Framework 4.x avançado (serviços ASP.NET e WCF).'
    'NetFx4Extended-ASPNET45' = 'Extensões do ASP.NET 4.x para sites e serviços web.'
    'TelnetClient' = 'Cliente Telnet (linha de comando) para testar portas e acessar equipamentos antigos. Inseguro: sem criptografia.'
    'TFTP' = 'Cliente TFTP: transfere arquivos para roteadores/equipamentos de rede (sem autenticação).'
    'SimpleTCP' = 'Serviços TCP/IP simples (echo, chargen, daytime); só para testes de rede. Mantenha desligado.'
    'SMB1Protocol' = 'SMB 1.0/CIFS: protocolo antigo de compartilhamento de arquivos. INSEGURO (usado por ransomware); mantenha desligado.'
    'SMB1Protocol-Client' = 'Cliente SMB 1.0: acessa servidores/NAS muito antigos. Inseguro; mantenha desligado.'
    'SMB1Protocol-Server' = 'Servidor SMB 1.0: compartilha arquivos pelo protocolo antigo. Inseguro; mantenha desligado.'
    'SMB1Protocol-Deprecation' = 'Aviso de descontinuação do SMB 1.0 (componente de apoio).'
    'SmbDirect' = 'SMB Direct: transferência de arquivos de alto desempenho via RDMA (servidores).'
    'MicrosoftWindowsPowerShellV2' = 'PowerShell 2.0 (legado). Sem recursos de segurança modernos; invasores o usam para fugir de proteção. Desligue se não precisar.'
    'MicrosoftWindowsPowerShellV2Root' = 'PowerShell 2.0 (legado). Desligue se nenhum sistema antigo depender dele.'
    'MediaPlayback' = 'Recursos de mídia: Windows Media Player e reprodução de áudio/vídeo.'
    'WindowsMediaPlayer' = 'Windows Media Player (player clássico de áudio e vídeo).'
    'Client-ProjFS' = 'Windows Projected File System: usado por ferramentas como o VFS for Git para projetar arquivos sob demanda.'
    'Client-DeviceLockdown' = 'Bloqueio de dispositivo (Assigned Access / quiosque): restringe o PC a poucos apps.'
    'Client-EmbeddedShellLauncher' = 'Shell Launcher: troca o Explorer por outro aplicativo como interface (quiosques).'
    'Client-KeyboardFilter' = 'Filtro de teclado: bloqueia combinações como Ctrl+Alt+Del em quiosques.'
    'Client-UnifiedWriteFilter' = 'Unified Write Filter: protege o disco contra gravações (volta ao estado original ao reiniciar).'
    'DirectPlay' = 'DirectPlay: componente antigo de jogos multiplayer; só para jogos muito velhos.'
    'LegacyComponents' = 'Componentes legados (ex.: DirectPlay) para programas e jogos antigos.'
    'Printing-PrintToPDFServices-Features' = 'Microsoft Print to PDF: impressora virtual que salva documentos em PDF.'
    'Printing-XPSServices-Features' = 'Microsoft XPS Document Writer: impressora virtual que salva em XPS.'
    'Printing-Foundation-Features' = 'Base dos serviços de impressão (fila de impressão, impressão de rede).'
    'Printing-Foundation-InternetPrinting-Client' = 'Impressão pela Internet (IPP): imprime em impressoras via URL/HTTP.'
    'Printing-Foundation-LPDPrintService' = 'Serviço de impressão LPD (compartilha impressoras com sistemas Unix/Linux antigos).'
    'Printing-Foundation-LPRPortMonitor' = 'Monitor de porta LPR: imprime em servidores de impressão Unix/Linux.'
    'WorkFolders-Client' = 'Pastas de Trabalho: sincroniza arquivos corporativos com o servidor da empresa.'
    'SearchEngine-Client-Package' = 'Pesquisa do Windows (indexador de arquivos e e-mails).'
    'Internet-Explorer-Optional-amd64' = 'Internet Explorer 11 (descontinuado); só para sites internos legados.'
    'MSRDC-Infrastructure' = 'Compressão Diferencial Remota (RDC): transfere só as partes alteradas dos arquivos.'
    'Microsoft-RemoteDifferentialCompression' = 'Compressão Diferencial Remota (RDC) para sincronização eficiente.'
    'Windows-Identity-Foundation' = 'Windows Identity Foundation: autenticação baseada em declarações para aplicativos .NET antigos.'
    'DataCenterBridging' = 'Data Center Bridging: priorização de tráfego de rede em servidores/armazenamento.'
    'HostGuardian' = 'Serviço Host Guardian Hyper-V: máquinas virtuais protegidas (Shielded VMs).'
    'Windows-Defender-ApplicationGuard' = 'Application Guard: abre sites não confiáveis do Edge em um contêiner isolado.'
    'Windows-Defender-Default-Definitions' = 'Definições padrão do Microsoft Defender (assinaturas iniciais de vírus).'
    'AppServerClient' = 'Cliente do servidor de aplicativos (suporte a aplicativos .NET distribuídos).'
    'NFS-Administration' = 'Ferramentas de administração do NFS (compartilhamento de arquivos Unix/Linux).'
    'ServicesForNFS-ClientOnly' = 'Serviços para NFS: acessa pastas compartilhadas por servidores Unix/Linux.'
    'ClientForNFS-Infrastructure' = 'Cliente para NFS: monta pastas de servidores Unix/Linux.'
    'TIFFIFilter' = 'Filtro de indexação TIFF: pesquisa texto dentro de imagens TIFF (OCR).'
    'MultiPoint-Connector' = 'Conector do Windows MultiPoint (vários usuários no mesmo PC, uso educacional).'
    'Recall' = 'Recall: histórico de capturas de tela pesquisável por IA (Copilot+ PCs). Questões de privacidade.'
    'IIS-WebServerRole' = 'Servidor Web (IIS): hospeda sites e aplicações ASP.NET neste computador.'
    'IIS-WebServer' = 'Serviços principais do servidor web IIS (HTTP).'
    'IIS-ManagementConsole' = 'Console de gerência do IIS (Gerenciador do IIS).'
    'IIS-FTPServer' = 'Servidor FTP do IIS: recebe e envia arquivos por FTP.'
    'IIS-FTPSvc' = 'Serviço FTP do IIS.'
    'IIS-FTPExtensibility' = 'Extensibilidade do servidor FTP do IIS.'
    'WAS-WindowsActivationService' = 'Serviço de Ativação do Windows (WAS): inicia aplicações sob demanda para o IIS/WCF.'
    'WAS-ProcessModel' = 'Modelo de processo do WAS (pools de aplicativos).'
    'WAS-NetFxEnvironment' = 'Ambiente .NET do WAS.'
    'WAS-ConfigurationAPI' = 'API de configuração do WAS.'
    'WCF-HTTP-Activation' = 'WCF: ativação de serviços por HTTP (.NET 3.5).'
    'WCF-HTTP-Activation45' = 'WCF: ativação de serviços por HTTP (.NET 4.x).'
    'WCF-TCP-Activation45' = 'WCF: ativação de serviços por TCP (.NET 4.x).'
    'WCF-Pipe-Activation45' = 'WCF: ativação de serviços por pipes nomeados (.NET 4.x).'
    'WCF-MSMQ-Activation45' = 'WCF: ativação de serviços por fila MSMQ (.NET 4.x).'
    'WCF-TCP-PortSharing45' = 'WCF: compartilhamento de porta TCP entre serviços.'
    'WCF-Services45' = 'Serviços WCF (Windows Communication Foundation) do .NET 4.x.'
    'WCF-Services' = 'Serviços WCF (Windows Communication Foundation).'
    'MSMQ-Container' = 'MSMQ: fila de mensagens para aplicações corporativas (pacote completo).'
    'MSMQ-Server' = 'Servidor MSMQ: guarda e entrega mensagens entre aplicações.'
    'MSMQ-Multicast' = 'Suporte a multicast do MSMQ.'
    'MSMQ-HTTP' = 'Suporte a HTTP do MSMQ.'
    'MSMQ-ADIntegration' = 'Integração do MSMQ com o Active Directory.'
    'MSMQ-Triggers' = 'Gatilhos do MSMQ: executa ações ao chegar mensagens.'
    'MSMQ-DCOMProxy' = 'Proxy DCOM do MSMQ.'
    'MSMQ-RoutingServer' = 'Servidor de roteamento do MSMQ.'
    'Microsoft-Windows-NetFx3-OC-Package' = '.NET Framework 3.5 (pacote opcional).'
    'Microsoft-Windows-NetFx4-US-OC-Package' = '.NET Framework 4.x (pacote opcional).'
    'Microsoft-Windows-Client-EmbeddedExp-Package' = 'Experiência embarcada do Windows (recursos para dispositivos dedicados).'
    'Microsoft-Windows-Printing-PrintToPDFServices-Package' = 'Microsoft Print to PDF (pacote).'
    'Microsoft-Windows-MediaFeaturePack' = 'Media Feature Pack: codecs e Media Player (edições N do Windows).'
}
$script:azFeatureInfoPatterns = @(
    ,@('^IIS-.*(Security|Auth|Filter|Restrict|IPSecurity)', 'Segurança do IIS: autenticação, filtros e restrições de acesso do servidor web.')
    ,@('^IIS-.*(Compress|Perf|Cach)', 'Desempenho do IIS: compressão e cache de conteúdo web.')
    ,@('^IIS-.*(ASP|Net|ISAPI|CGI|WebSockets|ServerSideInclude)', 'Suporte do IIS a tecnologias de aplicação (ASP, ASP.NET, CGI, ISAPI, WebSockets).')
    ,@('^IIS-.*(Log|Monitor|Tracing|Request)', 'Registro e monitoramento de requisições do IIS.')
    ,@('^IIS-', 'Componente do servidor web IIS (parte da hospedagem de sites no Windows).')
    ,@('^WCF-', 'Componente do WCF (Windows Communication Foundation) para serviços .NET.')
    ,@('^MSMQ-', 'Componente do MSMQ (fila de mensagens para aplicações corporativas).')
    ,@('^WAS-', 'Componente do Serviço de Ativação do Windows (usado pelo IIS/WCF).')
    ,@('^Microsoft-Hyper-V', 'Componente do Hyper-V (virtualização de máquinas).')
    ,@('^Printing-', 'Componente de impressão do Windows.')
    ,@('^SMB1', 'Componente do protocolo SMB 1.0 (antigo e inseguro).')
    ,@('^NFS|NFS-', 'Componente de compartilhamento NFS (Unix/Linux).')
    ,@('^Client-', 'Recurso do Windows para dispositivos dedicados/quiosque.')
    ,@('^Microsoft-Windows-.*Package$', 'Pacote opcional do Windows (componente de apoio).')
)
function Get-AZFeatureInfo([string]$Name) {
    if ($script:azFeatureInfoExact.ContainsKey($Name)) { return $script:azFeatureInfoExact[$Name] }
    foreach ($p in $script:azFeatureInfoPatterns) { if ($Name -match $p[0]) { return $p[1] } }
    return 'Recurso opcional do Windows (sem descrição cadastrada). Pesquise o nome técnico antes de alterar.'
}

function New-AZFeatureItem($feature) {
    $item = New-Object System.Windows.Forms.ListViewItem($feature.FeatureName)
    [void]$item.SubItems.Add($feature.State)
    [void]$item.SubItems.Add((Get-AZFeatureInfo $feature.FeatureName))
    $item.Tag = $feature.FeatureName
    $item.ForeColor = if ($feature.State -eq 'Enabled') { Get-AZSemanticColor 'Ok' } else { Get-AZSemanticColor 'Bad' }
    return $item
}

function Check-WindowsFeaturesStatus {
    # --- ETAPA 0: Preparar a UI ---
    $analyzeButton = $null
    foreach($control in $featuresMainPanelGroup.Controls) {
        if ($control -is [System.Windows.Forms.Panel]) {
            foreach($button in $control.Controls) {
                if ($button.Text -eq "Analisar Recursos") { $analyzeButton = $button; break }
            }
        }
        if ($analyzeButton) { break }
    }
    if ($analyzeButton) { $analyzeButton.Enabled = $false }

    $windowsFeaturesListView.Items.Clear()
    $loadingItem = New-Object System.Windows.Forms.ListViewItem("Analisando, por favor aguarde...")
    $loadingItem.ForeColor = (Get-AZSemanticColor 'Info')
    $windowsFeaturesListView.Items.Add($loadingItem)
    Update-Status "Iniciando análise dos Recursos do Windows em segundo plano (pode levar de 20 s a 1 min; a janela continua livre)..."
    $script:featuresAnalyzeButton = $analyzeButton
    $form.Cursor = [System.Windows.Forms.Cursors]::AppStarting

    Start-AZAsync -Work {
        Get-WindowsOptionalFeature -Online -ErrorAction Stop | ForEach-Object { @{ FeatureName = "$($_.FeatureName)"; State = "$($_.State)" } }
    } -OnDone {
        param($r)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        if ($script:featuresAnalyzeButton) { $script:featuresAnalyzeButton.Enabled = $true }
        $results = @($r | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ FeatureName = "$($_.FeatureName)"; State = "$($_.State)" } })
        $windowsFeaturesListView.BeginUpdate()
        try {
            $windowsFeaturesListView.Items.Clear()
            if ($results.Count -gt 0) {
                $script:cachedWindowsFeatures = $results
                $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
                foreach ($feature in $results) { $rows.Add((New-AZFeatureItem $feature)) }

                $windowsFeaturesListView.Items.AddRange($rows.ToArray())
                Update-Status "Lista de Recursos do Windows carregada: $($results.Count) recursos."
            } else { Update-Status "AVISO: Nenhum recurso opcional foi encontrado após a análise." }
        } finally { $windowsFeaturesListView.EndUpdate() }
        $windowsFeaturesListView.AutoResizeColumns(1); $windowsFeaturesListView.Columns[2].Width = [math]::Max($windowsFeaturesListView.Columns[2].Width, 520)
    } -OnError {
        param($m)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        if ($script:featuresAnalyzeButton) { $script:featuresAnalyzeButton.Enabled = $true }
        Update-Status "ERRO CRÍTICO ao analisar Recursos do Windows: $m"
        $windowsFeaturesListView.Items.Clear()
        $errorItem = New-Object System.Windows.Forms.ListViewItem("Falha ao carregar recursos. Verifique o log.")
        $errorItem.ForeColor = (Get-AZSemanticColor 'Bad')
        [void]$windowsFeaturesListView.Items.Add($errorItem)
    }
}
function Analyze-Bloatware {
    $panel = $bloatwarePanel
    $panel.AnalyzeButton.Enabled = $false
    $panel.CleanButton.Enabled = $false
    $panel.Control.Items.Clear()
    
    Run-Task "Verificar Apps Nativos (Local)" {
       
        $all = $script:config.BloatwareApps
        $panel.Control.BeginUpdate()
        $i = 1
        foreach ($e in $all.GetEnumerator()) {
            $tech = $e.Name
            $friendly = $e.Value.FriendlyName
            $wid = $e.Value.WingetId
            
            # Verificacao nativa rapida (sem internet/winget)
            $app = Get-AppxPackage -AllUsers -Name $tech -EA SilentlyContinue | Select -First 1
            
            $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
            $item.SubItems.Add($friendly) | Out-Null
            
            if ($app) {
                # Se o app existe, marcamos como instalado e pronto para remover
                $item.SubItems.Add("Instalado") | Out-Null
                $item.ForeColor = (Get-AZSemanticColor 'Ok')
                $item.Tag = @{ A = "Remove"; P = $app.PackageFullName }
            } else {
                $item.SubItems.Add("Não Encontrado") | Out-Null
                $item.ForeColor = (Get-AZSemanticColor 'Muted')
                
                # Se tiver ID do Winget, preparamos para instalar, mas o Winget so sera validado
                # se o usuario clicar em "Aplicar Acoes".
                if (-not [string]::IsNullOrWhiteSpace($wid)) {
                    $item.Tag = @{ A = "Install"; W = $wid }
                } else {
                    $item.Tag = @{ A = "None" }
                }
            }
            $panel.Control.Items.Add($item) | Out-Null
            $i++
        }
        $panel.Control.EndUpdate()
        $panel.Control.AutoResizeColumns(1)
        $panel.CleanButton.Enabled = $true
    }
    
    $panel.AnalyzeButton.Enabled = $true
}

function Apply-BloatwareActions {
    $panel = $bloatwarePanel
    $panel.CleanButton.Enabled = $false
    $items = $panel.Control.CheckedItems
    
    if ($items.Count -eq 0) {
        $panel.AnalyzeButton.Enabled = $true
        return
    }
    
    if (-not (Confirm-Action "Aplicar ações em $($items.Count) apps?")) {
        $panel.AnalyzeButton.Enabled = $true
        $panel.CleanButton.Enabled = $true
        return
    }
    
    Run-Task "Aplicar Ações nos Apps Nativos" {
	# --- INICIO DA VALIDACAO DE DEPENDENCIA ---
        # Garante que o winget esta disponivel antes de tentar usa-lo
        $wingetAvailable = $false
        try {
            $wingetAvailable = Ensure-WingetIsInstalled
        } catch {
             # Se a instalacao falhar, apenas registra o erro mas nao para o Run-Task
             # Isso permite que a funcao 'Remove' (que nao usa winget) ainda funcione.
            Update-Status "ERRO: Falha ao instalar o Winget. Ações de 'Install' ou 'Upgrade' podem falhar. Erro: $($_.Exception.Message)"
        }
		
        foreach ($item in $items) {
            $info = $item.Tag
            $name = $item.SubItems[1].Text
            $action = $info.A
            try {
                switch ($action) {
                    "Remove" {
                        Remove-AppxPackage -Package $info.P -AllUsers -EA Stop
                    }
                    "Install" {
                        $args = "install --id $($info.W) -e --silent --force --disable-interactivity --accept-package-agreements --accept-source-agreements"
                        Start-Process winget.exe -ArgumentList $args -Wait -PassThru -WindowStyle Hidden
                    }
                    "Upgrade" {
                        $args = "upgrade --id $($info.W) -e --silent --force --disable-interactivity --accept-package-agreements --accept-source-agreements --include-unknown"
                        Start-Process winget.exe -ArgumentList $args -Wait -PassThru -WindowStyle Hidden
                    }
                }
            } catch {}
            Start-Sleep -Seconds 2
        }
    }
    
    Analyze-Bloatware
    $panel.AnalyzeButton.Enabled = $true
}

# As tres operacoes de registro (analisar / backup / limpar) rodam em SEGUNDO PLANO (outro runspace):
# a janela continua livre para navegar e executar outras coisas enquanto elas trabalham.
$script:regBusy = $false
$script:regQueue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
$script:regQueueTimer = New-Object System.Windows.Forms.Timer; $script:regQueueTimer.Interval = 300
$script:regQueueTimer.Add_Tick({ $m = $null; while ($script:regQueue.TryDequeue([ref]$m)) { Update-Status $m } })

function Set-AZRegBusy([bool]$Busy) {
    $script:regBusy = $Busy
    if ($Busy) { $script:regQueueTimer.Start() }
    else { $script:regQueueTimer.Stop(); $m = $null; while ($script:regQueue.TryDequeue([ref]$m)) { Update-Status $m } }
}

$script:regAnalyzeWork = {
    function Update-Status($m) { }
    $res = [System.Collections.Generic.List[object]]::new()
    $protectedCount = 0
            # --- 1. Desinstaladores Orfaos ---
            $uninst = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
                "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
            )
            foreach ($p in $uninst) {
                Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                    $loc = $_.GetValue("InstallLocation")
                    if ($loc -and -not (Test-Path -LiteralPath $loc -ErrorAction SilentlyContinue)) {
                        $res.Add(@{
                            Type        = "Desinstalador Órfão"
                            Path        = $_.PSPath
                            DisplayPath = $_.Name
                            Location    = "Pasta: $loc"
                            Tag         = $_.PSPath
                        })
                    }
                }
            }

            # --- 2. Inicializacao Invalida ---
            $run = @(
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
            )
            foreach ($p in $run) {
                $key = Get-Item -Path $p -ErrorAction SilentlyContinue
                if ($key) {
                    foreach ($val in $key.GetValueNames()) {
                        $cmd = $key.GetValue($val)
                        if ($cmd -is [string]) {
                            $cmdStr   = $cmd.Trim()
                            $exePath  = $null
                            if ($cmdStr.StartsWith('"')) {
                                $endQuote = $cmdStr.IndexOf('"',1)
                                $exePath  = if ($endQuote -gt 0) { $cmdStr.Substring(1,$endQuote-1) } else { $cmdStr.Trim('"') }
                            } elseif ($cmdStr -match '\.exe') {
                                $exeIndex = $cmdStr.ToLower().IndexOf('.exe')
                                $exePath  = $cmdStr.Substring(0,$exeIndex+4)
                            } else {
                                $firstSpace = $cmdStr.IndexOf(' ')
                                $exePath = if ($firstSpace -gt 0) { $cmdStr.Substring(0,$firstSpace) } else { $cmdStr }
                            }
                            
                            $pathIsValid = $true
                            if (-not [string]::IsNullOrWhiteSpace($exePath)) {
                                if ($exePath -like "*\*") {
                                    $pathIsValid = Test-Path -LiteralPath $exePath -ErrorAction SilentlyContinue
                                }
                            }

                            if (-not $pathIsValid) {
                                $res.Add(@{
                                    Type        = "Inicialização Inválida"
                                    Path        = $key.PSPath
                                    DisplayPath = $key.Name
                                    Location    = "Valor: $val"
                                    Tag         = @{ Path = $key.PSPath; ValueName = $val }
                                })
                            }
                        }
                    }
                }
            }

            # --- 3. Referencias de Instaladores (Installer\Folders) ---
            $installerFoldersPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Installer\Folders")
            foreach ($regPath in $installerFoldersPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($folderPath in $key.GetValueNames()) {
                        if (-not [string]::IsNullOrWhiteSpace($folderPath) -and $folderPath.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $folderPath -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "Pasta de Instalador Inválida"
                                    Path        = $key.PSPath
                                    DisplayPath = "Installer Reference"
                                    Location    = $folderPath
                                    Tag         = @{ Path = $key.PSPath; ValueName = $folderPath }
                                })
                            }
                        }
                    }
                }
            }

            # --- 4. DLLs Compartilhadas Inexistentes (SharedDLLs) ---
            $sharedDllsPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\SharedDLLs",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\SharedDLLs"
            )
            foreach ($regPath in $sharedDllsPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($dllPath in $key.GetValueNames()) {
                        if (-not [string]::IsNullOrWhiteSpace($dllPath) -and $dllPath.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $dllPath -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "DLL Compartilhada Faltando"
                                    Path        = $key.PSPath
                                    DisplayPath = "SharedDLL"
                                    Location    = $dllPath
                                    Tag         = @{ Path = $key.PSPath; ValueName = $dllPath }
                                })
                            }
                        }
                    }
                }
            }

            # --- 5. Arquivos de Ajuda Invalidos ---
            $helpPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\Help")
            foreach ($regPath in $helpPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($helpFile in $key.GetValueNames()) {
                        $pathToFile = $key.GetValue($helpFile)
                        if ($pathToFile -is [string] -and $pathToFile.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $pathToFile -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "Arquivo de Ajuda Inválido"
                                    Path        = $key.PSPath
                                    DisplayPath = "Help File"
                                    Location    = $pathToFile
                                    Tag         = @{ Path = $key.PSPath; ValueName = $helpFile }
                                })
                            }
                        }
                    }
                }
            }

            # --- 6. Cache MUI Obsoleto ---
            $mui = "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache"
            if (Test-Path $mui) {
                $key = Get-Item -Path $mui
                foreach ($val in $key.GetValueNames()) {
                    if ($val -like "*:\*") {
                        $exe = $val.Split(',')[0]
                        if ($exe.Contains(".exe")) {
                            $exeIndex = $exe.ToLower().IndexOf(".exe")
                            $exe = $exe.Substring(0,$exeIndex+4)
                        }
                        
                        $exeClean = $exe.Trim('"')
                        if ($exeClean -match "^[a-zA-Z]:\\" -and -not (Test-Path -LiteralPath $exeClean -ErrorAction SilentlyContinue)) {
                            $res.Add(@{
                                Type        = "Cache MUI Obsoleto"
                                Path        = $key.PSPath
                                DisplayPath = $key.Name
                                Location    = "Executável: $exe"
                                Tag         = @{ Path = $key.PSPath; ValueName = $val }
                            })
                        }
                    }
                }
            }

            # --- 7. Caminhos de Aplicativos Invalidos (App Paths) ---
            $appPathsKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths"
            if (Test-Path $appPathsKey) {
                Get-ChildItem -Path $appPathsKey -ErrorAction SilentlyContinue | ForEach-Object {
                    $defaultVal = $_.GetValue($null)
                    if ($defaultVal -and ($defaultVal -match "\.exe") -and -not (Test-Path -LiteralPath ($defaultVal -replace '"','') -ErrorAction SilentlyContinue)) {
                        $res.Add(@{
                            Type        = "App Path Inválido"
                            Path        = $_.PSPath
                            DisplayPath = $_.PSChildName
                            Location    = $defaultVal
                            Tag         = $_.PSPath
                        })
                    }
                }
            }

            # --- 8. Regras de Firewall Obsoletas ---
            $firewallKey = "HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules"
            if (Test-Path $firewallKey) {
                $fwRules = Get-Item -Path $firewallKey
                foreach ($ruleName in $fwRules.GetValueNames()) {
                    $ruleValue = $fwRules.GetValue($ruleName)
                    if ($ruleValue -match "App=([^|]+)") {
                        $appPath = $matches[1]
                        $expandedPath = $ExecutionContext.InvokeCommand.ExpandString($appPath)
                        if ($expandedPath -notlike "*\Windows\System32\*" -and $expandedPath -like "*\*" -and -not (Test-Path -LiteralPath $expandedPath -ErrorAction SilentlyContinue)) {
                            $res.Add(@{
                                Type        = "Regra Firewall Obsoleta"
                                Path        = $fwRules.PSPath
                                DisplayPath = "Firewall Rule"
                                Location    = $appPath
                                Tag         = @{ Path = $fwRules.PSPath; ValueName = $ruleName }
                            })
                        }
                    }
                }
            }

            # --- 9. Extensoes de Arquivo Nao Usadas (User FileExts) ---
            $fileExtsKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts"
            if (Test-Path $fileExtsKey) {
                Get-ChildItem -Path $fileExtsKey -ErrorAction SilentlyContinue | ForEach-Object {
                    $ext = $_.PSChildName
                    $hasUserChoice = Test-Path "$($_.PSPath)\UserChoice"
                    $hasOpenWith   = Test-Path "$($_.PSPath)\OpenWithList"
                    if (-not $hasUserChoice) {
                        $mruList = $null
                        if ($hasOpenWith) {
                            $mruList = (Get-ItemProperty -Path "$($_.PSPath)\OpenWithList" -Name "MRUList" -ErrorAction SilentlyContinue).MRUList
                        }
                        if (-not $mruList) {
                            $res.Add(@{
                                Type        = "Extensão não usada"
                                Path        = $_.PSPath
                                DisplayPath = $ext
                                Location    = "HKCU\...\FileExts"
                                Tag         = $_.PSPath
                            })
                        }
                    }
                }
            }

# --- 10. Erros ActiveX/COM (CLSID) - FINAL (COM CONTADOR DE PROTEGIDOS) ---
            $root = [Microsoft.Win32.Registry]::ClassesRoot
            $clsidKey = $root.OpenSubKey("CLSID")
            if ($clsidKey) {
                $subKeyNames = $clsidKey.GetSubKeyNames()
                
                # Identificador de seguranca para Administradores
                $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
                $protectedCount = 0

                foreach ($name in $subKeyNames) {
                    $subKey = $null
                    try {
                        # Abre apenas para LEITURA
                        $subKey = $clsidKey.OpenSubKey($name) 
                        
                        if ($subKey) {
                            $shouldSkip = $false

                            # --- FILTRO DE SEGURANCA ---
                            try {
                                $acl = $subKey.GetAccessControl()
                                $ownerSid = $acl.GetOwner([System.Security.Principal.SecurityIdentifier]).Value
                                
                                # 1. Checagem de Dono (Owner)
                                if ($ownerSid -match "^S-1-5-80-" -or 
                                    $ownerSid -match "^S-1-5-18$" -or 
                                    $ownerSid -match "^S-1-5-19$" -or 
                                    $ownerSid -match "^S-1-5-20$") {
                                    $shouldSkip = $true
                                }

                                # 2. Checagem de Permissoes Explicitas
                                if (-not $shouldSkip) {
                                    $hasDeleteRight = $false
                                    $rules = $acl.GetAccessRules($true, $true, [System.Security.Principal.SecurityIdentifier])
                                    foreach ($rule in $rules) {
                                        if ($rule.IdentityReference.Value -eq $adminSid.Value -or 
                                            $rule.IdentityReference.Value -eq [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value) {
                                            if (($rule.FileSystemRights -band [System.Security.AccessControl.RegistryRights]::Delete) -eq [System.Security.AccessControl.RegistryRights]::Delete -or 
                                                ($rule.FileSystemRights -band [System.Security.AccessControl.RegistryRights]::FullControl) -eq [System.Security.AccessControl.RegistryRights]::FullControl) {
                                                if ($rule.AccessControlType -eq "Allow") { $hasDeleteRight = $true }
                                            }
                                        }
                                    }
                                    if (-not $hasDeleteRight) { $shouldSkip = $true }
                                }
                            } catch {
                                $shouldSkip = $true
                            }

                            if ($shouldSkip) { 
                                $protectedCount++
                                $subKey.Close()
                                continue 
                            }
                            # ---------------------------

                            # Logica Original: Verifica existencia do arquivo
                            foreach ($serverType in @("InProcServer32","LocalServer32")) {
                                $serverKey = $null
                                try {
                                    $serverKey = $subKey.OpenSubKey($serverType)
                                    if ($serverKey) {
                                        $path = $serverKey.GetValue("")
                                        if (-not [string]::IsNullOrWhiteSpace($path)) {
                                            $cleanPath = $path.Replace('"','').Split('/')[0].Trim()
                                            if ($cleanPath.Length -gt 3 -and $cleanPath[1] -eq ':' -and -not [System.IO.File]::Exists($cleanPath)) {
                                                $res.Add(@{
                                                    Type        = "Erros ActiveX/COM"
                                                    Path        = "HKCR\CLSID\$name"
                                                    DisplayPath = "CLSID Inválido"
                                                    Location    = $path
                                                    Tag         = "HKCR:\CLSID\$name"
                                                })
                                            }
                                        }
                                        $serverKey.Close()
                                    }
                                } catch {
                                    if ($serverKey) { $serverKey.Close() }
                                }
                            }
                            $subKey.Close()
                        }
                    } catch {
                        if ($subKey) { $subKey.Close() }
                    }
                }
                $clsidKey.Close()
                
                # Feedback visual no log para o usuario saber que o filtro esta ativo
                if ($protectedCount -gt 0) {
                    Update-Status " ... Info: $protectedCount chaves de sistema protegidas foram ignoradas por segurança."
                }
            }
    @{ Issues = @($res.ToArray()); Protected = $protectedCount }
}

function Analyze-RegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false
    $backupRegButton.Enabled  = $false
    $cleanRegButton.Enabled   = $false
    $regCleanerListView.Items.Clear()
    $regCleanerSummaryLabel.Text = "Analisando o registro em segundo plano..."
    Update-Status "Registro: análise iniciada em segundo plano (varre milhares de chaves; você pode continuar usando o programa)."
    $script:regSw = [Diagnostics.Stopwatch]::StartNew()
    Start-AZAsync -Work $script:regAnalyzeWork -OnDone {
        param($r)
        try {
            $out = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Issues') }) | Select-Object -Last 1
            $regCleanerListView.BeginUpdate()
            try {
                $i = 1
                foreach ($issue in @($out.Issues)) {
                    $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
                    $item.SubItems.Add($issue.Type)        | Out-Null
                    $item.SubItems.Add($issue.DisplayPath) | Out-Null
                    $item.SubItems.Add($issue.Location)    | Out-Null
                    $item.Tag = $issue.Tag
                    $item.Checked = $true
                    $regCleanerListView.Items.Add($item) | Out-Null
                    $i++
                }
            } finally { $regCleanerListView.EndUpdate(); $regCleanerListView.AutoResizeColumns(1) }
            if ($out.Protected -gt 0) { Update-Status " ... Info: $($out.Protected) chaves de sistema protegidas foram ignoradas por segurança." }
            Update-Status "Registro: análise concluída em $([int]$script:regSw.Elapsed.TotalSeconds) s — $($regCleanerListView.Items.Count) item(ns) encontrado(s)."
        } catch { Update-Status "ERRO ao mostrar o resultado da análise do registro: $($_.Exception.Message)" }
        Set-AZRegBusy $false
        $has = ($regCleanerListView.Items.Count -gt 0)
        $backupRegButton.Enabled = $has; $cleanRegButton.Enabled = $has; $analyzeRegButton.Enabled = $true
        $regCleanerSummaryLabel.Text = "Total de itens selecionados: $($regCleanerListView.CheckedItems.Count)"
    } -OnError {
        param($m)
        Update-Status "ERRO na análise do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true
        $regCleanerSummaryLabel.Text = "Falha na análise do registro."
    }
}
$script:regBackupWork = {
    param($file, $keys)
    "Windows Registry Editor Version 5.00`r`n" | Out-File -FilePath $file -Encoding Unicode
    $n = 0
    foreach ($key in $keys) {
        $keyPath = $key.Replace("HKEY_CURRENT_USER", "HKCU").Replace("HKEY_LOCAL_MACHINE", "HKLM").Replace("Microsoft.PowerShell.Core\Registry::", "")
        $tmp = Join-Path $env:TEMP ("reg_temp_{0}.reg" -f [guid]::NewGuid().ToString('N'))
        Start-Process reg -ArgumentList "export `"$keyPath`" `"$tmp`" /y" -Wait -NoNewWindow
        if (Test-Path -LiteralPath $tmp) {
            Get-Content $tmp | Select-Object -Skip 2 | Add-Content -Path $file -Encoding Unicode
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
            $n++
        }
    }
    @{ Exported = $n; Total = @($keys).Count; File = $file }
}

function Backup-SelectedRegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    $items = $regCleanerListView.CheckedItems
    if ($items.Count -eq 0) { return }

    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Arquivo de Registro (*.reg)|*.reg"
    $dlg.FileName = "AZTools_RegBackup_$(Get-Date -f 'yyyy-MM-dd_HHmmss').reg"
    if ($dlg.ShowDialog() -ne "OK") { return }

    $file = $dlg.FileName
    $keys = @($items | ForEach-Object { if ($_.Tag -is [string]) { $_.Tag } elseif ($_.Tag -is [hashtable]) { $_.Tag.Path } } | Select-Object -Unique)
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false; $backupRegButton.Enabled = $false; $cleanRegButton.Enabled = $false
    Update-Status "Registro: backup de $($keys.Count) chave(s) iniciado em segundo plano..."
    Start-AZAsync -Work $script:regBackupWork -ArgumentList @($file, $keys) -OnDone {
        param($r)
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Exported') }) | Select-Object -Last 1
        Update-Status "Registro: backup concluído ($($o.Exported) de $($o.Total) chave(s)) em '$($o.File)'."
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    } -OnError {
        param($m)
        Update-Status "ERRO no backup do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    }
}
function Set-RegistryKeyFullControl {
    param ([string]$RegPath)
    try {
        # 1. Ativa privilegios
        [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
        [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null
        
        # 2. Logica de resolucao de caminho fisico (HKCR -> HKLM)
        # Remove prefixos estranhos do PSProvider
        $cleanPath = $RegPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
        
        # Se for HKCR (Classes Root), 99% das vezes a permissao bloqueada esta no HKLM
        if ($cleanPath -match "^HKCR:|^HKEY_CLASSES_ROOT") {
            $subPath = $cleanPath -replace "^HKCR:\\|^HKCR:|^HKEY_CLASSES_ROOT\\", ""
            $hklmPath = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes\$subPath"
            
            # Se existir no HKLM, mudamos o alvo para la, pois e la que o ACL vive
            if (Test-Path "Registry::$hklmPath") {
                $cleanPath = $hklmPath
            }
        }
        
        # Normaliza para padrao .NET
        $cleanPath = $cleanPath -replace "HKLM:", "HKEY_LOCAL_MACHINE"
        $cleanPath = $cleanPath -replace "HKCU:", "HKEY_CURRENT_USER"
        $cleanPath = $cleanPath -replace "HKCR:", "HKEY_CLASSES_ROOT"
        
        $psPath = "Registry::$cleanPath"

        # 3. Executa a troca de dono no caminho FISICO real
        $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
        $adminAccount = $adminSid.Translate([System.Security.Principal.NTAccount])
        
        $acl = Get-Acl -Path $psPath -ErrorAction Stop
        $acl.SetOwner($adminSid)
        $rule = New-Object System.Security.AccessControl.RegistryAccessRule($adminAccount, "FullControl", "ContainerInherit, ObjectInherit", "None", "Allow")
        $acl.SetAccessRule($rule)
        
        Set-Acl -Path $psPath -AclObject $acl -ErrorAction Stop
        
        # Retorna o caminho fisico corrigido para que o comando de deletar use o mesmo
        return $cleanPath
    } catch {
        Update-Status "Falha de permissão em $RegPath : $($_.Exception.Message)"
        return $null
    }
}

$script:regCleanWork = {
    param($q, $entries)
    function Update-Status($m) { [void]$q.Enqueue([string]$m) }
    function Set-RegistryKeyFullControl {
        param ([string]$RegPath)
        try {
            # 1. Ativa privilegios
            [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
            [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null
            
            # 2. Logica de resolucao de caminho fisico (HKCR -> HKLM)
            # Remove prefixos estranhos do PSProvider
            $cleanPath = $RegPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
            
            # Se for HKCR (Classes Root), 99% das vezes a permissao bloqueada esta no HKLM
            if ($cleanPath -match "^HKCR:|^HKEY_CLASSES_ROOT") {
                $subPath = $cleanPath -replace "^HKCR:\\|^HKCR:|^HKEY_CLASSES_ROOT\\", ""
                $hklmPath = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes\$subPath"
                
                # Se existir no HKLM, mudamos o alvo para la, pois e la que o ACL vive
                if (Test-Path "Registry::$hklmPath") {
                    $cleanPath = $hklmPath
                }
            }
            
            # Normaliza para padrao .NET
            $cleanPath = $cleanPath -replace "HKLM:", "HKEY_LOCAL_MACHINE"
            $cleanPath = $cleanPath -replace "HKCU:", "HKEY_CURRENT_USER"
            $cleanPath = $cleanPath -replace "HKCR:", "HKEY_CLASSES_ROOT"
            
            $psPath = "Registry::$cleanPath"
    
            # 3. Executa a troca de dono no caminho FISICO real
            $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
            $adminAccount = $adminSid.Translate([System.Security.Principal.NTAccount])
            
            $acl = Get-Acl -Path $psPath -ErrorAction Stop
            $acl.SetOwner($adminSid)
            $rule = New-Object System.Security.AccessControl.RegistryAccessRule($adminAccount, "FullControl", "ContainerInherit, ObjectInherit", "None", "Allow")
            $acl.SetAccessRule($rule)
            
            Set-Acl -Path $psPath -AclObject $acl -ErrorAction Stop
            
            # Retorna o caminho fisico corrigido para que o comando de deletar use o mesmo
            return $cleanPath
        } catch {
            Update-Status "Falha de permissão em $RegPath : $($_.Exception.Message)"
            return $null
        }
    }
    $cleaned = 0
    $failed = 0
        [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
        [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null

        $cleaned = 0
        $failed = 0

        # reg.exe sem prompt/travamento: stdin fechado, aspas/barras escapadas e timeout.
        # (valor terminado em '\' fazia o cmd.exe engolir o /f e o reg.exe ficava esperando "Yes/No" para sempre)
        function Invoke-RegDelete([string]$KeyPath, [string]$ValueName, [bool]$IsValue) {
            $qa = { param($s) '"' + ($s -replace '(\\+)$', '$1$1') + '"' }
            $argLine = 'delete ' + (& $qa $KeyPath)
            if ($IsValue) { $argLine += ' /v ' + (& $qa $ValueName) }
            $argLine += ' /f'
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = Join-Path $env:SystemRoot 'System32\reg.exe'
            $psi.Arguments = $argLine
            $psi.UseShellExecute = $false
            $psi.CreateNoWindow = $true
            $psi.RedirectStandardInput = $true
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $p = [System.Diagnostics.Process]::Start($psi)
            try { $p.StandardInput.Close() } catch {}
            $so = $p.StandardOutput.ReadToEndAsync()
            $se = $p.StandardError.ReadToEndAsync()
            if (-not $p.WaitForExit(20000)) {
                try { $p.Kill() } catch {}
                return @{ Code = -1; Text = 'tempo esgotado (20s) no reg.exe' }
            }
            $p.WaitForExit()
            return @{ Code = $p.ExitCode; Text = ((@($so.Result, $se.Result) -join ' ').Trim()) }
        }

        # Ordena pelo tamanho do texto para tentar apagar subchaves antes das chaves pai (embora reg delete /f resolva isso)
        foreach ($item in $entries) {
            $tagData = $item.Tag
            $pathDisplay = if ($tagData -is [hashtable]) { $tagData.ValueName } else { $tagData }
            
            # --- CORREcÃO 1: Normalizacão dos Caminhos ---
            # $rawPath: Caminho original (pode conter Microsoft.PowerShell.Core\Registry::...)
            $rawPath = if ($tagData -is [hashtable]) { $tagData.Path } else { $tagData }
            
            # $cleanRegPath: Remove o prefixo do provedor do PowerShell para uso com ferramentas externas
            $cleanRegPath = $rawPath -replace "Microsoft.PowerShell.Core\\Registry::", ""

            # $regExePath: Formato OBRIGATÓRIO para o comando 'reg delete' (HKEY_...)
            # O cmd/reg.exe não entende HKCU: ou HKLM: com dois pontos
            $regExePath = $cleanRegPath -replace "^HKLM:\\", "HKEY_LOCAL_MACHINE\" `
                                        -replace "^HKCU:\\", "HKEY_CURRENT_USER\" `
                                        -replace "^HKCR:\\", "HKEY_CLASSES_ROOT\" `
                                        -replace "^HKLM:", "HKEY_LOCAL_MACHINE" `
                                        -replace "^HKCU:", "HKEY_CURRENT_USER" `
                                        -replace "^HKCR:", "HKEY_CLASSES_ROOT"

            Update-Status "Analisando: $pathDisplay"
            

            # --- CORREcÃO CRÍTICA: REMOcÃO DA VALIDAcÃO 'TEST-PATH' ---
            # A validacão prévia foi removida pois falha com chaves HKCR/CLSID virtuais,
            # impedindo a limpeza de itens que realmente existem.
            # Agora tentamos limpar direto.

            # ============================================================
            # VALIDACAO 2: Para CLSID, testa permissao antes de tentar
            # (BLOCO ORIGINAL MANTIDO CONFORME SOLICITADO)
            # ============================================================
            if ($rawPath -like "*CLSID*") {
                $canDelete = $false
                try {
                    $regKeyPath = $rawPath -replace "^HKCR:\\", "" `
                                           -replace "^HKLM:\\SOFTWARE\\Classes\\", "" `
                                           -replace "^HKCU:\\SOFTWARE\\Classes\\", "" `
                                           -replace "^Microsoft.PowerShell.Core\\Registry::HKEY_CLASSES_ROOT\\", ""

                    $testKey = $null
                    try {
                        $testKey = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey(
                            $regKeyPath,
                            [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
                            [System.Security.AccessControl.RegistryRights]::ReadPermissions
                        )

                        if ($testKey) {
                            try {
                                $acl = $testKey.GetAccessControl([System.Security.AccessControl.AccessControlSections]::Access)
                                $currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
                                $adminsSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-32-544")

                                foreach ($rule in $acl.Access) {
                                    if ($rule.AccessControlType -eq [System.Security.AccessControl.AccessControlType]::Allow) {
                                        $identity = $rule.IdentityReference
                                        if ($identity -eq $currentUser -or $identity -eq $adminsSid) {
                                            $rights = $rule.RegistryRights
                                            if (($rights -band [System.Security.AccessControl.RegistryRights]::Delete) -or
                                                ($rights -band [System.Security.AccessControl.RegistryRights]::FullControl)) {
                                                $canDelete = $true
                                                break
                                            }
                                        }
                                    }
                                }
                            } catch { $canDelete = $false }
                            $testKey.Close()
                        }
                    } catch { $canDelete = $false }
                } catch { $canDelete = $false }

                if (-not $canDelete) {
                    Update-Status "   -> FALHA: Chave protegida pelo sistema (sem permissão Delete)"
                    $failed++
                    continue
                }
            }

            # ============================================================
            # Tenta liberar a chave e obtem o caminho fisico corrigido
            # ============================================================
            # Passamos o path original, a funcão Set-RegistryKeyFullControl lida com a traducão
            $physicalPath = Set-RegistryKeyFullControl -RegPath $rawPath

            # Se a funcão retornar nulo (falha) ou vazio, usamos nossa versão normalizada $regExePath
            if ([string]::IsNullOrWhiteSpace($physicalPath)) {
                $physicalPath = $regExePath
            } else {
                # Garante que o retorno da funcão de permissão também esteja limpo para o REG.EXE
                $physicalPath = $physicalPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
            }

            # ============================================================
            # EXECUcÃO DA LIMPEZA (Com Fallback)
            # ============================================================
            try {
                $cmdSuccess = $false
                
                # TENTATIVA 1: Usando CMD / REG.EXE (Método Original)
                # Adicionada flag /f (force) explicitamente caso não estivesse
                if ($tagData -is [hashtable]) {
                    # Caso de VALORES
                    $valName = $tagData.ValueName
                    $rr = Invoke-RegDelete $physicalPath $valName $true
                    $res = $rr.Text
                    if ($rr.Code -eq 0) { $cmdSuccess = $true }
                } else {
                    # Caso de CHAVES
                    $rr = Invoke-RegDelete $physicalPath '' $false
                    $res = $rr.Text
                    if ($rr.Code -eq 0) { $cmdSuccess = $true }
                }

                if ($cmdSuccess) {
                    Update-Status "   -> SUCESSO: Removido."
                    $cleaned++
                } else {
                    # TENTATIVA 2: Fallback para PowerShell Nativo (Caso o caminho do REG.EXE esteja errado ou CMD falhe)
                    # Isso resolve casos onde caracteres especiais confundem o cmd.exe
                    try {
                        if ($tagData -is [hashtable]) {
                            Remove-ItemProperty -Path $rawPath -Name $tagData.ValueName -Force -ErrorAction Stop
                        } else {
                            Remove-Item -Path $rawPath -Recurse -Force -ErrorAction Stop
                        }
                        Update-Status "   -> SUCESSO (Via PowerShell): Removido."
                        $cleaned++
                    } catch {
                        # Se ambos falharem, reporta o erro original do CMD para debug
                        $errInfo = if ($res) { $res.Trim() } else { $_.Exception.Message }
                        Update-Status "   -> FALHA: $errInfo"
                        $failed++
                    }
                }

            } catch {
                Update-Status "   -> ERRO CRÍTICO: $($_.Exception.Message)"
                $failed++
            }
        }

        Update-Status "===================================================="
        Update-Status "Limpeza concluída!"
        Update-Status "Removidos com sucesso: $cleaned"
        if ($failed -gt 0) {
            Update-Status "Falhas (protegidos ou inacessíveis): $failed"
        }
        Update-Status "===================================================="
    @{ Cleaned = $cleaned; Failed = $failed }
}

function Clean-SelectedRegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    $items = $regCleanerListView.CheckedItems
    if ($items.Count -eq 0) { return }

    if (-not (Confirm-Action "Executar Limpeza profunda?`n`nIsso usara privilegios de Posse (Ownership) para apagar os itens protegidos.`n`nA limpeza roda em segundo plano: você pode continuar usando o programa.")) { return }

    # entradas (ordenadas pelo tamanho do caminho: subchaves antes das chaves pai)
    $entries = @(foreach ($item in ($items | Sort-Object { $_.SubItems[2].Text.Length } -Descending)) { [pscustomobject]@{ Tag = $item.Tag } })
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false; $backupRegButton.Enabled = $false; $cleanRegButton.Enabled = $false
    Update-Status "Registro: limpeza de $($entries.Count) item(ns) iniciada em segundo plano..."
    Start-AZAsync -Work $script:regCleanWork -ArgumentList @($script:regQueue, $entries) -OnDone {
        param($r)
        Set-AZRegBusy $false
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Cleaned') }) | Select-Object -Last 1
        Update-Status "Registro: limpeza concluída — removidos: $($o.Cleaned); falhas: $($o.Failed). Reanalisando..."
        Analyze-RegistryIssues
    } -OnError {
        param($m)
        Update-Status "ERRO na limpeza do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    }
}

# ---------- icones dos programas na arvore (real quando instalado; senao um glifo semelhante ao tipo) ----------
$script:azAppIconBase = @{}    # chave -> Bitmap 16x16
$script:azAppIconOrder = New-Object System.Collections.ArrayList   # ordem = indice 2.. no ImageList
$script:azUninstallIndex = $null

function Get-AZUninstallIndex {
    if ($null -ne $script:azUninstallIndex) { return $script:azUninstallIndex }
    $list = New-Object System.Collections.ArrayList
    foreach ($p in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        try {
            foreach ($k in @(Get-ItemProperty -Path $p -ErrorAction SilentlyContinue)) {
                if ($k.DisplayName) { [void]$list.Add([pscustomobject]@{ Name = "$($k.DisplayName)"; Icon = "$($k.DisplayIcon)"; Loc = "$($k.InstallLocation)" }) }
            }
        } catch { }
    }
    $script:azUninstallIndex = $list
    return $list
}

function Get-AZAppExeIcon([string]$Name) {
    # procura o programa instalado e extrai o icone do executavel (retorna Bitmap 16x16 ou $null)
    try {
        $rx = New-Object System.Text.RegularExpressions.Regex(("(?<!\w)" + [regex]::Escape($Name) + "(?!\w)"), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        foreach ($e in (Get-AZUninstallIndex)) {
            if (-not $rx.IsMatch($e.Name)) { continue }
            $path = $null
            if ($e.Icon) {
                $p = ($e.Icon -split ',')[0].Trim().Trim('"')
                $p = [Environment]::ExpandEnvironmentVariables($p)
                if ($p -and (Test-Path -LiteralPath $p -PathType Leaf -ErrorAction SilentlyContinue)) { $path = $p }
            }
            if (-not $path -and $e.Loc -and (Test-Path -LiteralPath $e.Loc -PathType Container -ErrorAction SilentlyContinue)) {
                $exe = Get-ChildItem -LiteralPath $e.Loc -Filter *.exe -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'unins|setup|update|crash|helper' } | Select-Object -First 1
                if ($exe) { $path = $exe.FullName }
            }
            if (-not $path) { continue }
            $ic = [System.Drawing.Icon]::ExtractAssociatedIcon($path)
            if (-not $ic) { continue }
            $bmp = New-Object System.Drawing.Bitmap(16, 16, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $g = [System.Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'
            $g.DrawImage($ic.ToBitmap(), 0, 0, 16, 16); $g.Dispose(); $ic.Dispose()
            return $bmp
        }
    } catch { }
    return $null
}

function Get-AZAppGlyph([string]$Name, [bool]$IsShortcut) {
    # glifo (Segoe MDL2 Assets) semelhante ao tipo da solucao
    if ($IsShortcut) { return 0xE71B }
    switch -Regex ($Name) {
        'chrome|firefox|edge|brave|opera|vivaldi|browser|navegador' { return 0xE774 }
        'teams|zoom|slack|skype|whatsapp|telegram|discord|webex|meet|chat' { return 0xE8BD }
        'voip|phone|softphone|3cx|zoiper|linphone|ramal|telefon' { return 0xE717 }
        'anydesk|teamviewer|rustdesk|vnc|remote|rdp|connect|acesso|supremo|splashtop|screenconnect|dameware' { return 0xE7F4 }
        'antiv|security|seguran|defender|trend|endpoint|crowdstrike|sentinel|eset|kaspersky|malware|firewall|vpn|forti|sophos|bitwarden|keepass|password' { return 0xE72E }
        'zip|rar|archiver|compress' { return 0xE7B8 }
        'office|word|excel|powerpoint|outlook|acrobat|pdf|reader|notepad|libre|onenote|document|foxit|sumatra' { return 0xE8A5 }
        'vlc|media|spotify|player|audio|video|obs|camtasia|youtube|music' { return 0xE768 }
        'code|git|python|java|node|putty|ssh|winscp|filezilla|studio|sdk|powershell|terminal|docker|postman|jdk|dev' { return 0xE943 }
        'onedrive|dropbox|drive|cloud|sync|nextcloud|box' { return 0xE753 }
        'print|impress|scanner|hp smart' { return 0xE749 }
        default { return 0xE71D }
    }
}

function New-AZGlyphBitmap([int]$Code) {
    $bmp = New-Object System.Drawing.Bitmap(16, 16, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $brush = New-Object System.Drawing.SolidBrush($script:themeColors.Accent)
    $font = New-Object System.Drawing.Font('Segoe MDL2 Assets', 11)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString([string][char]$Code, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, 16, 16)), $sf)
    $g.Dispose(); $brush.Dispose(); $font.Dispose(); $sf.Dispose()
    return $bmp
}

function Get-AZAppIconIndex([string]$Name, [bool]$IsShortcut = $false, [bool]$Installed = $false) {
    # devolve o indice da imagem (>= 2) do programa; registra o icone na primeira vez
    $key = if ($IsShortcut) { "sc:$Name" } else { "app:$Name" }
    # se antes nao estava instalado (so glifo) e agora esta, tenta o icone real
    if ($script:azAppIconBase.ContainsKey($key) -and -not $IsShortcut -and $Installed -and $script:azAppIconBase[$key].Kind -eq 'glyph' -and -not $script:azAppIconBase[$key].Tried) {
        $script:azAppIconBase[$key].Tried = $true
        $real = Get-AZAppExeIcon $Name
        if ($real) { $script:azAppIconBase[$key].Bmp.Dispose(); $script:azAppIconBase[$key].Bmp = $real; $script:azAppIconBase[$key].Kind = 'exe' }
    }
    if (-not $script:azAppIconBase.ContainsKey($key)) {
        $bmp = $null
        if (-not $IsShortcut -and $Installed) { $bmp = Get-AZAppExeIcon $Name }
        $kind = 'exe'
        if (-not $bmp) { $bmp = New-AZGlyphBitmap (Get-AZAppGlyph $Name $IsShortcut); $kind = 'glyph' }
        $script:azAppIconBase[$key] = @{ Bmp = $bmp; Kind = $kind; Tried = [bool]$Installed; Code = $(if ($kind -eq 'glyph') { Get-AZAppGlyph $Name $IsShortcut } else { 0 }) }
        [void]$script:azAppIconOrder.Add($key)
    }
    return (2 + $script:azAppIconOrder.IndexOf($key))
}

function Populate-AppsTreeView {
    $script:azUninstallIndex = $null
    $appsTreeView.BeginUpdate()
    try {
        $appsTreeView.Nodes.Clear()

        # Lista de nomes instalados (registro/Store) para consulta rapida
        $installedList = @()
        if ($script:cachedInstalledApps) { $installedList = @($script:cachedInstalledApps.Keys) }

        # Funcao auxiliar para criar e colorir os nos.
        # Desempenho: regex criada UMA vez por app e laco com 'break' (antes: pipeline Where-Object por app).
        # Lookarounds no lugar de \b: nomes como "Notepad++" passam a casar corretamente.
        function New-AppNode($appName, $categoryNode, $chocoPackage, [bool]$isCustom = $false, [bool]$isShared = $false) {
            $node = New-Object System.Windows.Forms.TreeNode("$appName")
            $node.Tag = $appName   # nome original: usado para localizar a tarefa mesmo apos o texto ser anotado
            $pkgKey = if ($chocoPackage) { "$chocoPackage".ToLower() } else { $null }

            $match = $false
            $rx = New-Object System.Text.RegularExpressions.Regex(("(?<!\w)" + [regex]::Escape($appName) + "(?!\w)"), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            foreach ($n in $installedList) { if ($rx.IsMatch($n)) { $match = $true; break } }
            $chocoVersion = if ($pkgKey -and $script:chocoInstalledMap -and $script:chocoInstalledMap.ContainsKey($pkgKey)) { $script:chocoInstalledMap[$pkgKey] } else { $null }
            if ($match -or $chocoVersion) {
                $node.Text += $(if ($chocoVersion) { " (Instalado v$chocoVersion)" } else { " (Instalado)" })
                $node.ForeColor = (Get-AZSemanticColor 'Ok')
                $node.Checked = $false # Desmarca por padrao se ja estiver instalado
            }
            # Nova versao disponivel segundo 'choco outdated'
            if ($pkgKey -and $script:chocoOutdatedMap -and $script:chocoOutdatedMap.ContainsKey($pkgKey)) {
                $node.Text += " -> NOVA VERSÃO v$($script:chocoOutdatedMap[$pkgKey])"
                $node.ForeColor = (Get-AZSemanticColor 'Warn')
            }
            if ($isShared) { $node.Text += " [compartilhado]" } elseif ($isCustom) { $node.Text += " [personalizado]" }
            $ii = Get-AZAppIconIndex $appName $false ([bool]($match -or $chocoVersion))
            $node.ImageIndex = $ii; $node.SelectedImageIndex = $ii
            $categoryNode.Nodes.Add($node) | Out-Null
        }

        # Cria as categorias da arvore
        $recomm = New-Object System.Windows.Forms.TreeNode("Aplicativos Recomendados")
        $optional = New-Object System.Windows.Forms.TreeNode("Aplicativos Opcionais")
        $remoteAccess = New-Object System.Windows.Forms.TreeNode("Acessos Remotos")
        $shortcuts = New-Object System.Windows.Forms.TreeNode("Atalhos da Web")

        # Popula as categorias a partir da configuracao central (inclui os itens personalizados)
        foreach ($a in @($script:config.RecommendedApps)) { New-AppNode -appName $a.Name -categoryNode $recomm -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($a in @($script:config.OptionalApps))    { New-AppNode -appName $a.Name -categoryNode $optional -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($a in @($script:config.RemoteAccessApps)) { New-AppNode -appName $a.Name -categoryNode $remoteAccess -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($s in @($script:config.WebShortcuts)) {
            $sn = New-Object System.Windows.Forms.TreeNode($(if ($s.Shared) { "Criar Atalho: $($s.Name) [compartilhado]" } elseif ($s.Custom) { "Criar Atalho: $($s.Name) [personalizado]" } else { "Criar Atalho: $($s.Name)" }))
            $sn.Tag = "Criar Atalho: $($s.Name)"
            $si = Get-AZAppIconIndex "$($s.Name)" $true
            $sn.ImageIndex = $si; $sn.SelectedImageIndex = $si
            $shortcuts.Nodes.Add($sn) | Out-Null
        }

        foreach ($c in @($recomm, $optional, $remoteAccess, $shortcuts)) { $c.ImageIndex = 1; $c.SelectedImageIndex = 1 }
        if (Get-Command Set-AZTreeRunIcons -ErrorAction SilentlyContinue) { Set-AZTreeRunIcons }
        $appsTreeView.Nodes.AddRange(@($recomm, $optional, $remoteAccess, $shortcuts))
        $appsTreeView.ExpandAll()
        if ($appsTreeView.Nodes.Count -gt 0) { $appsTreeView.Nodes[0].EnsureVisible() }
    } finally {
        $appsTreeView.EndUpdate()
    }
}

# ===================================================================================
# SOFTWARES PERSONALIZADOS: pacote Chocolatey, instalador por URL e atalho web
# (salvos em settings.json > CustomApps; aparecem na arvore e rodam como os demais)
# ===================================================================================
function ConvertTo-PSLiteral([string]$s) { return "'" + ("$s" -replace "'", "''") + "'" }

function Merge-AZCustomApps {
    # Recria os itens personalizados (do usuario) e compartilhados (do repositorio) dentro de $script:config
    $cfg = $script:config
    foreach ($k in @('RecommendedApps', 'OptionalApps', 'RemoteAccessApps', 'WebShortcuts')) {
        $cfg[$k] = @(@($cfg[$k]) | Where-Object { -not $_.Custom })
    }
    $names = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($k in @('RecommendedApps', 'OptionalApps', 'RemoteAccessApps')) { foreach ($a in @($cfg[$k])) { [void]$names.Add("A|$($a.Name)") } }
    foreach ($a in @($cfg.WebShortcuts)) { [void]$names.Add("W|$($a.Name)") }
    $sharedList = @((Get-AZEffectiveShared).SharedApps | ForEach-Object { @{ Item = $_; Shared = $true } })
    $personalList = @($script:settings.CustomApps | ForEach-Object { @{ Item = $_; Shared = $false } })
    foreach ($w in @($sharedList) + @($personalList)) {
        $ca = $w.Item
        if ($null -eq $ca) { continue }
        $isWeb = ($ca.Kind -eq 'web')
        $dupKey = $(if ($isWeb) { "W|$($ca.Name)" } else { "A|$($ca.Name)" })
        if (-not $names.Add($dupKey)) { continue }   # nome ja usado (padrao, compartilhado ou pessoal): ignora o repetido
        if ($isWeb) {
            $cfg.WebShortcuts += @{ Name = "$($ca.Name)"; Url = "$($ca.Url)"; Custom = $true; Shared = $w.Shared }
        } else {
            $entry = @{ Name = "$($ca.Name)"; ChocoPackage = "$($ca.ChocoPackage)"; Executable = "$($ca.Executable)"; Kind = "$($ca.Kind)"
                        Url = "$($ca.Url)"; SilentArgs = "$($ca.SilentArgs)"; Sha256 = "$($ca.Sha256)"; Custom = $true; Shared = $w.Shared }
            $key = switch ("$($ca.Category)") { 'Recommended' { 'RecommendedApps' } 'Remote' { 'RemoteAccessApps' } default { 'OptionalApps' } }
            $cfg[$key] += $entry
        }
    }
}
function Build-AppTasks {
    # (Re)constroi as tarefas de instalacao/atalho a partir de $script:config.
    # Valores de usuario entram no scriptblock como literais escapados (sem injecao de codigo).
    $script:appTasks = [ordered]@{ "Instalar OneDrive" = { Install-OneDrive } }
    $script:shortcutTasks = [ordered]@{ }
    $defs = @($script:config.RecommendedApps) + @($script:config.OptionalApps) + @($script:config.RemoteAccessApps)
    foreach ($app in $defs) {
        $taskName = "$($app.Name)"
        if ($script:appTasks.Contains($taskName)) { continue }
        if ($app.ChocoPackage -eq "softphone-interno") {
            $action = { Install-Softphone }
        } elseif ($app.Kind -eq 'url') {
            $action = [scriptblock]::Create("Install-CustomUrlApp -Name $(ConvertTo-PSLiteral $app.Name) -Url $(ConvertTo-PSLiteral $app.Url) -SilentArgs $(ConvertTo-PSLiteral $app.SilentArgs) -Sha256 $(ConvertTo-PSLiteral $app.Sha256) -Executable $(ConvertTo-PSLiteral $app.Executable)")
        } else {
            $exe = if ([string]::IsNullOrEmpty($app.Executable)) { "" } else { "$($app.Executable)" }
            $action = [scriptblock]::Create("Install-App -appInfo @{Name=$(ConvertTo-PSLiteral $app.Name); ChocoPackage=$(ConvertTo-PSLiteral $app.ChocoPackage); Executable=$(ConvertTo-PSLiteral $exe)}")
        }
        $script:appTasks.Add($taskName, $action)
    }
    foreach ($sc in @($script:config.WebShortcuts)) {
        $taskName = "Criar Atalho: $($sc.Name)"
        if ($script:shortcutTasks.Contains($taskName)) { continue }
        $script:shortcutTasks.Add($taskName, [scriptblock]::Create("Create-SingleWebShortcut -ShortcutName $(ConvertTo-PSLiteral $sc.Name)"))
    }
}

function Initialize-AZSoftwareData {
    # Usa os dados do cache (instantaneo) e so consulta de novo se estiverem velhos; os botoes de scan sempre atualizam.
    $resetFlag = { $script:softwaresTabHasBeenAnalyzed = $false }   # falhou: tenta de novo ao reabrir a aba
    $apps = Get-AZCache 'installedApps'
    if ($apps -and $apps.AgeMinutes -lt 360 -and @($apps.Data).Count -gt 0) {
        Set-InstalledAppsData @(@($apps.Data) | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Version = "$($_.Version)"; Publisher = "$($_.Publisher)"; UninstallString = "$($_.UninstallString)"; Origin = "$($_.Origin)" } })
        Update-Status "Softwares instalados: dados do cache de $(Format-AZCacheTime $apps.Time) (use 'Escanear' para atualizar)."
    } else { Update-RegisteredAppsListAsync -OnDone { Populate-AppsTreeView } -OnError $resetFlag }
    $ch = Get-AZCache 'choco'
    if ($ch -and $ch.AgeMinutes -lt 120 -and $ch.Data) {
        $map = @{}; if ($ch.Data.Installed) { foreach ($p in $ch.Data.Installed.PSObject.Properties) { $map[$p.Name] = "$($p.Value)" } }
        $out = @(@($ch.Data.Outdated) | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Current = "$($_.Current)"; Available = "$($_.Available)" } })
        Set-ChocoScanResult $map $out
        Update-Status "Chocolatey: dados do cache de $(Format-AZCacheTime $ch.Time) (use 'Scanner' para atualizar)."
    } else { Scan-OutdatedChocoAppsAsync -OnDone { Populate-AppsTreeView } -OnError $resetFlag }
    Populate-AppsTreeView
}

function Refresh-AZSoftwareList {
    Save-AZDraft
    Merge-AZCustomApps
    Build-AppTasks
    Populate-AppsTreeView
}

function Install-CustomUrlApp {
    # Instalador (.exe/.msi) baixado de uma URL https, com SHA256 opcional e instalacao silenciosa.
    param([string]$Name, [string]$Url, [string]$SilentArgs = "", [string]$Sha256 = "", [string]$Executable = "")
    $uri = $null
    if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { throw "URL inválida (somente https): $Url" }
    $fileName = [System.IO.Path]::GetFileName($uri.AbsolutePath)
    if ($fileName -notmatch '^[\w\-. ()]+\.(exe|msi)$') { throw "A URL deve apontar diretamente para um arquivo .exe ou .msi." }
    Test-NetConnectionSafe
    $dir = Join-Path $env:TEMP ("AZTools_" + [guid]::NewGuid().ToString("N"))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $wc = $null
    try {
        $installer = Join-Path $dir $fileName
        Update-Status "--> Baixando $Name..."
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
        $wc.DownloadFile($Url, $installer)
        if ($Sha256) {
            $actual = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash.ToLower()
            if ($actual -ne $Sha256.ToLower()) { throw "SHA256 do instalador não confere (esperado $Sha256, obtido $actual). Instalação cancelada." }
            Update-Status "--> Integridade verificada (SHA256 OK)."
        } else {
            Update-Status "AVISO: nenhum SHA256 informado; a integridade do instalador não foi verificada."
        }
        Update-Status "--> Instalando $Name (silencioso)..."
        if ($fileName -like '*.msi') {
            $p = Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$installer`" /qn /norestart $SilentArgs" -Wait -PassThru
        } elseif ($SilentArgs) {
            $p = Start-Process -FilePath $installer -ArgumentList $SilentArgs -Wait -PassThru
        } else {
            Update-Status "AVISO: sem argumentos silenciosos; o instalador pode exibir a interface."
            $p = Start-Process -FilePath $installer -Wait -PassThru
        }
        if ($p.ExitCode -in @(1641, 3010)) { $script:rebootRequired = $true }
        elseif ($p.ExitCode -ne 0) { throw "O instalador de '$Name' retornou o código $($p.ExitCode)." }
        Update-Status "--> $Name instalado."
        if ($Executable) {
            $exePath = Find-ExecutablePath -ExecutableName $Executable | Select-Object -First 1
            if ($exePath) { Start-Process -FilePath $exePath }
        }
    } finally {
        if ($wc) { $wc.Dispose() }
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function New-AZUiLabel($text, $x, $y, $w = 150) { $l = New-Object System.Windows.Forms.Label; $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, 22); $l.TextAlign = "MiddleLeft"; return $l }
function New-AZUiButton($text, $x, $y, $w = 90) { $b = New-Object System.Windows.Forms.Button; $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y); $b.Size = New-Object System.Drawing.Size($w, 26); return $b }

function Show-AZAddSoftware {
    param([switch]$ForceShared)
    if ($ForceShared -and -not (Test-AZIsAdmin)) { return }
    if (-not (Test-AZCanEditPersonal)) { [System.Windows.Forms.MessageBox]::Show($form, "O administrador desativou a inclusão de itens pessoais. Peca a um administrador para compartilhar o item.", "Adicionar", "OK", "Information") | Out-Null; return }
    $ui = @{}
    $script:addUi = $ui
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Adicionar Software / Link"
    $dlg.Size = New-Object System.Drawing.Size(580, 520)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui.Dialog = $dlg

    $dlg.Controls.Add((New-AZUiLabel "Tipo:" 15 15 110))
    $ui.Kind = New-Object System.Windows.Forms.ComboBox; $ui.Kind.DropDownStyle = "DropDownList"; $ui.Kind.Location = New-Object System.Drawing.Point(130, 15); $ui.Kind.Width = 410
    foreach ($i in @("Pacote Chocolatey", "Instalador por URL (.exe/.msi)", "Atalho Web (link)")) { [void]$ui.Kind.Items.Add($i) }
    $dlg.Controls.Add($ui.Kind)

    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 50 110))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(130, 50); $ui.Name.Width = 410; $ui.Name.MaxLength = 60
    $dlg.Controls.Add($ui.Name)

    $ui.CatLabel = New-AZUiLabel "Categoria:" 15 85 110
    $ui.Cat = New-Object System.Windows.Forms.ComboBox; $ui.Cat.DropDownStyle = "DropDownList"; $ui.Cat.Location = New-Object System.Drawing.Point(130, 85); $ui.Cat.Width = 410
    foreach ($i in @("Aplicativos Recomendados", "Aplicativos Opcionais", "Acessos Remotos")) { [void]$ui.Cat.Items.Add($i) }
    $dlg.Controls.AddRange(@($ui.CatLabel, $ui.Cat))

    # --- Painel Chocolatey ---
    $pChoco = New-Object System.Windows.Forms.Panel; $pChoco.Location = New-Object System.Drawing.Point(0, 120); $pChoco.Size = New-Object System.Drawing.Size(565, 190)
    $pChoco.Controls.Add((New-AZUiLabel "ID do pacote:" 15 5 110))
    $ui.ChocoId = New-Object System.Windows.Forms.TextBox; $ui.ChocoId.Location = New-Object System.Drawing.Point(130, 5); $ui.ChocoId.Width = 300; $ui.ChocoId.MaxLength = 100
    $btnSearch = New-AZUiButton "Buscar..." 440 3 100
    $ui.Results = New-Object System.Windows.Forms.ListBox; $ui.Results.Location = New-Object System.Drawing.Point(130, 38); $ui.Results.Size = New-Object System.Drawing.Size(410, 110)
    $pChoco.Controls.Add((New-AZUiLabel "Resultados:" 15 38 110))
    $lblHint = New-AZUiLabel "Digite o nome (ou parte) e clique em Buscar; selecione um resultado para preencher o ID." 130 152 410
    $lblHint.Height = 34; $lblHint.TextAlign = "TopLeft"
    $pChoco.Controls.AddRange(@($ui.ChocoId, $btnSearch, $ui.Results, $lblHint))

    # --- Painel URL ---
    $pUrl = New-Object System.Windows.Forms.Panel; $pUrl.Location = New-Object System.Drawing.Point(0, 120); $pUrl.Size = New-Object System.Drawing.Size(565, 190)
    $pUrl.Controls.Add((New-AZUiLabel "URL (https):" 15 5 110))
    $ui.Url = New-Object System.Windows.Forms.TextBox; $ui.Url.Location = New-Object System.Drawing.Point(130, 5); $ui.Url.Width = 410
    $pUrl.Controls.Add((New-AZUiLabel "Args silenciosos:" 15 40 110))
    $ui.Args = New-Object System.Windows.Forms.TextBox; $ui.Args.Location = New-Object System.Drawing.Point(130, 40); $ui.Args.Width = 410
    $pUrl.Controls.Add((New-AZUiLabel "SHA256 (opcional):" 15 75 115))
    $ui.Sha = New-Object System.Windows.Forms.TextBox; $ui.Sha.Location = New-Object System.Drawing.Point(130, 75); $ui.Sha.Width = 410; $ui.Sha.MaxLength = 64
    $lblUrlHint = New-AZUiLabel "A URL deve apontar direto para um .exe ou .msi. Ex. de args: /S, /silent, /VERYSILENT. Para .msi, /qn e adicionado automaticamente. Informar o SHA256 é recomendado." 130 108 410
    $lblUrlHint.Height = 60; $lblUrlHint.TextAlign = "TopLeft"
    $pUrl.Controls.AddRange(@($ui.Url, $ui.Args, $ui.Sha, $lblUrlHint))

    # --- Painel Web ---
    $pWeb = New-Object System.Windows.Forms.Panel; $pWeb.Location = New-Object System.Drawing.Point(0, 120); $pWeb.Size = New-Object System.Drawing.Size(565, 190)
    $pWeb.Controls.Add((New-AZUiLabel "Link (http/https):" 15 5 115))
    $ui.WebUrl = New-Object System.Windows.Forms.TextBox; $ui.WebUrl.Location = New-Object System.Drawing.Point(130, 5); $ui.WebUrl.Width = 410
    $lblWebHint = New-AZUiLabel "Cria um atalho na Área de Trabalho que abre o link no Microsoft Edge como aplicativo." 130 38 410
    $lblWebHint.Height = 40; $lblWebHint.TextAlign = "TopLeft"
    $pWeb.Controls.AddRange(@($ui.WebUrl, $lblWebHint))
    $ui.PChoco = $pChoco; $ui.PUrl = $pUrl; $ui.PWeb = $pWeb
    $dlg.Controls.AddRange(@($pChoco, $pUrl, $pWeb))

    $ui.ExeLabel = New-AZUiLabel "Executável (opcional):" 15 318 125
    $ui.Exe = New-Object System.Windows.Forms.TextBox; $ui.Exe.Location = New-Object System.Drawing.Point(145, 318); $ui.Exe.Width = 395; $ui.Exe.MaxLength = 100
    $ui.ExeHint = New-AZUiLabel "Se informado (ex.: app.exe), o programa e aberto após a instalação." 145 346 395
    $dlg.Controls.AddRange(@($ui.ExeLabel, $ui.Exe, $ui.ExeHint))
    $ui.Shared = New-Object System.Windows.Forms.CheckBox; $ui.Shared.Text = "Compartilhar com TODOS os usuários (só vale após Publicar no repositório)"; $ui.Shared.Location = New-Object System.Drawing.Point(15, 404); $ui.Shared.Width = 530
    $ui.Shared.Visible = (Test-AZIsAdmin); $ui.Shared.Checked = [bool]$ForceShared; if ($ForceShared) { $ui.Shared.Enabled = $false }
    $dlg.Controls.Add($ui.Shared)

    $ui.Kind.Add_SelectedIndexChanged({
        $k = "$($script:addUi.Kind.SelectedItem)"
        $script:addUi.PChoco.Visible = ($k -eq "Pacote Chocolatey")
        $script:addUi.PUrl.Visible   = ($k -like "Instalador*")
        $script:addUi.PWeb.Visible   = ($k -like "Atalho*")
        $isApp = -not ($k -like "Atalho*")
        foreach ($c in @($script:addUi.Cat, $script:addUi.CatLabel, $script:addUi.Exe, $script:addUi.ExeLabel, $script:addUi.ExeHint)) { $c.Visible = $isApp }
    })
    $btnSearch.Add_Click({
        $term = $script:addUi.Name.Text.Trim(); if ($term.Length -lt 2) { $term = $script:addUi.ChocoId.Text.Trim() }
        $script:addUi.Results.Items.Clear()
        $script:addUi.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            foreach ($r in @(Search-ChocoPackages -Term $term)) { [void]$script:addUi.Results.Items.Add("$($r.Id)  |  v$($r.Version)") }
            if ($script:addUi.Results.Items.Count -eq 0) { [void]$script:addUi.Results.Items.Add("(nenhum resultado)") }
        } catch { [System.Windows.Forms.MessageBox]::Show($script:addUi.Dialog, $_.Exception.Message, "Busca no Chocolatey", "OK", "Warning") | Out-Null }
        finally { $script:addUi.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default }
    })
    $ui.Results.Add_SelectedIndexChanged({
        $sel = "$($script:addUi.Results.SelectedItem)"
        if ($sel -and $sel -notlike '(nenhum*') {
            $id = ($sel -split '\s+\|\s+')[0].Trim()
            $script:addUi.ChocoId.Text = $id
            if (-not $script:addUi.Name.Text.Trim()) { $script:addUi.Name.Text = $id }
        }
    })

    $btnAdd = New-AZUiButton "Adicionar" 330 440 100
    $btnCancel = New-AZUiButton "Cancelar" 440 440 100
    $btnCancel.Add_Click({ $script:addUi.Dialog.Close() })
    $btnAdd.Add_Click({
        $u = $script:addUi
        try {
            $kindText = "$($u.Kind.SelectedItem)"
            $kind = if ($kindText -eq "Pacote Chocolatey") { 'choco' } elseif ($kindText -like "Instalador*") { 'url' } else { 'web' }
            $name = ($u.Name.Text -replace '[\x00-\x1F]', '').Trim()
            if ($name.Length -lt 2) { throw "Informe um nome (mínimo 2 caracteres)." }

            # Nome unico entre apps (ou entre atalhos)
            $existing = if ($kind -eq 'web') { @($script:config.WebShortcuts | ForEach-Object { $_.Name }) }
                        else { @(@($script:config.RecommendedApps) + @($script:config.OptionalApps) + @($script:config.RemoteAccessApps) | ForEach-Object { $_.Name }) }
            if ($existing -contains $name) { throw "Já existe um item chamado '$name'. Escolha outro nome." }

            $entry = @{ Kind = $kind; Name = $name }
            if ($kind -eq 'web') {
                $uri = $null
                $link = $u.WebUrl.Text.Trim()
                if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @('http', 'https')) { throw "Link invalido. Use http:// ou https://." }
                $entry.Url = $link
            } else {
                $entry.Category = switch ("$($u.Cat.SelectedItem)") { 'Aplicativos Recomendados' { 'Recommended' } 'Acessos Remotos' { 'Remote' } default { 'Optional' } }
                $exe = $u.Exe.Text.Trim()
                if ($exe -and $exe -notmatch '^[\w\-. ()+]+\.exe$') { throw "Executável inválido (use apenas o nome do arquivo, ex.: app.exe)." }
                $entry.Executable = $exe
                if ($kind -eq 'choco') {
                    $id = $u.ChocoId.Text.Trim()
                    if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9._\-]{0,99}$') { throw "ID de pacote Chocolatey inválido." }
                    $entry.ChocoPackage = $id
                } else {
                    $uri = $null
                    $link = $u.Url.Text.Trim()
                    if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { throw "URL invalida. O instalador deve usar https://." }
                    if ([System.IO.Path]::GetFileName($uri.AbsolutePath) -notmatch '^[\w\-. ()]+\.(exe|msi)$') { throw "A URL deve apontar direto para um arquivo .exe ou .msi." }
                    $sha = $u.Sha.Text.Trim()
                    if ($sha -and $sha -notmatch '^[0-9A-Fa-f]{64}$') { throw "SHA256 inválido (64 caracteres hexadecimais)." }
                    $entry.Url = $link; $entry.SilentArgs = $u.Args.Text.Trim(); $entry.Sha256 = $sha
                }
            }
            if ($u.Shared.Checked -and (Test-AZIsAdmin)) {
                $norm = ConvertTo-AZSharedEntry $entry
                if (-not $norm) { throw "Item inválido para compartilhar. Instaladores por URL exigem SHA256 (64 caracteres hexadecimais)." }
                $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) + $norm)
                Refresh-AZSoftwareList
                Update-Status "Item COMPARTILHADO adicionado: $name ($kind) - pendente de publicação (menu Admin > Administração > Publicar)."
            } else {
                if (-not (Test-AZCanEditPersonal)) { throw "O administrador desativou a inclusão de itens pessoais." }
                $previousCustom = $script:settings.CustomApps
                $script:settings.CustomApps = @(@($script:settings.CustomApps) + $entry)
                if (-not (Save-AZSettings)) { $script:settings.CustomApps = $previousCustom; throw "Não foi possível salvar as configurações." }
                Refresh-AZSoftwareList
                Update-Status "Item personalizado adicionado: $name ($kind)."
            }
            $u.Dialog.Close()
        } catch {
            [System.Windows.Forms.MessageBox]::Show($u.Dialog, $_.Exception.Message, "Adicionar", "OK", "Warning") | Out-Null
        }
    })
    $dlg.Controls.AddRange(@($btnAdd, $btnCancel))

    $ui.Kind.SelectedIndex = 0; $ui.Cat.SelectedIndex = 1
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Remove-AZCustomSoftware {
    $node = $appsTreeView.SelectedNode
    if (-not $node -or -not $node.Tag) { [System.Windows.Forms.MessageBox]::Show("Selecione na arvore um item personalizado para remover.", "Remover", "OK", "Information") | Out-Null; return }
    $name = ([string]$node.Tag) -replace '^Criar Atalho: ', ''
    if (-not (Test-AZCanEditPersonal)) { [System.Windows.Forms.MessageBox]::Show("O administrador desativou a remoção de itens pessoais.", "Remover", "OK", "Information") | Out-Null; return }
    $shared = @((Get-AZEffectiveShared).SharedApps | Where-Object { $_.Name -eq $name }) | Select-Object -First 1
    if ($shared) {
        if (-not (Test-AZIsAdmin)) { [System.Windows.Forms.MessageBox]::Show("'$name' e um item compartilhado: somente administradores podem remove-lo.", "Remover", "OK", "Information") | Out-Null; return }
        if (-not (Confirm-Action "Remover '$name' dos itens COMPARTILHADOS (vale para todos após publicar)?`n(Isto não desinstala o programa.)")) { return }
        $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) | Where-Object { $_.Name -ne $name })
        Refresh-AZSoftwareList; Update-Status "Item compartilhado removido: $name (pendente de publicação)."
        return
    }
    $target = @($script:settings.CustomApps | Where-Object { $_.Name -eq $name }) | Select-Object -First 1
    if (-not $target) { [System.Windows.Forms.MessageBox]::Show("'$name' não é um item personalizado (itens padrão não podem ser removidos).", "Remover", "OK", "Information") | Out-Null; return }
    if (-not (Confirm-Action "Remover '$name' da lista de softwares personalizados?`n(Isto não desinstala o programa.)")) { return }
    $previousCustom = $script:settings.CustomApps
    $script:settings.CustomApps = @(@($script:settings.CustomApps) | Where-Object { $_.Name -ne $name })
    if (Save-AZSettings) { Refresh-AZSoftwareList; Update-Status "Item personalizado removido: $name." }
    else { $script:settings.CustomApps = $previousCustom }
}

# ===================================================================================
# ACESSO (login / perfis) E CONFIGURACAO COMPARTILHADA VIA GITHUB
#   Perfis: Usuario (padrao, sem login) e Admin.
#   Arquivo compartilhado no repositorio: shared-config.json (+ .sha256), com:
#     Policy (regras), Admins (usuario + hash PBKDF2 da senha) e SharedApps (softwares/links de todos).
#   Todos baixam o arquivo ao abrir (hash SHA256 conferido; sem rede usa o ultimo cache).
#   O Admin edita localmente e usa "Publicar" (grava os arquivos na pasta do repositorio e, se
#   confirmar, faz git add/commit/push). Quem controla a escrita de verdade e o acesso ao repositorio.
# ===================================================================================
$script:session = @{ Role = 'Usuário'; User = '' }
$script:sharedConfig = $null     # configuracao efetiva (repositorio ou cache)
$script:sharedDraft  = $null     # alteracoes do admin ainda NAO publicadas
$script:sharedCacheFile = Join-Path $script:settingsDir "shared-config.cache.json"
$script:loginFails = 0
$script:loginLockUntil = [datetime]::MinValue

function New-AZSharedConfig {
    return @{ SchemaVersion = 1; UpdatedAt = ""; UpdatedBy = ""; Policy = @{ AllowUserCustomApps = $true }; Admins = @(); SharedApps = @() }
}

function Copy-AZHashtable($o) {
    $h = @{}
    if ($null -eq $o) { return $h }
    if ($o -is [System.Collections.IDictionary]) { foreach ($k in $o.Keys) { $h["$k"] = $o[$k] } }
    else { foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value } }
    return $h
}

function ConvertTo-AZSharedEntry($o) {
    # Valida e normaliza um item vindo do repositorio (dado nao confiavel). Retorna $null se invalido.
    if ($null -eq $o) { return $null }
    $h = Copy-AZHashtable $o
    $name = ("$($h.Name)" -replace '[\x00-\x1F]', '').Trim()
    if ($name.Length -lt 2 -or $name.Length -gt 60) { return $null }
    $kind = "$($h.Kind)"
    if ($kind -notin @('choco', 'url', 'web')) { return $null }
    $e = @{ Kind = $kind; Name = $name }
    $uri = $null
    if ($kind -eq 'web') {
        $link = "$($h.Url)".Trim()
        if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @('http', 'https')) { return $null }
        $e.Url = $link
        return $e
    }
    $e.Category = switch ("$($h.Category)") { 'Recommended' { 'Recommended' } 'Remote' { 'Remote' } default { 'Optional' } }
    $exe = "$($h.Executable)".Trim()
    if ($exe -and $exe -notmatch '^[\w\-. ()+]+\.exe$') { return $null }
    $e.Executable = $exe
    if ($kind -eq 'choco') {
        $id = "$($h.ChocoPackage)".Trim()
        if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9._\-]{0,99}$') { return $null }
        $e.ChocoPackage = $id
    } else {
        $link = "$($h.Url)".Trim()
        if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { return $null }
        if ([System.IO.Path]::GetFileName($uri.AbsolutePath) -notmatch '^[\w\-. ()]+\.(exe|msi)$') { return $null }
        # Item compartilhado por URL EXIGE SHA256 (executa em todas as maquinas)
        $sha = "$($h.Sha256)".Trim()
        if ($sha -notmatch '^[0-9A-Fa-f]{64}$') { return $null }
        $sa = "$($h.SilentArgs)" -replace '[\x00-\x1F]', ''
        if ($sa.Length -gt 200) { return $null }
        $e.Url = $link; $e.Sha256 = $sha; $e.SilentArgs = $sa.Trim()
    }
    return $e
}

function ConvertFrom-AZSharedJson([string]$text) {
    # Retorna a configuracao normalizada (hashtable) ou $null se o JSON for invalido
    try {
        $j = ($text.TrimStart([char]0xFEFF)) | ConvertFrom-Json -ErrorAction Stop
        $c = New-AZSharedConfig
        $c.UpdatedAt = "$($j.UpdatedAt)"; $c.UpdatedBy = "$($j.UpdatedBy)"
        if ($null -ne $j.Policy -and $null -ne $j.Policy.AllowUserCustomApps) { $c.Policy.AllowUserCustomApps = [bool]$j.Policy.AllowUserCustomApps }
        $admins = New-Object System.Collections.Generic.List[object]
        foreach ($a in @($j.Admins)) {
            if ($null -eq $a) { continue }
            $h = Copy-AZHashtable $a
            $it = 0; [void][int]::TryParse("$($h.Iterations)", [ref]$it)
            if ("$($h.User)" -match '^[\w.\-@]{2,40}$' -and "$($h.Salt)" -match '^[A-Za-z0-9+/=]{16,64}$' -and "$($h.Hash)" -match '^[A-Za-z0-9+/=]{32,64}$' -and $it -ge 10000 -and $it -le 1000000) {
                $admins.Add(@{ User = "$($h.User)"; Salt = "$($h.Salt)"; Iterations = $it; Hash = "$($h.Hash)" })
            }
        }
        $c.Admins = $admins.ToArray()
        $apps = New-Object System.Collections.Generic.List[object]
        foreach ($s in @($j.SharedApps)) { $n = ConvertTo-AZSharedEntry $s; if ($n) { $apps.Add($n) } }
        $c.SharedApps = $apps.ToArray()
        return $c
    } catch { return $null }
}

function Get-AZEffectiveShared {
    # O admin enxerga as alteracoes pendentes (rascunho); os demais, so o que esta publicado
    if ($script:session.Role -eq 'Admin' -and $script:sharedDraft) { return $script:sharedDraft }
    if ($script:sharedConfig) { return $script:sharedConfig }
    return (New-AZSharedConfig)
}

function Get-AZDraft {
    if (-not $script:sharedDraft) {
        $src = if ($script:sharedConfig) { $script:sharedConfig } else { New-AZSharedConfig }
        $script:sharedDraft = @{
            SchemaVersion = 1; UpdatedAt = "$($src.UpdatedAt)"; UpdatedBy = "$($src.UpdatedBy)"
            Policy = @{ AllowUserCustomApps = [bool]$src.Policy.AllowUserCustomApps }
            Admins = @(@($src.Admins) | ForEach-Object { Copy-AZHashtable $_ })
            SharedApps = @(@($src.SharedApps) | ForEach-Object { Copy-AZHashtable $_ })
        }
    }
    return $script:sharedDraft
}

function Test-AZIsAdmin { return ($script:session.Role -eq 'Admin') }

function Test-AZCanEditPersonal {
    if (Test-AZIsAdmin) { return $true }
    $s = Get-AZEffectiveShared
    return [bool]$s.Policy.AllowUserCustomApps
}

# --- Senhas: PBKDF2 (Rfc2898) com salt aleatorio; comparacao em tempo constante ---
function New-AZPasswordRecord([string]$User, [string]$Password) {
    $salt = New-Object byte[] 16
    $rng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
    try { $rng.GetBytes($salt) } finally { $rng.Dispose() }
    $iter = 120000
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, $iter)
    try { $hash = $kdf.GetBytes(32) } finally { $kdf.Dispose() }
    return @{ User = $User; Salt = [Convert]::ToBase64String($salt); Iterations = $iter; Hash = [Convert]::ToBase64String($hash) }
}

function Test-AZPasswordRecord($Record, [string]$Password) {
    try {
        $salt = [Convert]::FromBase64String("$($Record.Salt)")
        $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, [int]$Record.Iterations)
        try { $calc = $kdf.GetBytes(32) } finally { $kdf.Dispose() }
        $want = [Convert]::FromBase64String("$($Record.Hash)")
        if ($calc.Length -ne $want.Length) { return $false }
        $diff = 0
        for ($i = 0; $i -lt $calc.Length; $i++) { $diff = $diff -bor ($calc[$i] -bxor $want[$i]) }
        return ($diff -eq 0)
    } catch { return $false }
}

# --- Download / cache da configuracao compartilhada ---
function Set-AZSharedFromText([string]$Text, [bool]$WriteCache) {
    $c = ConvertFrom-AZSharedJson $Text
    if (-not $c) { return $false }
    $script:sharedConfig = $c
    if ($WriteCache) {
        try {
            if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
            [System.IO.File]::WriteAllText($script:sharedCacheFile, $Text, (New-Object System.Text.UTF8Encoding($false)))
        } catch { }
    }
    return $true
}

function Load-AZSharedCache {
    Load-AZDraft   # alteracoes de admin ainda nao publicadas (se houver)
    try {
        if (Test-Path -LiteralPath $script:sharedCacheFile) {
            [void](Set-AZSharedFromText ([System.IO.File]::ReadAllText($script:sharedCacheFile)) $false)
        }
    } catch { }
}

function Start-AZSharedSync {
    $readBase = "$($script:settings.SharedBaseUrl)".Trim().TrimEnd('/')
    if ($readBase -notmatch '^https://') { $readBase = $script:config.UpdateBaseUrl }
    Start-AZAsync -ArgumentList @($readBase) -Work {
        param($base)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $get = {
            param($u)
            $r = [System.Net.HttpWebRequest]::Create($u)
            $r.Timeout = 8000; $r.ReadWriteTimeout = 8000; $r.UserAgent = "Mozilla/5.0"
            $resp = $r.GetResponse()
            try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms); ,$ms.ToArray() } finally { $resp.Close() }
        }
        $rnd = Get-Random
        try { $bytes = & $get "$base/shared-config.json?v=$rnd" }
        catch [System.Net.WebException] {
            if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) { return @{ Status = 'NoFile' } }
            throw
        }
        $hashBytes = & $get "$base/shared-config.json.sha256?v=$rnd"
        $expected = ([System.Text.Encoding]::UTF8.GetString($hashBytes).TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $actual = ([BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($expected -notmatch '^[0-9a-f]{64}$' -or $expected -ne $actual) { throw "hash SHA256 da configuração compartilhada não confere (arquivo ignorado)." }
        return @{ Status = 'Ok'; Text = [System.Text.Encoding]::UTF8.GetString($bytes) }
    } -OnDone {
        param($r)
        $res = if ($r -and $r.Count -gt 0) { $r[0] } else { $null }
        if ($res -and $res.Status -eq 'Ok') {
            if (Set-AZSharedFromText "$($res.Text)" $true) {
                $n = @($script:sharedConfig.SharedApps).Count
                Update-Status "Configuração compartilhada carregada do repositório ($n item(ns) compartilhado(s))."
                Refresh-AZSoftwareList
                Update-AZAccessUi
            } else { Update-Status "AVISO: configuração compartilhada inválida; mantida a anterior." }
        } else {
            Update-Status "Nenhuma configuração compartilhada publicada no repositório ainda."
        }
    } -OnError {
        param($m)
        Update-Status "AVISO: não foi possível atualizar a configuração compartilhada ($m). Usando o último cache."
    }
}

# --- Dialogo de credenciais (Login / Criar admin / Trocar senha) ---
function Show-AZCredentialDialog {
    param([string]$Title, [ValidateSet('Login', 'Create', 'Password')][string]$Mode = 'Login', [string]$Hint = "")
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title; $dlg.FormBorderStyle = "FixedDialog"; $dlg.StartPosition = "CenterParent"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $y = 15
    $ctl = @{}
    if ($Hint) {
        $lh = New-AZUiLabel $Hint 15 $y 340; $lh.Height = 48; $lh.TextAlign = "TopLeft"; $dlg.Controls.Add($lh); $y += 55
    }
    if ($Mode -ne 'Password') {
        $dlg.Controls.Add((New-AZUiLabel "Usuário:" 15 $y 100))
        $ctl.User = New-Object System.Windows.Forms.TextBox; $ctl.User.Location = New-Object System.Drawing.Point(120, $y); $ctl.User.Width = 235; $ctl.User.MaxLength = 40
        $dlg.Controls.Add($ctl.User); $y += 35
    }
    $dlg.Controls.Add((New-AZUiLabel "Senha:" 15 $y 100))
    $ctl.Pwd = New-Object System.Windows.Forms.TextBox; $ctl.Pwd.Location = New-Object System.Drawing.Point(120, $y); $ctl.Pwd.Width = 235; $ctl.Pwd.UseSystemPasswordChar = $true; $ctl.Pwd.MaxLength = 100
    $dlg.Controls.Add($ctl.Pwd); $y += 35
    if ($Mode -ne 'Login') {
        $dlg.Controls.Add((New-AZUiLabel "Confirmar senha:" 15 $y 105))
        $ctl.Pwd2 = New-Object System.Windows.Forms.TextBox; $ctl.Pwd2.Location = New-Object System.Drawing.Point(120, $y); $ctl.Pwd2.Width = 235; $ctl.Pwd2.UseSystemPasswordChar = $true; $ctl.Pwd2.MaxLength = 100
        $dlg.Controls.Add($ctl.Pwd2); $y += 35
    }
    $ok = New-AZUiButton "OK" 160 ($y + 5) 90; $cancel = New-AZUiButton "Cancelar" 260 ($y + 5) 95
    $dlg.Controls.AddRange(@($ok, $cancel))
    $dlg.ClientSize = New-Object System.Drawing.Size(375, ($y + 50))
    $dlg.AcceptButton = $ok; $dlg.CancelButton = $cancel
    $script:credCtl = $ctl; $script:credMode = $Mode; $script:credResult = $null; $script:credDlg = $dlg
    $ok.Add_Click({
        $c = $script:credCtl
        $u = if ($c.User) { $c.User.Text.Trim() } else { "" }
        if ($script:credMode -ne 'Password' -and $u -notmatch '^[\w.\-@]{2,40}$') { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "Usuário inválido (2 a 40 caracteres: letras, números, . _ - @).", "Credenciais", "OK", "Warning") | Out-Null; return }
        if ($script:credMode -ne 'Login') {
            if ($c.Pwd.Text.Length -lt 8) { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "A senha deve ter pelo menos 8 caracteres.", "Credenciais", "OK", "Warning") | Out-Null; return }
            if ($c.Pwd.Text -ne $c.Pwd2.Text) { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "As senhas não conferem.", "Credenciais", "OK", "Warning") | Out-Null; return }
        } elseif ($c.Pwd.Text.Length -eq 0) { return }
        $script:credResult = @{ User = $u; Password = $c.Pwd.Text }
        $script:credDlg.Close()
    })
    $cancel.Add_Click({ $script:credDlg.Close() })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
    $r = $script:credResult
    $script:credResult = $null; $script:credCtl = $null
    return $r
}

function Update-AZAccessUi {
    if ($accessButton) {
        $accessButton.Text = if (Test-AZIsAdmin) { "Admin: $($script:session.User)" } else { "Entrar" }
        $toolTipAccess.SetToolTip($accessButton, $(if (Test-AZIsAdmin) { "Perfil Administrador. Clique para o menu." } else { "Perfil Usuário. Clique para entrar como administrador." }))
    }
    $can = Test-AZCanEditPersonal
    if ($addCustomButton)    { $addCustomButton.Enabled = $can }
    if ($removeCustomButton) { $removeCustomButton.Enabled = $can }
}

# --- Rascunho local: alteracoes compartilhadas ainda NAO publicadas (sobrevive ao fechar o AZTools) ---
$script:sharedDraftFile = Join-Path $script:settingsDir "shared-draft.json"

function ConvertTo-AZSharedJson($d, [string]$By) {
    $obj = [ordered]@{
        SchemaVersion = 1
        UpdatedAt = (Get-Date).ToString("s"); UpdatedBy = $By
        Policy = [ordered]@{ AllowUserCustomApps = [bool]$d.Policy.AllowUserCustomApps }
        Admins = @(@($d.Admins) | ForEach-Object { [ordered]@{ User = $_.User; Salt = $_.Salt; Iterations = [int]$_.Iterations; Hash = $_.Hash } })
        SharedApps = @(@($d.SharedApps) | ForEach-Object { $x = [ordered]@{}; foreach ($k in ($_.Keys | Sort-Object)) { $x[$k] = $_[$k] }; $x })
    }
    return (ConvertTo-Json -InputObject $obj -Depth 6).Replace("`r`n", "`n") + "`n"
}

function Get-AZSharedFingerprint($c) {
    # Conteudo comparavel (sem data/autor): serve para saber se o rascunho difere do que ja esta publicado
    if (-not $c) { return "" }
    $x = ConvertTo-AZSharedJson $c ""
    return ($x -replace '"UpdatedAt":\s*"[^"]*",?', '' -replace '"UpdatedBy":\s*"[^"]*",?', '')
}

function Save-AZDraft {
    try {
        if (-not $script:sharedDraft) { return }
        if ((Get-AZSharedFingerprint $script:sharedDraft) -eq (Get-AZSharedFingerprint $script:sharedConfig)) {
            # Igual ao publicado: nao ha nada pendente
            if (Test-Path -LiteralPath $script:sharedDraftFile) { Remove-Item -LiteralPath $script:sharedDraftFile -Force }
            return
        }
        if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
        [System.IO.File]::WriteAllText($script:sharedDraftFile, (ConvertTo-AZSharedJson $script:sharedDraft $script:session.User), (New-Object System.Text.UTF8Encoding($false)))
    } catch { Update-Status "AVISO: não foi possível salvar o rascunho local: $($_.Exception.Message)" }
}

function Clear-AZDraft {
    $script:sharedDraft = $null
    try { if (Test-Path -LiteralPath $script:sharedDraftFile) { Remove-Item -LiteralPath $script:sharedDraftFile -Force } } catch { }
}

function Load-AZDraft {
    try {
        if (Test-Path -LiteralPath $script:sharedDraftFile) {
            $c = ConvertFrom-AZSharedJson ([System.IO.File]::ReadAllText($script:sharedDraftFile))
            if ($c) { $script:sharedDraft = $c }
        }
    } catch { }
}

# --- Git: chave SSH, repositorio, branch e autor vem das Configuracoes ---
function Get-AZGitEnv([string]$KeyPath = $null) {
    if ($null -eq $KeyPath) { $KeyPath = "$($script:settings.GitSshKeyPath)" }
    $KeyPath = $KeyPath.Trim()
    $ssh = "ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new"
    if ($KeyPath) { $ssh = "ssh -i `"$($KeyPath -replace '\\', '/')`" -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=accept-new" }
    return @{ GIT_SSH_COMMAND = $ssh; GIT_TERMINAL_PROMPT = '0' }   # BatchMode/TERMINAL_PROMPT: nunca fica esperando senha
}

function Invoke-AZGit {
    param([string[]]$Arguments, [string]$RepoDir = "", [int]$TimeoutSec = 90)
    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if (-not $git) { throw "Git não encontrado. Instale o Git for Windows (ex.: choco install git) e tente novamente." }
    $a = New-Object System.Collections.Generic.List[string]
    if ($RepoDir) { $a.Add('-C'); $a.Add($RepoDir) }
    $name = "$($script:settings.GitAuthorName)".Trim(); $mail = "$($script:settings.GitAuthorEmail)".Trim()
    if ($name) { $a.Add('-c'); $a.Add("user.name=$name") }
    if ($mail) { $a.Add('-c'); $a.Add("user.email=$mail") }
    foreach ($x in $Arguments) { $a.Add($x) }
    return (Invoke-NativeCapture -FilePath $git.Source -Arguments $a.ToArray() -TimeoutSec $TimeoutSec -Environment (Get-AZGitEnv))
}

# --- Chave SSH do git: importar um arquivo existente, gerar uma nova ou copiar a chave publica (para cadastrar no GitHub) ---
function Get-AZKeyDir {
    $d = Join-Path $env:LOCALAPPDATA "AZTools\keys"
    if (-not (Test-Path -LiteralPath $d)) { New-Item -Path $d -ItemType Directory -Force | Out-Null }
    return $d
}

function Protect-AZKeyFile([string]$Path) {
    # o OpenSSH recusa chave privada legivel por outros usuarios: deixa so o usuario atual (e SYSTEM) com acesso
    & icacls.exe $Path /inheritance:r /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" "*S-1-5-18:(F)" | Out-Null
}

function Get-AZSshKeygen {
    $c = Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @("$env:ProgramFiles\Git\usr\bin\ssh-keygen.exe", "${env:ProgramFiles(x86)}\Git\usr\bin\ssh-keygen.exe")) { if (Test-Path -LiteralPath $p) { return $p } }
    return $null
}

function Import-AZSshKey([string]$Source) {
    # copia a chave privada escolhida para a pasta protegida do AZTools e devolve o novo caminho
    if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) { throw "Arquivo não encontrado: $Source" }
    $fi = Get-Item -LiteralPath $Source
    if ($fi.Length -gt 20KB) { throw "O arquivo é grande demais para ser uma chave SSH." }
    $text = [System.IO.File]::ReadAllText($Source)
    if ($text -notmatch '-----BEGIN [A-Z ]*PRIVATE KEY-----') { throw "Esse arquivo não parece uma chave SSH privada (esperado: '-----BEGIN ... PRIVATE KEY-----'). Não escolha o arquivo .pub." }
    $dest = Join-Path (Get-AZKeyDir) "aztools_git"
    if (Test-Path -LiteralPath $dest) { & icacls.exe $dest /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" | Out-Null }
    $lf = $text -replace "`r`n", "`n"; if (-not $lf.EndsWith("`n")) { $lf += "`n" }   # o OpenSSH exige quebras de linha LF e termino em nova linha
    [System.IO.File]::WriteAllText($dest, $lf, (New-Object System.Text.UTF8Encoding($false)))
    Protect-AZKeyFile $dest
    $pubSrc = "$Source.pub"
    if (Test-Path -LiteralPath $pubSrc) { Copy-Item -LiteralPath $pubSrc -Destination "$dest.pub" -Force }
    return $dest
}

function New-AZSshKey {
    # gera um par ed25519 sem senha na pasta protegida; devolve o caminho da chave privada
    $kg = Get-AZSshKeygen
    if (-not $kg) { throw "ssh-keygen não encontrado. Instale o 'Cliente OpenSSH' do Windows ou o Git for Windows." }
    $dest = Join-Path (Get-AZKeyDir) "aztools_git"
    foreach ($f in @($dest, "$dest.pub")) { if (Test-Path -LiteralPath $f) { & icacls.exe $f /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" | Out-Null; Remove-Item -LiteralPath $f -Force } }
    $r = Invoke-NativeCapture -FilePath $kg -Arguments @('-t', 'ed25519', '-N', '', '-C', "aztools@$($env:COMPUTERNAME)", '-f', $dest) -TimeoutSec 30
    if ($r.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $dest)) { throw "ssh-keygen falhou: $((@($r.ErrLines) + @($r.Lines) | Where-Object { $_ } | Select-Object -Last 2) -join ' ')" }
    Protect-AZKeyFile $dest
    return $dest
}

function Get-AZSshPublicKey([string]$KeyPath) {
    # le a chave publica ao lado da privada; se nao houver .pub, deriva da privada com ssh-keygen -y
    if (-not $KeyPath -or -not (Test-Path -LiteralPath $KeyPath)) { throw "Escolha, importe ou gere a chave SSH primeiro." }
    if (Test-Path -LiteralPath "$KeyPath.pub") { return ([System.IO.File]::ReadAllText("$KeyPath.pub")).Trim() }
    $kg = Get-AZSshKeygen
    if (-not $kg) { throw "Não há arquivo .pub e o ssh-keygen não foi encontrado para derivar a chave pública." }
    $r = Invoke-NativeCapture -FilePath $kg -Arguments @('-y', '-f', $KeyPath) -TimeoutSec 20
    $pub = @($r.Lines | Where-Object { $_ -match '^(ssh-|ecdsa-)' }) | Select-Object -First 1
    if ($r.ExitCode -ne 0 -or -not $pub) { throw "Não foi possível obter a chave pública (a chave pode ter senha)." }
    return "$pub".Trim()
}

function Test-AZGitConnection {
    # Usada pelo Configurador com os valores digitados na tela (ainda nao salvos)
    param([string]$Url, [string]$Branch, [string]$KeyPath)
    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if (-not $git) { return @{ Ok = $false; Message = "Git não encontrado (instale o Git for Windows)." } }
    if (-not $Url) { return @{ Ok = $false; Message = "Informe o endereço do repositório remoto." } }
    if (-not $Branch) { $Branch = 'main' }
    if ($KeyPath -and -not (Test-Path -LiteralPath $KeyPath -PathType Leaf)) { return @{ Ok = $false; Message = "Arquivo da chave SSH não encontrado: $KeyPath" } }
    try {
        $r = Invoke-NativeCapture -FilePath $git.Source -Arguments @('ls-remote', '--heads', '--', $Url, $Branch) -TimeoutSec 30 -Environment (Get-AZGitEnv $KeyPath)
        if ($r.ExitCode -eq 0 -and @($r.Lines).Count -gt 0) { return @{ Ok = $true; Message = "Conexão OK: o repositório respondeu e a branch '$Branch' existe." } }
        if ($r.ExitCode -eq 0) { return @{ Ok = $false; Message = "Conectou, mas a branch '$Branch' não existe nesse repositório." } }
        $why = (@($r.ErrLines) | Where-Object { $_ } | Select-Object -First 2) -join ' '
        return @{ Ok = $false; Message = "Falha ($($r.ExitCode)): $why" }
    } catch { return @{ Ok = $false; Message = "Falha: $($_.Exception.Message)" } }
}

function Resolve-AZRepo {
    # Pasta local do repositorio: a configurada, ou clona do endereco remoto das Configuracoes
    $repo = "$($script:settings.RepoPath)".Trim()
    if ($repo -and (Test-Path -LiteralPath (Join-Path $repo ".git"))) { return $repo }
    $url = "$($script:settings.GitRemoteUrl)".Trim()
    $branch = "$($script:settings.GitBranch)".Trim(); if (-not $branch) { $branch = 'main' }
    if ($url) {
        $target = if ($repo) { $repo } else { Join-Path $env:LOCALAPPDATA "AZTools\repo" }
        $hasFiles = (Test-Path -LiteralPath $target) -and (@(Get-ChildItem -LiteralPath $target -Force -ErrorAction SilentlyContinue).Count -gt 0)
        if (-not $hasFiles -and (Confirm-Action "Não há copia local do repositório.`n`nClonar agora?`n$url`npara: $target")) {
            Update-Status "Clonando $url (branch $branch)..."
            $r = Invoke-AZGit -Arguments @('clone', '--branch', $branch, '--', $url, $target) -TimeoutSec 300
            if ($r.ExitCode -eq 0 -and (Test-Path -LiteralPath (Join-Path $target ".git"))) {
                $script:settings.RepoPath = $target; [void](Save-AZSettings)
                Update-Status "Repositório clonado em $target."
                return $target
            }
            $why = (@($r.ErrLines) + @($r.Lines) | Where-Object { $_ } | Select-Object -Last 3) -join ' | '
            [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível clonar o repositório.`n`n$why`n`nConfira o endereço e a chave SSH em Configurações (engrenagem) > Repositório Git.", "Publicar", "OK", "Error") | Out-Null
            return $null
        }
    }
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.Description = "Selecione a pasta do repositório local do AZTools (a que contem a pasta .git)"
    if ($fb.ShowDialog($form) -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    if (-not (Test-Path -LiteralPath (Join-Path $fb.SelectedPath ".git"))) { [System.Windows.Forms.MessageBox]::Show($form, "Essa pasta não é um repositório git (sem .git).", "Publicar", "OK", "Warning") | Out-Null; return $null }
    $script:settings.RepoPath = $fb.SelectedPath; [void](Save-AZSettings)
    return $fb.SelectedPath
}

function Invoke-AZLogin {
    if ([datetime]::Now -lt $script:loginLockUntil) {
        $s = [int]($script:loginLockUntil - [datetime]::Now).TotalSeconds
        [System.Windows.Forms.MessageBox]::Show($form, "Muitas tentativas. Aguarde $s s.", "Login", "OK", "Warning") | Out-Null; return
    }
    # Admins publicados + admins criados neste PC e ainda nao publicados (rascunho salvo em disco)
    $pub = @($script:sharedConfig.Admins | Where-Object { $_ })
    $admins = @($pub) + @($script:sharedDraft.Admins | Where-Object { $a = $_; $a -and -not (@($pub | Where-Object { $_.User -ieq $a.User }).Count -gt 0) })
    if ($admins.Count -eq 0) {
        $r = Show-AZCredentialDialog -Title "Criar administrador inicial" -Mode Create -Hint "Nenhum administrador cadastrado. Crie o primeiro; ele fica salvo neste PC e, ao PUBLICAR, vai para o repositório git e vale para todos."
        if (-not $r) { return }
        $d = Get-AZDraft
        $d.Admins = @(@($d.Admins) + (New-AZPasswordRecord $r.User $r.Password))
        $script:session = @{ Role = 'Admin'; User = $r.User }
        Save-AZDraft
        Update-AZAccessUi; Refresh-AZSoftwareList
        Update-Status "Administrador '$($r.User)' criado e salvo neste PC (ainda não publicado no git)."
        Publish-AZAdminChange "administrador '$($r.User)' criado"
        return
    }
    $r = Show-AZCredentialDialog -Title "Entrar como administrador" -Mode Login
    if (-not $r) { return }
    $rec = @($admins | Where-Object { $_.User -ieq $r.User }) | Select-Object -First 1
    # Mesmo custo de verificacao quando o usuario nao existe (nao revela quais usuarios existem)
    $dummy = @{ Salt = [Convert]::ToBase64String((New-Object byte[] 16)); Iterations = 120000; Hash = [Convert]::ToBase64String((New-Object byte[] 32)) }
    $valid = if ($rec) { Test-AZPasswordRecord $rec $r.Password } else { [void](Test-AZPasswordRecord $dummy $r.Password); $false }
    if ($valid) {
        $script:loginFails = 0
        $script:session = @{ Role = 'Admin'; User = "$($rec.User)" }
        Update-AZAccessUi; Refresh-AZSoftwareList
        Update-Status "Login realizado: perfil Administrador ($($rec.User))."
        if ($script:sharedDraft -and (Test-Path -LiteralPath $script:sharedDraftFile)) { Update-Status "AVISO: há alterações compartilhadas NÃO publicadas neste PC (menu Admin > Administração > Publicar)." }
        Play-AZSound "Success"
    } else {
        $script:loginFails++
        if ($script:loginFails -ge 5) { $script:loginLockUntil = [datetime]::Now.AddSeconds(60); $script:loginFails = 0 }
        Update-Status "AVISO: usuário ou senha inválidos."
        [System.Windows.Forms.MessageBox]::Show($form, "Usuário ou senha inválidos.", "Login", "OK", "Warning") | Out-Null
    }
}

function Invoke-AZLogout {
    # O rascunho nao publicado continua salvo em disco; so deixa de ser exibido para quem nao e admin
    $pending = [bool]($script:sharedDraft -and (Test-Path -LiteralPath $script:sharedDraftFile))
    $script:session = @{ Role = 'Usuário'; User = '' }
    Update-AZAccessUi; Refresh-AZSoftwareList
    Update-Status "Sessão encerrada: perfil Usuário.$(if ($pending) { ' Alteracoes nao publicadas continuam salvas neste PC.' })"
}

function Publish-AZAdminChange([string]$What) {
    # Mudancas em administradores valem para todos so depois de publicadas: publica na hora (sem pedir confirmacao).
    # Se o git nao estiver configurado/falhar, o rascunho continua salvo neste PC e o aviso de pendencia aparece.
    if (-not "$($script:settings.GitRemoteUrl)".Trim() -and -not "$($script:settings.RepoPath)".Trim()) {
        Update-Status "AVISO: Administradores: $What, mas o repositório git não está configurado (Configurações > Repositório Git). A alteração ficou salva só neste PC, PENDENTE de publicação."
        return
    }
    Update-Status "Administradores: $What. Publicando no repositório para valer em todos os computadores..."
    Publish-AZSharedConfig -Auto
}

function Publish-AZSharedConfig {
    param([switch]$Auto)
    if (-not (Test-AZIsAdmin)) { return }
    $d = Get-AZDraft
    if (@($d.Admins).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Cadastre pelo menos um administrador antes de publicar.", "Publicar", "OK", "Warning") | Out-Null; return }
    $branch = "$($script:settings.GitBranch)".Trim(); if (-not $branch) { $branch = 'main' }
    $remote = "$($script:settings.GitRemoteUrl)".Trim()
    if (-not $Auto -and -not (Confirm-Action "Publicar a configuração compartilhada no repositório?`n`nRepositorio: $(if ($remote) { $remote } else { '(pasta local configurada)' })`nBranch: $branch`n`nSera feito: pull, commit e push de shared-config.json e shared-config.json.sha256.`n(Endereço, chave e branch ficam em Configurações > Repositório Git.)")) { return }

    Save-AZDraft   # garante que nada se perde se o git falhar
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    try {
        $repo = Resolve-AZRepo
        if (-not $repo) { return }
        Update-Status "Publicando em $repo (branch $branch)..."

        # 1) traz o que ja esta no remoto (evita push rejeitado)
        $pull = Invoke-AZGit -Arguments @('pull', '--ff-only', 'origin', $branch) -RepoDir $repo -TimeoutSec 120
        if ($pull.ExitCode -ne 0) {
            $why = (@($pull.ErrLines) + @($pull.Lines) | Where-Object { $_ } | Select-Object -Last 4) -join "`n"
            throw "git pull falhou (código $($pull.ExitCode)):`n$why"
        }

        # 1b) se o remoto ja tem exatamente esta configuracao, nao gera commit so por causa da data
        $existingPath = Join-Path $repo "shared-config.json"
        if (Test-Path -LiteralPath $existingPath) {
            $existingText = [System.IO.File]::ReadAllText($existingPath)
            $ex = ConvertFrom-AZSharedJson $existingText
            if ($ex -and (Get-AZSharedFingerprint $ex) -eq (Get-AZSharedFingerprint $d)) {
                [void](Set-AZSharedFromText $existingText $true)
                Clear-AZDraft; Refresh-AZSoftwareList
                Update-Status "O repositório já tem exatamente esta configuração: nada a publicar."
                if (-not $Auto) { [System.Windows.Forms.MessageBox]::Show($form, "O repositório já está atualizado com esta configuração. Nada novo para publicar.", "Publicar", "OK", "Information") | Out-Null }
                return
            }
        }

        # 2) grava os arquivos (LF; o hash e do arquivo exatamente como vai para o GitHub)
        $json = ConvertTo-AZSharedJson $d $script:session.User
        $enc = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText((Join-Path $repo "shared-config.json"), $json, $enc)
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hash = ([BitConverter]::ToString($sha.ComputeHash($enc.GetBytes($json))) -replace '-', '').ToLower()
        [System.IO.File]::WriteAllText((Join-Path $repo "shared-config.json.sha256"), "$hash`n", $enc)

        # 3) add / commit / push
        $add = Invoke-AZGit -Arguments @('add', '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
        if ($add.ExitCode -ne 0) { throw "git add falhou: $((@($add.ErrLines) | Select-Object -First 2) -join ' ')" }
        $st = Invoke-AZGit -Arguments @('status', '--porcelain', '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
        if (@($st.Lines | Where-Object { $_ }).Count -gt 0) {
            $c = Invoke-AZGit -Arguments @('commit', '-m', "Atualiza configuração compartilhada do AZTools ($($script:session.User))", '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
            if ($c.ExitCode -ne 0) { throw "git commit falhou:`n$((@($c.ErrLines) + @($c.Lines) | Where-Object { $_ } | Select-Object -Last 3) -join "`n")" }
            Update-Status "   git: commit criado."
        } else { Update-Status "   git: nada novo para commitar (o repositório já tem esta configuração)." }
        $p = Invoke-AZGit -Arguments @('push', 'origin', "HEAD:refs/heads/$branch") -RepoDir $repo -TimeoutSec 120
        foreach ($l in @($p.ErrLines) + @($p.Lines)) { if ($l) { Update-Status "   git: $l" } }
        if ($p.ExitCode -ne 0) { throw "git push falhou (código $($p.ExitCode)):`n$((@($p.ErrLines) | Where-Object { $_ } | Select-Object -Last 4) -join "`n")" }

        # 4) pronto: o publicado passa a ser a configuracao efetiva e o rascunho some
        [void](Set-AZSharedFromText $json $true)
        Clear-AZDraft
        Refresh-AZSoftwareList
        Update-Status "Configuração compartilhada PUBLICADA no git. Os demais usuários recebem ao abrir o AZTools."
        if (-not $Auto) { [System.Windows.Forms.MessageBox]::Show($form, "Configuração publicada com sucesso no repositório (branch $branch).`n`nOs demais usuários recebem ao abrir o AZTools (o GitHub pode levar alguns minutos para refletir).", "Publicar", "OK", "Information") | Out-Null }
    } catch {
        Update-Status "ERRO ao publicar: $($_.Exception.Message)"
        [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível publicar no git.`n`n$($_.Exception.Message)`n`nNada foi perdido: o rascunho (admins e itens) continua salvo neste PC.`nConfira endereço, chave SSH e branch em Configurações (engrenagem) > Repositório Git.", "Publicar", "OK", "Error") | Out-Null
    } finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
}

function Show-AZAdmin {
    if (-not (Test-AZIsAdmin)) { return }
    [void](Get-AZDraft)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Administração (configuração compartilhada)"; $dlg.Size = New-Object System.Drawing.Size(640, 560)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:admUi = $ui

    $g1 = New-Object System.Windows.Forms.GroupBox; $g1.Text = "Softwares e links compartilhados (valem para todos)"; $g1.Location = New-Object System.Drawing.Point(10, 8); $g1.Size = New-Object System.Drawing.Size(605, 215)
    $ui.List = New-Object System.Windows.Forms.ListView; $ui.List.View = "Details"; $ui.List.FullRowSelect = $true; $ui.List.Location = New-Object System.Drawing.Point(10, 22); $ui.List.Size = New-Object System.Drawing.Size(585, 150)
    [void]$ui.List.Columns.Add("Nome", 250); [void]$ui.List.Columns.Add("Tipo", 110); [void]$ui.List.Columns.Add("Categoria", 200)
    $bAdd = New-AZUiButton "Adicionar..." 10 180 130; $bDel = New-AZUiButton "Remover selecionado" 150 180 160
    $g1.Controls.AddRange(@($ui.List, $bAdd, $bDel))

    $g2 = New-Object System.Windows.Forms.GroupBox; $g2.Text = "Regras"; $g2.Location = New-Object System.Drawing.Point(10, 230); $g2.Size = New-Object System.Drawing.Size(605, 60)
    $ui.Allow = New-Object System.Windows.Forms.CheckBox; $ui.Allow.Text = "Permitir que usuários (sem admin) adicionem/removam seus proprios softwares e links"; $ui.Allow.Location = New-Object System.Drawing.Point(15, 24); $ui.Allow.Width = 575
    $g2.Controls.Add($ui.Allow)

    $g3 = New-Object System.Windows.Forms.GroupBox; $g3.Text = "Administradores"; $g3.Location = New-Object System.Drawing.Point(10, 297); $g3.Size = New-Object System.Drawing.Size(605, 140)
    $ui.Admins = New-Object System.Windows.Forms.ListBox; $ui.Admins.Location = New-Object System.Drawing.Point(10, 22); $ui.Admins.Size = New-Object System.Drawing.Size(250, 105)
    $bNewAdm = New-AZUiButton "Novo admin..." 275 22 140; $bPwd = New-AZUiButton "Trocar minha senha..." 275 55 170; $bDelAdm = New-AZUiButton "Remover admin" 275 88 140
    $g3.Controls.AddRange(@($ui.Admins, $bNewAdm, $bPwd, $bDelAdm))

    $ui.Info = New-AZUiLabel "" 10 445 605; $ui.Info.Height = 36; $ui.Info.TextAlign = "TopLeft"
    $bPub = New-AZUiButton "Publicar..." 345 488 130; $bClose = New-AZUiButton "Fechar" 485 488 130
    $dlg.Controls.AddRange(@($g1, $g2, $g3, $ui.Info, $bPub, $bClose))

    $script:admRefresh = {
        $d = Get-AZDraft; $u = $script:admUi
        Save-AZDraft   # tudo que muda aqui fica salvo neste PC ate ser publicado
        $u.List.BeginUpdate(); $u.List.Items.Clear()
        foreach ($a in @($d.SharedApps)) {
            $tipo = switch ($a.Kind) { 'choco' { 'Chocolatey' } 'url' { 'Instalador URL' } default { 'Link web' } }
            $cat = switch ($a.Category) { 'Recommended' { 'Recomendados' } 'Remote' { 'Acessos Remotos' } default { if ($a.Kind -eq 'web') { 'Atalhos da Web' } else { 'Opcionais' } } }
            $it = New-Object System.Windows.Forms.ListViewItem("$($a.Name)"); [void]$it.SubItems.Add($tipo); [void]$it.SubItems.Add($cat); $u.List.Items.Add($it) | Out-Null
        }
        $u.List.EndUpdate()
        $u.Admins.Items.Clear(); foreach ($a in @($d.Admins)) { [void]$u.Admins.Items.Add("$($a.User)") }
        $u.Allow.Checked = [bool]$d.Policy.AllowUserCustomApps
        $pend = if (Test-Path -LiteralPath $script:sharedDraftFile) { "HÁ ALTERAÇÕES NÃO PUBLICADAS (salvas neste PC): clique em Publicar. " } else { "Tudo publicado$(if ($script:sharedConfig.UpdatedAt) { " (última atualização: $($script:sharedConfig.UpdatedAt) por $($script:sharedConfig.UpdatedBy))" }). " }
        $u.Info.Text = "$($pend)Alterações de administradores são publicadas automaticamente. Publicar faz pull + commit + push de shared-config.json no repositório: $(if ($script:settings.GitRemoteUrl) { $script:settings.GitRemoteUrl } else { '(defina em Configuracoes)' }), branch $(if ($script:settings.GitBranch) { $script:settings.GitBranch } else { 'main' }). Endereço, chave SSH e pasta local: Configurações > Repositório Git."
    }
    $ui.Allow.Add_CheckedChanged({ (Get-AZDraft).Policy.AllowUserCustomApps = $script:admUi.Allow.Checked; Save-AZDraft; Update-AZAccessUi })
    $bAdd.Add_Click({ Show-AZAddSoftware -ForceShared; & $script:admRefresh })
    $bDel.Add_Click({
        $u = $script:admUi
        if ($u.List.SelectedItems.Count -eq 0) { return }
        $name = $u.List.SelectedItems[0].Text
        if (-not (Confirm-Action "Remover '$name' dos itens compartilhados?`n(Vale para todos após publicar. Não desinstala nada.)")) { return }
        $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) | Where-Object { $_.Name -ne $name })
        Refresh-AZSoftwareList; & $script:admRefresh
    })
    $bNewAdm.Add_Click({
        $r = Show-AZCredentialDialog -Title "Novo administrador" -Mode Create
        if (-not $r) { return }
        $d = Get-AZDraft
        if (@($d.Admins | Where-Object { $_.User -ieq $r.User }).Count -gt 0) { [System.Windows.Forms.MessageBox]::Show($script:admUi.Dialog, "Esse usuário já existe.", "Admin", "OK", "Warning") | Out-Null; return }
        $d.Admins = @(@($d.Admins) + (New-AZPasswordRecord $r.User $r.Password)); & $script:admRefresh
        Publish-AZAdminChange "administrador '$($r.User)' criado"; & $script:admRefresh
    })
    $bPwd.Add_Click({
        $r = Show-AZCredentialDialog -Title "Trocar minha senha" -Mode Password
        if (-not $r) { return }
        $d = Get-AZDraft; $me = $script:session.User
        $d.Admins = @(@($d.Admins | ForEach-Object { if ($_.User -ieq $me) { New-AZPasswordRecord $_.User $r.Password } else { $_ } })); & $script:admRefresh
        Publish-AZAdminChange "senha de '$me' alterada"; & $script:admRefresh
    })
    $bDelAdm.Add_Click({
        $u = $script:admUi; $sel = "$($u.Admins.SelectedItem)"
        if (-not $sel) { return }
        $d = Get-AZDraft
        if (@($d.Admins).Count -le 1) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Deve restar pelo menos um administrador.", "Admin", "OK", "Warning") | Out-Null; return }
        if ($sel -ieq $script:session.User) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Você não pode remover o próprio usuário logado.", "Admin", "OK", "Warning") | Out-Null; return }
        if (-not (Confirm-Action "Remover o administrador '$sel'?")) { return }
        $d.Admins = @(@($d.Admins) | Where-Object { $_.User -ine $sel }); & $script:admRefresh
        Publish-AZAdminChange "administrador '$sel' removido"; & $script:admRefresh
    })
    $bPub.Add_Click({ Publish-AZSharedConfig; & $script:admRefresh })
    $bClose.Add_Click({ $script:admUi.Dialog.Close() })
    & $script:admRefresh
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Get-AZControlPanelInfo([string]$Guid) {
    # Descricao oficial do Windows (InfoTip do item, no idioma do sistema); '@dll,-id' e resolvido com SHLoadIndirectString
    try {
        if (-not ('AZIndirect' -as [type])) {
            Add-Type -TypeDefinition 'using System;using System.Text;using System.Runtime.InteropServices;public static class AZIndirect{[DllImport("shlwapi.dll",CharSet=CharSet.Unicode)]public static extern int SHLoadIndirectString(string src,StringBuilder buf,int cch,IntPtr r);public static string Get(string s){var sb=new StringBuilder(1024);return SHLoadIndirectString(s,sb,sb.Capacity,IntPtr.Zero)==0?sb.ToString():null;}}'
        }
        $tip = (Get-ItemProperty -Path "Registry::HKEY_CLASSES_ROOT\CLSID\$Guid" -Name InfoTip -ErrorAction SilentlyContinue).InfoTip
        if ($tip) {
            $txt = if ("$tip" -like '@*') { [AZIndirect]::Get("$tip") } else { "$tip" }
            if (-not [string]::IsNullOrWhiteSpace($txt)) { return $txt.Trim() }
        }
    } catch { }
    return "Abre este item do Painel de Controle."
}

function Populate-GodModeList {
    $script:godModeItems = @()
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\ControlPanel\NameSpace"
    foreach ($k in @(Get-ChildItem $path -ErrorAction SilentlyContinue)) {
        $name = (Get-ItemProperty -Path $k.PSPath -Name '(default)' -ErrorAction SilentlyContinue).'(default)'
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        $script:godModeItems += @{ Name = $name; Command = "explorer.exe shell:::$($k.PSChildName)"; Info = (Get-AZControlPanelInfo $k.PSChildName) }
    }
    $script:godModeItems = @($script:godModeItems | Sort-Object { $_.Name })
    $fill = {
        param($text)
        $godModeListView.BeginUpdate(); $godModeListView.Items.Clear()
        foreach ($g in $script:godModeItems) {
            if ($text -and $g.Name -notlike "*$text*" -and $g.Info -notlike "*$text*") { continue }
            $item = New-Object System.Windows.Forms.ListViewItem($g.Name)
            [void]$item.SubItems.Add($g.Command); [void]$item.SubItems.Add($g.Info)
            [void]$godModeListView.Items.Add($item)
        }
        $godModeListView.EndUpdate()
    }
    & $fill ""
    $godModeListView.AutoResizeColumns(1)
    $godModeListView.Add_MouseDoubleClick({ if ($this.SelectedItems.Count -gt 0) { $cmd = $this.SelectedItems[0].SubItems[1].Text; try { $parts = $cmd -split ' ', 2; $exe = $parts[0]; $args = if ($parts.Count -gt 1) { $parts[1] } else { "" }; Start-Process -FilePath $exe -ArgumentList $args } catch {} } })
    $script:godModeFill = $fill
    $godModeSearchBox.Add_TextChanged({ & $script:godModeFill $this.Text })
}
function Set-CheckedStateOnControl { param($Control, $State); if ($Control -is [System.Windows.Forms.CheckedListBox]) { for ($i = 0; $i -lt $Control.Items.Count; $i++) { $Control.SetItemChecked($i, $State) } } elseif ($Control -is [System.Windows.Forms.TreeView]) { function Set-Node($nodes, $check) { foreach ($n in $nodes) { $n.Checked = $check; if ($n.Nodes.Count -gt 0) { Set-Node $n.Nodes $check } } }; Set-Node $Control.Nodes $State } elseif ($Control -is [System.Windows.Forms.ListView]) { $Control.Items | % { $_.Checked = $State } } }
function Sort-ListView {
    param($sender, $e)

    $listView = $sender
    $columnIndex = $e.Column

    if (-not $listView.Name) { return }

    # Garante que a variavel de estado exista antes de usa-la.
    if ($null -eq $script:listViewSortState) {
        $script:listViewSortState = @{}
    }
    if (-not $script:listViewSortState.ContainsKey($listView.Name)) {
        $script:listViewSortState[$listView.Name] = @{ Column = -1; Order = 'Ascending' }
    }

    # Determina a nova ordem de classificacao
    $currentSort = $script:listViewSortState[$listView.Name]
    if ($currentSort.Column -eq $columnIndex) {
        if ($currentSort.Order -eq 'Ascending') {
            $currentSort.Order = 'Descending'
        } else {
            $currentSort.Order = 'Ascending'
        }
    } else {
        $currentSort.Column = $columnIndex
        $currentSort.Order = 'Ascending'
    }

    # Cria uma lista de objetos personalizados para uma ordenacao segura e correta
    $itemsToSort = [System.Collections.ArrayList]::new()
    foreach ($item in $listView.Items) {
        $sortValue = $item.SubItems[$columnIndex].Text
        # Tenta converter o valor para um numero para ordenacao numerica
        $isNumeric, $numericValue = [decimal]::TryParse($sortValue, [ref]$null)
        
        $itemsToSort.Add([pscustomobject]@{
            SortKey = if ($isNumeric) { $numericValue } else { $sortValue }
            Item = $item
        }) | Out-Null
    }

    # Ordena a lista de objetos
    $sortedItems = $itemsToSort | Sort-Object -Property SortKey -Descending:($currentSort.Order -eq 'Descending')

    # Re-popula a lista com os itens ordenados
    $listView.BeginUpdate()
    $listView.Items.Clear()
    foreach ($sorted in $sortedItems) {
        $listView.Items.Add($sorted.Item) | Out-Null
    }
    $listView.EndUpdate()
}

function Start-Execution {
    param(
        [bool]$AllTabs = $false,
        [System.Collections.ArrayList]$CustomTasks = $null,
        [string]$Title = ""
    )
    
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)   # idem: nao para o timer de inatividade (nunca era religado)

    # Listas para organizar o que fazer
    $tasksToProcess = [System.Collections.ArrayList]::new()
    $interactiveTasksToRun = [System.Collections.ArrayList]::new()
    $backgroundTasksToRun = [System.Collections.ArrayList]::new()

    # Le o estado do novo checkbox "Parar na primeira falha"
    $stopOnFail = if ($stopOnFailCheckBox.Checked) { $true } else { $false }
    if (-not $Title) { $Title = if ($CustomTasks) { "Execução $($script:runSeq + 1)" } elseif ($AllTabs) { "Todas as abas" } else { "Aba: $($tabControl.SelectedTab.Text)" } }

    # --- ETAPA 1: Coletar todas as tarefas selecionadas na UI ---
    if ($CustomTasks) {
        $tasksToProcess.AddRange($CustomTasks)
    } else {
        $tabs = if ($AllTabs) { $tabControl.TabPages } else { @($tabControl.SelectedTab) }
        foreach ($tab in $tabs) {
            switch ($tab.Text) {
                "Sistema e Manutenção" {
                    $systemCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $systemTasks[$_] }) | Out-Null }
                    $maintenanceCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $maintenanceTasks[$_] }) | Out-Null }
                }
                "Recursos do Windows (Beta)" {
                    foreach ($item in $windowsFeaturesListView.CheckedItems) {
                        $featureName = $item.Text 
                        $currentStatus = $item.SubItems[1].Text

                        if ($currentStatus -eq 'Disabled') {
                            $actionBlock = [scriptblock]::Create(@"
                                Enable-WindowsOptionalFeature -Online -FeatureName '$featureName' -All -NoRestart -Verbose -ErrorAction Stop
                                `$status = Get-WindowsOptionalFeature -Online -FeatureName '$featureName'
                                if (`$status.RestartNeeded) { `$script:rebootRequired = `$true }
"@)
                            $tasksToProcess.Add(@{ Name = "Habilitando Recurso: $featureName"; Definition = $actionBlock }) | Out-Null
                        }
                        elseif ($currentStatus -eq 'Enabled') {
                            $actionBlock = [scriptblock]::Create(@"
                                Disable-WindowsOptionalFeature -Online -FeatureName '$featureName' -NoRestart -Verbose -ErrorAction Stop
                                `$status = Get-WindowsOptionalFeature -Online -FeatureName '$featureName'
                                if (`$status.RestartNeeded) { `$script:rebootRequired = `$true }
"@)
                            $tasksToProcess.Add(@{ Name = "Desabilitando Recurso: $featureName"; Definition = $actionBlock }) | Out-Null
                        }
                    }
                }
                "Personalização" {
                    $personalizationCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $personalizationTasks[$_] }) | Out-Null }
                }
                "Softwares" {
                    function Get-CheckedTreeNodes($nodes) { foreach ($node in $nodes) { if ($node.Checked -and $node.Nodes.Count -eq 0) { $node }; if ($node.Nodes.Count -gt 0) { Get-CheckedTreeNodes $node.Nodes } } }
                    Get-CheckedTreeNodes $appsTreeView.Nodes | ForEach-Object {
                        $taskName = if ($_.Tag) { [string]$_.Tag } else { $_.Text }
                        # CORREcaO: Verifica se a tarefa existe em appTasks ou shortcutTasks
                        if ($appTasks.Keys -contains $taskName) { $tasksToProcess.Add(@{ Name = $taskName; Definition = $appTasks[$taskName] }) | Out-Null }
                        elseif ($shortcutTasks.Keys -contains $taskName) { $tasksToProcess.Add(@{ Name = $taskName; Definition = $shortcutTasks[$taskName] }) | Out-Null }
                    }
                }
                "Otimização e Bloatware" {
                    $debloatCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $debloatTasks[$_] }) | Out-Null }
                }
                "Endpoint Security" {
                    $endpointSecurityCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $endpointSecurityTasks[$_] }) | Out-Null }
                }
            }
        }
    }

    if ($tasksToProcess.Count -eq 0) { return }

    # Execucoes simultaneas sao permitidas; avisa quando duas usariam o mesmo recurso (ex.: Chocolatey, Windows Update/DISM/SFC)
    $conf = @(Get-AZRunConflicts $tasksToProcess)
    if ($conf.Count -gt 0 -and -not (Confirm-Action "Outra execução em andamento já usa: $($conf -join ', ').`n`nRodar duas execuções que usam o mesmo recurso ao mesmo tempo pode causar erros ou travar esses programas.`n`nIniciar mesmo assim?" "Execuções simultâneas")) { $script:shutdownTimer.Start(); return }

    $script:interactiveFailed = $false
    Play-AZSound "Start"

    # --- ETAPA 2: Separar as tarefas entre Interativas e de Fundo ---
    foreach ($task in $tasksToProcess) {
        if ($task.Definition -is [hashtable] -and $task.Definition.ContainsKey('Interactive') -and $task.Definition.Interactive) {
            $interactiveTasksToRun.Add($task) | Out-Null
        } else {
            $backgroundTasksToRun.Add($task) | Out-Null
        }
    }

    $script:progTotalAll = [math]::Max(1, $interactiveTasksToRun.Count + $backgroundTasksToRun.Count)
    Set-AZProgress 0 "Iniciando..."

    # --- ETAPA 3: Executar tarefas interativas ---
    if ($interactiveTasksToRun.Count -gt 0) {
        Update-Status "Executando $($interactiveTasksToRun.Count) tarefa(s) interativa(s)..."
        $iIdx = 0
        foreach ($task in $interactiveTasksToRun) {
            $script:progTaskSw = [System.Diagnostics.Stopwatch]::StartNew()
            Set-AZProgress (100.0 * $iIdx / $script:progTotalAll) "Tarefa $($iIdx + 1) de $($script:progTotalAll): $($task.Name)" $false $true (100.0 * ($iIdx + 1) / $script:progTotalAll)
            [System.Windows.Forms.Application]::DoEvents()
            try {
                $action = $task.Definition.Action
                Run-Task -description $task.Name -action $action
            } catch {
                $script:interactiveFailed = $true
                Set-AZProgress (100.0 * ($iIdx + 1) / $script:progTotalAll) "Falha em: $($task.Name)" $true
                if ($script:uiCancelledNow) { $script:uiCancelledNow = $false; Update-Status "Execução cancelada pelo usuário."; Set-AZProgress (100.0 * ($iIdx + 1) / $script:progTotalAll) "Cancelada" $true; Play-AZSound "Error"; return }
                if ($stopOnFail) {
                    Update-Status "Execução interrompida por falha em tarefa interativa."
                    Play-AZSound "Error"
                    return
                }
            }
            $iIdx++
            Set-AZProgress (100.0 * $iIdx / $script:progTotalAll) "Tarefa $iIdx de $($script:progTotalAll) concluída"
        }
    }

    # --- ETAPA 4: Executar tarefas de fundo ---
    if ($backgroundTasksToRun.Count -eq 0) {
        Set-AZProgress 100 $(if ($script:interactiveFailed) { "Concluído com falhas" } else { "Concluído" }) $script:interactiveFailed
        Update-Status "Processo concluído."
        Play-AZSound $(if ($script:interactiveFailed) { "Error" } else { "Success" })
        return
    }

    $runBase = 100.0 * $interactiveTasksToRun.Count / $script:progTotalAll
    $runSpan = 100.0 * $backgroundTasksToRun.Count / $script:progTotalAll
    Set-AZProgress $runBase "Iniciando tarefas em segundo plano..."
    Update-Status "Iniciando a execução '$Title' ($($backgroundTasksToRun.Count) tarefa(s) em segundo plano). A janela continua livre: você pode navegar e iniciar outras execuções."

    $requiredFunctions = @( 'Run-Task', 'Ensure-ChocolateyIsInstalled', 'Install-Chocolatey', 'Test-NetConnectionSafe', 'Install-App', 'Install-Softphone', 'Create-SingleWebShortcut', 'Handle-Hostname', 'Activate-Windows', 'Install-VCRedist', 'Install-DotNetFX', 'Force-WindowsUpdates', 'Configure-System-ThemeAndTaskbar', 'Configure-System-Wallpaper', 'Configure-Teams-Backgrounds', 'Start-AZTeamsApp', 'Backup-AZTeamsBackgrounds', 'Get-AZMissingTeamsBackgrounds', 'Restore-AZTeamsBackgrounds', 'Install-OneDrive', 'Disable-Telemetry', 'Adjust-For-Performance', 'Clean-Prefetch', 'Empty-RecycleBin', 'Disk-Cleanup', 'Clean-TempFiles', 'Install-TrendMicroAgent', 'Run-SFC-Scan', 'Run-DISM-Repair', 'Run-Chkdsk', 'Flush-DNS-Cache', 'Reset-Winsock', 'Validate-And-Repair-OneDrive', 'Stop-Process-AndWait', 'Get-Image-List-From-Url', 'Download-File-Robust', 'Find-ExecutablePath', 'Get-DownloadsPath', 'Get-And-Convert-ShortcutIcon', 'Set-TargetReleaseVersion', 'Get-AZWindowsVersionInfo', 'Show-WindowsUpdateStatus', 'Test-DirectoryIntegration', 'Install-DotNetFX35', 'Install-DotNetFX48', 'Install-DirectX', 'Start-ResetWebExperience', 'Get-ChocoOutdatedList', 'Get-ChocoInstalledMap', 'Report-ChocoUpdates', 'Update-AllChocoApps', 'Show-SystemSummary', 'Export-SoftwareInventory', 'Reset-StoreCache', 'Invoke-NativeCapture', 'Install-CustomUrlApp', 'ConvertTo-PSLiteral', 'Update-AZVendorDrivers' )

    # Funcoes copiadas como TEXTO (cada runspace tem o proprio estado de sessao; scriptblocks do runspace da janela nao podem ser usados la)
    $functionDefinitions = @{}
    $requiredFunctions | ForEach-Object { if(Test-Path "function:$_") { $functionDefinitions[$_] = "$((Get-Content "function:$_") -join "`n")" } }

    # Tarefas tambem como texto
    $taskList = @($backgroundTasksToRun | ForEach-Object {
        $def = $_.Definition
        if ($def -is [hashtable]) { @{ Name = "$($_.Name)"; Definition = @{ Action = "$($def.Action)" } } } else { @{ Name = "$($_.Name)"; Definition = "$def" } }
    })

    # Executa em um RUNSPACE no proprio processo (antes: Start-Job). Sem processo novo (~1 s travando a janela), sem
    # serializacao de saida via Receive-Job e sem a ponte de host (progresso/prompts) que podia prender a janela.
    $sb = {
        param($tasks, $functions, $stopOnFailFlag, $cfg, $q)
        foreach ($funcName in $functions.Keys) { Set-Item -Path "Function:\$funcName" -Value $functions[$funcName] }
        $ProgressPreference = 'SilentlyContinue'; $ConfirmPreference = 'None'
        function Update-Status($message) { $q.Enqueue("LOG:$message") }

        $script:taskResults = [ordered]@{}
        $script:rebootRequired = $false
        $script:config = $cfg

        $total = $tasks.Count; $c = 0; $failed = $false
        foreach ($task in $tasks) {
            $q.Enqueue(("TASKSTART:{0}:{1}:{2}" -f ($c + 1), $total, $task.Name))
            try {
                $action = if ($task.Definition -is [hashtable]) { $task.Definition.Action } else { $task.Definition }
                Run-Task -description $task.Name -action $action
            } catch {
                $failed = $true
                $q.Enqueue("LOG:ERRO FATAL NA TAREFA '$($task.Name)': $($_.Exception.ToString())")
                if ($stopOnFailFlag) {
                    $q.Enqueue("LOG:--- Execução interrompida devido à opção 'Parar na primeira falha' ---")
                    break
                }
            }
            $c++; $p = [int](($c / $total) * 100)
            $q.Enqueue(("PROGRESS:{0}:{1}" -f $p, $task.Name))
        }
        $q.Enqueue("REBOOT_REQUIRED:$($script:rebootRequired)")
        $q.Enqueue("COMPLETE:$failed")
    }

    $q = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ThreadOptions = [System.Management.Automation.Runspaces.PSThreadOptions]::UseNewThread
    $rs.Open()
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript($sb.ToString()).AddArgument($taskList).AddArgument($functionDefinitions).AddArgument([bool]$stopOnFail).AddArgument($script:config).AddArgument($q)
    $handle = $ps.BeginInvoke()
    $job = [pscustomobject]@{ Ps = $ps; Runspace = $rs; Handle = $handle; Queue = $q }
    Add-Member -InputObject $job -MemberType ScriptProperty -Name State -Value { if (-not $this.Handle.IsCompleted) { 'Running' } elseif ($this.Ps.InvocationStateInfo.State -eq 'Failed') { 'Failed' } else { 'Completed' } }

    # Nova execucao na lista (execucoes concluidas anteriores saem da lista quando nao ha nada rodando)
    if (-not (Test-AZRunsActive)) {
        try { $script:runsList.Items.Clear() } catch { }
        $script:runs.Clear()
    }
    $script:runSeq++
    $short = if ($Title.Length -gt 24) { $Title.Substring(0, 23) + "..." } else { $Title }
    $run = @{
        Id = $script:runSeq; Title = $Title; Short = $short; Job = $job; Msgs = (New-Object System.Collections.Generic.Queue[string])
        Base = $runBase; Span = $runSpan; BgTotal = $backgroundTasksToRun.Count; Idx = 0; Sub = 0; TaskName = ""
        Sw = [System.Diagnostics.Stopwatch]::StartNew(); Percent = $runBase; StageText = "Iniciando..."; StateText = "Executando"
        Failed = $false; Reboot = $false; Done = $false; DoneAt = $null; Item = $null; TaskSw = $null; EtaText = ""
        TaskNames = @($backgroundTasksToRun | ForEach-Object { "$($_.Name)" })
        Locks = @(@($backgroundTasksToRun) | ForEach-Object { Get-AZTaskLocks $_ } | Select-Object -Unique)
    }
    $item = New-Object System.Windows.Forms.ListViewItem($Title)
    foreach ($col in 1..5) { [void]$item.SubItems.Add("") }
    $item.Tag = $run.Id
    [void]$script:runsList.Items.Add($item); $run.Item = $item
    [void]$script:runs.Add($run); Set-AZRunsPanelHeight
    Update-AZRunsUi
    $script:uiBeat.Activity = "executando $($script:runs.Count) execução(ões) em segundo plano"
    $script:progressTimer.Start()
}
function Clean-OrphanedRegistryEntries {
    Run-Task "Limpeza de Desinstaladores Órfãos do Registro" {
        Update-Status "... Verificando Desinstaladores Órfãos no Registro do Windows..."
        $orphansToDelete = [System.Collections.ArrayList]::new()

        # Logica que busca por entradas de desinstalacao cuja pasta de instalacao nao existe mais
        $uninstPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
        foreach ($p in $uninstPaths) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $installLocation = $_.GetValue("InstallLocation")
                $displayName = $_.GetValue("DisplayName")
                # So considera orfao se tiver um DisplayName e uma pasta de instalacao que nao existe
                if ((-not [string]::IsNullOrWhiteSpace($displayName)) -and $installLocation -and (-not (Test-Path $installLocation))) {
                    $orphansToDelete.Add(@{ Name = $displayName; Path = $_.PSPath }) | Out-Null
                }
            }
        }

        if ($orphansToDelete.Count -eq 0) {
            Update-Status "... Nenhum Desinstalador Órfão encontrado no registro."
            return
        }

        Update-Status "--> Encontrados $($orphansToDelete.Count) desinstaladores órfãos. Iniciando limpeza automática..."
        foreach ($orphan in $orphansToDelete) {
            try {
                Update-Status "--> Removendo registro órfão: $($orphan.Name)"
                Remove-Item -Path $orphan.Path -Recurse -Force -ErrorAction Stop
            } catch {
                Update-Status "AVISO: Falha ao remover chave de registro para '$($orphan.Name)'."
            }
        }
        Update-Status "... Limpeza de registros órfãos concluída."
    }
}

function Start-ResetWebExperience {
    $atLeastOneActionSucceeded = $false
    $errors = [System.Collections.ArrayList]::new()
    
    Update-Status "Iniciando redefinição da Experiência de Pesquisa..."

    # --- ETAPA 0 (NOVA): Matar processos que bloqueiam o reset ---
    # Isso e crucial. Se o SearchHost estiver rodando, o Reset-AppxPackage falha.
    $processesToKill = @("SearchApp", "SearchHost", "StartMenuExperienceHost", "ShellExperienceHost")
    foreach ($procName in $processesToKill) {
        if (Get-Process -Name $procName -ErrorAction SilentlyContinue) {
            Update-Status "... Encerrando processo: $procName (para liberar arquivos)"
            Stop-Process -Name $procName -Force -ErrorAction SilentlyContinue
        }
    }
    # Pequena pausa para o sistema liberar os handles dos arquivos
    Start-Sleep -Seconds 2

    # --- ETAPA 1: Redefinir pacotes Appx (se existirem) ---
    Update-Status "Tentativa 1: Procurando e resetando pacotes Appx de pesquisa..."
    try {
        $patterns = @("*WebExperience*", "*SearchApp*", "*Windows.Search*")
        $packagesToReset = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        
        foreach ($pattern in $patterns) {
            # Filtramos para pegar apenas pacotes 'Main' (do usuario) ou que nao sejam puramente de sistema intocavel
            $foundPackages = Get-AppxPackage -Name $pattern -ErrorAction SilentlyContinue | Where-Object { $_.SignatureKind -ne "System" }
            foreach ($pkg in $foundPackages) {
                if ($packagesToReset.Add($pkg.PackageFullName)) {
                     Update-Status "... Pacote identificado: $($pkg.Name)"
                }
            }
        }

        if ($packagesToReset.Count -gt 0) {
            foreach ($packageName in $packagesToReset) {
                try {
                    Update-Status "... Resetando: $packageName"
                    $package = Get-AppxPackage -Name $packageName -ErrorAction Stop
                    $package | Reset-AppxPackage -ErrorAction Stop
                    Update-Status "--> SUCESSO: Pacote '$packageName' redefinido."
                    $atLeastOneActionSucceeded = $true
                } catch {
                    $errMsg = "AVISO: Falha ao redefinir '$packageName'. (O Windows pode estar bloqueando). Erro: $($_.Exception.Message)"
                    Update-Status $errMsg
                    $errors.Add($errMsg) | Out-Null
                }
            }
        } else {
            Update-Status "Nenhum pacote Appx de pesquisa encontrado para resetar (Normal em algumas versões do Win10/11)."
        }
    } catch {
        $errMsg = "AVISO: Erro genérico na busca por pacotes Appx. Erro: $($_.Exception.Message)"
        Update-Status $errMsg
        $errors.Add($errMsg) | Out-Null
    }

    # --- ETAPA 2: Reconstruir o indice do Windows Search (WSearch) ---
    Update-Status "Tentativa 2: Recriando banco de dados do índice (WSearch)..."
    try {
        $service = Get-Service -Name "WSearch" -ErrorAction Stop
        if ($service.Status -ne 'Stopped') {
            Update-Status "... Parando serviço 'WSearch'"
            Stop-Service -Name "WSearch" -Force -ErrorAction Stop
        }
        
        # Local padrao do banco de dados do indice
        $indexPath = "$env:ProgramData\Microsoft\Search\Data\Applications\Windows\Windows.edb"
        if (Test-Path $indexPath) {
            Update-Status "... Removendo arquivo de índice corrompido/antigo (Windows.edb)"
            Remove-Item -Path $indexPath -Force -ErrorAction Stop
        }
        
        Update-Status "... Reiniciando serviço 'WSearch'"
        Start-Service -Name "WSearch" -ErrorAction Stop
        $atLeastOneActionSucceeded = $true
        Update-Status "--> índice recriado. O Windows comecara a reindexar em segundo plano."
    } catch {
        $errMsg = "ERRO: Falha ao manipular serviço WSearch. Erro: $($_.Exception.Message)"
        Update-Status $errMsg
        $errors.Add($errMsg) | Out-Null
        # Tenta reiniciar o servico por garantia caso tenha ficado parado
        try { Start-Service -Name "WSearch" -ErrorAction SilentlyContinue } catch {}
    }

    # --- Verificacao Final ---
    if (-not $atLeastOneActionSucceeded) {
        throw "Falha total: Não foi possível resetar Appx nem o Serviço de Busca."
    }
    
    Update-Status "Redefinição de pesquisa concluída."
}

# --- CRIAcaO DO FORMULARiO (continuacao) ---
$form = if ('AZForm' -as [type]) { New-Object AZForm } else { New-Object System.Windows.Forms.Form }
$form.Text = 'AZTools || CDW'
$script:appVersionInfo = 'AZTools 2.2 - Build 27112026'
$script:defaultFormIcon = $form.Icon
# Tamanho: o salvo pelo usuario, ou um padrao maior (1360x820) limitado a area util da tela
$script:workArea = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form.MinimumSize = New-Object System.Drawing.Size([math]::Min(960, $script:workArea.Width), [math]::Min(620, $script:workArea.Height))
try { $form.SetMax($script:workArea) } catch { }
$wantW = if ([int]$script:settings.WindowW -ge 600) { [int]$script:settings.WindowW } else { 1360 }
$wantH = if ([int]$script:settings.WindowH -ge 400) { [int]$script:settings.WindowH } else { 820 }
$form.Size = New-Object System.Drawing.Size([math]::Min($wantW, $script:workArea.Width), [math]::Min($wantH, $script:workArea.Height))
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = 'None'
$form.Padding = New-Object System.Windows.Forms.Padding(1)
$form.BackColor = $script:themeColors.Accent

# -- Barra de Titulo Personalizada --
$titleBar = New-Object System.Windows.Forms.Panel
$titleBar.Height = 32
$titleBar.Name = "TitleBarPanel"
$titleBar.Dock = "Top"
$titleBar.BackColor = $script:themeColors.FormBackground

$titleIcon = New-Object System.Windows.Forms.PictureBox
$titleIcon.Size = New-Object System.Drawing.Size(16, 16)
$titleIcon.Location = New-Object System.Drawing.Point(8, 8)
$titleIcon.SizeMode = 'StretchImage'

$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = $form.Text
$titleLabel.Location = New-Object System.Drawing.Point(32, 8)
$titleLabel.AutoSize = $true
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)

$closeButtonTitle = New-Object System.Windows.Forms.Button
$closeButtonTitle.Text = "X"
$closeButtonTitle.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$closeButtonTitle.Dock = "Right"

$maximizeButton = New-Object System.Windows.Forms.Button
$maximizeButton.Text = "[ ]"
$maximizeButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$maximizeButton.Dock = "Right"

$minimizeButton = New-Object System.Windows.Forms.Button
$minimizeButton.Text = "_"
$minimizeButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$minimizeButton.Dock = "Right"

$settingsButton = New-Object System.Windows.Forms.Button
$settingsButton.Text = [string][char]0x2699   # engrenagem
$settingsButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$settingsButton.Dock = "Right"
$settingsButton.Name = "SettingsButton"

$pinButton = New-Object System.Windows.Forms.Button
$pinButton.Text = ""
$pinButton.Size = New-Object System.Drawing.Size(40, $titleBar.Height)
$pinButton.Dock = "Right"
$pinButton.Name = "PinButton"

$updateButton = New-Object System.Windows.Forms.Button
$updateButton.Text = "Atualizar"; $updateButton.Size = New-Object System.Drawing.Size(86, $titleBar.Height); $updateButton.Dock = "Right"; $updateButton.Name = "UpdateButton"; $updateButton.Visible = $false

$accessButton = New-Object System.Windows.Forms.Button
$accessButton.Text = "Entrar"
$accessButton.Size = New-Object System.Drawing.Size(110, $titleBar.Height)
$accessButton.Dock = "Right"
$accessButton.Name = "AccessButton"
$toolTipAccess = New-Object System.Windows.Forms.ToolTip

@($closeButtonTitle, $maximizeButton, $minimizeButton, $settingsButton, $accessButton, $pinButton, $updateButton) | ForEach-Object {
    $_.FlatStyle = 'Flat'
    $_.ForeColor = $script:themeColors.Foreground
    $_.FlatAppearance.BorderSize = 0
    $_.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
}
$closeButtonTitle.add_Click({ $form.Close() })
$minimizeButton.add_Click({ $form.WindowState = 'Minimized' })
$maximizeButton.add_Click({ if ($form.WindowState -eq 'Normal') { $form.WindowState = 'Maximized' } else { $form.WindowState = 'Normal' } })
$titleBar.add_DoubleClick({ if ($form.WindowState -eq 'Normal') { $form.WindowState = 'Maximized' } else { $form.WindowState = 'Normal' } })
$form.add_Shown({ if ($script:settings.WindowMax) { $form.WindowState = 'Maximized' } })
# Hover dos botoes da barra de titulo: tratado em Apply-DarkTheme via FlatAppearance (sem handlers que trocam BackColor)

$settingsButton.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 11)
$settingsButton.add_Click({ Show-AZConfigurator })

$accessButton.Add_Click({
    if (Test-AZIsAdmin) {
        $m = New-Object System.Windows.Forms.ContextMenuStrip
        [void]$m.Items.Add("Administração (configuração compartilhada)...", $null, { Show-AZAdmin })
        [void]$m.Items.Add("Sair (voltar ao perfil Usuário)", $null, { Invoke-AZLogout })
        $m.Show($accessButton, (New-Object System.Drawing.Point(0, $accessButton.Height)))
    } else { Invoke-AZLogin }
})
$pinButton.Add_Click({ Set-AZTopMost (-not $form.TopMost) $true })
$updateButton.Add_Click({ Invoke-AZSelfUpdate })
$toolTipAccess.SetToolTip($updateButton, "Há uma versão nova do AZTools. Clique para atualizar.")
$titleBar.Controls.AddRange(@($updateButton, $pinButton, $accessButton, $settingsButton, $minimizeButton, $maximizeButton, $closeButtonTitle, $titleIcon, $titleLabel))

Enable-FormDragging -Control $titleBar -Form $form
Enable-FormDragging -Control $titleLabel -Form $form

# --- Criacao das Abas ---
$tabControl = if ('AZTabControl' -as [type]) { New-Object AZTabControl } else { New-Object System.Windows.Forms.TabControl }
$tabControl.Multiline = $true
# Desenho manual das abas (usado apenas no layout "Abas Laterais": texto na horizontal, cores do tema)
$tabControl.Add_DrawItem({
    param($sender, $e)
    try {
        $sel = ($e.Index -eq $sender.SelectedIndex)
        $bg = if ($sel) { $script:themeColors.Accent } else { $script:themeColors.ControlBackground }
        $fg = if ($sel) { $script:themeColors.ForegroundButton } else { $script:themeColors.Foreground }
        $bgBrush = New-Object System.Drawing.SolidBrush($bg); $fgBrush = New-Object System.Drawing.SolidBrush($fg)
        $sf = New-Object System.Drawing.StringFormat
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
        $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
        $textX = $e.Bounds.X + 10
        $pageTag = $sender.TabPages[$e.Index].Tag
        if ($pageTag -eq "AZSep") {
            $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
            $penSep = New-Object System.Drawing.Pen($script:themeColors.ControlBorder)
            $e.Graphics.DrawLine($penSep, $e.Bounds.X + 8, $e.Bounds.Y + [int]($e.Bounds.Height / 2), $e.Bounds.X + 50, $e.Bounds.Y + [int]($e.Bounds.Height / 2))
            $e.Graphics.DrawString("BETA", $sender.Font, $fgBrush, (New-Object System.Drawing.RectangleF(($e.Bounds.X + 58), $e.Bounds.Y, 100, $e.Bounds.Height)), $sf)
            $penSep.Dispose(); $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose(); return
        }
        if ($script:tabGlyphs -and $e.Index -lt $script:tabGlyphs.Count) {
            $gf = New-Object System.Drawing.Font($script:tabGlyphFontName, 14, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
            $e.Graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
            $e.Graphics.DrawString($script:tabGlyphs[$e.Index], $gf, $fgBrush, (New-Object System.Drawing.RectangleF(($e.Bounds.X + 8), $e.Bounds.Y, 24, $e.Bounds.Height)), $sf)
            $gf.Dispose(); $textX = $e.Bounds.X + 36
        }
        $rect = New-Object System.Drawing.RectangleF($textX, $e.Bounds.Y, ($e.Bounds.Width - ($textX - $e.Bounds.X) - 4), $e.Bounds.Height)
        $e.Graphics.DrawString($sender.TabPages[$e.Index].Text, $sender.Font, $fgBrush, $rect, $sf)
        $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose()
    } catch { }
})
$homeTabPage = New-Object System.Windows.Forms.TabPage; $homeTabPage.Text = "Home"
$script:homePanel = New-Object System.Windows.Forms.FlowLayoutPanel
$script:homePanel.Dock = "Fill"; $script:homePanel.WrapContents = $true; $script:homePanel.FlowDirection = "LeftToRight"
# so rolagem vertical (a horizontal deixava a Home deslocada/cortada ao redimensionar)
$script:homePanel.AutoScroll = $false; $script:homePanel.HorizontalScroll.Enabled = $false; $script:homePanel.HorizontalScroll.Visible = $false; $script:homePanel.HorizontalScroll.Maximum = 0; $script:homePanel.AutoScroll = $true
$script:homePanel.Padding = New-Object System.Windows.Forms.Padding(10)
$homeTabPage.Controls.Add($script:homePanel)
$driversTabPage = New-Object System.Windows.Forms.TabPage; $driversTabPage.Text = "Drivers"
$script:driversTabPage = $driversTabPage
$complianceTabPage = New-Object System.Windows.Forms.TabPage; $complianceTabPage.Text = "Conformidade"
$script:complianceTabPage = $complianceTabPage
$systemTabPage = New-Object System.Windows.Forms.TabPage; $systemTabPage.Text = "Sistema e Manutenção"
$filesTabPage = New-Object System.Windows.Forms.TabPage; $filesTabPage.Text = "Limpeza de Arquivos e Registros"
$personalizationTabPage = New-Object System.Windows.Forms.TabPage; $personalizationTabPage.Text = "Personalização"
$softwaresTabPage = New-Object System.Windows.Forms.TabPage; $softwaresTabPage.Text = "Softwares"
$debloatTabPage = New-Object System.Windows.Forms.TabPage; $debloatTabPage.Text = "Otimização e Bloatware"
$endpointSecurityTabPage = New-Object System.Windows.Forms.TabPage; $endpointSecurityTabPage.Text = "Endpoint Security"
$godModeTabPage = New-Object System.Windows.Forms.TabPage; $godModeTabPage.Text = "God Mode"
$windowsFeaturesTabPage = New-Object System.Windows.Forms.TabPage; $windowsFeaturesTabPage.Text = "Recursos do Windows (Beta)"

# Abas estaveis primeiro; as Beta ficam juntas no fim, depois de um separador (que nao pode ser selecionado)
$sepTabPage = New-Object System.Windows.Forms.TabPage; $sepTabPage.Text = "- BETA -"; $sepTabPage.Tag = "AZSep"
$tabControl.TabPages.AddRange(@($homeTabPage, $systemTabPage, $filesTabPage, $softwaresTabPage, $driversTabPage, $complianceTabPage, $debloatTabPage, $endpointSecurityTabPage, $godModeTabPage, $personalizationTabPage, $sepTabPage, $windowsFeaturesTabPage))
$tabControl.Add_Selecting({ param($s, $e) if ($e.TabPage -and $e.TabPage.Tag -eq "AZSep") { $e.Cancel = $true } })
Set-AZTabIcons

# --- Criacao e Populacao dos Controles das Abas ---

# Aba Sistema e Manutencao
$systemMaintenanceTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $systemMaintenanceTablePanel.Dock = "Fill"; $systemMaintenanceTablePanel.ColumnCount = 2; $systemMaintenanceTablePanel.RowCount = 1
$systemMaintenanceTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$systemMaintenanceTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$systemTabPage.Controls.Add($systemMaintenanceTablePanel)

#Aba de recursos do Windows
$featuresContainerPanel = New-Object System.Windows.Forms.TableLayoutPanel
$featuresContainerPanel.Dock = "Fill"
$featuresContainerPanel.ColumnCount = 1
$featuresContainerPanel.RowCount = 3 
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) | Out-Null
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) | Out-Null
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100))) | Out-Null

$featuresInfoLabel = New-Object System.Windows.Forms.Label
$featuresInfoLabel.Text = "Nota: A instalação de recursos depende da saude do sistema. Em caso de erros, utilize as tarefas de reparo neste na aba Sistemas e Manutenção."
$featuresInfoLabel.Dock = "Top"; $featuresInfoLabel.AutoSize = $true; $featuresInfoLabel.Padding = New-Object System.Windows.Forms.Padding(5); $featuresInfoLabel.ForeColor = (Get-AZSemanticColor 'Info')
$featuresContainerPanel.Controls.Add($featuresInfoLabel, 0, 0)

# NOVA CAIXA DE PESQUISA
$featuresSearchBox = New-Object System.Windows.Forms.TextBox
$featuresSearchBox.Dock = "Fill"
$featuresSearchBox.Margin = New-Object System.Windows.Forms.Padding(5,0,5,5)
$featuresContainerPanel.Controls.Add($featuresSearchBox, 0, 1)

$windowsFeaturesListView = New-Object System.Windows.Forms.ListView; $windowsFeaturesListView.View = 'Details'; $windowsFeaturesListView.CheckBoxes = $true; $windowsFeaturesListView.FullRowSelect = $true
$windowsFeaturesListView.Name = "featuresListView" 
$windowsFeaturesListView.Add_ColumnClick({ Sort-ListView @args }) 
$windowsFeaturesListView.Columns.Add("Nome Técnico", 350) | Out-Null
$windowsFeaturesListView.Columns.Add("Status", 100) | Out-Null
$windowsFeaturesListView.Columns.Add("O que faz", 560) | Out-Null
$featuresMainPanelGroup = (Create-TitledControlPanel $featuresContainerPanel "Recursos Opcionais do Windows" $windowsFeaturesListView -ExtraButtonText "Analisar Recursos" -ExtraButtonAction { Check-WindowsFeaturesStatus }).Parent

$featuresContainerPanel.Controls.Add($featuresMainPanelGroup, 0, 2)

$windowsFeaturesTabPage.Controls.Add($featuresContainerPanel)

$systemCheckedListBox = Create-TitledControlPanel $systemMaintenanceTablePanel "Tarefas de Sistema e Configuração" (New-AZCheckedList)
$maintenanceCheckedListBox = Create-TitledControlPanel $systemMaintenanceTablePanel "Tarefas de Manutenção e Reparação" (New-AZCheckedList)

# Aba Personalizacao
$personalizationCheckedListBox = Create-TitledControlPanel $personalizationTabPage "Tarefas de Personalização" (New-AZCheckedList)

# Aba Otimizacao e Bloatware
$debloatTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $debloatTablePanel.Dock = "Fill"; $debloatTablePanel.ColumnCount = 2
$debloatTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$debloatTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null

$debloatTablePanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null

$debloatTabPage.Controls.Add($debloatTablePanel)
$debloatCheckedListBox = Create-TitledControlPanel $debloatTablePanel "Tarefas de Otimização" (New-AZCheckedList)
$bloatwarePanel = Create-ListViewManagementPanel "Gerenciar apps nativos" "Verificar Status" "Aplicar Ações"
$bloatwarePanel.Control.Name = 'bloatwareListView'
$bloatwarePanel.Control.Add_ColumnClick({ Sort-ListView @args })
$debloatTablePanel.Controls.Add($bloatwarePanel.Group, 1, 0)

# --- Aba Limpeza de Arquivos e Registros ---
$filesAndRegTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $filesAndRegTablePanel.Dock = "Fill"; $filesAndRegTablePanel.ColumnCount = 2
$filesAndRegTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 65))) | Out-Null
$filesAndRegTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 35))) | Out-Null
$filesTabPage.Controls.Add($filesAndRegTablePanel)

# Lado Esquerdo (Arquivos)
$filesPanel = Create-TreeViewAnalysisPanel "Limpeza de Arquivos" "Analisar Arquivos" "Limpar Selecionados"
$filesAndRegTablePanel.Controls.Add($filesPanel.Group, 0, 0)

# Lado Direito (Registro) - INICIO DA CORREcaO
$regCleanerGroup = New-Object System.Windows.Forms.GroupBox; $regCleanerGroup.Text = "Limpeza de Registro"; $regCleanerGroup.Dock = "Fill"

# ... (continua o código igual ao original ate o Endpoint Security)

$regCleanerListView = New-Object System.Windows.Forms.ListView; $regCleanerListView.Dock = "Fill"; $regCleanerListView.View = "Details"; $regCleanerListView.CheckBoxes = $true
$regCleanerListView.Name = 'registryCleanerListView' 
$regCleanerListView.Add_ColumnClick({ Sort-ListView @args }) 
Add-ListViewColumns $regCleanerListView @("(#)", "Tipo", "Registro", "Localização")

$regCleanerSummaryLabel = New-Object System.Windows.Forms.Label
$regCleanerSummaryLabel.Dock = "Bottom"
$regCleanerSummaryLabel.Text = "Total de itens selecionados: 0"
$regCleanerSummaryLabel.TextAlign = "MiddleRight"
$regCleanerSummaryLabel.Padding = New-Object System.Windows.Forms.Padding(0,0,5,5)

$regCleanerButtonPanel = New-Object System.Windows.Forms.Panel; $regCleanerButtonPanel.Height = 30; $regCleanerButtonPanel.Dock = "Bottom"

# Botoes Corrigidos com AutoSize
$analyzeRegButton = New-Object System.Windows.Forms.Button; $analyzeRegButton.Text = "Analisar"; $analyzeRegButton.Dock = "Left"
$analyzeRegButton.AutoSize = $true; $analyzeRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $analyzeRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$backupRegButton = New-Object System.Windows.Forms.Button; $backupRegButton.Text = "Fazer Backup"; $backupRegButton.Dock = "Left"; $backupRegButton.Enabled = $false
$backupRegButton.AutoSize = $true; $backupRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $backupRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$cleanRegButton = New-Object System.Windows.Forms.Button; $cleanRegButton.Text = "Limpar Selecionados"; $cleanRegButton.Dock = "Right"; $cleanRegButton.Enabled = $false
$cleanRegButton.AutoSize = $true; $cleanRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $cleanRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

# 1. Adiciona botoes ao painel de botoes
$regCleanerButtonPanel.Controls.AddRange(@($analyzeRegButton, $backupRegButton, $cleanRegButton))

# 2. Adiciona Lista, Label e Botoes ao Grupo (GroupBox)
$regCleanerGroup.Controls.AddRange(@($regCleanerListView, $regCleanerSummaryLabel, $regCleanerButtonPanel))

# 3. Adiciona o Grupo ao Painel Principal (Lado Direito - Coluna 1)
$filesAndRegTablePanel.Controls.Add($regCleanerGroup, 1, 0)
# --- FIM DA CORREcaO ---
# Endpoint Security
# CRIA UM PAINEL DE LAYOUT PARA ABRIGAR O AVISO E A LISTA
$endpointContainerPanel = New-Object System.Windows.Forms.TableLayoutPanel
$endpointContainerPanel.Dock = "Fill"
$endpointContainerPanel.ColumnCount = 1
$endpointContainerPanel.RowCount = 2 # Duas linhas: uma para o aviso, uma para o conteudo
$endpointContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) # A primeira linha se ajusta ao tamanho do texto
$endpointContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100))) # A segunda linha ocupa o resto do espaco
$endpointSecurityTabPage.Controls.Add($endpointContainerPanel)

# CRIA O LABEL DE AVISO
$endpointInfoLabel = New-Object System.Windows.Forms.Label
$endpointInfoLabel.Text = "Nota: A instalação requer que a página de download do agente seja aberta no navegador. Siga as instruções que aparecerão na tela.
Se não souber qual versão instalar, pergunte ao System Team"
$endpointInfoLabel.Dock = "Top"
$endpointInfoLabel.AutoSize = $true
$endpointInfoLabel.Padding = New-Object System.Windows.Forms.Padding(5)
$endpointInfoLabel.ForeColor = (Get-AZSemanticColor 'Info')
$endpointContainerPanel.Controls.Add($endpointInfoLabel) # Adiciona o label na primeira linha

$endpointSecurityCheckedListBox = Create-TitledControlPanel $endpointContainerPanel "Instalação de Agente de Segurança" (New-AZCheckedList)

# Aba Softwares
$softwaresTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $softwaresTablePanel.Dock = "Fill"; $softwaresTablePanel.ColumnCount = 2
$softwaresTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 40)))
$softwaresTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 60)))
$softwaresTabPage.Controls.Add($softwaresTablePanel)

$treeViewForApps = New-Object System.Windows.Forms.TreeView
$treeViewForApps.CheckBoxes = $true

$appsTreeView = Create-TitledControlPanel $softwaresTablePanel "Instalação de Aplicativos e Atalhos" $treeViewForApps

$appsTreeGroup = $appsTreeView.Parent
$appsTreeButtonPanel = $appsTreeGroup.Controls | Where-Object { $_ -is [System.Windows.Forms.Panel] }

$cleanChocoCacheButton = New-Object System.Windows.Forms.Button
$cleanChocoCacheButton.Text = "Limpar Cache Choco"
$cleanChocoCacheButton.Dock = "Left"
$cleanChocoCacheButton.AutoSize = $true
$cleanChocoCacheButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$cleanChocoCacheButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$cleanChocoCacheButton.BringToFront() 

$appsTreeButtonPanel.Controls.Add($cleanChocoCacheButton)

# Segunda linha de botoes: softwares e links personalizados
$customBtnPanel = New-Object System.Windows.Forms.Panel; $customBtnPanel.Height = 30; $customBtnPanel.Dock = "Bottom"
$addCustomButton = New-Object System.Windows.Forms.Button
$addCustomButton.Text = "Adicionar Software / Link..."
$addCustomButton.Dock = "Left"; $addCustomButton.AutoSize = $true
$addCustomButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$addCustomButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$removeCustomButton = New-Object System.Windows.Forms.Button
$removeCustomButton.Text = "Remover Personalizado"
$removeCustomButton.Dock = "Left"; $removeCustomButton.AutoSize = $true
$removeCustomButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$removeCustomButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$customBtnPanel.Controls.AddRange(@($removeCustomButton, $addCustomButton))
$appsTreeGroup.Controls.Add($customBtnPanel)
$addCustomButton.Add_Click({ Show-AZAddSoftware })
$removeCustomButton.Add_Click({ Remove-AZCustomSoftware })

$managementSplitContainer = New-Object System.Windows.Forms.SplitContainer; $managementSplitContainer.Dock = "Fill"; $managementSplitContainer.Orientation = "Horizontal"
$softwaresTablePanel.Controls.Add($managementSplitContainer, 1, 0)

$managementSplitContainer.Panel1.Controls.Add($chocoUpdatesGroup)
$chocoUpdatesGroup = New-Object System.Windows.Forms.GroupBox; $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey)"; $chocoUpdatesGroup.Dock = "Fill"
$chocoUpdatesListView = New-Object System.Windows.Forms.ListView; $chocoUpdatesListView.Dock = "Fill"; $chocoUpdatesListView.View = "Details"; $chocoUpdatesListView.CheckBoxes = $true
$chocoUpdatesListView.Name = 'chocoUpdatesListView' # Atribui um nome para o estado da ordenacao
$chocoUpdatesListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $chocoUpdatesListView @("(#)", "Nome", "Versão Atual", "Nova Versão")
$chocoUpdatesButtonPanel = New-Object System.Windows.Forms.Panel; $chocoUpdatesButtonPanel.Height = 30; $chocoUpdatesButtonPanel.Dock = "Bottom"

# Botao Scanner Choco
$scanChocoButton = New-Object System.Windows.Forms.Button
$scanChocoButton.Text = "Scanner Choco"
$scanChocoButton.Dock = "Left"
$scanChocoButton.AutoSize = $true
$scanChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$scanChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Atualizar Selecionados
$updateChocoButton = New-Object System.Windows.Forms.Button
$updateChocoButton.Text = "Atualizar Selecionados"
$updateChocoButton.Dock = "Right"
$updateChocoButton.Enabled = $false
$updateChocoButton.AutoSize = $true
$updateChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$updateChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Atualizar Todos (choco upgrade all)
$updateAllChocoButton = New-Object System.Windows.Forms.Button
$updateAllChocoButton.Text = "Atualizar Todos"
$updateAllChocoButton.Dock = "Right"
$updateAllChocoButton.Enabled = $false
$updateAllChocoButton.AutoSize = $true
$updateAllChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$updateAllChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

$chocoUpdatesButtonPanel.Controls.AddRange(@($scanChocoButton, $updateAllChocoButton, $updateChocoButton))
$chocoUpdatesGroup.Controls.AddRange(@($chocoUpdatesListView, $chocoUpdatesButtonPanel))

$managementSplitContainer.Panel1.Controls.Add($chocoUpdatesGroup)
$regUpdatesGroup = New-Object System.Windows.Forms.GroupBox; $regUpdatesGroup.Text = "Todos os aplicativos instalados"; $regUpdatesGroup.Dock = "Fill"

$regSearchBox = New-Object System.Windows.Forms.TextBox
$regSearchBox.Dock = "Top" # Define que ela ficara no topo do GroupBox


$regUpdatesListView = New-Object System.Windows.Forms.ListView; $regUpdatesListView.Dock = "Fill"; $regUpdatesListView.View = "Details"; $regUpdatesListView.CheckBoxes = $true;
$regUpdatesListView.Name = 'registeredAppsListView' # Atribui um nome para o estado da ordenacao
$regUpdatesListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $regUpdatesListView @("Origem", "(#)", "Nome", "Versão", "Desenvolvedor")
$regButtonPanel = New-Object System.Windows.Forms.Panel; $regButtonPanel.Height = 30; $regButtonPanel.Dock = "Bottom"

# Botao Scanner Registro
$scanRegButton = New-Object System.Windows.Forms.Button
$scanRegButton.Text = "Scanner Registro"
$scanRegButton.Dock = "Left"
$scanRegButton.AutoSize = $true
$scanRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$scanRegButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Pesquisar Att.
$searchForUpdateButton = New-Object System.Windows.Forms.Button
$searchForUpdateButton.Text = "Pesquisar Att."
$searchForUpdateButton.Dock = "Right"
$searchForUpdateButton.Enabled = $false
$searchForUpdateButton.AutoSize = $true
$searchForUpdateButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$searchForUpdateButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Desinstalar Selecionados
$uninstallRegButton = New-Object System.Windows.Forms.Button
$uninstallRegButton.Text = "Desinstalar Selecionados"
$uninstallRegButton.Dock = "Right"
$uninstallRegButton.Enabled = $false
$uninstallRegButton.AutoSize = $true
$uninstallRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$uninstallRegButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# A ordem aqui define quem fica mais a direita. 
# O primeiro adicionado com Dock=Right fica na extrema direita.
$regButtonPanel.Controls.AddRange(@($scanRegButton, $searchForUpdateButton, $uninstallRegButton))
$regUpdatesGroup.Controls.AddRange(@($regUpdatesListView, $regButtonPanel, $regSearchBox))
$managementSplitContainer.Panel2.Controls.Add($regUpdatesGroup)

# Aba God Mode
$godModeGroup = New-Object System.Windows.Forms.GroupBox; $godModeGroup.Text = "Atalhos do Painel de Controle (Duplo Clique para Abrir)"; $godModeGroup.Dock = "Fill"
$godModeSearchBox = New-Object System.Windows.Forms.TextBox; $godModeSearchBox.Dock = "Top"
$godModeListView = New-Object System.Windows.Forms.ListView; $godModeListView.Dock = "Fill"; $godModeListView.View = "Details"; $godModeListView.FullRowSelect = $true
$godModeListView.Name = 'godModeListView' # Atribui um nome para o estado da ordenacao
$godModeListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $godModeListView @("Nome da Configuração", "Comando", "O que faz")
$godModeGroup.Controls.AddRange(@($godModeListView, $godModeSearchBox))
$godModeTabPage.Controls.Add($godModeGroup)

# --- Controles Principais (Log, Botoes, Progresso) ---
$statusGroup = New-Object System.Windows.Forms.GroupBox; $statusGroup.Text = "Log de Execução";
$statusBox = New-Object System.Windows.Forms.TextBox; $statusBox.Multiline = $true; $statusBox.Dock = "Fill"; $statusBox.ScrollBars = "Vertical"; $statusBox.Font = "Consolas, 8"; $statusBox.ReadOnly = $true; $statusGroup.Controls.Add($statusBox)
# Barra de progresso geral (percentual + tarefa atual), abaixo do log
if ('AZProgressBar' -as [type]) {
    $script:progressBar = New-Object AZProgressBar
    $script:progressBar.Dock = "Fill"
    $script:progressBar.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $script:progressBar.Caption = "Pronto"
    # barra + botao Cancelar na mesma linha (o cancelar vale para a execucao/tarefa em andamento)
    $progRow = New-Object System.Windows.Forms.Panel; $progRow.Dock = "Bottom"; $progRow.Height = 26
    $script:progCancelButton = New-Object System.Windows.Forms.Button; $script:progCancelButton.Text = "Cancelar"; $script:progCancelButton.Dock = "Right"; $script:progCancelButton.Width = 90; $script:progCancelButton.Enabled = $false
    $script:progCancelButton.Add_Click({ Request-AZCancel })
    $progRow.Controls.Add($script:progressBar); $progRow.Controls.Add($script:progCancelButton)
    $statusGroup.Controls.Add($progRow)
}
# Painel "Execucoes": uma linha por execucao em andamento (varias podem rodar ao mesmo tempo; a janela fica livre)
$script:runsPanel = New-Object System.Windows.Forms.Panel
$script:runsPanel.Dock = "Top"; $script:runsPanel.Height = 0; $script:runsPanel.Visible = $false; $script:runsPanel.Name = "RunsPanel"
$script:runsList = New-Object System.Windows.Forms.ListView
$script:runsList.Dock = "Fill"; $script:runsList.View = "Details"; $script:runsList.FullRowSelect = $true; $script:runsList.HideSelection = $false; $script:runsList.MultiSelect = $false
foreach ($c in @(@('Execução', 220), @('Etapa atual', 420), @('%', 50), @('Tempo', 65), @('Restante', 90), @('Estado', 80))) { [void]$script:runsList.Columns.Add($c[0], $c[1]) }
$script:runsCancelButton = New-Object System.Windows.Forms.Button
$script:runsCancelButton.Text = "Cancelar execução"; $script:runsCancelButton.Dock = "Right"; $script:runsCancelButton.Width = 140
$script:runsCancelButton.Add_Click({ Request-AZCancel })
$script:runsPanel.Controls.Add($script:runsList); $script:runsPanel.Controls.Add($script:runsCancelButton)
$statusGroup.Controls.Add($script:runsPanel)

$mainButtonPanel = New-Object System.Windows.Forms.Panel; $mainButtonPanel.Height = 40; $mainButtonPanel.Dock = "Bottom"

# Botoes Esquerda (Executar) - AutoSize e Padding maior para destaque
$runCurrentTabButton = New-Object System.Windows.Forms.Button; $runCurrentTabButton.Text = "Executar Aba Atual"; $runCurrentTabButton.Dock = "Left"
$runCurrentTabButton.AutoSize = $true; $runCurrentTabButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $runCurrentTabButton.Padding = New-Object System.Windows.Forms.Padding(15,0,15,0)

$runAllButton = New-Object System.Windows.Forms.Button; $runAllButton.Text = "Executar Tudo"; $runAllButton.Dock = "Left"
$runAllButton.AutoSize = $true; $runAllButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $runAllButton.Padding = New-Object System.Windows.Forms.Padding(15,0,15,0)

$copyLogButton = New-Object System.Windows.Forms.Button; $copyLogButton.Text = "Copiar Log"; $copyLogButton.Dock = "Right"
$copyLogButton.AutoSize = $true; $copyLogButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $copyLogButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
$copyLogButton.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($statusBox.Text)) {
        try { [System.Windows.Forms.Clipboard]::SetText($statusBox.Text); Update-Status "INFO: Log copiado para a área de transferência." } catch { Update-Status "ERRO ao copiar: $($_.Exception.Message)" }
    } else { [System.Windows.Forms.MessageBox]::Show("O log esta vazio.", "Aviso", "OK", "Warning") }
})

# Botoes Direita (Fechar/Log)
$clearLogButton = New-Object System.Windows.Forms.Button; $clearLogButton.Text = "Limpar Log"; $clearLogButton.Dock = "Right"
$clearLogButton.AutoSize = $true; $clearLogButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $clearLogButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$closeButtonMain = New-Object System.Windows.Forms.Button; $closeButtonMain.Text = "Fechar"; $closeButtonMain.Dock = "Right"
$closeButtonMain.AutoSize = $true; $closeButtonMain.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $closeButtonMain.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

# O restante do codigo do timer/label permanece igual...
$shutdownLabel = New-Object System.Windows.Forms.Label
$shutdownLabel.Name = 'shutdownLabel' # Damos um nome para encontra-lo depois
$shutdownLabel.Text = "15:00"
$shutdownLabel.Dock = "Right"
$shutdownLabel.Width = 60
$shutdownLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$shutdownLabel.TextAlign = "MiddleCenter"

# Adicionamos o contador ao painel
$mainButtonPanel.Controls.Add($shutdownLabel)

$mainButtonPanel.Controls.AddRange(@($runAllButton, $runCurrentTabButton, $copyLogButton, $clearLogButton, $closeButtonMain))
$stopOnFailCheckBox = New-Object System.Windows.Forms.CheckBox
$stopOnFailCheckBox.Text = "Parar na primeira falha"
$stopOnFailCheckBox.Dock = "Right"
$stopOnFailCheckBox.Width = 180
$stopOnFailCheckBox.Padding = New-Object System.Windows.Forms.Padding(0, 5, 0, 0)
$mainButtonPanel.Controls.Add($stopOnFailCheckBox)

$mainAreaPanel = New-Object System.Windows.Forms.Panel; $mainAreaPanel.Dock = "Fill"
$tabControl.Dock = "Top"; $tabControl.Height = 400 
$statusGroup.Dock = "Fill"
$mainAreaPanel.Controls.AddRange(@($statusGroup, $tabControl))
$form.Controls.AddRange(@($mainAreaPanel, $titleBar, $mainButtonPanel))

$script:controlsToToggle = @($tabControl, $runAllButton, $runCurrentTabButton, $copyLogButton, $scanChocoButton, $updateChocoButton, $scanRegButton, $searchForUpdateButton, $uninstallRegButton, $clearLogButton, $analyzeRegButton, $backupRegButton, $windowsFeaturesListView, $cleanRegButton)
# ===================================================================================
# HOME: botoes de acao rapida e TEMPLATES DE ACAO
#   - Template = lista nomeada de tarefas (as mesmas das outras abas), executada com um clique.
#   - Padroes (somente leitura) + templates do usuario (salvos em settings.json > ActionTemplates).
#   - Cada tarefa e identificada por "grupo|nome" (ex.: "system|Instalar DirectX").
# ===================================================================================
$script:azBuiltinTemplates = @(
    @{ Name = 'Limpeza rápida'; Description = 'Prefetch, lixeira, cache de DNS e cache da Microsoft Store.'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)') }
    @{ Name = 'Limpeza completa'; Description = 'Rápida + Limpeza de Disco e temporários (demorado).'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)', 'debloat|Executar Limpeza de Disco Avançada (Demorado)', 'debloat|Limpar Arquivos Temporários de Instalação (Demorado)') }
    @{ Name = 'Instalação básica'; Description = 'Chocolatey, Visual C++ Runtimes, .NET Framework e DirectX.'
       Tasks = @('system|Instalar Gerenciador de Pacotes Chocolatey', 'system|Instalar Microsoft Visual C++ Runtimes', 'system|Instalar .NET Framework (Mais Recente)', 'system|Instalar DirectX') }
    @{ Name = 'Windows em dia'; Description = 'Atualizações do Windows + SFC + DISM.'
       Tasks = @('system|Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)', 'maintenance|Verificar Integridade do Sistema (SFC)', 'maintenance|Reparar Imagem do Windows (DISM)') }
    @{ Name = 'Diagnóstico'; Description = 'Resumo, AD/Entra ID, versão do Windows e apps.'
       Tasks = @('system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)', 'system|Validar integração com Active Directory / Entra ID (resultado no log)', 'system|Diagnosticar versão do Windows e travas de atualização (resultado no log)', 'maintenance|Verificar Novas Versões de Apps (Chocolatey)') }
    @{ Name = 'Rede e Windows lento'; Description = 'DNS, Winsock e pesquisa do Windows (Iniciar lento).'
       Tasks = @('maintenance|Limpar Cache de DNS', 'maintenance|Redefinir Catálogo Winsock (requer reinicialização)', 'maintenance|Redefinir Pesquisa do Windows (WebExperience) - Quando menu iniciar estiver lento') }
)

# Botoes de um clique (uma tarefa so)
$script:azQuickButtons = @(
    @{ Title = 'Chocolatey';             Desc = 'Gerenciador de pacotes';  Key = 'system|Instalar Gerenciador de Pacotes Chocolatey' }
    @{ Title = 'DirectX';                Desc = 'Instala/atualiza o DirectX';        Key = 'system|Instalar DirectX' }
    @{ Title = 'Visual C++ Runtimes';    Desc = 'Todos os runtimes';   Key = 'system|Instalar Microsoft Visual C++ Runtimes' }
    @{ Title = '.NET Framework';         Desc = 'Versão mais recente';               Key = 'system|Instalar .NET Framework (Mais Recente)' }
    @{ Title = 'Atualizar apps';         Desc = 'choco upgrade all';                 Key = 'maintenance|Atualizar Todos os Apps (Chocolatey - choco upgrade all)' }
    @{ Title = 'Resumo do sistema';      Desc = 'Modelo, serial, RAM, disco'; Key = 'system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)' }
    @{ Title = 'Integração AD / Entra';  Desc = 'Máquina e usuário: AD ou Entra?'; Key = 'system|Validar integração com Active Directory / Entra ID (resultado no log)' }
    @{ Title = 'Atualizar o Windows';    Desc = 'Todas as atualizações'; Key = 'system|Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)' }
)

# --- Icones (emoji) dos itens da Home ---
# Padroes por item (codepoints, para manter o fonte em ASCII). O usuario pode trocar o icone de qualquer item.
$script:azDefaultIcons = @{
    'tpl|Limpeza rápida' = 0x1F9F9; 'tpl|Limpeza completa' = 0x1F9FC; 'tpl|Instalação básica' = 0x1F4E6; 'tpl|Windows em dia' = 0x1FA9F
    'tpl|Diagnóstico' = 0x1FA7A; 'tpl|Rede e Windows lento' = 0x1F310
    'quick|Chocolatey' = 0x1F36B; 'quick|DirectX' = 0x1F3AE; 'quick|Visual C++ Runtimes' = 0x1F527; 'quick|.NET Framework' = 0x1F9E9
    'quick|Atualizar apps' = 0x1F504; 'quick|Resumo do sistema' = 0x1F4BB; 'quick|Integração AD / Entra' = 0x1F510; 'quick|Atualizar o Windows' = 0x1F680
}
$script:azEmojiPalette = @(0x1F9F9, 0x1F9FC, 0x1F4E6, 0x1FA9F, 0x1FA7A, 0x1F310, 0x1F36B, 0x1F3AE, 0x1F527, 0x1F9E9, 0x1F504, 0x1F4BB, 0x1F510, 0x1F680, 0x2699, 0x1F6E0,
                          0x1F9F0, 0x1F6E1, 0x1F4E5, 0x1F9EA, 0x1F5A8, 0x1F4F6, 0x2601, 0x1F3E2, 0x1F50D, 0x1F4CB, 0x2B50, 0x26A1, 0x1F5D1, 0x1F4BE, 0x1F50C, 0x1F4CA,
                          0x1F4C1, 0x1F4F7, 0x1F4DE, 0x1F4E7, 0x1F512, 0x1F511, 0x1F527, 0x2705)

function ConvertFrom-AZCodePoint([int]$cp) { return [char]::ConvertFromUtf32($cp) }

function Get-AZHomeIcon([string]$Id, [string]$TemplateIcon = "") {
    # Ordem: icone escolhido pelo usuario para o item > icone do template > padrao do item > generico
    $ov = $null
    if ($script:settings.HomeIcons -is [System.Collections.IDictionary]) {
        $plainId = ConvertTo-AZPlain $Id   # ($pid e variavel automatica do PowerShell: nao usar)
        foreach ($k in $script:settings.HomeIcons.Keys) { if ((ConvertTo-AZPlain "$k") -eq $plainId) { $ov = $script:settings.HomeIcons[$k]; break } }
    }
    if ($ov) { return "$ov" }
    if ($TemplateIcon) { return $TemplateIcon }
    if ($script:azDefaultIcons.ContainsKey($Id)) { return (ConvertFrom-AZCodePoint $script:azDefaultIcons[$Id]) }
    return (ConvertFrom-AZCodePoint 0x25B6)
}

function New-AZEmojiBitmap([string]$Emoji, [int]$Size = 30) {
    # Desenha o emoji (glifo da fonte Segoe UI Emoji) em um bitmap transparente, na cor do texto dos botoes
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", [single]($Size * 0.62), [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $brush = New-Object System.Drawing.SolidBrush($script:themeColors.ForegroundButton)
        $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $g.DrawString($Emoji, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, $Size, $Size)), $sf)
        $font.Dispose(); $brush.Dispose(); $sf.Dispose()
    } finally { $g.Dispose() }
    return $bmp
}

function Show-AZIconPicker {
    # Escolha de emoji: grade de sugestoes + campo livre (Win + . abre o seletor de emojis do Windows).
    # Retorna o emoji escolhido, '' para "usar o padrao", ou $null se cancelado.
    param([string]$Current = "", [string]$Title = "Escolher ícone")
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title; $dlg.Size = New-Object System.Drawing.Size(420, 400)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg; Result = $null }; $script:iconUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Ícone (emoji):" 15 15 100))
    $ui.Text = New-Object System.Windows.Forms.TextBox
    $ui.Text.Location = New-Object System.Drawing.Point(120, 14); $ui.Text.Width = 70; $ui.Text.MaxLength = 8
    $ui.Text.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 14); $ui.Text.Text = $Current
    $dlg.Controls.Add($ui.Text)
    $dlg.Controls.Add((New-AZUiLabel "Digite/cole um emoji (Win + . abre o seletor do Windows) ou clique em uma sugestão:" 15 52 380))
    $dlg.Controls[$dlg.Controls.Count - 1].Height = 38; $dlg.Controls[$dlg.Controls.Count - 1].TextAlign = "TopLeft"
    $x0 = 15; $y0 = 95; $i = 0
    foreach ($cp in $script:azEmojiPalette) {
        $b = New-Object System.Windows.Forms.Button
        $b.Size = New-Object System.Drawing.Size(42, 38); $b.Location = New-Object System.Drawing.Point(($x0 + ($i % 8) * 47), ($y0 + [math]::Floor($i / 8) * 43))
        $b.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 14); $b.Text = (ConvertFrom-AZCodePoint $cp); $b.Padding = New-Object System.Windows.Forms.Padding(0)
        $b.Add_Click({ $script:iconUi.Text.Text = $this.Text })
        $dlg.Controls.Add($b); $i++
    }
    $bOk = New-AZUiButton "OK" 100 320 90; $bDef = New-AZUiButton "Usar padrão" 200 320 110; $bCancel = New-AZUiButton "Cancelar" 320 320 80
    $bOk.Add_Click({
        $u = $script:iconUi; $t = ($u.Text.Text -replace '[\x00-\x1F]', '').Trim()
        if ($t.Length -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Escolha ou digite um emoji (ou use 'Usar padrão').", "Ícone", "OK", "Information") | Out-Null; return }
        $u.Result = $t; $u.Dialog.Close()
    })
    $bDef.Add_Click({ $script:iconUi.Result = ""; $script:iconUi.Dialog.Close() })
    $bCancel.Add_Click({ $script:iconUi.Dialog.Close() })
    $dlg.Controls.AddRange(@($bOk, $bDef, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $r = $ui.Result
    $dlg.Dispose()
    return $r
}

function Get-AZTaskCatalog {
    # Todas as tarefas disponiveis nas abas, em ordem: [{Key; Group; GroupLabel; Name; Definition}]
    $list = New-Object System.Collections.Generic.List[object]
    $sources = @(
        @{ Id = 'system';          Label = 'Sistema';       Table = $script:systemTasks }
        @{ Id = 'maintenance';     Label = 'Manutenção';    Table = $script:maintenanceTasks }
        @{ Id = 'personalization'; Label = 'Personalização'; Table = $script:personalizationTasks }
        @{ Id = 'debloat';         Label = 'Otimização';    Table = $script:debloatTasks }
        @{ Id = 'endpoint';        Label = 'Segurança';     Table = $script:endpointSecurityTasks }
        @{ Id = 'apps';            Label = 'Software';      Table = $script:appTasks }
        @{ Id = 'shortcuts';       Label = 'Atalho';        Table = $script:shortcutTasks }
    )
    foreach ($s in $sources) {
        if (-not $s.Table) { continue }
        foreach ($name in @($s.Table.Keys)) {
            $list.Add(@{ Key = "$($s.Id)|$name"; Group = $s.Id; GroupLabel = $s.Label; Name = "$name"; Definition = $s.Table[$name] })
        }
    }
    return $list.ToArray()
}

function Get-AZAllTemplates {
    $all = New-Object System.Collections.Generic.List[object]
    foreach ($b in $script:azBuiltinTemplates) { $all.Add(@{ Name = $b.Name; Description = $b.Description; Tasks = @($b.Tasks); Builtin = $true }) }
    foreach ($t in @($script:settings.ActionTemplates)) {
        if ($t -and $t.Name) { $all.Add(@{ Name = "$($t.Name)"; Description = "$($t.Description)"; Icon = "$($t.Icon)"; Tasks = @($t.Tasks); Builtin = $false }) }
    }
    return $all.ToArray()
}

function Resolve-AZTemplateTasks($Keys) {
    # Converte as chaves do template nas tarefas reais (ignora e avisa as que nao existem mais)
    $byKey = @{}
    foreach ($c in (Get-AZTaskCatalog)) { $byKey[(ConvertTo-AZPlain $c.Key)] = $c }
    $tasks = [System.Collections.ArrayList]::new(); $missing = New-Object System.Collections.Generic.List[string]
    foreach ($k in @($Keys)) {
        $pk = ConvertTo-AZPlain "$k"
        if ($byKey.ContainsKey($pk)) { [void]$tasks.Add(@{ Name = $byKey[$pk].Name; Definition = $byKey[$pk].Definition }) }
        else { $missing.Add("$k") }
    }
    return @{ Tasks = $tasks; Missing = $missing.ToArray() }
}

function Invoke-AZTemplate($Template) {
    if (-not $Template) { return }
    $r = Resolve-AZTemplateTasks $Template.Tasks
    foreach ($m in $r.Missing) { Update-Status "AVISO: tarefa não encontrada no template '$($Template.Name)': $m" }
    if ($r.Tasks.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Este template não tem nenhuma tarefa válida.", "Template", "OK", "Warning") | Out-Null; return }
    $names = @($r.Tasks | ForEach-Object { "- $($_.Name)" })
    $shown = ($names | Select-Object -First 12) -join "`n"
    if ($names.Count -gt 12) { $shown += "`n... e mais $($names.Count - 12)" }
    if (-not (Confirm-Action "Executar '$($Template.Name)' ($($r.Tasks.Count) tarefa(s))?`n`n$shown" "Executar template")) { return }
    Update-Status "Template '$($Template.Name)': $($r.Tasks.Count) tarefa(s)."
    Start-Execution -CustomTasks $r.Tasks -Title $Template.Name
}

# ---------- Painel "Este computador" (modelo, serial, usuario, Windows, hardware) ----------
$script:azMachineInfoWork = {
    $ErrorActionPreference = 'SilentlyContinue'
    $cs = Get-CimInstance Win32_ComputerSystem; $bios = Get-CimInstance Win32_BIOS; $os = Get-CimInstance Win32_OperatingSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1; $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $ip = (Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=true" | Where-Object { $_.DefaultIPGateway } | Select-Object -First 1)
    $bit = $null; try { $bit = (Get-CimInstance -Namespace root/cimv2/Security/MicrosoftVolumeEncryption -ClassName Win32_EncryptableVolume -Filter "DriveLetter='C:'" -ErrorAction Stop | Select-Object -First 1).ProtectionStatus } catch {}
    $tpm = $null; try { $tpm = Get-Tpm -ErrorAction Stop } catch {}
    [pscustomobject]@{
        Manufacturer = "$($cs.Manufacturer)"; Model = "$($cs.Model)"; Serial = "$($bios.SerialNumber)"; Bios = "$($bios.SMBIOSBIOSVersion)"
        Host = "$($cs.Name)"; Domain = $(if ($cs.PartOfDomain) { "$($cs.Domain)" } else { "Grupo: $($cs.Domain)" }); ConsoleUser = "$($cs.UserName)"
        Windows = "$($cv.ProductName -replace 'Windows 10','Windows 11') $($cv.DisplayVersion) (build $($cv.CurrentBuild).$($cv.UBR))"
        Cpu = ("$($cpu.Name)" -replace '\s+', ' ').Trim(); RamGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        DiskFreeGB = [math]::Round($disk.FreeSpace / 1GB, 0); DiskTotalGB = [math]::Round($disk.Size / 1GB, 0)
        Ip = $(if ($ip) { "$(@($ip.IPAddress | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' })[0])" } else { '' }); Boot = $os.LastBootUpTime
        BitLocker = $(if ($null -eq $bit) { '?' } elseif ([int]$bit -eq 1) { 'ativo' } else { 'desligado' })
        Tpm = $(if ($tpm) { if ($tpm.TpmPresent) { if ($tpm.TpmReady) { 'pronto' } else { 'presente' } } else { 'ausente' } } else { '?' })
    }
}

function Get-AZMachineInfoLines {
    $i = $script:azMachineInfo
    if (-not $i) { return @("Carregando informações do computador...", "", "") }
    $up = if ($i.Boot) { $s = (Get-Date) - [datetime]$i.Boot; "{0}d {1}h" -f [int][math]::Floor($s.TotalDays), $s.Hours } else { '?' }
    $user = if ($env:USERDOMAIN) { "$($env:USERDOMAIN)\$($env:USERNAME)" } else { "$($env:USERNAME)" }
    $c1 = @("Modelo:  $(if ("$($i.Model)" -like "$($i.Manufacturer)*") { $i.Model } else { "$($i.Manufacturer) $($i.Model)" })", "Serial:  $($i.Serial)", "BIOS:  $($i.Bios)", "Nome:  $($i.Host)") -join "`n"
    $c2 = @("Usuário:  $user", "Domínio:  $($i.Domain)", "IP:  $($i.Ip)", "Ligado há:  $up") -join "`n"
    $c3 = @("Windows:  $($i.Windows)", "CPU:  $($i.Cpu)", "RAM:  $($i.RamGB) GB    Disco C:  $($i.DiskFreeGB) livres de $($i.DiskTotalGB) GB", "BitLocker:  $($i.BitLocker)    TPM:  $($i.Tpm)") -join "`n"
    return @($c1, $c2, $c3)
}

function Update-AZMachineInfoPanel {
    $p = $script:homePanel; if (-not $p) { return }
    $card = $p.Controls | Where-Object { $_.Name -eq 'AZHomeInfo' } | Select-Object -First 1
    if (-not $card) { return }
    $cols = @(Get-AZMachineInfoLines)
    $n = 0; foreach ($l in @($card.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left)) { $l.Text = "$($cols[$n])"; $n++ }
}

function Request-AZMachineInfo([switch]$Force) {
    if ($script:azMachineInfoBusy) { return }
    if ($script:azMachineInfo -and -not $Force) { return }
    $script:azMachineInfoBusy = $true
    Start-AZAsync -Work $script:azMachineInfoWork -OnDone {
        param($r)
        $script:azMachineInfoBusy = $false
        $v = @($r | Where-Object { $_ }) | Select-Object -First 1
        if ($v) { $script:azMachineInfo = $v; Update-AZMachineInfoPanel }
    } -OnError { param($m) $script:azMachineInfoBusy = $false; Update-Status "AVISO: não foi possível ler os dados do computador: $m" }
}

function New-AZMachineInfoCard {
    $card = New-Object System.Windows.Forms.Panel
    $card.Name = 'AZHomeInfo'; $card.Height = 96; $card.Margin = New-Object System.Windows.Forms.Padding(6, 4, 6, 6)
    $card.BorderStyle = 'FixedSingle'; $card.Padding = New-Object System.Windows.Forms.Padding(8, 6, 8, 4)
    $cols = @(Get-AZMachineInfoLines)
    foreach ($k in 0..2) {
        $l = New-Object System.Windows.Forms.Label; $l.Tag = 'AZInfoCol'; $l.AutoSize = $false; $l.AutoEllipsis = $true
        $l.Font = New-Object System.Drawing.Font("Segoe UI", 9); $l.Text = "$($cols[$k])"; $l.Top = 6; $l.Height = 84
        $card.Controls.Add($l)
    }
    $btn = New-Object System.Windows.Forms.Button; $btn.Text = "Copiar"; $btn.Tag = 'AZInfoBtn'; $btn.Size = New-Object System.Drawing.Size(70, 24)
    $btn.Add_Click({
        try {
            $card = $this.Parent
            $txt = (@($card.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left | ForEach-Object { $_.Text }) -join "`n") -replace '\s{2,}', ' '
            [System.Windows.Forms.Clipboard]::SetText($txt); Update-Status "Dados do computador copiados para a área de transferência."
        } catch { }
    })
    $btn2 = New-Object System.Windows.Forms.Button; $btn2.Text = "Atualizar"; $btn2.Tag = 'AZInfoBtn'; $btn2.Size = New-Object System.Drawing.Size(70, 24)
    $btn2.Add_Click({ Request-AZMachineInfo -Force })
    $card.Controls.AddRange(@($btn, $btn2))
    return $card
}

function Update-AZHomeLayout {
    # Cabecalhos na largura toda e botoes que dividem a linha igualmente (nunca ficam cortados na lateral)
    $p = $script:homePanel
    if (-not $p -or $p.ClientSize.Width -lt 200) { return }
    $avail = $p.ClientSize.Width - $p.Padding.Horizontal
    $groups = @{ AZHomeTpl = @{ Min = 290; H = 88 }; AZHomeQuick = @{ Min = 270; H = 80 }; AZHomeCfg = @{ Min = 290; H = 88 } }
    $p.SuspendLayout()
    try {
        foreach ($c in $p.Controls) {
            if ($c.Tag -eq "AZHeader") { $c.Width = [math]::Max(300, $avail - 12); continue }
            if ($c.Name -eq "AZHomeInfo") {
                $c.Width = [math]::Max(300, $avail - 12)
                $inner = $c.ClientSize.Width - 16 - 84
                $w1 = [int]($inner * 0.28); $w2 = [int]($inner * 0.24); $w3 = $inner - $w1 - $w2
                $x = 8; $n = 0
                foreach ($l in @($c.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left)) { $l.Left = $x; $l.Width = @($w1, $w2, $w3)[$n]; $x += $l.Width + 6; $n++ }
                $by = 6; foreach ($b in @($c.Controls | Where-Object { $_.Tag -eq 'AZInfoBtn' })) { $b.Left = $c.ClientSize.Width - 78; $b.Top = $by; $by += 30 }
                continue
            }
            if ($c.Name -eq "AZHomeScore") { Update-AZScoreCardLayout $c $avail; continue }
            $g = $groups["$($c.Name)"]
            if ($g) {
                $cols = [math]::Max(1, [math]::Floor($avail / ($g.Min + 12)))
                $c.Width = [int]([math]::Floor($avail / $cols) - 12); $c.Height = $g.H
            }
        }
    } finally { $p.ResumeLayout($true) }
    if ($p.HorizontalScroll.Value -ne 0) { $p.AutoScrollPosition = New-Object System.Drawing.Point(0, [math]::Abs($p.AutoScrollPosition.Y)) }
}

function New-AZHomeButton($Title, $Desc, $Tag, [int]$W = 300, [int]$H = 84, [string]$Icon = "") {
    if ('AZHomeButton' -as [type]) {
        # titulo grande/negrito + subtitulo menor (desenhado pelo proprio botao)
        $b = New-Object AZHomeButton; $b.Title = "$Title"; $b.Subtitle = "$Desc"; $b.Text = ""; $b.AccessibleName = "$Title. $Desc"
    } else {
        $b = New-Object System.Windows.Forms.Button; $b.Text = "$Title`r`n$Desc"; $b.TextAlign = 'MiddleLeft'
    }
    $b.Size = New-Object System.Drawing.Size($W, $H); $b.Margin = New-Object System.Windows.Forms.Padding(6)
    $b.Padding = New-Object System.Windows.Forms.Padding(8, 0, 6, 0)
    if ($Icon) { $b.Image = New-AZEmojiBitmap $Icon 34; $b.ImageAlign = 'MiddleLeft'; $b.TextImageRelation = 'ImageBeforeText' }
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $b.Tag = $Tag
    return $b
}

function Build-AZHome {
    $p = $script:homePanel
    if (-not $p) { return }
    if (-not $script:homeResizeHooked) {
        $script:homeResizeHooked = $true
        # cabecalhos ocupam a largura toda (acompanham o redimensionamento da janela)
        $p.Add_SizeChanged({ Update-AZHomeLayout })
    }
    $p.SuspendLayout()
    try {
        foreach ($c in @($p.Controls)) { $p.Controls.Remove($c); if ($c -is [System.Windows.Forms.Button] -and $c.Image) { $c.Image.Dispose() }; $c.Dispose() }
        $addHeader = {
            param($text)
            $l = New-Object System.Windows.Forms.Label
            $l.Text = $text; $l.AutoSize = $false; $l.Tag = "AZHeader"; $l.Width = [math]::Max(300, $p.ClientSize.Width - 32); $l.Height = 30
            $l.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
            $l.Margin = New-Object System.Windows.Forms.Padding(6, 10, 6, 2); $l.TextAlign = 'BottomLeft'
            $p.Controls.Add($l)   # largura total: forca a quebra de linha sem SetFlowBreak (que deixava um vao grande)
        }
        & $addHeader "Este computador"
        $p.Controls.Add((New-AZMachineInfoCard))
        Request-AZMachineInfo
        & $addHeader "Conformidade"
        $p.Controls.Add((New-AZScoreCard))
        & $addHeader "Templates de ação  (um clique executa a lista de tarefas)"
        $hidden = @(@($script:settings.HomeHidden) | ForEach-Object { ConvertTo-AZPlain "$_" })
        $anyShown = $false
        foreach ($t in (Get-AZAllTemplates)) {
            if ($hidden -contains (ConvertTo-AZPlain "tpl|$($t.Name)")) { continue }
            $anyShown = $true
            $title = if ($t.Builtin) { $t.Name } else { "$($t.Name)  (meu)" }
            $b = New-AZHomeButton $title $t.Description $t 300 76 (Get-AZHomeIcon "tpl|$($t.Name)" $t.Icon); $b.Name = "AZHomeTpl"
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }

        $quickShown = @($script:azQuickButtons | Where-Object { $hidden -notcontains (ConvertTo-AZPlain "quick|$($_.Title)") })
        if ($quickShown.Count -gt 0) { & $addHeader "Instalar / ajustar agora" }
        foreach ($q in $quickShown) {
            $anyShown = $true
            $b = New-AZHomeButton $q.Title $q.Desc @{ Name = $q.Title; Description = $q.Desc; Tasks = @($q.Key); Builtin = $true } 240 66 (Get-AZHomeIcon "quick|$($q.Title)"); $b.Name = "AZHomeQuick"
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }

        & $addHeader "Configurar"
        if (-not $anyShown) {
            $info = New-Object System.Windows.Forms.Label
            $info.Text = "Todos os itens da Home estão escondidos. Use 'Personalizar Home...' para escolher o que mostrar."
            $info.AutoSize = $false; $info.Tag = "AZHeader"; $info.Height = 24; $info.Width = [math]::Max(300, $p.ClientSize.Width - 32); $info.Margin = New-Object System.Windows.Forms.Padding(6)
            $p.Controls.Add($info)
        }
        $bMgr = New-AZHomeButton "Configurar templates..." "Criar, editar, duplicar e excluir seus templates" $null 300 74 (ConvertFrom-AZCodePoint 0x1F6E0)
        $bMgr.Name = "AZHomeCfg"; $bMgr.Add_Click({ Show-AZTemplateManager })
        $bHome = New-AZHomeButton "Personalizar Home..." "Escolha o que aparece aqui e troque os ícones" $null 300 74 (ConvertFrom-AZCodePoint 0x1F39B)
        $bHome.Name = "AZHomeCfg"; $bHome.Add_Click({ Show-AZHomeCustomizer })
        $bNew = New-AZHomeButton "Novo template..." "Escolha as tarefas, o ícone e salve com um nome" $null 300 74 (ConvertFrom-AZCodePoint 0x2795)
        $bNew.Name = "AZHomeCfg"; $bNew.Add_Click({ if (Show-AZTemplateEditor $null) { Build-AZHome } })
        $p.Controls.AddRange(@($bHome, $bMgr, $bNew))
    } finally { $p.ResumeLayout($true) }
    Apply-DarkTheme -Control $p
    Update-AZHomeScoreCard
    Update-AZHomeLayout
}

function Save-AZTemplates($list) {
    $prev = $script:settings.ActionTemplates
    $script:settings.ActionTemplates = @($list)
    if (-not (Save-AZSettings)) { $script:settings.ActionTemplates = $prev; return $false }
    return $true
}

function Show-AZTemplateEditor($Template) {
    # Retorna $true se salvou. $Template = $null para criar um novo; hashtable (nao padrao) para editar.
    $isNew = ($null -eq $Template)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $(if ($isNew) { "Novo template" } else { "Editar template" }); $dlg.Size = New-Object System.Drawing.Size(680, 600)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg; Saved = $false; OldName = $(if ($isNew) { "" } else { $Template.Name }) }; $script:tplUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 15 80))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(100, 15); $ui.Name.Width = 540; $ui.Name.MaxLength = 40
    $dlg.Controls.Add($ui.Name)
    $dlg.Controls.Add((New-AZUiLabel "Descrição:" 15 48 80))
    $ui.Desc = New-Object System.Windows.Forms.TextBox; $ui.Desc.Location = New-Object System.Drawing.Point(100, 48); $ui.Desc.Width = 540; $ui.Desc.MaxLength = 120
    $dlg.Controls.Add($ui.Desc)
    $dlg.Controls.Add((New-AZUiLabel "Ícone (emoji):" 15 81 90))
    $ui.Icon = New-Object System.Windows.Forms.TextBox; $ui.Icon.Location = New-Object System.Drawing.Point(100, 80); $ui.Icon.Width = 60; $ui.Icon.MaxLength = 8
    $ui.Icon.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 12); $ui.Icon.Text = $(if ($isNew) { (ConvertFrom-AZCodePoint 0x1F4CC) } else { "$($Template.Icon)" })
    $bPick = New-AZUiButton "Escolher..." 170 80 110
    $bPick.Add_Click({ $r = Show-AZIconPicker $script:tplUi.Icon.Text "Ícone do template"; if ($null -ne $r) { $script:tplUi.Icon.Text = $r } })
    $dlg.Controls.AddRange(@($ui.Icon, $bPick))
    $dlg.Controls.Add((New-AZUiLabel "Marque as tarefas (executam na ordem da lista; use Subir/Descer):" 15 116 640))

    $ui.List = New-Object System.Windows.Forms.CheckedListBox
    $ui.List.Location = New-Object System.Drawing.Point(15, 142); $ui.List.Size = New-Object System.Drawing.Size(540, 366); $ui.List.CheckOnClick = $true
    $ui.Keys = New-Object System.Collections.ArrayList
    $catalog = @(Get-AZTaskCatalog)
    $byKey = @{}; foreach ($c in $catalog) { $byKey[$c.Key] = $c }
    $ordered = New-Object System.Collections.Generic.List[object]
    $chosenKeys = @(); if (-not $isNew) { $chosenKeys = @($Template.Tasks | Where-Object { $byKey.ContainsKey("$_") }) }
    foreach ($k in $chosenKeys) { $ordered.Add(@{ Item = $byKey["$k"]; Checked = $true }) }
    foreach ($c in $catalog) { if ($chosenKeys -notcontains $c.Key) { $ordered.Add(@{ Item = $c; Checked = $false }) } }
    foreach ($o in $ordered) { [void]$ui.List.Items.Add("[$($o.Item.GroupLabel)] $($o.Item.Name)", $o.Checked); [void]$ui.Keys.Add($o.Item.Key) }
    $dlg.Controls.Add($ui.List)
    $bUp = New-AZUiButton "Subir" 565 142 85; $bDown = New-AZUiButton "Descer" 565 176 85
    $move = {
        param([int]$delta)
        $u = $script:tplUi; $i = $u.List.SelectedIndex; $j = $i + $delta
        if ($i -lt 0 -or $j -lt 0 -or $j -ge $u.List.Items.Count) { return }
        $ti = $u.List.Items[$i]; $ci = $u.List.GetItemChecked($i); $tj = $u.List.Items[$j]; $cj = $u.List.GetItemChecked($j)
        $u.List.Items[$i] = $tj; $u.List.SetItemChecked($i, $cj); $u.List.Items[$j] = $ti; $u.List.SetItemChecked($j, $ci)
        $ki = $u.Keys[$i]; $u.Keys[$i] = $u.Keys[$j]; $u.Keys[$j] = $ki
        $u.List.SelectedIndex = $j
    }
    $script:tplMove = $move
    $bUp.Add_Click({ & $script:tplMove -1 }); $bDown.Add_Click({ & $script:tplMove 1 })
    $dlg.Controls.AddRange(@($bUp, $bDown))
    if (-not $isNew) { $ui.Name.Text = "$($Template.Name)"; $ui.Desc.Text = "$($Template.Description)" }

    $bOk = New-AZUiButton "Salvar" 455 520 95; $bCancel = New-AZUiButton "Cancelar" 560 520 95
    $bCancel.Add_Click({ $script:tplUi.Dialog.Close() })
    $bOk.Add_Click({
        $u = $script:tplUi
        $name = ($u.Name.Text -replace '[\x00-\x1F]', '').Trim(); $desc = ($u.Desc.Text -replace '[\x00-\x1F]', '').Trim()
        if ($name.Length -lt 2) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Informe um nome (mínimo 2 caracteres).", "Template", "OK", "Warning") | Out-Null; return }
        $taken = @(Get-AZAllTemplates | Where-Object { $_.Name -ieq $name -and $_.Name -ine $u.OldName })
        if ($taken.Count -gt 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Já existe um template chamado '$name'.", "Template", "OK", "Warning") | Out-Null; return }
        $keys = @(); for ($i = 0; $i -lt $u.List.Items.Count; $i++) { if ($u.List.GetItemChecked($i)) { $keys += "$($u.Keys[$i])" } }
        if ($keys.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Marque pelo menos uma tarefa.", "Template", "OK", "Warning") | Out-Null; return }
        $others = @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $u.OldName })
        $icon = ($u.Icon.Text -replace '[\x00-\x1F]', '').Trim()
        $mine = @{ Name = $name; Description = $desc; Icon = $icon; Tasks = $keys }
        # na edicao, o template volta para a mesma posicao
        $all = @(); $placed = $false
        foreach ($t in @($script:settings.ActionTemplates)) { if ($t -and $t.Name -ieq $u.OldName -and $u.OldName) { $all += $mine; $placed = $true } elseif ($t) { $all += $t } }
        if (-not $placed) { $all += $mine }
        if (Save-AZTemplates $all) { $u.Saved = $true; Update-Status "Template salvo: $name ($($keys.Count) tarefa(s))."; Build-AZHome; $u.Dialog.Close() }
        else { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Não foi possível salvar as configurações.", "Template", "OK", "Error") | Out-Null }
    })
    $dlg.Controls.AddRange(@($bOk, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $saved = $ui.Saved
    $dlg.Dispose()
    return $saved
}

function Show-AZTemplateManager {
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Templates de ação"; $dlg.Size = New-Object System.Drawing.Size(640, 470)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:tplMgr = $ui
    $ui.List = New-Object System.Windows.Forms.ListBox; $ui.List.Location = New-Object System.Drawing.Point(15, 15); $ui.List.Size = New-Object System.Drawing.Size(400, 360)
    $ui.Info = New-AZUiLabel "" 15 380 400; $ui.Info.Height = 45; $ui.Info.TextAlign = "TopLeft"
    $bNew = New-AZUiButton "Novo..." 430 15 180; $bEdit = New-AZUiButton "Editar..." 430 50 180; $bDup = New-AZUiButton "Duplicar" 430 85 180
    $bDel = New-AZUiButton "Excluir" 430 120 180; $bClose = New-AZUiButton "Fechar" 430 390 180
    $dlg.Controls.AddRange(@($ui.List, $ui.Info, $bNew, $bEdit, $bDup, $bDel, $bClose))
    $script:tplMgrRefresh = {
        $u = $script:tplMgr; $u.All = @(Get-AZAllTemplates)
        $u.List.Items.Clear()
        foreach ($t in $u.All) { [void]$u.List.Items.Add($(if ($t.Builtin) { "$($t.Name)   (padrão)" } else { "$($t.Name)   (meu)" })) }
        Build-AZHome
    }
    $ui.List.Add_SelectedIndexChanged({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex
        if ($i -ge 0 -and $i -lt $u.All.Count) { $t = $u.All[$i]; $u.Info.Text = "$($t.Description)`n$(@($t.Tasks).Count) tarefa(s)$(if ($t.Builtin) { ' - padrao: use Duplicar para personalizar.' })" }
    })
    $bNew.Add_Click({ if (Show-AZTemplateEditor $null) { & $script:tplMgrRefresh } })
    $bEdit.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrão não podem ser editados. Use 'Duplicar' para criar uma copia sua.", "Templates", "OK", "Information") | Out-Null; return }
        if (Show-AZTemplateEditor $t) { & $script:tplMgrRefresh }
    })
    $bDup.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        $base = "$($t.Name) (copia)"; $n = $base; $k = 2
        while (@(Get-AZAllTemplates | Where-Object { $_.Name -ieq $n }).Count -gt 0) { $n = "$base $k"; $k++ }
        $copy = @{ Name = $n; Description = "$($t.Description)"; Icon = "$($t.Icon)"; Tasks = @($t.Tasks) }
        if (Save-AZTemplates (@($script:settings.ActionTemplates | Where-Object { $_ }) + $copy)) { & $script:tplMgrRefresh }
    })
    $bDel.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrão não podem ser excluidos.", "Templates", "OK", "Information") | Out-Null; return }
        if (-not (Confirm-Action "Excluir o template '$($t.Name)'?")) { return }
        if (Save-AZTemplates @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $t.Name })) { & $script:tplMgrRefresh }
    })
    $bClose.Add_Click({ $script:tplMgr.Dialog.Close() })
    & $script:tplMgrRefresh
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Show-AZHomeCustomizer {
    # Escolhe quais templates e botoes aparecem na Home (marcado = aparece)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Personalizar Home"; $dlg.Size = New-Object System.Drawing.Size(560, 610)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:homeCustUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Marque o que deve aparecer na Home (os desmarcados ficam escondidos; você pode voltar aqui quando quiser):" 15 12 515))
    $dlg.Controls[0].Height = 40; $dlg.Controls[0].TextAlign = "TopLeft"
    $ui.List = New-Object System.Windows.Forms.CheckedListBox
    $ui.List.Location = New-Object System.Drawing.Point(15, 58); $ui.List.Size = New-Object System.Drawing.Size(515, 400); $ui.List.CheckOnClick = $true
    $ui.Ids = New-Object System.Collections.ArrayList
    $hidden = @(@($script:settings.HomeHidden) | ForEach-Object { ConvertTo-AZPlain "$_" })
    $ui.TplIcons = @{}
    foreach ($t in (Get-AZAllTemplates)) {
        $id = "tpl|$($t.Name)"; $ui.TplIcons[$id] = "$($t.Icon)"
        [void]$ui.List.Items.Add("[Template] $(Get-AZHomeIcon $id $t.Icon) $($t.Name)$(if (-not $t.Builtin) { '  (meu)' })", ($hidden -notcontains (ConvertTo-AZPlain $id))); [void]$ui.Ids.Add($id)
    }
    foreach ($q in $script:azQuickButtons) {
        $id = "quick|$($q.Title)"
        [void]$ui.List.Items.Add("[Botão] $(Get-AZHomeIcon $id) $($q.Title) - $($q.Desc)", ($hidden -notcontains (ConvertTo-AZPlain $id))); [void]$ui.Ids.Add($id)
    }
    $ui.PendingIcons = @{}; foreach ($k in @($script:settings.HomeIcons.Keys)) { $ui.PendingIcons[$k] = $script:settings.HomeIcons[$k] }
    $bIcon = New-AZUiButton "Alterar ícone..." 15 505 140
    $bIcon.Add_Click({
        $u = $script:homeCustUi; $i = $u.List.SelectedIndex
        if ($i -lt 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Selecione um item da lista para trocar o ícone.", "Home", "OK", "Information") | Out-Null; return }
        $id = "$($u.Ids[$i])"
        $cur = if ($u.PendingIcons.ContainsKey($id)) { $u.PendingIcons[$id] } else { Get-AZHomeIcon $id "$($u.TplIcons[$id])" }
        $r = Show-AZIconPicker $cur "Ícone de: $($u.List.Items[$i])"
        if ($null -eq $r) { return }
        if ($r -eq "") { [void]$u.PendingIcons.Remove($id) } else { $u.PendingIcons[$id] = $r }
        $u.List.Items[$i] = ($u.List.Items[$i] -replace '^(\[[^\]]+\]) \S+ ', '$1 ')   # remove emoji antigo do texto
        $u.List.Items[$i] = ($u.List.Items[$i] -replace '^(\[[^\]]+\]) ', ("`$1 " + $(if ($r -eq "") { Get-AZHomeIcon $id "$($u.TplIcons[$id])" } else { $r }) + " "))
        $u.List.SetItemChecked($i, $u.List.GetItemChecked($i))
    })
    $bAll = New-AZUiButton "Marcar todos" 15 470 120; $bNone = New-AZUiButton "Desmarcar todos" 145 470 130
    $bOk = New-AZUiButton "Salvar" 330 470 95; $bCancel = New-AZUiButton "Cancelar" 435 470 95
    $bAll.Add_Click({ $l = $script:homeCustUi.List; for ($i = 0; $i -lt $l.Items.Count; $i++) { $l.SetItemChecked($i, $true) } })
    $bNone.Add_Click({ $l = $script:homeCustUi.List; for ($i = 0; $i -lt $l.Items.Count; $i++) { $l.SetItemChecked($i, $false) } })
    $bCancel.Add_Click({ $script:homeCustUi.Dialog.Close() })
    $bOk.Add_Click({
        $u = $script:homeCustUi
        $hide = @(); for ($i = 0; $i -lt $u.List.Items.Count; $i++) { if (-not $u.List.GetItemChecked($i)) { $hide += "$($u.Ids[$i])" } }
        $prev = $script:settings.HomeHidden; $prevIcons = $script:settings.HomeIcons
        $script:settings.HomeHidden = $hide; $script:settings.HomeIcons = $u.PendingIcons
        if (-not (Save-AZSettings)) { $script:settings.HomeHidden = $prev; $script:settings.HomeIcons = $prevIcons; [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Não foi possível salvar as configurações.", "Home", "OK", "Error") | Out-Null; return }
        Update-Status "Home personalizada: $($u.List.Items.Count - $hide.Count) item(ns) visível(is), $($hide.Count) escondido(s)."
        Build-AZHome
        $u.Dialog.Close()
    })
    $dlg.Controls.AddRange(@($ui.List, $bAll, $bNone, $bIcon, $bOk, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}
# ===================================================================================
# DRIVERS: inventario dos drivers instalados, verificacao de versoes mais novas e download/instalacao
#   Fontes (oficiais): Windows Update (WUA) para localizar/instalar atualizacoes de driver e Catalogo do
#   Microsoft Update para buscar/baixar o pacote (.cab, com conferencia de hash e assinatura).
#   Links para o site do fabricante (OEM e fornecedor do chip) quando o Windows Update nao tem versao nova.
# ===================================================================================
$script:drvMachine = $null
$script:drvInstalled = @()
$script:drvUpdates = @()
$script:drvChecked = $false

$script:drvCatMap = @{}
$script:drvCatChecked = $false
$script:drvFlow = $null

$script:drvRestorePointWork = {
    try { Checkpoint-Computer -Description "AZTools - antes de atualizar drivers" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; return "Ponto de restauração criado." }
    catch { return "Ponto de restauração NÃO criado: $($_.Exception.Message)" }
}

# Busca AUTOMATICA no Catalogo do Microsoft Update por hardware (VEN/DEV ou VID/PID): devolve o pacote mais recente de cada consulta
$script:drvCatalogAutoWork = {
    param($queries)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    $strip = { param($s) (([regex]::Replace("$s", '<[^>]+>', ' ')) -replace '\s+', ' ').Trim() }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($q in $queries) {
        try {
            $r = Invoke-WebRequest -Uri ("https://www.catalog.update.microsoft.com/Search.aspx?q=" + [uri]::EscapeDataString($q)) -UseBasicParsing -TimeoutSec 30
            $best = $null
            foreach ($m in [regex]::Matches($r.Content, '<tr[^>]*id="([0-9a-fA-F\-]{36})_R\d+"[^>]*>(.*?)</tr>', 'Singleline')) {
                $c = @{}
                foreach ($cm in [regex]::Matches($m.Groups[2].Value, '_C(\d)_R\d+"[^>]*>(.*?)</td>', 'Singleline')) { $c[[int]$cm.Groups[1].Value] = & $strip $cm.Groups[2].Value }
                if (-not $c.ContainsKey(1) -or -not $c.ContainsKey(2)) { continue }
                # so pacotes de Windows 10/11 para este PC (x64); fora servidor, ARM, versoes antigas e Insider
                if ($c[2] -notmatch 'Windows (10|11)' -or "$($c[2]) $($c[1])" -match 'Server|ARM64|Insider|Windows 7|Windows 8') { continue }
                $date = $null; try { $date = [datetime]::ParseExact($c[4], 'M/d/yyyy', [Globalization.CultureInfo]::InvariantCulture) } catch { }
                $cand = [pscustomobject]@{ Query = $q; UpdateId = $m.Groups[1].Value; Title = $c[1]; Products = $c[2]; Class = $c[3]; Date = $date; Version = $c[5]; Size = ($c[6] -replace '\s*\d{6,}\s*$', '') }
                if (-not $best -or ($cand.Date -and (-not $best.Date -or $cand.Date -gt $best.Date))) { $best = $cand }
            }
            if ($best) { $out.Add($best) }
        } catch { }
    }
    return $out.ToArray()
}

# ---------- trabalhos em segundo plano (AUTOSSUFICIENTES: rodam em outro runspace) ----------
$script:drvInventoryWork = {
    $cs = Get-CimInstance Win32_ComputerSystem
    $bios = Get-CimInstance Win32_BIOS
    $list = New-Object System.Collections.Generic.List[object]
    foreach ($d in (Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DeviceName -and $_.DriverVersion })) {
        $list.Add([pscustomobject]@{
            Name = "$($d.DeviceName)"; Class = "$($d.DeviceClass)"; Manufacturer = "$($d.Manufacturer)"; Provider = "$($d.DriverProviderName)"
            Version = "$($d.DriverVersion)"; Date = $d.DriverDate; Inf = "$($d.InfName)"; HardwareId = "$($d.HardWareID)"; DeviceId = "$($d.DeviceID)"
        })
    }
    return @{ Machine = @{ Manufacturer = "$($cs.Manufacturer)"; Model = "$($cs.Model)"; Serial = "$($bios.SerialNumber)" }; Drivers = $list.ToArray() }
}

$script:drvWuaSearchWork = {
    $session = New-Object -ComObject Microsoft.Update.Session
    $searcher = $session.CreateUpdateSearcher()
    $res = $searcher.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($u in $res.Updates) {
        $out.Add([pscustomobject]@{
            UpdateId = "$($u.Identity.UpdateID)"; Title = "$($u.Title)"; Manufacturer = "$($u.DriverManufacturer)"; Model = "$($u.DriverModel)"
            Class = "$($u.DriverClass)"; Provider = "$($u.DriverProvider)"; VerDate = [datetime]$u.DriverVerDate
            HardwareId = "$($u.DriverHardwareID)"; SizeMB = [math]::Round($u.MaxDownloadSize / 1MB, 1)
        })
    }
    return $out.ToArray()
}

$script:drvWuaInstallWork = {
    param($ids, $makeRestorePoint)
    $note = ""
    if ($makeRestorePoint) {
        try { Checkpoint-Computer -Description "AZTools - antes de atualizar drivers" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; $note = "Ponto de restauração criado." }
        catch { $note = "Ponto de restauração NÃO criado: $($_.Exception.Message)" }
    }
    $session = New-Object -ComObject Microsoft.Update.Session
    $searcher = $session.CreateUpdateSearcher()
    $res = $searcher.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    $coll = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($u in $res.Updates) {
        if ($ids -contains "$($u.Identity.UpdateID)") { if (-not $u.EulaAccepted) { $u.AcceptEula() }; [void]$coll.Add($u) }
    }
    if ($coll.Count -eq 0) { return @{ Ok = $false; Note = $note; Message = "Nenhuma das atualizações selecionadas esta mais disponível no Windows Update."; Items = @() } }
    $dl = $session.CreateUpdateDownloader(); $dl.Updates = $coll; [void]$dl.Download()
    $inst = $session.CreateUpdateInstaller(); $inst.Updates = $coll; $ir = $inst.Install()
    $items = @(); for ($i = 0; $i -lt $coll.Count; $i++) { $items += @{ Title = "$($coll.Item($i).Title)"; Code = [int]$ir.GetUpdateResult($i).ResultCode } }
    return @{ Ok = ([int]$ir.ResultCode -eq 2); ResultCode = [int]$ir.ResultCode; Reboot = [bool]$ir.RebootRequired; Note = $note; Items = $items; Message = "" }
}

$script:drvCatalogSearchWork = {
    param($q)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    $r = Invoke-WebRequest -Uri ("https://www.catalog.update.microsoft.com/Search.aspx?q=" + [uri]::EscapeDataString($q)) -UseBasicParsing -TimeoutSec 40
    $strip = { param($s) (([regex]::Replace("$s", '<[^>]+>', ' ')) -replace '\s+', ' ').Trim() }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($m in [regex]::Matches($r.Content, '<tr[^>]*id="([0-9a-fA-F\-]{36})_R\d+"[^>]*>(.*?)</tr>', 'Singleline')) {
        $id = $m.Groups[1].Value; $row = $m.Groups[2].Value
        $c = @{}
        foreach ($cm in [regex]::Matches($row, '_C(\d)_R\d+"[^>]*>(.*?)</td>', 'Singleline')) { $c[[int]$cm.Groups[1].Value] = & $strip $cm.Groups[2].Value }
        if (-not $c.ContainsKey(1)) { continue }
        $date = $null; try { $date = [datetime]::ParseExact($c[4], 'M/d/yyyy', [Globalization.CultureInfo]::InvariantCulture) } catch { }
        $out.Add([pscustomobject]@{ UpdateId = $id; Title = $c[1]; Products = $c[2]; Class = $c[3]; Date = $date; Version = $c[5]; Size = ($c[6] -replace '\s*\d{6,}\s*$', '') })
    }
    return $out.ToArray()
}

$script:drvCatalogDownloadWork = {
    param($updateId, $destDir)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    if ($updateId -notmatch '^[0-9a-fA-F\-]{36}$') { throw "Identificador de atualização inválido." }
    $body = 'updateIDs=' + [uri]::EscapeDataString('[{"size":0,"languages":"","uidInfo":"' + $updateId + '","updateID":"' + $updateId + '"}]')
    $r = Invoke-WebRequest -Uri 'https://www.catalog.update.microsoft.com/DownloadDialog.aspx' -Method Post -Body $body -ContentType 'application/x-www-form-urlencoded' -UseBasicParsing -TimeoutSec 40
    $files = @{}
    foreach ($m in [regex]::Matches($r.Content, "downloadInformation\[\d+\]\.files\[(\d+)\]\.(url|fileName|digest)\s*=\s*'([^']*)'")) {
        $i = [int]$m.Groups[1].Value; if (-not $files.ContainsKey($i)) { $files[$i] = @{} }; $files[$i][$m.Groups[2].Value] = $m.Groups[3].Value
    }
    if ($files.Count -eq 0) { throw "O Catálogo não devolveu arquivo para este item." }
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    $results = @()
    foreach ($k in ($files.Keys | Sort-Object)) {
        $f = $files[$k]
        if ("$($f.url)" -notmatch '^https://[\w.\-]+\.(windowsupdate\.com|microsoft\.com|delivery\.mp\.microsoft\.com)/') { throw "URL de download fora dos dominios da Microsoft: $($f.url)" }
        $name = ($f.fileName -replace '[\\/:*?"<>|]', '_')
        $path = Join-Path $destDir $name
        $wc = New-Object System.Net.WebClient
        try { $wc.DownloadFile($f.url, $path) } finally { $wc.Dispose() }
        # Conferencia de integridade (SHA1 informado pelo Catalogo) e assinatura digital
        $sha1 = [Convert]::ToBase64String((New-Object System.Security.Cryptography.SHA1Managed).ComputeHash([System.IO.File]::ReadAllBytes($path)))
        $sig = Get-AuthenticodeSignature -FilePath $path
        $results += @{ Path = $path; Name = $name; DigestOk = ("$($f.digest)" -eq $sha1); Signature = "$($sig.Status)"; Signer = "$($sig.SignerCertificate.Subject)" }
    }
    return $results
}

$script:drvPnpInstallWork = {
    param($cab)
    $dir = Join-Path ([System.IO.Path]::GetDirectoryName($cab)) ("extraido_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $ex = & "$env:SystemRoot\System32\expand.exe" -F:* $cab $dir 2>&1 | Out-String
    $infs = @(Get-ChildItem -Path $dir -Filter *.inf -Recurse -ErrorAction SilentlyContinue)
    if ($infs.Count -eq 0) { return @{ Ok = $false; Output = "Nenhum .inf encontrado no pacote.`n$ex"; Dir = $dir } }
    $out = & "$env:SystemRoot\System32\pnputil.exe" /add-driver (Join-Path $dir '*.inf') /subdirs /install 2>&1 | Out-String
    $code = $LASTEXITCODE
    return @{ Ok = ($code -eq 0 -or $code -eq 3010); Code = $code; Reboot = ($code -eq 3010); Output = $out; Dir = $dir }
}

# ---------- links de fabricante ----------
function Get-AZDriverVendorLink($Row) {
    # Retorna @{ Url; Hint } para a pagina de downloads mais adequada (fornecedor do chip; senao, o fabricante do PC)
    $hw = "$($Row.HardwareId)"
    if ($hw -match 'VEN_([0-9A-Fa-f]{4})') {
        switch ($Matches[1].ToUpper()) {
            '10DE' { return @{ Url = 'https://www.nvidia.com/en-us/drivers/'; Hint = 'NVIDIA' } }
            '1002' { return @{ Url = 'https://www.amd.com/en/support/download/drivers.html'; Hint = 'AMD' } }
            '1022' { return @{ Url = 'https://www.amd.com/en/support/download/drivers.html'; Hint = 'AMD' } }
            '8086' { return @{ Url = 'https://www.intel.com/content/www/us/en/support/detect.html'; Hint = 'Intel Driver & Support Assistant' } }
            '10EC' { return @{ Url = 'https://www.realtek.com/Download'; Hint = 'Realtek' } }
            '14E4' { return @{ Url = 'https://www.broadcom.com/support/download-search'; Hint = 'Broadcom' } }
        }
    }
    $mf = "$($script:drvMachine.Manufacturer)"; $serial = "$($script:drvMachine.Serial)"
    switch -Regex ($mf) {
        'Dell'                 { return @{ Url = "https://www.dell.com/support/home/en-us/product-support/servicetag/$([uri]::EscapeDataString($serial))/drivers"; Hint = 'Dell (pelo Service Tag)' } }
        'HP|Hewlett'           { return @{ Url = 'https://support.hp.com/br-pt/drivers'; Hint = 'HP (número de serie copiado para a área de transferência)'; Copy = $serial } }
        'LENOVO'               { return @{ Url = 'https://pcsupport.lenovo.com/br/pt/'; Hint = 'Lenovo (número de serie copiado)'; Copy = $serial } }
        'ASUS'                 { return @{ Url = 'https://www.asus.com/support/download-center/'; Hint = 'ASUS'; Copy = "$($script:drvMachine.Model)" } }
        'Acer'                 { return @{ Url = 'https://www.acer.com/br-pt/support/drivers-and-manuals'; Hint = 'Acer'; Copy = $serial } }
        'Micro-Star|MSI'       { return @{ Url = 'https://www.msi.com/support/download/'; Hint = 'MSI'; Copy = "$($script:drvMachine.Model)" } }
        'Microsoft'            { return @{ Url = 'https://support.microsoft.com/surface/download-drivers-and-firmware-for-surface-09bb2e09-2a4b-cb69-0951-078a7739e120'; Hint = 'Surface' } }
        'Samsung'              { return @{ Url = 'https://www.samsung.com/br/support/'; Hint = 'Samsung'; Copy = $serial } }
    }
    return @{ Url = 'https://www.catalog.update.microsoft.com/'; Hint = 'Catálogo do Microsoft Update' }
}

function Open-AZUrl([string]$Url) {
    if ($Url -notmatch '^https://') { return }
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList $Url } catch { Update-Status "AVISO: não foi possível abrir $Url ($($_.Exception.Message))" }
}

# ---------- apresentacao ----------
function Get-AZVersionFromText([string]$Text) {
    # titulos do Windows Update/Catalogo trazem a versao no fim ("Intel - Net - 22.250.1.2"): pega a ultima sequencia a.b.c[.d]
    $m = [regex]::Matches("$Text", '\d+(?:\.\d+){2,3}')
    if ($m.Count -gt 0) { return $m[$m.Count - 1].Value }
    return ""
}

function Get-AZDriverQuery($Row) {
    # identificador de hardware usado na busca do Catalogo: PCI (VEN/DEV) ou USB (VID/PID)
    $hw = "$($Row.HardwareId)"
    if ($hw -match '(VEN_[0-9A-Fa-f]{4}&DEV_[0-9A-Fa-f]{4})') { return $Matches[1].ToUpper() }
    if ($hw -match '(VID_[0-9A-Fa-f]{4}&PID_[0-9A-Fa-f]{4})') { return $Matches[1].ToUpper() }
    return ""
}

function Get-AZCatalogQueries {
    # drivers de fabricante (nao genericos), sem atualizacao no Windows Update, mais importantes e mais antigos primeiro (max. 40 consultas)
    $order = @{ 'NET' = 0; 'DISPLAY' = 1; 'MEDIA' = 2; 'BLUETOOTH' = 3; 'SYSTEM' = 4; 'CAMERA' = 5; 'IMAGE' = 5; 'SENSOR' = 6; 'SCSIADAPTER' = 7; 'HDC' = 7; 'FIRMWARE' = 8 }
    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($d in @($script:drvInstalled)) {
        if ("$($d.Provider)" -match 'Microsoft' -or "$($d.Manufacturer)" -match 'Microsoft|^\(Standard|^\(Padr') { continue }
        if (Get-AZDriverUpdateFor $d) { continue }
        $q = Get-AZDriverQuery $d; if (-not $q) { continue }
        $k = "$($d.Class)".ToUpper()
        $rows.Add([pscustomobject]@{ Q = $q; Rank = $(if ($order.ContainsKey($k)) { $order[$k] } else { 9 }); Date = $(if ($d.Date) { [datetime]$d.Date } else { [datetime]::MinValue }) })
    }
    return @($rows | Sort-Object Rank, Date | ForEach-Object { $_.Q } | Select-Object -Unique | Select-Object -First 40)
}

function Get-AZCatalogFor($Row) {
    # pacote do Catalogo mais novo que o driver instalado (compara a versao; sem versao comparavel, a data)
    if (-not $script:drvCatChecked) { return $null }
    $q = Get-AZDriverQuery $Row
    if (-not $q -or -not $script:drvCatMap.ContainsKey($q)) { return $null }
    $c = $script:drvCatMap[$q]
    $inst = $null; $new = $null
    if ([version]::TryParse("$($Row.Version)", [ref]$inst) -and [version]::TryParse("$($c.Version)", [ref]$new)) { if ($new -gt $inst) { return $c } else { return $null } }
    if ($c.Date -and $Row.Date -and ([datetime]$c.Date) -gt ([datetime]$Row.Date).AddDays(180)) { return $c }
    return $null
}

function Get-AZDriverUpdateFor($Row) {
    $hw = "$($Row.HardwareId)".ToLower()
    if (-not $hw) { return $null }
    foreach ($u in @($script:drvUpdates)) {
        $uh = "$($u.HardwareId)".ToLower()
        if (-not $uh) { continue }
        if (($hw -eq $uh -or $hw.StartsWith($uh) -or $uh.StartsWith($hw)) -and $u.VerDate -gt $Row.Date) { return $u }
    }
    return $null
}

function Save-AZDriversCache {
    $iso = { param($v) if ($v) { ([datetime]$v).ToString('o') } else { '' } }
    Set-AZCache 'drivers' @{
        Machine = $script:drvMachine; Checked = [bool]$script:drvChecked; CatChecked = [bool]$script:drvCatChecked
        CatUpdates = @($script:drvCatMap.Values | ForEach-Object { @{ Query = $_.Query; UpdateId = $_.UpdateId; Title = $_.Title; Products = $_.Products; Class = $_.Class; Date = $(if ($_.Date) { ([datetime]$_.Date).ToString('o') } else { '' }); Version = $_.Version; Size = $_.Size } })
        Drivers = @($script:drvInstalled | ForEach-Object { @{ Name = $_.Name; Class = $_.Class; Manufacturer = $_.Manufacturer; Provider = $_.Provider; Version = $_.Version; Date = (& $iso $_.Date); Inf = $_.Inf; HardwareId = $_.HardwareId; DeviceId = $_.DeviceId } })
        Updates = @($script:drvUpdates | ForEach-Object { @{ UpdateId = $_.UpdateId; Title = $_.Title; Manufacturer = $_.Manufacturer; Model = $_.Model; Class = $_.Class; Provider = $_.Provider; VerDate = (& $iso $_.VerDate); HardwareId = $_.HardwareId; SizeMB = $_.SizeMB } })
    }
}

function Restore-AZDriversCache {
    $c = Get-AZCache 'drivers'
    if (-not $c -or -not $c.Data -or @($c.Data.Drivers).Count -eq 0) { return $false }
    $rt = [System.Globalization.DateTimeStyles]::RoundtripKind; $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $dt = { param($s) if ("$s") { [datetime]::Parse("$s", $inv, $rt) } else { $null } }
    $script:drvMachine = @{ Manufacturer = "$($c.Data.Machine.Manufacturer)"; Model = "$($c.Data.Machine.Model)"; Serial = "$($c.Data.Machine.Serial)" }
    $script:drvInstalled = @(@($c.Data.Drivers) | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Class = "$($_.Class)"; Manufacturer = "$($_.Manufacturer)"; Provider = "$($_.Provider)"; Version = "$($_.Version)"; Date = (& $dt $_.Date); Inf = "$($_.Inf)"; HardwareId = "$($_.HardwareId)"; DeviceId = "$($_.DeviceId)" } })
    $script:drvUpdates = @(@($c.Data.Updates) | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ UpdateId = "$($_.UpdateId)"; Title = "$($_.Title)"; Manufacturer = "$($_.Manufacturer)"; Model = "$($_.Model)"; Class = "$($_.Class)"; Provider = "$($_.Provider)"; VerDate = (& $dt $_.VerDate); HardwareId = "$($_.HardwareId)"; SizeMB = $_.SizeMB } })
    $script:drvChecked = [bool]$c.Data.Checked
    $script:drvCatMap = @{}
    foreach ($cu in @($c.Data.CatUpdates | Where-Object { $_ })) { $script:drvCatMap["$($cu.Query)"] = [pscustomobject]@{ Query = "$($cu.Query)"; UpdateId = "$($cu.UpdateId)"; Title = "$($cu.Title)"; Products = "$($cu.Products)"; Class = "$($cu.Class)"; Date = (& $dt $cu.Date); Version = "$($cu.Version)"; Size = "$($cu.Size)" } }
    $script:drvCatChecked = [bool]$c.Data.CatChecked
    $script:drvCacheTime = $c.Time
    $script:drvMachineLabel.Text = "$($script:drvMachine.Manufacturer) | $($script:drvMachine.Model) | Serial: $($script:drvMachine.Serial)"
    return $true
}

function Update-AZDriversList {
    $lv = $script:drvList
    if (-not $lv) { return }
    $hideMs = [bool]$script:drvHideMs.Checked
    $onlyUpd = [bool]$script:drvOnlyUpd.Checked
    $now = Get-Date
    $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
    $shown = 0; $withUpd = 0; $old = 0
    foreach ($d in ($script:drvInstalled | Sort-Object Class, Name)) {
        # "generico da Microsoft": driver que acompanha o Windows (fornecedor Microsoft ou fabricante "(Standard ...)")
        $isMs = ("$($d.Provider)" -match 'Microsoft' -or "$($d.Manufacturer)" -match 'Microsoft|^\(Standard|^\(Padr')
        if ($hideMs -and $isMs) { continue }
        $upd = if ($script:drvChecked) { Get-AZDriverUpdateFor $d } else { $null }
        $cat = if (-not $upd) { Get-AZCatalogFor $d } else { $null }
        $years = if ($d.Date) { [math]::Round(($now - [datetime]$d.Date).TotalDays / 365.25, 1) } else { $null }
        if ($onlyUpd -and -not $upd -and -not $cat) { continue }
        $status = if ($upd) { "Atualização disponível: $($upd.VerDate.ToString('dd/MM/yyyy')) ($($upd.SizeMB) MB) - Windows Update" }
                  elseif ($cat) { "Novo no Catálogo Microsoft$(if ($cat.Date) { " ($($cat.Date.ToString('dd/MM/yyyy')))" }) - instalação automática" }
                  elseif (-not $script:drvChecked) { "Não verificado" }
                  elseif ($years -ne $null -and $years -gt 3 -and -not $isMs) { "Antigo ($years anos) - confira no fabricante" }
                  else { "Sem atualização no Windows Update" }
        $newVer = ""; $newDate = ""
        if ($upd) { $newVer = Get-AZVersionFromText $upd.Title; if (-not $newVer) { $newVer = "(ver título)" }; $newDate = $upd.VerDate.ToString('dd/MM/yyyy') }
        elseif ($cat) { $newVer = $(if ("$($cat.Version)" -match '^\s*(n/a)?\s*$') { "(sem versão)" } else { "$($cat.Version)" }); $newDate = $(if ($cat.Date) { $cat.Date.ToString('dd/MM/yyyy') } else { '' }) }
        $it = New-Object System.Windows.Forms.ListViewItem("$($d.Name)")
        [void]$it.SubItems.Add("$($d.Class)"); [void]$it.SubItems.Add("$($d.Manufacturer)"); [void]$it.SubItems.Add("$($d.Version)")
        [void]$it.SubItems.Add($(if ($d.Date) { ([datetime]$d.Date).ToString('dd/MM/yyyy') } else { '' }))
        [void]$it.SubItems.Add($newVer); [void]$it.SubItems.Add($newDate)
        [void]$it.SubItems.Add($(if ($years -ne $null) { "$years a" } else { '' })); [void]$it.SubItems.Add($status)
        $it.Tag = @{ Row = $d; Update = $upd; Cat = $cat }
        if ($upd -or $cat) { $it.ForeColor = Get-AZSemanticColor 'Warn'; $withUpd++ }
        elseif ($script:drvChecked -and $years -ne $null -and $years -gt 3 -and -not $isMs) { $it.ForeColor = Get-AZSemanticColor 'Info'; $old++ }
        $rows.Add($it); $shown++
    }
    $lv.BeginUpdate()
    try { $lv.Items.Clear(); $lv.Items.AddRange($rows.ToArray()) } finally { $lv.EndUpdate() }
    $cacheNote = if ($script:drvCacheTime) { " (dados do cache de $(Format-AZCacheTime $script:drvCacheTime); clique em 'Escanear e verificar' para atualizar)" } else { "" }
    $script:drvSummary.Text = "$shown driver(s) exibido(s) de $(@($script:drvInstalled).Count).$cacheNote $(if ($script:drvChecked) { "$withUpd com versão nova (Windows Update ou Catálogo Microsoft); $old antigo(s) (3+ anos) sem versao nova encontrada." } else { 'Clique em ''Escanear e verificar'' para procurar versoes novas.' })"
}

$script:drvScanPending = 0
$script:drvScanTimer = $null

function Complete-AZDriverScanPart {
    # chamado quando cada fonte (Windows Update / Catalogo) termina; libera os botoes quando as duas acabam
    $script:drvScanPending = [math]::Max(0, $script:drvScanPending - 1)
    Save-AZDriversCache
    Update-AZDriversList
    if ($script:drvChecked -or $script:drvCatChecked) { $script:drvBtnInstall.Enabled = $true }
    if ($script:drvScanPending -eq 0) {
        $script:drvBtnScan.Enabled = $true
        if ($script:drvScanTimer) { $script:drvScanTimer.Stop() }
    }
}

function Start-AZDriverScan {
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Lendo os drivers instalados..."
    Update-Status "Drivers: lendo drivers instalados (pode levar alguns segundos)..."
    Start-AZAsync -Work $script:drvInventoryWork -OnDone {
        param($r)
        $res = $r[0]
        $script:drvMachine = $res.Machine; $script:drvInstalled = @($res.Drivers); $script:drvChecked = $false; $script:drvUpdates = @(); $script:drvCacheTime = $null
        $script:drvCatMap = @{}; $script:drvCatChecked = $false
        $script:drvMachineLabel.Text = "$($res.Machine.Manufacturer) | $($res.Machine.Model) | Serial: $($res.Machine.Serial)"
        Update-AZDriversList
        $qs = @(Get-AZCatalogQueries)
        $script:drvScanPending = 2
        $script:drvSummary.Text = "Consultando o Windows Update e o Catálogo da Microsoft em paralelo (de 1 a 3 min)..."
        Update-Status "Drivers: $(@($script:drvInstalled).Count) drivers lidos. Consultando Windows Update e Catálogo ($($qs.Count) dispositivos) em paralelo..."
        # se uma das fontes travar (o Windows Update as vezes demora muito), libera os botoes depois de 5 min
        if (-not $script:drvScanTimer) {
            $script:drvScanTimer = New-Object System.Windows.Forms.Timer; $script:drvScanTimer.Interval = 300000
            $script:drvScanTimer.Add_Tick({
                $script:drvScanTimer.Stop()
                if ($script:drvScanPending -gt 0) {
                    $script:drvScanPending = 0; $script:drvBtnScan.Enabled = $true
                    Update-Status "AVISO: uma das consultas de drivers está demorando muito; os resultados disponíveis já foram mostrados."
                }
            })
        }
        $script:drvScanTimer.Stop(); $script:drvScanTimer.Start()

        Start-AZAsync -Work $script:drvWuaSearchWork -OnDone {
            param($r2)
            $script:drvUpdates = @($r2 | Where-Object { $_ })
            $script:drvChecked = $true
            Update-Status "Drivers: Windows Update ofereceu $(@($script:drvUpdates).Count) atualização(oes) de driver."
            Complete-AZDriverScanPart
        } -OnError {
            param($m)
            Update-Status "AVISO: consulta ao Windows Update falhou: $m"
            Complete-AZDriverScanPart
        }

        if ($qs.Count -eq 0) { $script:drvCatChecked = $true; Complete-AZDriverScanPart }
        else {
            Start-AZAsync -Work $script:drvCatalogAutoWork -ArgumentList @(, $qs) -OnDone {
                param($r3)
                foreach ($x in @($r3 | Where-Object { $_ })) { $script:drvCatMap["$($x.Query)"] = $x }
                $script:drvCatChecked = $true
                Update-Status "Drivers: o Catálogo retornou pacotes para $($script:drvCatMap.Count) dispositivo(s); os mais novos que o instalado aparecem marcáveis."
                Complete-AZDriverScanPart
            } -OnError {
                param($m)
                Update-Status "AVISO: busca no Catálogo falhou: $m"
                Complete-AZDriverScanPart
            }
        }
    } -OnError {
        param($m)
        $script:drvSummary.Text = "Falha ao ler os drivers: $m"; Update-Status "ERRO ao ler drivers: $m"
        $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    }
}

function Install-AZDriverUpdates {
    # Instala TUDO que estiver marcado: Windows Update (WUA) e pacotes do Catalogo (baixa, confere hash/assinatura e instala com pnputil)
    $checked = @($script:drvList.CheckedItems)
    $wua = @($checked | Where-Object { $_.Tag.Update })
    $cat = @($checked | Where-Object { -not $_.Tag.Update -and $_.Tag.Cat })
    if (($wua.Count + $cat.Count) -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Marque pelo menos um driver que tenha versão nova (coluna 'Versão nova').", "Drivers", "OK", "Information") | Out-Null; return }
    $ids = @($wua | ForEach-Object { $_.Tag.Update.UpdateId } | Select-Object -Unique)
    $catItems = @($cat | Group-Object { $_.Tag.Cat.UpdateId } | ForEach-Object { $f = $_.Group[0]; @{ Name = "$($f.Text)"; Cat = $f.Tag.Cat; Row = $f.Tag.Row } })
    $all = @($wua) + @($cat)
    $names = ($all | Select-Object -First 8 | ForEach-Object { "- $($_.Text)" }) -join "`n"
    if ($all.Count -gt 8) { $names += "`n... e mais $($all.Count - 8)" }
    $how = @(); if ($ids.Count -gt 0) { $how += "$($ids.Count) pelo Windows Update" }; if ($catItems.Count -gt 0) { $how += "$($catItems.Count) pelo Catálogo da Microsoft (baixa o pacote, confere hash e assinatura e instala com o pnputil)" }
    $risky = @($all | Where-Object { "$($_.Tag.Row.Class)" -match 'SCSIAdapter|HDC|Firmware' -or "$($_.Text)" -match 'VMD|RST|NVMe|Storage' })
    $riskNote = if ($risky.Count -gt 0) { "`n`nATENÇÃO: a seleção inclui controlador de armazenamento/firmware ($($risky.Count)). Uma troca errada pode impedir o boot ou pedir a chave do BitLocker: confirme que tem a chave de recuperação e um backup." } else { "" }
    if (-not (Confirm-Action "Instalar agora: $($how -join '; ').`n`n$names`n`nSerá criado um ponto de restauração antes (se o Windows permitir). Alguns drivers pedem reinício e a tela pode piscar durante a instalação de vídeo/rede.$riskNote" "Instalar drivers")) { return }
    $script:drvFlow = @{ Ids = $ids; Items = $catItems; Idx = 0; Reboot = $false; Ok = 0; Fail = 0 }
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Instalando drivers (baixa e instala; pode demorar vários minutos)..."
    Update-Status "Drivers: instalando $($ids.Count) pelo Windows Update e $($catItems.Count) pelo Catálogo..."
    Set-AZProgress 0 "Preparando a instalação de drivers" $false $true 100
    $script:progTaskSw = [System.Diagnostics.Stopwatch]::StartNew()
    Start-AZAsync -Work $script:drvRestorePointWork -OnDone {
        param($r)
        Update-Status "Drivers: $(@($r)[0])"
        Step-AZDriverFlowWua
    } -OnError { param($m) Update-Status "AVISO: ponto de restauração: $m"; Step-AZDriverFlowWua }
}

function Step-AZDriverFlowWua {
    $f = $script:drvFlow
    if (@($f.Ids).Count -eq 0) { Step-AZDriverFlowCat; return }
    Set-AZProgress 5 "Windows Update: baixando e instalando $(@($f.Ids).Count) driver(s)" $false $true 100
    Start-AZAsync -Work $script:drvWuaInstallWork -ArgumentList @(, $f.Ids) -OnDone {
        param($r)
        $f = $script:drvFlow; $res = $r[0]
        if ($res.Message) { Update-Status "Drivers: $($res.Message)" }
        foreach ($i in @($res.Items)) {
            Update-Status ("   - {0}: {1}" -f $i.Title, $(switch ($i.Code) { 2 { 'instalado' } 3 { 'instalado com avisos' } 4 { 'FALHOU' } 5 { 'cancelado' } default { "código $($i.Code)" } }))
            if ($i.Code -in 2, 3) { $f.Ok++ } else { $f.Fail++ }
        }
        if (-not @($res.Items).Count) { $f.Fail += @($f.Ids).Count }
        if ($res.Reboot) { $f.Reboot = $true }
        Step-AZDriverFlowCat
    } -OnError {
        param($m)
        $f = $script:drvFlow; Update-Status "ERRO no Windows Update: $m"; $f.Fail += @($f.Ids).Count
        Step-AZDriverFlowCat
    }
}

function Step-AZDriverFlowCat {
    $f = $script:drvFlow
    $n = @($f.Items).Count
    if ($f.Idx -ge $n) { Complete-AZDriverFlow; return }
    $it = $f.Items[$f.Idx]
    Set-AZProgress (100.0 * $f.Idx / $n) "Catálogo: baixando $($it.Name) ($($f.Idx + 1) de $n)" $false $true (100.0 * ($f.Idx + 1) / $n)
    $safe = ($it.Cat.Title -replace '[\\/:*?"<>|]', '_'); if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
    $dest = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\AZTools-Drivers\$safe"
    Update-Status "Drivers: baixando '$($it.Cat.Title)'..."
    Start-AZAsync -Work $script:drvCatalogDownloadWork -ArgumentList @($it.Cat.UpdateId, $dest) -OnDone {
        param($r)
        $f = $script:drvFlow
        $files = @($r | Where-Object { $_ })
        $allOk = ($files.Count -gt 0) -and (@($files | Where-Object { -not $_.DigestOk -or $_.Signature -ne 'Valid' }).Count -eq 0)
        $cab = $files | Where-Object { $_.Name -like '*.cab' } | Select-Object -First 1
        if (-not $allOk -or -not $cab) {
            Update-Status "   FALHA: pacote sem hash/assinatura válidos ou sem .cab. NÃO foi instalado."
            $f.Fail++; $f.Idx++; Step-AZDriverFlowCat; return
        }
        Update-Status "   pacote verificado (hash e assinatura da Microsoft OK). Instalando com o pnputil..."
        Set-AZProgress (100.0 * ($f.Idx + 0.5) / @($f.Items).Count) "Catálogo: instalando $($f.Items[$f.Idx].Name) ($($f.Idx + 1) de $(@($f.Items).Count))" $false $true (100.0 * ($f.Idx + 1) / @($f.Items).Count)
        Start-AZAsync -Work $script:drvPnpInstallWork -ArgumentList @($cab.Path) -OnDone {
            param($r2)
            $f = $script:drvFlow; $p = @($r2)[0]
            foreach ($l in ("$($p.Output)" -split "`r?`n")) { if ($l.Trim()) { Update-Status "   pnputil: $l" } }
            if ($p.Reboot) { $f.Reboot = $true }
            if ($p.Ok) { $f.Ok++ } else { $f.Fail++; Update-Status "   FALHA: pnputil terminou com código $($p.Code)." }
            $f.Idx++; Step-AZDriverFlowCat
        } -OnError { param($m) $f = $script:drvFlow; Update-Status "   FALHA ao instalar: $m"; $f.Fail++; $f.Idx++; Step-AZDriverFlowCat }
    } -OnError { param($m) $f = $script:drvFlow; Update-Status "   FALHA no download: $m"; $f.Fail++; $f.Idx++; Step-AZDriverFlowCat }
}

function Complete-AZDriverFlow {
    $f = $script:drvFlow; $script:drvFlow = $null
    if ($f.Reboot) { $script:rebootRequired = $true }
    $failed = ($f.Fail -gt 0)
    Set-AZProgress 100 $(if ($failed) { "Drivers: concluído com falhas" } else { "Drivers: concluído" }) $failed
    $txt = "Drivers instalados: $($f.Ok). Com falha: $($f.Fail).$(if ($f.Reboot) { ' É necessário REINICIAR o computador.' })"
    Update-Status "Drivers: $txt"
    Play-AZSound $(if ($failed) { "Error" } else { "Success" })
    [System.Windows.Forms.MessageBox]::Show($form, $txt, "Drivers", "OK", $(if ($failed) { "Warning" } else { "Information" })) | Out-Null
    $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    Start-AZDriverScan
}

function Update-AZVendorDrivers {
    # Ferramenta oficial do fabricante, instalada pelo Chocolatey e executada em modo silencioso (roda como tarefa em segundo plano)
    param([string]$Maker)
    Ensure-ChocolateyIsInstalled | Out-Null
    $choco = "$env:ProgramData\chocolatey\bin\choco.exe"
    if ($Maker -eq 'HP') {
        $find = { foreach ($root in @("$env:ProgramData\chocolatey\lib\hpimageassistant", 'C:\SWSetup', "$env:ProgramFiles\HP", "${env:ProgramFiles(x86)}\HP")) { if (Test-Path -LiteralPath $root) { $x = Get-ChildItem -LiteralPath $root -Recurse -Filter 'HPImageAssistant.exe' -ErrorAction SilentlyContinue | Select-Object -First 1; if ($x) { return $x.FullName } } } }
        $exe = & $find
        if (-not $exe) {
            Update-Status "--> Instalando o HP Image Assistant (Chocolatey)..."
            & $choco install hpimageassistant -y --no-progress 2>&1 | ForEach-Object { Update-Status "   $_" }
            $exe = & $find
        }
        if (-not $exe) { throw "HP Image Assistant não encontrado após a instalação." }
        $rep = Join-Path $env:ProgramData 'AZTools\hpia'; New-Item -Path $rep -ItemType Directory -Force | Out-Null
        Update-Status "--> Analisando e instalando drivers com o HP Image Assistant (pode levar bastante tempo)..."
        $r = Invoke-NativeCapture -FilePath $exe -Arguments @('/Operation:Analyze', '/Action:Install', '/Category:Drivers', '/Selection:All', '/Silent', '/Noninteractive', "/ReportFolder:$rep", "/SoftpaqDownloadFolder:$rep\dl") -TimeoutSec 5400
        foreach ($l in (@($r.Lines) + @($r.ErrLines))) { if ("$l".Trim()) { Update-Status "   hpia: $l" } }
        switch ($r.ExitCode) {
            0     { Update-Status "HP Image Assistant: drivers instalados." }
            256   { Update-Status "HP Image Assistant: nenhuma atualização de driver pendente para este modelo." }
            3010  { Update-Status "HP Image Assistant: drivers instalados. É necessário REINICIAR."; $script:rebootRequired = $true }
            default { throw "HP Image Assistant terminou com o código $($r.ExitCode). Relatórios em $rep." }
        }
    }
    elseif ($Maker -eq 'Dell') {
        $exe = "$env:ProgramFiles\Dell\CommandUpdate\dcu-cli.exe"
        if (-not (Test-Path -LiteralPath $exe)) {
            Update-Status "--> Instalando o Dell Command | Update (Chocolatey)..."
            & $choco install dellcommandupdate -y --no-progress 2>&1 | ForEach-Object { Update-Status "   $_" }
        }
        if (-not (Test-Path -LiteralPath $exe)) { throw "Dell Command | Update (dcu-cli.exe) não encontrado após a instalação." }
        $log = Join-Path $env:ProgramData 'AZTools\dcu.log'; New-Item -Path (Split-Path $log) -ItemType Directory -Force | Out-Null
        Update-Status "--> Aplicando atualizações com o Dell Command | Update (pode levar bastante tempo)..."
        $r = Invoke-NativeCapture -FilePath $exe -Arguments @('/applyUpdates', '-silent', '-reboot=disable', "-outputLog=$log") -TimeoutSec 5400
        foreach ($l in (@($r.Lines) + @($r.ErrLines))) { if ("$l".Trim()) { Update-Status "   dcu: $l" } }
        switch ($r.ExitCode) {
            0 { Update-Status "Dell Command | Update: atualizações aplicadas." }
            1 { Update-Status "Dell Command | Update: atualizações aplicadas. É necessário REINICIAR."; $script:rebootRequired = $true }
            500 { Update-Status "Dell Command | Update: nenhuma atualização aplicável." }
            default { throw "Dell Command | Update terminou com o código $($r.ExitCode). Log em $log." }
        }
    }
    else { throw "Sem ferramenta automática para o fabricante '$Maker'." }
}

function Start-AZVendorDriverUpdate {
    $mf = "$($script:drvMachine.Manufacturer)"
    $maker = if ($mf -match 'HP|Hewlett') { 'HP' } elseif ($mf -match 'Dell') { 'Dell' } else { '' }
    if (-not $maker) {
        [System.Windows.Forms.MessageBox]::Show($form, "Não há ferramenta automática de fabricante para '$mf'.`n`nUse 'Escanear e verificar' + 'Instalar selecionados' (Windows Update e Catálogo da Microsoft) ou 'Site do fabricante'.", "Drivers", "OK", "Information") | Out-Null; return
    }
    $tool = if ($maker -eq 'HP') { 'HP Image Assistant' } else { 'Dell Command | Update' }
    if (-not (Confirm-Action "Atualizar os drivers pelo fabricante usando o ${tool}?`n`nO AZTools instala a ferramenta oficial pelo Chocolatey (se faltar), analisa este computador e instala os drivers recomendados em modo silencioso. Pode levar vários minutos e pedir reinício.`n`nAcompanhe e cancele no painel de execuções." "Drivers pelo fabricante")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    [void]$tasks.Add(@{ Name = "Drivers pelo fabricante ($tool)"; Definition = [scriptblock]::Create("Update-AZVendorDrivers -Maker '$maker'") })
    Start-Execution -CustomTasks $tasks -Title "Drivers: $tool"
}

function Show-AZDriverVendor {
    $it = $script:drvList.SelectedItems | Select-Object -First 1
    if (-not $it) { [System.Windows.Forms.MessageBox]::Show($form, "Selecione um driver na lista.", "Drivers", "OK", "Information") | Out-Null; return }
    $link = Get-AZDriverVendorLink $it.Tag.Row
    if ($link.Copy) { try { [System.Windows.Forms.Clipboard]::SetText("$($link.Copy)"); Update-Status "Drivers: '$($link.Copy)' copiado para a área de transferência." } catch { } }
    Update-Status "Drivers: abrindo página de downloads - $($link.Hint)."
    Open-AZUrl $link.Url
}

function Export-AZDriversCsv {
    if (@($script:drvInstalled).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Escaneie os drivers primeiro.", "Drivers", "OK", "Information") | Out-Null; return }
    $file = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Drivers-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd'))
    $script:drvInstalled | ForEach-Object {
        $u = if ($script:drvChecked) { Get-AZDriverUpdateFor $_ } else { $null }
        [pscustomobject]@{ Dispositivo = $_.Name; Classe = $_.Class; Fabricante = $_.Manufacturer; Versao = $_.Version; Data = $(if ($_.Date) { ([datetime]$_.Date).ToString('yyyy-MM-dd') } else { '' }); INF = $_.Inf; HardwareId = $_.HardwareId; AtualizacaoDisponivel = $(if ($u) { $u.VerDate.ToString('yyyy-MM-dd') } else { '' }) }
    } | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "Drivers: inventário salvo em $file"
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "/select,`"$file`"" } catch { }
}

function Show-AZDriverCatalog {
    $it = $script:drvList.SelectedItems | Select-Object -First 1
    if (-not $it) { [System.Windows.Forms.MessageBox]::Show($form, "Selecione um driver na lista.", "Drivers", "OK", "Information") | Out-Null; return }
    $row = $it.Tag.Row
    $q = ""
    if ("$($row.HardwareId)" -match '(VEN_[0-9A-Fa-f]{4}&DEV_[0-9A-Fa-f]{4})') { $q = $Matches[1] }
    elseif ("$($row.HardwareId)" -match '(VID_[0-9A-Fa-f]{4}&PID_[0-9A-Fa-f]{4})') { $q = $Matches[1] }
    elseif ($row.HardwareId) { $q = "$($row.HardwareId)" } else { $q = "$($row.Name)" }

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Catálogo do Microsoft Update - $($row.Name)"; $dlg.Size = New-Object System.Drawing.Size(900, 560)
    $dlg.StartPosition = "CenterParent"; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false
    $ui = @{ Dialog = $dlg; Row = $row }; $script:drvCat = $ui
    $dlg.Controls.Add((New-AZUiLabel "Buscar:" 15 15 55))
    $ui.Query = New-Object System.Windows.Forms.TextBox; $ui.Query.Location = New-Object System.Drawing.Point(75, 14); $ui.Query.Width = 560; $ui.Query.Text = $q
    $bSearch = New-AZUiButton "Buscar" 650 12 100
    $ui.Info = New-AZUiLabel "Instalado: v$($row.Version) de $(if ($row.Date) { ([datetime]$row.Date).ToString('dd/MM/yyyy') } else { '?' }). Os resultados mais novos que o instalado aparecem em destaque." 15 45 860
    $ui.List = New-Object System.Windows.Forms.ListView
    $ui.List.View = "Details"; $ui.List.FullRowSelect = $true; $ui.List.HideSelection = $false; $ui.List.Location = New-Object System.Drawing.Point(15, 75); $ui.List.Size = New-Object System.Drawing.Size(860, 310)
    foreach ($c in @(@('Título', 380), @('Classe', 120), @('Atualizado', 85), @('Versão', 100), @('Tamanho', 70), @('Comparado ao instalado', 90))) { [void]$ui.List.Columns.Add($c[0], $c[1]) }
    # Comparacao lado a lado: instalado x selecionado (para validar antes de baixar)
    $ui.Cmp = New-Object System.Windows.Forms.Label
    $ui.Cmp.Location = New-Object System.Drawing.Point(15, 392); $ui.Cmp.Size = New-Object System.Drawing.Size(860, 66); $ui.Cmp.BorderStyle = 'FixedSingle'
    $ui.Cmp.Font = New-Object System.Drawing.Font("Consolas", 9); $ui.Cmp.Padding = New-Object System.Windows.Forms.Padding(6, 3, 6, 3)
    $ui.Cmp.Text = "Selecione um resultado para comparar com o driver instalado."
    $ui.Status = New-AZUiLabel "" 15 462 860
    $bDown = New-AZUiButton "Baixar selecionado" 15 490 170; $bClose = New-AZUiButton "Fechar" 775 490 100
    $dlg.Controls.AddRange(@($ui.Query, $bSearch, $ui.Info, $ui.List, $ui.Cmp, $ui.Status, $bDown, $bClose))
    $ui.List.Add_SelectedIndexChanged({
        $u = $script:drvCat; $s = $u.List.SelectedItems | Select-Object -First 1
        if (-not $s) { return }
        $x = $s.Tag; $r = $u.Row
        $curD = if ($r.Date) { ([datetime]$r.Date).ToString('dd/MM/yyyy') } else { '?' }
        $newD = if ($x.Date) { $x.Date.ToString('dd/MM/yyyy') } else { '?' }
        $nv = if ("$($x.Version)") { "$($x.Version)" } else { Get-AZVersionFromText $x.Title }
        $w = 22
        $u.Cmp.Text = ("{0,-8}{1,-$w}{2,-14}{3}" -f '', 'VERSÃO', 'DATA', 'FABRICANTE/PROVEDOR') + "`n" +
                      ("{0,-8}{1,-$w}{2,-14}{3}" -f 'ATUAL', "$($r.Version)", $curD, "$($r.Provider)") + "`n" +
                      ("{0,-8}{1,-$w}{2,-14}{3}" -f 'NOVO', $nv, $newD, "$($x.Class)")
        $iv = $null; $nvv = $null
        if ([version]::TryParse("$($r.Version)", [ref]$iv) -and [version]::TryParse($nv, [ref]$nvv)) { $u.Cmp.ForeColor = if ($nvv -gt $iv) { Get-AZSemanticColor 'Warn' } else { Get-AZSemanticColor 'Info' } }
    })

    $bSearch.Add_Click({
        $u = $script:drvCat; $u.Status.Text = "Buscando no Catálogo (pode levar alguns segundos)..."; $u.List.Items.Clear()
        Start-AZAsync -Work $script:drvCatalogSearchWork -ArgumentList @($u.Query.Text.Trim()) -OnDone {
            param($r)
            $u = $script:drvCat; $items = @($r | Where-Object { $_ } | Sort-Object { $_.Date } -Descending)
            $instVer = $null; [void][version]::TryParse(("$($u.Row.Version)"), [ref]$instVer)
            $u.List.BeginUpdate()
            foreach ($x in $items) {
                $li = New-Object System.Windows.Forms.ListViewItem("$($x.Title)")
                [void]$li.SubItems.Add("$($x.Class)"); [void]$li.SubItems.Add($(if ($x.Date) { $x.Date.ToString('dd/MM/yyyy') } else { '' })); [void]$li.SubItems.Add("$($x.Version)"); [void]$li.SubItems.Add("$($x.Size)")
                $cmp = ""; $v = $null
                if ([version]::TryParse(("$($x.Version)"), [ref]$v) -and $instVer) { if ($v -gt $instVer) { $cmp = "MAIS NOVO"; $li.ForeColor = Get-AZSemanticColor 'Warn' } elseif ($v -eq $instVer) { $cmp = "igual" } else { $cmp = "mais antigo" } }
                [void]$li.SubItems.Add($cmp); $li.Tag = $x; [void]$u.List.Items.Add($li)
            }
            $u.List.EndUpdate()
            $u.Status.Text = "$($items.Count) resultado(s). Selecione um e clique em 'Baixar selecionado'."
        } -OnError { param($m) $script:drvCat.Status.Text = "Falha na busca: $m" }
    })
    $bDown.Add_Click({
        $u = $script:drvCat; $sel = $u.List.SelectedItems | Select-Object -First 1
        if (-not $sel) { $u.Status.Text = "Selecione um resultado."; return }
        $x = $sel.Tag
        $safe = ($x.Title -replace '[\\/:*?"<>|]', '_'); if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
        $dest = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\AZTools-Drivers\$safe"
        $u.Status.Text = "Baixando e conferindo o pacote..."; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        Start-AZAsync -Work $script:drvCatalogDownloadWork -ArgumentList @($x.UpdateId, $dest) -OnDone {
            param($r)
            $u = $script:drvCat; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default
            $files = @($r | Where-Object { $_ })
            $lines = $files | ForEach-Object { "- $($_.Name): hash $(if ($_.DigestOk) { 'OK' } else { 'NAO CONFERE' }) | assinatura $($_.Signature)" }
            $allOk = (@($files | Where-Object { -not $_.DigestOk -or $_.Signature -ne 'Valid' }).Count -eq 0)
            $u.Status.Text = "Baixado em: $(Split-Path $files[0].Path) ($($files.Count) arquivo(s)). $(if ($allOk) { 'Integridade e assinatura OK.' } else { 'ATENCAO: ha arquivo com hash/assinatura invalido.' })"
            Update-Status "Drivers: pacote baixado em $(Split-Path $files[0].Path). $(if ($allOk) { 'Hash e assinatura OK.' } else { 'ATENCAO: verificar hash/assinatura.' })"
            $cab = $files | Where-Object { $_.Name -like '*.cab' } | Select-Object -First 1
            if ($allOk -and $cab -and (Confirm-Action "Pacote baixado e verificado:`n$($lines -join "`n")`n`nInstalar agora com o pnputil?`n(Será criada uma copia extraída ao lado do .cab. Recomenda-se criar um ponto de restauração antes.)")) {
                $u.Status.Text = "Instalando com o pnputil..."; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
                Start-AZAsync -Work $script:drvPnpInstallWork -ArgumentList @($cab.Path) -OnDone {
                    param($r2)
                    $u = $script:drvCat; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $p = $r2[0]
                    foreach ($l in ("$($p.Output)" -split "`r?`n")) { if ($l.Trim()) { Update-Status "   pnputil: $l" } }
                    if ($p.Reboot) { $script:rebootRequired = $true }
                    $u.Status.Text = $(if ($p.Ok) { "Driver instalado.$(if ($p.Reboot) { ' Reinicie o computador.' })" } else { "pnputil terminou com código $($p.Code). Veja o log." })
                    Start-AZDriverScan
                } -OnError { param($m) $script:drvCat.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $script:drvCat.Status.Text = "Falha: $m" }
            } else {
                if (-not $allOk) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Hash ou assinatura não conferem. NÃO instale esse arquivo.`n`n$($lines -join "`n")", "Drivers", "OK", "Warning") | Out-Null }
                try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "`"$(Split-Path $files[0].Path)`"" } catch { }
            }
        } -OnError { param($m) $script:drvCat.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $script:drvCat.Status.Text = "Falha no download: $m" }
    })
    $bClose.Add_Click({ $script:drvCat.Dialog.Close() })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Build-AZDriversTab {
    $page = $script:driversTabPage
    if (-not $page) { return }
    $top = New-Object System.Windows.Forms.Panel; $top.Dock = "Top"; $top.Height = 112
    $script:drvMachineLabel = New-Object System.Windows.Forms.Label
    $script:drvMachineLabel.Location = New-Object System.Drawing.Point(10, 8); $script:drvMachineLabel.AutoSize = $true
    $script:drvMachineLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold); $script:drvMachineLabel.Text = "Computador: (clique em Escanear)"
    $script:drvBtnScan = New-AZUiButton "Escanear e verificar" 10 38 170
    $script:drvBtnInstall = New-AZUiButton "Instalar selecionados" 188 38 170
    $bCat = New-AZUiButton "Catálogo Microsoft..." 366 38 170
    $bVendor = New-AZUiButton "Site do fabricante" 544 38 150
    $bCsv = New-AZUiButton "Exportar CSV" 702 38 120
    $bOem = New-AZUiButton "Atualizar pelo fabricante" 830 38 200
    foreach ($b in @($script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv, $bOem)) { $b.Height = 30 }
    $script:drvHideMs = New-Object System.Windows.Forms.CheckBox; $script:drvHideMs.Text = "Ocultar drivers genéricos da Microsoft"; $script:drvHideMs.Checked = $true
    $script:drvHideMs.Location = New-Object System.Drawing.Point(10, 76); $script:drvHideMs.Width = 280
    $script:drvOnlyUpd = New-Object System.Windows.Forms.CheckBox; $script:drvOnlyUpd.Text = "Mostrar só com atualização disponível"
    $script:drvOnlyUpd.Location = New-Object System.Drawing.Point(300, 76); $script:drvOnlyUpd.Width = 280
    $top.Controls.AddRange(@($script:drvMachineLabel, $script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv, $bOem, $script:drvHideMs, $script:drvOnlyUpd))

    $script:drvSummary = New-Object System.Windows.Forms.Label; $script:drvSummary.Dock = "Bottom"; $script:drvSummary.Height = 40; $script:drvSummary.TextAlign = "MiddleLeft"
    $script:drvSummary.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $script:drvSummary.Text = "Clique em 'Escanear e verificar': busca no Windows Update e, automaticamente, no Catálogo da Microsoft por hardware. Marque e use 'Instalar selecionados' (baixa, confere e instala). HP/Dell: 'Atualizar pelo fabricante'."

    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"; $lv.View = "Details"; $lv.FullRowSelect = $true; $lv.CheckBoxes = $true; $lv.HideSelection = $false; $lv.GridLines = $true
    foreach ($c in @(@('Dispositivo', 270), @('Classe', 100), @('Fabricante', 160), @('Versão atual', 110), @('Data atual', 80), @('Versão nova', 110), @('Data nova', 80), @('Idade', 55), @('Status', 360))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $script:drvList = $lv
    # so quem tem atualizacao disponivel pode ser marcado
    $lv.Add_ItemCheck({ param($s, $e) $it = $s.Items[$e.Index]; if ($e.NewValue -eq [System.Windows.Forms.CheckState]::Checked -and -not ($it.Tag.Update -or $it.Tag.Cat)) { $e.NewValue = [System.Windows.Forms.CheckState]::Unchecked } })
    $lv.Add_DoubleClick({ Show-AZDriverVendor })
    $page.Controls.Add($lv); $page.Controls.Add($script:drvSummary); $page.Controls.Add($top)

    $script:drvBtnScan.Add_Click({ Start-AZDriverScan })
    $script:drvBtnInstall.Add_Click({ Install-AZDriverUpdates })
    $bCat.Add_Click({ Show-AZDriverCatalog })
    $bVendor.Add_Click({ Show-AZDriverVendor })
    $bCsv.Add_Click({ Export-AZDriversCsv })
    $bOem.Add_Click({ Start-AZVendorDriverUpdate })
    $script:drvHideMs.Add_CheckedChanged({ Update-AZDriversList })
    $script:drvOnlyUpd.Add_CheckedChanged({ Update-AZDriversList })
    Apply-DarkTheme -Control $page
    if (Restore-AZDriversCache) { Update-AZDriversList }   # abre ja com o ultimo resultado (cache)
}
# ===================================================================================
# Aba Conformidade: checklist do que deve estar instalado/configurado neste computador
# (Teams, VoIP, antivirus...) e se o Windows esta em dia. Valida e mostra OK / ATENCAO / FALHA.
# ===================================================================================

# Itens prontos. Type 'app' = programa instalado (Match e uma expressao regular sobre o nome); Type 'sys' = verificacao do Windows.
function Get-AZComplianceCatalog {
    return @(
        @{ Id = 'app:teams';    Type = 'app'; Name = 'Microsoft Teams';            Match = '^(?!.*Add-in)(Microsoft Teams|MSTeams|Teams Machine-Wide)'; Choco = 'microsoft-teams-new-bootstrapper' }
        @{ Id = 'app:voip';     Type = 'app'; Name = 'Softphone / VoIP';           Match = 'softphone|3CX|Zoiper|MicroSIP'; Choco = 'softphone-interno' }
        @{ Id = 'app:edge';     Type = 'app'; Name = 'Microsoft Edge';             Match = '^Microsoft Edge$'; Choco = 'microsoft-edge' }
        @{ Id = 'app:chrome';   Type = 'app'; Name = 'Google Chrome';              Match = 'Google Chrome'; Choco = 'googlechrome' }
        @{ Id = 'app:7zip';     Type = 'app'; Name = '7-Zip';                      Match = '^7-Zip'; Choco = '7zip' }
        @{ Id = 'app:acrobat';  Type = 'app'; Name = 'Adobe Acrobat Reader';       Match = 'Adobe (Acrobat|Reader)'; Choco = 'adobereader' }
        @{ Id = 'app:onedrive'; Type = 'app'; Name = 'Microsoft OneDrive';         Match = 'OneDrive'; Choco = 'onedrive' }
        @{ Id = 'app:office';   Type = 'app'; Name = 'Microsoft 365 / Office';     Match = 'Microsoft 365|Microsoft Office' ; Choco = '' }
        @{ Id = 'app:trend';    Type = 'app'; Name = 'Trend Micro (agente)';       Match = 'Trend Micro|Apex One|Security Agent|Worry-Free'; Choco = '' }
        @{ Id = 'app:anydesk';  Type = 'app'; Name = 'AnyDesk';                    Match = 'AnyDesk'; Choco = 'anydesk.install' }
        @{ Id = 'app:teamv';    Type = 'app'; Name = 'TeamViewer';                 Match = 'TeamViewer'; Choco = 'teamviewer' }
        @{ Id = 'app:zoom';     Type = 'app'; Name = 'Zoom';                       Match = '^Zoom'; Choco = 'zoom' }
        @{ Id = 'app:powerbi';  Type = 'app'; Name = 'Power BI Desktop';           Match = 'Power BI Desktop'; Choco = 'powerbi-desktop' }
        @{ Id = 'app:npp';      Type = 'app'; Name = 'Notepad++';                  Match = 'Notepad\+\+'; Choco = 'notepadplusplus.install' }
        @{ Id = 'sys:winver';     Type = 'sys'; Name = 'Windows na versão-alvo (feature update)'; Match = '' }
        @{ Id = 'sys:lastupdate'; Type = 'sys'; Name = 'Atualização do Windows instalada nos últimos 35 dias'; Match = '' }
        @{ Id = 'sys:pending';    Type = 'sys'; Name = 'Sem atualizações do Windows pendentes'; Match = '' }
        @{ Id = 'sys:reboot';     Type = 'sys'; Name = 'Sem reinicialização pendente'; Match = '' }
        @{ Id = 'sys:wuservice';  Type = 'sys'; Name = 'Serviço do Windows Update habilitado'; Match = '' }
        @{ Id = 'sys:bitlocker';  Type = 'sys'; Name = 'BitLocker ativo no disco C:'; Match = '' }
        @{ Id = 'sys:firewall';   Type = 'sys'; Name = 'Firewall do Windows ligado (todos os perfis)'; Match = '' }
        @{ Id = 'sys:defender';   Type = 'sys'; Name = 'Antivírus com proteção em tempo real'; Match = '' }
        @{ Id = 'sys:tpm';        Type = 'sys'; Name = 'TPM presente e pronto'; Match = '' }
        @{ Id = 'sys:secureboot'; Type = 'sys'; Name = 'Secure Boot ativo'; Match = '' }
    )
}

$script:azCompDefaultName = "Padrão AZCorp"
function Get-AZComplianceLists {
    # lista padrao (fixa) + as do usuario (salvas em settings.json)
    $def = @{ Name = $script:azCompDefaultName; Builtin = $true
              Items = @('app:teams', 'app:voip', 'app:edge', 'app:onedrive', 'app:trend', 'sys:winver', 'sys:lastupdate', 'sys:pending', 'sys:reboot', 'sys:bitlocker', 'sys:firewall', 'sys:defender'); Custom = @() }
    return @(@($def) + @($script:settings.ComplianceLists | Where-Object { $_ }))
}

function Resolve-AZComplianceItems($List) {
    $cat = @{}; foreach ($c in (Get-AZComplianceCatalog)) { $cat[$c.Id] = $c }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($id in @($List.Items)) { if ($cat.ContainsKey("$id")) { $out.Add($cat["$id"]) } }
    foreach ($cu in @($List.Custom)) {
        if (-not $cu -or -not "$($cu.Name)") { continue }
        $m = if ("$($cu.Match)") { "$($cu.Match)" } else { [regex]::Escape("$($cu.Name)") }
        $out.Add(@{ Id = "custom:$($cu.Name)"; Type = 'app'; Name = "$($cu.Name)"; Match = $m; MinVersion = "$($cu.MinVersion)"; Choco = "$($cu.Choco)" })
    }
    return $out.ToArray()
}

# Trabalho executado em segundo plano (runspace): le o inventario e devolve uma linha por item
$script:azCompWork = {
    param($items, $target)
    $ErrorActionPreference = 'SilentlyContinue'
    $inv = New-Object System.Collections.Generic.List[object]
    foreach ($p in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*') {
        Get-ItemProperty $p | Where-Object { $_.DisplayName } | ForEach-Object { $inv.Add([pscustomobject]@{ N = "$($_.DisplayName)"; V = "$($_.DisplayVersion)" }) }
    }
    $appx = @(Get-AppxPackage -AllUsers); if ($appx.Count -eq 0) { $appx = @(Get-AppxPackage) }   # -AllUsers exige administrador
    $appx | ForEach-Object { $inv.Add([pscustomobject]@{ N = "$($_.Name)"; V = "$($_.Version)" }) }
    function Get-V($s) { $m = [regex]::Match("$s", '\d+(\.\d+){0,3}'); if (-not $m.Success) { return $null }; $t = $m.Value; if ($t -notmatch '\.') { $t += '.0' }; $v = $null; if ([version]::TryParse($t, [ref]$v)) { return $v }; return $null }
    function Get-Rel($s) { if ("$s" -match '^(\d\d)H([12])$') { return ([int]$Matches[1] * 10 + [int]$Matches[2]) }; return $null }
    function New-CompRow($it, $exp, $found, $status, $detail) { [pscustomobject]@{ Id = $it.Id; Name = $it.Name; Expected = $exp; Found = $found; Status = $status; Detail = $detail; Choco = "$($it.Choco)"; Type = $it.Type } }

    foreach ($it in $items) {
        if ($it.Type -eq 'app') {
            $hits = @($inv | Where-Object { $_.N -match $it.Match })
            $exp = if ($it.MinVersion) { "instalado (>= $($it.MinVersion))" } else { "instalado" }
            if ($hits.Count -eq 0) { New-CompRow $it $exp 'não encontrado' 'FALHA' $(if ($it.Choco) { "Pode ser instalado pelo Chocolatey ($($it.Choco))." } else { 'Instale manualmente.' }); continue }
            $best = $hits | Sort-Object { $v = Get-V $_.V; if ($v) { $v } else { [version]'0.0' } } -Descending | Select-Object -First 1
            $found = "$($best.N) $($best.V)".Trim()
            if ($it.MinVersion) {
                $min = Get-V $it.MinVersion; $cur = Get-V $best.V
                if ($min -and $cur -and $cur -lt $min) { New-CompRow $it $exp $found 'ATENÇÃO' "Versão $($best.V) abaixo da mínima $($it.MinVersion)."; continue }
                if ($min -and -not $cur) { New-CompRow $it $exp $found 'ATENÇÃO' 'Não foi possível ler a versão instalada.'; continue }
            }
            New-CompRow $it $exp $found 'OK' ''
            continue
        }
        switch ($it.Id) {
            'sys:winver' {
                $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
                $cur = "$($cv.DisplayVersion)"; $found = "$cur (build $($cv.CurrentBuild).$($cv.UBR))"
                $a = Get-Rel $cur; $b = Get-Rel $target
                if ($null -eq $a -or $null -eq $b) { New-CompRow $it ">= $target" $found '?' 'Não foi possível comparar a versão.' }
                elseif ($a -ge $b) { New-CompRow $it ">= $target" $found 'OK' '' }
                else { New-CompRow $it ">= $target" $found 'FALHA' "Atualize o recurso do Windows para $target (use 'Atualizar o Windows' na Home)." }
            }
            'sys:lastupdate' {
                $last = $null
                $s = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\Results\Install').LastSuccessTime
                if ($s) { try { $last = [datetime]::Parse("$s", [Globalization.CultureInfo]::InvariantCulture).ToLocalTime() } catch { } }
                if (-not $last) { $h = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1; if ($h) { $last = [datetime]$h.InstalledOn } }
                if (-not $last) { New-CompRow $it 'até 35 dias' 'sem registro' '?' 'Não há registro de instalação de atualizações.'; continue }
                $age = [int]((Get-Date) - $last).TotalDays
                $st = if ($age -le 35) { 'OK' } elseif ($age -le 70) { 'ATENÇÃO' } else { 'FALHA' }
                New-CompRow $it 'até 35 dias' "há $age dia(s) ($($last.ToString('dd/MM/yyyy')))" $st $(if ($st -ne 'OK') { 'Rode "Windows em dia" na Home.' } else { '' })
            }
            'sys:pending' {
                try {
                    $res = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
                    $n = $res.Updates.Count
                    $titles = @(0..([math]::Min($n, 3) - 1) | ForEach-Object { if ($n -gt 0) { $res.Updates.Item($_).Title } }) -join '; '
                    if ($n -eq 0) { New-CompRow $it '0 pendentes' '0 pendentes' 'OK' '' } else { New-CompRow $it '0 pendentes' "$n pendente(s)" 'FALHA' $titles }
                } catch { New-CompRow $it '0 pendentes' 'não verificado' '?' "Falha ao consultar o Windows Update: $($_.Exception.Message)" }
            }
            'sys:reboot' {
                # Sinais confiaveis (os mesmos de Intune/SCCM). PendingFileRenameOperations NAO conta: instaladores (Office, Edge...) deixam
                # milhares de entradas la mesmo sem reinicio pendente, o que gerava falso positivo.
                $pend = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\PackagesPending')
                New-CompRow $it 'nenhuma' $(if ($pend) { 'reinício pendente' } else { 'nenhuma' }) $(if ($pend) { 'ATENÇÃO' } else { 'OK' }) $(if ($pend) { 'Reinicie o computador.' } else { '' })
            }
            'sys:wuservice' {
                $sv = Get-Service wuauserv
                if (-not $sv) { New-CompRow $it 'habilitado' 'não encontrado' '?' '' }
                elseif ("$($sv.StartType)" -eq 'Disabled') { New-CompRow $it 'habilitado' 'desabilitado' 'FALHA' 'O serviço wuauserv está desabilitado.' }
                else { New-CompRow $it 'habilitado' "$($sv.StartType) / $($sv.Status)" 'OK' '' }
            }
            'sys:bitlocker' {
                $v = Get-CimInstance -Namespace root/cimv2/Security/MicrosoftVolumeEncryption -ClassName Win32_EncryptableVolume -Filter "DriveLetter='C:'" | Select-Object -First 1
                if (-not $v) { New-CompRow $it 'ativo' 'não verificado' '?' 'Sem acesso (execute como administrador) ou recurso indisponível.' }
                elseif ([int]$v.ProtectionStatus -eq 1) { New-CompRow $it 'ativo' 'ativo' 'OK' '' }
                else { New-CompRow $it 'ativo' 'desligado' 'FALHA' 'Disco C: sem proteção do BitLocker.' }
            }
            'sys:firewall' {
                $fw = @(Get-NetFirewallProfile)
                $off = @($fw | Where-Object { -not $_.Enabled } | ForEach-Object { "$($_.Name)" })
                if ($fw.Count -eq 0) { New-CompRow $it 'ligado' 'não verificado' '?' '' }
                elseif ($off.Count -eq 0) { New-CompRow $it 'ligado' 'ligado' 'OK' '' } else { New-CompRow $it 'ligado' "desligado em: $($off -join ', ')" 'FALHA' '' }
            }
            'sys:defender' {
                $mp = Get-MpComputerStatus
                # productState do Security Center: bits 12-15 = estado (1 = ligado), bits 4-7 = assinaturas (0 = em dia)
                $avs = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct | ForEach-Object {
                    $ps = [int64]$_.productState
                    [pscustomobject]@{ Name = "$($_.displayName)"; On = ((($ps -shr 12) -band 0xF) -eq 1); Old = ((($ps -shr 4) -band 0xF) -ne 0); IsMs = ("$($_.displayName)" -match 'Windows Defender|Microsoft Defender') }
                })
                $third = @($avs | Where-Object { -not $_.IsMs -and $_.On })
                if ($mp -and $mp.RealTimeProtectionEnabled) { New-CompRow $it 'ativo' "Defender ativo (assinaturas: $($mp.AntivirusSignatureLastUpdated.ToString('dd/MM/yyyy')))" 'OK' '' }
                elseif ($third.Count -gt 0) {
                    # Outro antivirus ativo: o Defender se desliga sozinho (esperado), nao e falha
                    $old = @($third | Where-Object { $_.Old })
                    if ($old.Count -gt 0) { New-CompRow $it 'ativo' (($third | ForEach-Object { $_.Name }) -join ', ') 'ATENÇÃO' "Antivírus ativo, mas com assinaturas desatualizadas: $(($old | ForEach-Object { $_.Name }) -join ', ')." }
                    else { New-CompRow $it 'ativo' "$(($third | ForEach-Object { $_.Name }) -join ', ') ativo (Defender desligado por conta dele)" 'OK' '' }
                }
                elseif ($avs.Count -gt 0) { New-CompRow $it 'ativo' (($avs | ForEach-Object { $_.Name }) -join ', ') 'FALHA' 'Antivírus registrado, mas desligado.' }
                else { New-CompRow $it 'ativo' 'nenhum ativo' 'FALHA' 'Sem proteção em tempo real.' }
            }
            'sys:tpm' {
                $tp = Get-Tpm
                if (-not $tp) { New-CompRow $it 'pronto' 'não verificado' '?' 'Sem acesso (execute como administrador).' }
                elseif ($tp.TpmPresent -and $tp.TpmReady) { New-CompRow $it 'pronto' 'pronto' 'OK' '' }
                elseif ($tp.TpmPresent) { New-CompRow $it 'pronto' 'presente, não pronto' 'ATENÇÃO' '' } else { New-CompRow $it 'pronto' 'ausente' 'FALHA' '' }
            }
            'sys:secureboot' {
                try { if (Confirm-SecureBootUEFI -ErrorAction Stop) { New-CompRow $it 'ativo' 'ativo' 'OK' '' } else { New-CompRow $it 'ativo' 'desligado' 'FALHA' '' } }
                catch { New-CompRow $it 'ativo' 'não suportado/legado' '?' "$($_.Exception.Message)" }
            }
            default { New-CompRow $it '' '' '?' 'Verificação desconhecida.' }
        }
    }
}

$script:compResults = @()
$script:compBusy = $false

function Get-AZCompActiveList {
    $name = "$($script:compCombo.SelectedItem)"
    return (Get-AZComplianceLists | Where-Object { $_.Name -eq $name } | Select-Object -First 1)
}

# ----- Score de conformidade (0 a 100) mostrado na Home -----
# OK = 1 ponto, ATENCAO = meio ponto, FALHA = 0; itens "nao verificados" (?) ficam fora da conta.
function Get-AZComplianceScore {
    $res = @($script:compResults)
    if ($res.Count -eq 0) { return $null }
    $ok = @($res | Where-Object { $_.Status -eq 'OK' }).Count
    $warn = @($res | Where-Object { $_.Status -eq 'ATENÇÃO' }).Count
    $fail = @($res | Where-Object { $_.Status -eq 'FALHA' }).Count
    $unk = $res.Count - $ok - $warn - $fail
    $den = $ok + $warn + $fail
    $score = if ($den -eq 0) { 0 } else { [int][math]::Round(100.0 * ($ok + 0.5 * $warn) / $den) }
    return @{ Score = $score; Ok = $ok; Warn = $warn; Fail = $fail; Unk = $unk; Total = $res.Count }
}

function Get-AZScoreColor([int]$Score) {
    if ($Score -ge 90) { return (Get-AZSemanticColor 'Ok') }
    if ($Score -ge 70) { return (Get-AZSemanticColor 'Warn') }
    return (Get-AZSemanticColor 'Bad')
}

function New-AZScoreCard {
    $card = New-Object System.Windows.Forms.Panel
    $card.Name = 'AZHomeScore'; $card.Height = 96; $card.Margin = New-Object System.Windows.Forms.Padding(6, 4, 6, 6)
    $card.BorderStyle = 'FixedSingle'
    $num = New-Object System.Windows.Forms.Label; $num.Tag = 'AZScoreNum'; $num.AutoSize = $false; $num.Location = New-Object System.Drawing.Point(10, 6); $num.Size = New-Object System.Drawing.Size(268, 58)
    $num.Font = New-Object System.Drawing.Font("Segoe UI", 30, [System.Drawing.FontStyle]::Bold); $num.TextAlign = 'MiddleLeft'; $num.Text = "--/100"
    $txt = New-Object System.Windows.Forms.Label; $txt.Tag = 'AZScoreText'; $txt.AutoSize = $false; $txt.AutoEllipsis = $true; $txt.Location = New-Object System.Drawing.Point(288, 8)
    $txt.Font = New-Object System.Drawing.Font("Segoe UI", 9.5); $txt.Height = 54; $txt.Text = "Avaliando..."
    $bar = New-Object System.Windows.Forms.Panel; $bar.Tag = 'AZScoreBar'; $bar.Height = 12; $bar.Left = 10; $bar.Top = 72
    $bar.Add_Paint({
        param($s, $e)
        $g = $e.Graphics; $w = $s.ClientSize.Width; $h = $s.ClientSize.Height
        $track = [System.Drawing.Color]::FromArgb(70, $script:themeColors.Foreground)
        $b1 = New-Object System.Drawing.SolidBrush($track); $g.FillRectangle($b1, 0, 0, $w, $h); $b1.Dispose()
        $st = $s.Parent.Tag
        if ($st -is [hashtable] -and $st.Score -ge 0) {
            $b2 = New-Object System.Drawing.SolidBrush((Get-AZScoreColor ([int]$st.Score))); $g.FillRectangle($b2, 0, 0, [int]($w * $st.Score / 100.0), $h); $b2.Dispose()
        }
    })
    $b1 = New-Object System.Windows.Forms.Button; $b1.Text = "Reavaliar"; $b1.Tag = 'AZScoreBtn'; $b1.Size = New-Object System.Drawing.Size(84, 24)
    $b1.Add_Click({ Start-AZComplianceCheck })
    $b2 = New-Object System.Windows.Forms.Button; $b2.Text = "Detalhes"; $b2.Tag = 'AZScoreBtn'; $b2.Size = New-Object System.Drawing.Size(84, 24)
    $b2.Add_Click({ try { $tabControl.SelectedTab = $script:complianceTabPage } catch { } })
    $card.Controls.AddRange(@($num, $txt, $bar, $b1, $b2))
    $card.Tag = @{ Score = -1 }
    return $card
}

function Update-AZScoreCardLayout($card, [int]$avail) {
    $card.Width = [math]::Max(300, $avail - 12)
    $cw = $card.ClientSize.Width
    foreach ($c in $card.Controls) {
        switch ("$($c.Tag)") {
            'AZScoreText' { $c.Width = [math]::Max(80, $cw - 288 - 100) }
            'AZScoreBar'  { $c.Width = [math]::Max(80, $cw - 20 - 94) }
            'AZScoreBtn'  { $c.Left = $cw - 92 }
        }
    }
    $by = 8; foreach ($b in @($card.Controls | Where-Object { $_.Tag -eq 'AZScoreBtn' })) { $b.Top = $by; $by += 30 }
}

function Update-AZHomeScoreCard {
    $p = $script:homePanel; if (-not $p) { return }
    $card = $p.Controls | Where-Object { $_.Name -eq 'AZHomeScore' } | Select-Object -First 1
    if (-not $card) { return }
    $num = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreNum' } | Select-Object -First 1
    $txt = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreText' } | Select-Object -First 1
    $bar = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreBar' } | Select-Object -First 1
    $rerun = $card.Controls | Where-Object { $_.Text -eq 'Reavaliar' } | Select-Object -First 1
    $sc = Get-AZComplianceScore
    if ($rerun) { $rerun.Enabled = -not $script:compBusy }
    if ($script:compBusy -and -not $sc) {
        $card.Tag = @{ Score = -1 }; $num.Text = "--/100"; $num.ForeColor = Get-AZSemanticColor 'Muted'
        $txt.Text = "Avaliando conformidade em segundo plano...`nVocê pode usar o programa normalmente."; $txt.ForeColor = $script:themeColors.Foreground
    } elseif (-not $sc) {
        $card.Tag = @{ Score = -1 }; $num.Text = "--/100"; $num.ForeColor = Get-AZSemanticColor 'Muted'
        $txt.Text = "Ainda não avaliado. Clique em 'Reavaliar'."; $txt.ForeColor = $script:themeColors.Foreground
    } else {
        $card.Tag = @{ Score = $sc.Score }
        $col = Get-AZScoreColor $sc.Score
        $num.Text = "$($sc.Score)/100"; $num.ForeColor = $col
        $lbl = if ($sc.Score -ge 90) { "Em conformidade" } elseif ($sc.Score -ge 70) { "Atenção: alguns itens precisam de ajuste" } else { "Fora de conformidade" }
        $when = if ($script:compRunTime) { "  |  avaliado às $($script:compRunTime.ToString('HH:mm'))" } else { "" }
        $txt.Text = "$lbl$(if ($script:compBusy) { '  (reavaliando...)' })`n$($sc.Ok) OK, $($sc.Warn) atenção, $($sc.Fail) falha(s)$(if ($sc.Unk) { ", $($sc.Unk) não verificado(s)" }) de $($sc.Total) itens$when"
        $txt.ForeColor = $script:themeColors.Foreground
    }
    if ($bar) { $bar.Invalidate() }
}

function Update-AZComplianceView {
    $lv = $script:compList; if (-not $lv) { return }
    $lv.BeginUpdate(); $lv.Items.Clear()
    $ok = 0; $fail = 0; $warn = 0; $unk = 0
    foreach ($r in @($script:compResults)) {
        $it = New-Object System.Windows.Forms.ListViewItem("$($r.Name)")
        [void]$it.SubItems.Add("$($r.Expected)"); [void]$it.SubItems.Add("$($r.Found)"); [void]$it.SubItems.Add("$($r.Status)"); [void]$it.SubItems.Add("$($r.Detail)")
        switch ("$($r.Status)") {
            'OK'      { $ok++;   $it.ForeColor = Get-AZSemanticColor 'Ok' }
            'FALHA'   { $fail++; $it.ForeColor = Get-AZSemanticColor 'Bad' }
            'ATENÇÃO' { $warn++; $it.ForeColor = Get-AZSemanticColor 'Warn' }
            default   { $unk++;  $it.ForeColor = Get-AZSemanticColor 'Info' }
        }
        $it.Tag = $r; [void]$lv.Items.Add($it)
    }
    $lv.EndUpdate()
    try { Update-AZHomeScoreCard } catch { }
    $tot = @($script:compResults).Count
    if ($tot -eq 0) { $script:compSummary.Text = "Escolha um checklist e clique em 'Validar agora'."; return }
    $pct = (Get-AZComplianceScore).Score
    $script:compSummary.Text = "$tot itens: $ok OK, $warn atenção, $fail falha(s)$(if ($unk) { ", $unk não verificado(s)" })  |  score de conformidade: $pct/100"
    $script:compSummary.ForeColor = if ($fail -gt 0) { Get-AZSemanticColor 'Bad' } elseif ($warn -gt 0) { Get-AZSemanticColor 'Warn' } else { Get-AZSemanticColor 'Ok' }
}

function Start-AZComplianceCheck([switch]$Silent) {
    if ($script:compBusy) { return }
    $list = Get-AZCompActiveList
    if (-not $list) { return }
    $items = @(Resolve-AZComplianceItems $list)
    if ($items.Count -eq 0) { if (-not $Silent) { [System.Windows.Forms.MessageBox]::Show($form, "Este checklist não tem itens. Use 'Editar checklist...'.", "Conformidade", "OK", "Information") | Out-Null }; return }
    $script:compBusy = $true; $script:compBtnRun.Enabled = $false
    try { Update-AZHomeScoreCard } catch { }
    $script:compSummary.ForeColor = $script:themeColors.Foreground
    $script:compSummary.Text = "Validando $($items.Count) item(ns) (a consulta ao Windows Update pode levar até 1 minuto)..."
    Update-Status "Conformidade: validando '$($list.Name)' ($($items.Count) itens)..."
    $target = "$($script:config.TargetReleaseVersion)"
    Start-AZAsync -Work $script:azCompWork -ArgumentList @($items, $target) -OnDone {
        param($r)
        $script:compBusy = $false; $script:compBtnRun.Enabled = $true
        $script:compResults = @($r | Where-Object { $_ })
        $script:compRunTime = Get-Date
        Update-AZComplianceView
        $bad = @($script:compResults | Where-Object { $_.Status -eq 'FALHA' }).Count
        Update-Status "Conformidade: $(@($script:compResults).Count) itens validados, $bad falha(s)."
        $script:compBtnFix.Enabled = (@($script:compResults | Where-Object { $_.Status -eq 'FALHA' -and $_.Type -eq 'app' -and $_.Choco }).Count -gt 0)
    } -OnError {
        param($m)
        $script:compBusy = $false; $script:compBtnRun.Enabled = $true
        $script:compSummary.Text = "Falha na validação: $m"; try { Update-AZHomeScoreCard } catch { }; Update-Status "ERRO na validação de conformidade: $m"
    }
}

function Install-AZComplianceMissing {
    $missing = @($script:compResults | Where-Object { $_.Status -eq 'FALHA' -and $_.Type -eq 'app' -and $_.Choco })
    if ($missing.Count -eq 0) { return }
    $tasks = [System.Collections.ArrayList]::new()
    foreach ($m in $missing) {
        $act = [scriptblock]::Create("Install-App -appInfo @{Name=$(ConvertTo-PSLiteral $m.Name); ChocoPackage=$(ConvertTo-PSLiteral $m.Choco); Executable=''}")
        [void]$tasks.Add(@{ Name = "Instalar $($m.Name)"; Definition = $act })
    }
    $names = ($missing | ForEach-Object { "- $($_.Name)" }) -join "`n"
    if (-not (Confirm-Action "Instalar os itens ausentes pelo Chocolatey?`n`n$names" "Conformidade")) { return }
    Start-Execution -CustomTasks $tasks -Title "Conformidade: instalar ausentes"
}

function Export-AZComplianceCsv {
    if (@($script:compResults).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Valide o checklist primeiro.", "Conformidade", "OK", "Information") | Out-Null; return }
    $file = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Conformidade-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd-HHmm'))
    $script:compResults | ForEach-Object { [pscustomobject]@{ Computador = $env:COMPUTERNAME; Item = $_.Name; Esperado = $_.Expected; Encontrado = $_.Found; Status = $_.Status; Detalhe = $_.Detail } } |
        Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "Conformidade: relatório salvo em $file"
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "/select,`"$file`"" } catch { }
}

function Show-AZComplianceEditor($Existing) {
    # Cria/edita um checklist: marca itens prontos e adiciona programas proprios (nome, regex opcional, versao minima, pacote Chocolatey)
    $ui = @{}
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $(if ($Existing) { "Editar checklist" } else { "Novo checklist" }); $dlg.Size = New-Object System.Drawing.Size(660, 640)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui.Dialog = $dlg
    $dlg.Controls.Add((New-AZUiLabel "Nome do checklist:" 15 14 130))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(150, 14); $ui.Name.Width = 380
    if ($Existing) { $ui.Name.Text = "$($Existing.Name)" }
    $dlg.Controls.Add($ui.Name)
    $dlg.Controls.Add((New-AZUiLabel "Itens a validar:" 15 46 200))
    $ui.Cat = New-Object System.Windows.Forms.CheckedListBox; $ui.Cat.Location = New-Object System.Drawing.Point(15, 70); $ui.Cat.Size = New-Object System.Drawing.Size(615, 270); $ui.Cat.CheckOnClick = $true
    $catalog = @(Get-AZComplianceCatalog); $ui.Catalog = $catalog
    foreach ($c in $catalog) {
        $label = if ($c.Type -eq 'app') { "[Programa] $($c.Name)" } else { "[Windows] $($c.Name)" }
        [void]$ui.Cat.Items.Add($label, [bool]($Existing -and (@($Existing.Items) -contains $c.Id)))
    }
    $dlg.Controls.Add($ui.Cat)
    $dlg.Controls.Add((New-AZUiLabel "Programas próprios (verificados pelo nome na lista de instalados):" 15 346 500))
    $ui.Custom = New-Object System.Windows.Forms.ListBox; $ui.Custom.Location = New-Object System.Drawing.Point(15, 370); $ui.Custom.Size = New-Object System.Drawing.Size(615, 80)
    $ui.CustomData = New-Object System.Collections.ArrayList
    if ($Existing) { foreach ($cu in @($Existing.Custom)) { if ($cu) { [void]$ui.CustomData.Add(@{ Name = "$($cu.Name)"; Match = "$($cu.Match)"; MinVersion = "$($cu.MinVersion)"; Choco = "$($cu.Choco)" }) } } }
    $dlg.Controls.Add($ui.Custom)
    $ui.Refresh = { $u = $script:compEd; $u.Custom.Items.Clear(); foreach ($c in $u.CustomData) { [void]$u.Custom.Items.Add("$($c.Name)   |   versão mín.: $(if ($c.MinVersion) { $c.MinVersion } else { '-' })   |   choco: $(if ($c.Choco) { $c.Choco } else { '-' })") } }
    $script:compEd = $ui
    $y = 458
    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 $y 50)); $ui.CName = New-Object System.Windows.Forms.TextBox; $ui.CName.Location = New-Object System.Drawing.Point(65, $y); $ui.CName.Width = 170
    $dlg.Controls.Add((New-AZUiLabel "Versão mín.:" 245 $y 80)); $ui.CMin = New-Object System.Windows.Forms.TextBox; $ui.CMin.Location = New-Object System.Drawing.Point(325, $y); $ui.CMin.Width = 90
    $dlg.Controls.Add((New-AZUiLabel "Pacote choco:" 425 $y 90)); $ui.CChoco = New-Object System.Windows.Forms.TextBox; $ui.CChoco.Location = New-Object System.Drawing.Point(515, $y); $ui.CChoco.Width = 115
    $y2 = 488
    $dlg.Controls.Add((New-AZUiLabel "Regex (opcional):" 15 $y2 110)); $ui.CMatch = New-Object System.Windows.Forms.TextBox; $ui.CMatch.Location = New-Object System.Drawing.Point(125, $y2); $ui.CMatch.Width = 300
    $bAdd = New-AZUiButton "Adicionar" 440 ($y2 - 2) 90; $bRem = New-AZUiButton "Remover" 540 ($y2 - 2) 90
    $dlg.Controls.AddRange(@($ui.CName, $ui.CMin, $ui.CChoco, $ui.CMatch, $bAdd, $bRem))
    $hint = New-AZUiLabel "Sem regex, o nome é procurado no nome do programa. Versão mínima e pacote choco são opcionais." 15 516 615
    $dlg.Controls.Add($hint)
    $bSave = New-AZUiButton "Salvar" 430 565 100; $bCancel = New-AZUiButton "Cancelar" 540 565 90
    $dlg.Controls.AddRange(@($bSave, $bCancel)); $dlg.CancelButton = $bCancel
    & $ui.Refresh
    $bAdd.Add_Click({
        $u = $script:compEd; $n = $u.CName.Text.Trim()
        if (-not $n) { return }
        if ($u.CMatch.Text.Trim()) { try { [void][regex]::new($u.CMatch.Text.Trim()) } catch { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "A expressão regular é inválida.", "Checklist", "OK", "Warning") | Out-Null; return } }
        [void]$u.CustomData.Add(@{ Name = $n; Match = $u.CMatch.Text.Trim(); MinVersion = $u.CMin.Text.Trim(); Choco = $u.CChoco.Text.Trim() })
        $u.CName.Clear(); $u.CMatch.Clear(); $u.CMin.Clear(); $u.CChoco.Clear(); & $u.Refresh
    })
    $bRem.Add_Click({ $u = $script:compEd; $i = $u.Custom.SelectedIndex; if ($i -ge 0) { $u.CustomData.RemoveAt($i); & $u.Refresh } })
    $script:compEdResult = $null
    $bSave.Add_Click({
        $u = $script:compEd; $nm = $u.Name.Text.Trim()
        if ($nm.Length -lt 2 -or $nm.Length -gt 40) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Dê um nome ao checklist (2 a 40 caracteres).", "Checklist", "OK", "Warning") | Out-Null; return }
        if ($nm -eq $script:azCompDefaultName) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Esse nome é reservado para o checklist padrão.", "Checklist", "OK", "Warning") | Out-Null; return }
        $ids = @(); for ($i = 0; $i -lt $u.Cat.Items.Count; $i++) { if ($u.Cat.GetItemChecked($i)) { $ids += $u.Catalog[$i].Id } }
        if ($ids.Count -eq 0 -and $u.CustomData.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Marque ao menos um item.", "Checklist", "OK", "Warning") | Out-Null; return }
        $script:compEdResult = @{ Name = $nm; Items = $ids; Custom = @($u.CustomData | ForEach-Object { $_ }) }
        $u.Dialog.DialogResult = [System.Windows.Forms.DialogResult]::OK
    })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $res = $script:compEdResult; $script:compEdResult = $null
    return $res
}

function Update-AZComplianceCombo([string]$Select = "") {
    $script:compCombo.Items.Clear()
    foreach ($l in (Get-AZComplianceLists)) { [void]$script:compCombo.Items.Add("$($l.Name)") }
    $want = if ($Select) { $Select } elseif ($script:settings.ComplianceActive) { "$($script:settings.ComplianceActive)" } else { $script:azCompDefaultName }
    $i = $script:compCombo.Items.IndexOf($want); if ($i -lt 0) { $i = 0 }
    $script:compCombo.SelectedIndex = $i
}

function Build-AZComplianceTab {
    $page = $script:complianceTabPage
    if (-not $page) { return }
    $top = New-Object System.Windows.Forms.Panel; $top.Dock = "Top"; $top.Height = 84
    $top.Controls.Add((New-AZUiLabel "Checklist:" 10 10 70))
    $script:compCombo = New-Object System.Windows.Forms.ComboBox; $script:compCombo.DropDownStyle = 'DropDownList'; $script:compCombo.Location = New-Object System.Drawing.Point(82, 11); $script:compCombo.Width = 250
    $script:compBtnRun = New-AZUiButton "Validar agora" 345 8 130
    $bEdit = New-AZUiButton "Editar..." 485 8 90; $bNew = New-AZUiButton "Novo..." 583 8 90; $bDel = New-AZUiButton "Excluir" 681 8 90
    $script:compBtnFix = New-AZUiButton "Instalar ausentes" 10 44 150; $script:compBtnFix.Enabled = $false
    $bCsv = New-AZUiButton "Exportar CSV" 168 44 130
    foreach ($b in @($script:compBtnRun, $bEdit, $bNew, $bDel, $script:compBtnFix, $bCsv)) { $b.Height = 28 }
    $top.Controls.AddRange(@($script:compCombo, $script:compBtnRun, $bEdit, $bNew, $bDel, $script:compBtnFix, $bCsv))
    $script:compSummary = New-Object System.Windows.Forms.Label; $script:compSummary.Dock = "Bottom"; $script:compSummary.Height = 34; $script:compSummary.TextAlign = "MiddleLeft"
    $script:compSummary.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold); $script:compSummary.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $script:compSummary.Text = "Escolha um checklist e clique em 'Validar agora'."
    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"; $lv.View = "Details"; $lv.FullRowSelect = $true; $lv.HideSelection = $false; $lv.GridLines = $true
    foreach ($c in @(@('Item', 330), @('Esperado', 130), @('Encontrado', 290), @('Status', 80), @('Detalhe', 420))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $script:compList = $lv
    $page.Controls.Add($lv); $page.Controls.Add($script:compSummary); $page.Controls.Add($top)
    Update-AZComplianceCombo

    $script:compCombo.Add_SelectedIndexChanged({
        $script:settings.ComplianceActive = "$($script:compCombo.SelectedItem)"; [void](Save-AZSettings)
        $l = Get-AZCompActiveList
        $script:compResults = @(); $script:compBtnFix.Enabled = $false; Update-AZComplianceView
    })
    $script:compBtnRun.Add_Click({ Start-AZComplianceCheck })
    $script:compBtnFix.Add_Click({ Install-AZComplianceMissing })
    $bCsv.Add_Click({ Export-AZComplianceCsv })
    $bNew.Add_Click({
        $r = Show-AZComplianceEditor $null
        if ($r) { $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) + $r); [void](Save-AZSettings); Update-AZComplianceCombo $r.Name }
    })
    $bEdit.Add_Click({
        $cur = Get-AZCompActiveList
        if (-not $cur) { return }
        if ($cur.Builtin) { Update-Status "O checklist padrão não pode ser editado. Use 'Novo...' para criar o seu (pode marcar os mesmos itens)."; [System.Windows.Forms.MessageBox]::Show($form, "O checklist padrão é fixo. Use 'Novo...' para criar o seu.", "Conformidade", "OK", "Information") | Out-Null; return }
        $r = Show-AZComplianceEditor $cur
        if ($r) {
            $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) | ForEach-Object { if ($_.Name -eq $cur.Name) { $r } else { $_ } })
            [void](Save-AZSettings); Update-AZComplianceCombo $r.Name
        }
    })
    $bDel.Add_Click({
        $cur = Get-AZCompActiveList
        if (-not $cur -or $cur.Builtin) { return }
        if (-not (Confirm-Action "Excluir o checklist '$($cur.Name)'?" "Conformidade")) { return }
        $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) | Where-Object { $_.Name -ne $cur.Name })
        [void](Save-AZSettings); Update-AZComplianceCombo
    })
}
# --- LOGICA PRINCIPAL E EVENTOS ---

# =================================================================================================
# Todas as tarefas com Confirm-Action serao marcadas como Interativas.
# =================================================================================================
$systemTasks = [ordered]@{
    "Validar/Alterar Nome da Máquina"          = @{ Action = { Handle-Hostname }; Interactive = $true }
    "Ativar o Windows (Precisa da Chave)"                         = @{ Action = { Activate-Windows }; Interactive = $true }
    "Instalar Gerenciador de Pacotes Chocolatey" = { Install-Chocolatey }
    "Instalar Microsoft Visual C++ Runtimes"   = { Install-VCRedist }
    "Instalar .NET Framework (Mais Recente)"     = { Install-DotNetFX }
    "Instalar .NET Framework 3.5"              = { Install-DotNetFX35 }
    "Instalar .NET Framework 4.8"              = { Install-DotNetFX48 }
    "Instalar DirectX"                         = { Install-DirectX }
    "Travar Windows na versão 25H2 (impede atualizar para versões mais novas)" = { Set-TargetReleaseVersion }
    "Validar integração com Active Directory / Entra ID (resultado no log)" = { Test-DirectoryIntegration }
    "Diagnosticar versão do Windows e travas de atualização (resultado no log)" = { Show-WindowsUpdateStatus }
    "Liberar versão do Windows (remove trava 25H2, adiamentos e pausas)" = @{ Action = { Remove-WindowsUpdateVersionLock }; Interactive = $true }
    "Atualizar para a ÚLTIMA versão do Windows 11 (forçar - Assistente da Microsoft)" = @{ Action = { Install-LatestWindowsFeatureUpdate }; Interactive = $true }
    "Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)"  = { Force-WindowsUpdates }
    "Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)" = { Show-SystemSummary }
    "Exportar Inventário de Softwares (CSV na Área de Trabalho)"      = { Export-SoftwareInventory }
}

$personalizationTasks = [ordered]@{
    "Configurar Tema e Barra de Tarefas"       = { Configure-System-ThemeAndTaskbar }
    "Configurar Wallpaper do Windows (com Seleção)" = @{ Action = { Configure-System-Wallpaper }; Interactive = $true }
    "Instalar Fundos do Microsoft Teams"  = @{ Action = { Configure-Teams-Backgrounds }; Interactive = $true }
    "Edge: definir o Google como buscador padrão (troca o Bing) e validar" = @{ Action = { Set-EdgeDefaultSearchGoogle }; Interactive = $true }
}

$debloatTasks = [ordered]@{
    "Desativar Telemetria"                     = @{ Action = { Disable-Telemetry }; Interactive = $true }
    "Ajustar para Melhor Desempenho"           = @{ Action = { Adjust-For-Performance }; Interactive = $true }
    "Limpar Prefetch do Windows"               = @{ Action = { Clean-Prefetch }; Interactive = $true }
    "Esvaziar Lixeira"                         = @{ Action = { Empty-RecycleBin }; Interactive = $true }
    "Executar Limpeza de Disco Avançada (Demorado)"       = @{ Action = { Disk-Cleanup }; Interactive = $true }
    "Limpar Arquivos Temporários de Instalação (Demorado)" = @{ Action = { Clean-TempFiles }; Interactive = $true }
}

$maintenanceTasks = [ordered]@{
    "Verificar Integridade do Sistema (SFC)"       = { Run-SFC-Scan }
    "Reparar Imagem do Windows (DISM)"             = { Run-DISM-Repair }
    "Verificar Disco (Chkdsk - requer reinicialização)" = @{ Action = { Run-Chkdsk }; Interactive = $true }
    "Limpar Cache de DNS"                          = { Flush-DNS-Cache }
    "Redefinir Catálogo Winsock (requer reinicialização)" = { Reset-Winsock }
	"Redefinir Pesquisa do Windows (WebExperience) - Quando menu iniciar estiver lento" = { Start-ResetWebExperience } 
    "Manutenção OneDrive"                          = @{ Action = { Validate-And-Repair-OneDrive }; Interactive = $true }
    "Verificar Novas Versões de Apps (Chocolatey)" = { Report-ChocoUpdates }
    "Atualizar Todos os Apps (Chocolatey - choco upgrade all)" = { Update-AllChocoApps }
    "Limpar Fila de Impressão (Reinicia o Spooler)" = @{ Action = { Clear-PrintQueue }; Interactive = $true }
    "Limpar Cache da Microsoft Store (wsreset)"    = { Reset-StoreCache }
}

# --- Tarefas de software (padrao + personalizados) ---
Load-AZSharedCache   # ultima configuracao compartilhada conhecida (funciona offline)
Merge-AZCustomApps
Build-AppTasks

$endpointSecurityTasks = [ordered]@{
    "Instalar Trend Micro (Subscrição NFR)" = { Install-TrendMicroAgent -SubscriptionType "NFR" -ActivationUrl "https://wfbs-svc-nabu.trendmicro.com/scansource_br:f80e424527c74decad12f7d4f519d706/download/pt/view/activation_mgclink?id=la8EQHxcCAR-qQ2yx9sL6wZQpAVk-iRH6T9w5U1zRDGn13cJ3T-PisiQ74SfuUBUYegl6tmbSzq25eoUyFljyJi9vNiPYLzKPT_r-JQvLFSV7ZundxYfo8PTuN8e_vgne9ZyQHNJZEwAuBEnvpczbw%3D%3D&store=1&pscd=scd6GSqa" }
    "Instalar Trend Micro (Subscrição Paga)" = { Install-TrendMicroAgent -SubscriptionType "Paga" -ActivationUrl "https://wfbs-svc-nabu.trendmicro.com/scansource_br:f80e424527c74decad12f7d4f519d706/download/en/view/activation_mgclink?id=c_PkZgH9vGVgXwp4nTZjNxJY8zsDLWE7eI8Z1sxW3282gCYv7DtA0WUrTcF8c6SDZV2aACx-Y0C4aHBbLJp4IssPsmadDKR42iBZKqHWmGfxsVb0U7F234d8D50LOwUPwNjqOk_SFeDWXv6xZUh3SQ%3D%3D&store=1&pscd=wzjvpzqa" }
}

# --- Botao "Executar" por item (lista) e icone de execucao (arvore de softwares) ---
function Invoke-AZRunSingle([string]$Name, $Definition) {
    if (-not $Definition) { Update-Status "AVISO: tarefa '$Name' não encontrada."; return }
    if (-not (Confirm-Action "Executar agora este item?`n`n$Name" "Executar item")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    [void]$tasks.Add(@{ Name = $Name; Definition = $Definition })
    Start-Execution -CustomTasks $tasks -Title $Name
}

function Set-AZTreeRunIcons {
    # Icone 0 = botao "executar" (play); icone 1 = vazio (categorias). Recolorido conforme o tema.
    if (-not $appsTreeView) { return }
    try {
        $il = New-Object System.Windows.Forms.ImageList
        $il.ColorDepth = [System.Windows.Forms.ColorDepth]::Depth32Bit; $il.ImageSize = New-Object System.Drawing.Size(40, 18)
        $bmp = New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'
        $brush = New-Object System.Drawing.SolidBrush($script:themeColors.Accent)
        $g.FillRectangle($brush, 1, 2, 18, 14)
        $fg = New-Object System.Drawing.SolidBrush($script:themeColors.ForegroundButton)
        $font = New-Object System.Drawing.Font("Segoe UI Symbol", 8, [System.Drawing.FontStyle]::Bold)
        $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $g.DrawString([string][char]0x25B6, $font, $fg, (New-Object System.Drawing.RectangleF(1, 2, 18, 14)), $sf)
        $g.Dispose(); $brush.Dispose(); $fg.Dispose(); $font.Dispose(); $sf.Dispose()
        [void]$il.Images.Add($bmp)
        [void]$il.Images.Add((New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)))
        # indice 2..: botao executar + icone do programa (20 px de play, 2 de espaco, 16 do icone)
        foreach ($key in @($script:azAppIconOrder)) {
            $rec = $script:azAppIconBase[$key]
            if ($rec.Kind -eq 'glyph') { $rec.Bmp.Dispose(); $rec.Bmp = New-AZGlyphBitmap $rec.Code }   # recolore conforme o tema
            $comp = New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $cg = [System.Drawing.Graphics]::FromImage($comp)
            $cg.DrawImage($bmp, 0, 0, 20, 18); $cg.DrawImage($rec.Bmp, 22, 1, 16, 16); $cg.Dispose()
            [void]$il.Images.Add($comp)
        }
        $old =$appsTreeView.ImageList; $appsTreeView.ImageList = $il; if ($old) { $old.Dispose() }
    } catch { }
}

$appsTreeView.Add_MouseDown({
    param($sender, $e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Left) { return }
    $h = $sender.HitTest($e.X, $e.Y)
    if ($h.Node -and $h.Location -eq [System.Windows.Forms.TreeViewHitTestLocations]::Image -and $h.Node.Nodes.Count -eq 0 -and $e.X -lt ($h.Node.Bounds.X - 20)) {
        $name = if ($h.Node.Tag) { [string]$h.Node.Tag } else { $h.Node.Text }
        $def = if ($script:appTasks.Contains($name)) { $script:appTasks[$name] } elseif ($script:shortcutTasks.Contains($name)) { $script:shortcutTasks[$name] } else { $null }
        Invoke-AZRunSingle $name $def
    }
})
Set-AZTreeRunIcons

# Clique no botao de execucao de uma lista: executa so aquele item
function Register-AZRunHandlers {
    $pairs = @(
        @($systemCheckedListBox, 'system'), @($maintenanceCheckedListBox, 'maintenance'), @($personalizationCheckedListBox, 'personalization'),
        @($debloatCheckedListBox, 'debloat'), @($endpointSecurityCheckedListBox, 'endpoint'))
    foreach ($p in $pairs) {
        $lb = $p[0]; $lb.Tag = $p[1]
        if ($lb.GetType().Name -eq 'AZRunListBox') {
            $lb.Add_RunItem({
                $name = "$($this.Items[$this.RunIndex])"
                $tbl = switch ($this.Tag) { 'system' { $systemTasks } 'maintenance' { $maintenanceTasks } 'personalization' { $personalizationTasks } 'debloat' { $debloatTasks } default { $endpointSecurityTasks } }
                Invoke-AZRunSingle $name $tbl[$name]
            })
        }
    }
}

# --- Populacao Inicial dos Controles ---
$systemTasks.Keys | ForEach-Object { $systemCheckedListBox.Items.Add($_, $false) }
$maintenanceTasks.Keys | ForEach-Object { $maintenanceCheckedListBox.Items.Add($_, $false) }
$personalizationTasks.Keys | ForEach-Object { $personalizationCheckedListBox.Items.Add($_, $false) }
Populate-AppsTreeView
$debloatTasks.Keys | ForEach-Object { $debloatCheckedListBox.Items.Add($_, $false) }
$endpointSecurityTasks.Keys | ForEach-Object { $endpointSecurityCheckedListBox.Items.Add($_, $false) }
Register-AZRunHandlers
Build-AZHome   # aba Home: templates e botoes de acao rapida
Build-AZDriversTab   # aba Drivers: inventario, verificacao de versoes e download
Build-AZComplianceTab   # aba Conformidade: checklist de programas e atualizacoes
Add-ListViewColumns $bloatwarePanel.Control @("(#)", "Nome", "Status")


# #############################################################################
# ####### INICIO DA ASSOCIACAO DE EVENTOS #######
# #############################################################################

# --- Evento do botao de MANUTENCAO COMPLETA (Choco + Registro) ---
$cleanChocoCacheButton.Add_Click({
    if (-not (Confirm-Action "Isso ira executar uma MANUTENÇÃO COMPLETA:`n`n1. Limpar registros órfãos do Windows.`n2. Atualizar o Choco e limpar seus caches.`n3. Forçar sincronia do Choco com o Windows.`n`nEste e o 'botão do pânico' para resolver problemas de instalação. Deseja continuar?")) { return }
    
    # Executa a limpeza de registro primeiro, pois ela pode ser a causa dos problemas do Choco
    Clean-OrphanedRegistryEntries

    # Executa a manutencao completa do Chocolatey
    Run-Task "Manutenção Completa do Chocolatey" {
        Ensure-ChocolateyIsInstalled | Out-Null
        $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
        
        Update-Status "--> ETAPA 1/2: Atualizando o Chocolatey e limpando caches..."
        & $chocoExe upgrade chocolatey -y -r
        $tempPath = Join-Path $env:ProgramData "chocolatey\temp"
        if (Test-Path $tempPath) { Remove-Item -Path "$tempPath\*" -Recurse -Force -ErrorAction SilentlyContinue }
        $downloadsPath = Join-Path $env:ProgramData "chocolatey\downloads"
        if (Test-Path $downloadsPath) { Remove-Item -Path "$downloadsPath\*" -Recurse -Force -ErrorAction SilentlyContinue }

        Update-Status "--> ETAPA 2/2: Iniciando Sincronização Forcada do Choco..."
        Update-Status "... Obtendo lista de pacotes do Chocolatey..."
        $chocoPackages = & $chocoExe list --local-only --exact --limit-output -r | ForEach-Object { ($_.Split('|')[0]) }
        
        Update-Status "... Re-verificando lista de programas do Registro do Windows..."
        $installedWindowsApps = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $regPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
        foreach ($p in $regPaths) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $displayName = $_.GetValue("DisplayName")
                if (-not [string]::IsNullOrWhiteSpace($displayName)) {
                    $installedWindowsApps.Add($displayName) | Out-Null
                }
            }
        }
        
        Update-Status "... Comparando as listas para encontrar pacotes choco órfãos..."
        $orphanFound = $false
        foreach ($pkgName in $chocoPackages) {
            if ([string]::IsNullOrWhiteSpace($pkgName) -or $pkgName -eq 'chocolatey') { continue }
			$match = $installedWindowsApps | Where-Object { $_ -match "\b$([regex]::Escape($pkgName))\b" }
            if (-not $match) {
                $orphanFound = $true
                Update-Status "AVISO: Pacote Choco órfão detectado: '$pkgName'."
                Update-Status "--> Forçando desinstalação para limpar o registro do Choco..."
                & $chocoExe uninstall $pkgName --force -y -r
            }
        }

        if (-not $orphanFound) {
            Update-Status "... Nenhum pacote choco órfão encontrado. O Chocolatey esta sincronizado."
        }
        
        Update-Status "--> Manutenção concluída. Atualizando todas as listas no AZTools..."
        Refresh-AppLists
    }
})

# Evento para o timer que dispara as analises iniciais assim que a UI e exibida
$script:hasInitialized = $false

# Evento para o timer que monitora o progresso da execucao em segundo plano
$script:progressTimer.Add_Tick({
    if ($script:runs.Count -eq 0) { $script:progressTimer.Stop(); return }

    # Cada execucao tem a propria fila; todas dividem um orcamento de ~70 ms por tick (a janela nunca fica presa em rajadas de log)
    $budget = [System.Diagnostics.Stopwatch]::StartNew()
    $multi = ($script:runs.Count -gt 1)
    foreach ($run in @($script:runs)) {
        if ($run.Done) {
            # execucoes concluidas ficam visiveis por 20 s e saem da lista
            if ($run.DoneAt -and ((Get-Date) - $run.DoneAt).TotalSeconds -gt 20) {
                try { if ($run.Item) { $script:runsList.Items.Remove($run.Item) } } catch { }
                $script:runs.Remove($run); Set-AZRunsPanelHeight
            }
            continue
        }
        Read-AZRunQueue $run
        $prefix = if ($multi) { "[$($run.Short)] " } else { "" }
        $logBuf = New-Object System.Collections.Generic.List[string]
        while ($run.Msgs.Count -gt 0 -and $budget.ElapsedMilliseconds -lt 70) {
            $msg = $run.Msgs.Dequeue()
            if ($msg.StartsWith("TASKSTART:")) {
                $ps = $msg.Split(":", 4)
                $run.Idx = [int]$ps[1]; $run.BgTotal = [int]$ps[2]; $run.TaskName = $ps[3]; $run.Sub = 0; $run.TaskSw = [System.Diagnostics.Stopwatch]::StartNew()
                Update-AZRunPercent $run
            }
            elseif ($msg.StartsWith("PROGRESS:")) {
                $parts = $msg.Split(":")
                $percent = [int]$parts[1]; $taskName = $parts[2]
                if ($run.TaskName -and $run.TaskSw) { Add-AZTaskTime $run.TaskName $run.TaskSw.Elapsed.TotalSeconds }   # aprende a duracao da tarefa
                $run.Sub = 0
                $run.Percent = $run.Base + $run.Span * $percent / 100.0
                $run.StageText = "Tarefa $([math]::Round($percent * $run.BgTotal / 100.0)) de $($run.BgTotal) concluída: $taskName"
                $logBuf.Add("$prefix[$percent%] Executando: $taskName...")
            }
            elseif ($msg.StartsWith("LOG:")) {
                $logText = $msg.Substring(4)
                $logBuf.Add("$prefix$logText")
                # Tarefas que informam "[NN%] ..." movem a barra dentro da tarefa atual
                if ($logText -match '^\[(\d{1,3})%\]') { $run.Sub = [math]::Min(100, [int]$Matches[1]); Update-AZRunPercent $run }
            }
            elseif ($msg.StartsWith("COMPLETE:")) { $run.Failed = ($msg.Split(":")[1] -eq 'True') }
            elseif ($msg.StartsWith("REBOOT_REQUIRED:")) { $run.Reboot = ($msg.Split(":")[1] -eq 'True') }
        }
        Add-AZLogBatch $logBuf.ToArray()

        if ($run.Job.State -in @('Completed', 'Failed', 'Stopped') -and $run.Msgs.Count -eq 0 -and $run.Job.Queue.IsEmpty) {
            # (a execucao acabou e a fila de mensagens foi toda mostrada)
            Read-AZRunQueue $run
            $finalLog = @()
            while ($run.Msgs.Count -gt 0) { $m = $run.Msgs.Dequeue(); if ($m.StartsWith("COMPLETE:")) { $run.Failed = ($m.Split(":")[1] -eq 'True') } elseif ($m.StartsWith("REBOOT_REQUIRED:")) { $run.Reboot = ($m.Split(":")[1] -eq 'True') } elseif ($m.StartsWith("LOG:")) { $finalLog += "$prefix$($m.Substring(4))" } }
            # erros que escaparam das tarefas (excecoes nao tratadas no executor)
            foreach ($er in @($run.Job.Ps.Streams.Error | Select-Object -First 5)) { $finalLog += "${prefix}ERRO (execução): $($er.ToString())" }
            if ($finalLog.Count -gt 0) { Add-AZLogBatch $finalLog }
            if ($run.Job.State -eq 'Failed') { $run.Failed = $true }
            if ($run.Reboot) { $script:rebootRequired = $true }
            $run.Done = $true; $run.DoneAt = Get-Date; $run.Sw.Stop(); $run.Percent = 100
            $run.StageText = if ($run.Failed) { "Concluída com falhas" } else { "Concluída" }
            $run.StateText = if ($run.Failed) { "Falhas" } else { "OK" }
            if ($run.Item) { $run.Item.ForeColor = $(if ($run.Failed) { Get-AZSemanticColor 'Bad' } else { Get-AZSemanticColor 'Ok' }) }
            Stop-AZRun $run
            Update-Status "Execução '$($run.Title)' $(if ($run.Failed) { 'concluída com uma ou mais falhas' } else { 'concluída com sucesso' })."
            Play-AZSound $(if ($run.Failed) { "Error" } else { "Success" })

            if (-not (Test-AZRunsActive)) {
                $script:uiBeat.Activity = ""
                $anyFailed = (@($script:runs | Where-Object { $_.Failed }).Count -gt 0) -or $script:interactiveFailed
                Set-AZProgress 100 $(if ($anyFailed) { "Concluído com falhas" } else { "Concluído" }) $anyFailed
                $resetShutdownTimer.Invoke()   # reinicia a contagem de inatividade (15:00)
            }
            if ($script:dismRepairSuggested) {
                $script:dismRepairSuggested = $false
                [System.Windows.Forms.MessageBox]::Show("O Windows não encontrou os arquivos para instalar/alterar um ou mais recursos.`n`nRecomenda-se executar 'Reparar Imagem do Windows (DISM)' e 'Verificar Integridade do Sistema (SFC)'.", "Sugestão de Reparo", "OK", "Information")
            }
            if ($run.Reboot) {
                [System.Windows.Forms.MessageBox]::Show("A execução '$($run.Title)' requer que o computador seja reiniciado para aplicar as alterações.", "Reinicialização Necessária", "OK", "Warning")
            }
        }
    }
    Update-AZRunsUi
})

# --- Eventos dos Controles da Interface ---
# ===================================================================================
# Eventos Gerais e Finais
# ===================================================================================

$form.Add_FormClosing({
    param($s, $e)
    if ((Test-AZRunsActive) -and -not (Confirm-Action "Há execuções em andamento. Fechar agora interrompe todas.`n`nFechar mesmo assim?" "Fechar")) { $e.Cancel = $true; return }
    # Lembra o tamanho da janela (o normal, mesmo se fechar maximizada)
    try {
        $b = if ($form.WindowState -eq 'Normal') { $form.Size } else { $form.RestoreBounds.Size }
        $script:settings.WindowW = [int]$b.Width; $script:settings.WindowH = [int]$b.Height
        $script:settings.WindowMax = ($form.WindowState -eq 'Maximized')
        [void](Save-AZSettings)
    } catch {}
    # Encerra tarefas de fundo pendentes (runspaces)
    try { $script:asyncTimer.Stop(); foreach ($j in @($script:asyncJobs)) { try { [void]$j.Ps.BeginStop($null, $null) } catch {} } } catch {}
    # --- CORREcaO CRiTICA: MATAR O TIMER ---
    if ($script:shutdownTimer) {
        $script:shutdownTimer.Stop()
        $script:shutdownTimer.Dispose()
        $script:shutdownTimer = $null
    }
    # ---------------------------------------

    # Limpeza de recursos: timers, jobs pendentes e o arquivo de log
    foreach ($t in @($script:progressTimer, $script:initialScanTimer)) { if ($t) { try { $t.Stop(); $t.Dispose() } catch {} } }
    Stop-AZAllRuns
    try { $script:uiBeatTimer.Stop(); $script:uiBeat.Quit = $true; if ($script:uiWatchdog) { $script:uiWatchdog.Dispose() } } catch {}
    if ($script:logWriter) { try { $script:logWriter.Flush(); $script:logWriter.Dispose() } catch {}; $script:logWriter = $null }
})

# Logica dos checkboxes da arvore de aplicativos (Pai marca Filho)
$appsTreeView.Add_AfterCheck({
    param($sender, $e)
    if ($script:isUpdatingChecks) { return }
    try {
        $script:isUpdatingChecks = $true
        $node = $e.Node
        
        # Sincroniza Filhos (Baixo)
        $node.Nodes | ForEach-Object { $_.Checked = $node.Checked }

        # Sincroniza Pai (Cima)
        $p = $node.Parent
        while ($p -ne $null) {
            $allChecked = $true
            foreach($child in $p.Nodes) { if (-not $child.Checked) { $allChecked = $false; break } }
            $p.Checked = $allChecked
            # Dica visual: Se nao estiver tudo marcado, muda a cor do texto do Pai para Salmon
            if (-not $allChecked -and ($p.Nodes | Where-Object { $_.Checked })) { $p.ForeColor = (Get-AZSemanticColor 'Bad') }
            else { $p.ForeColor = $script:themeColors.Foreground }
            $p = $p.Parent
        }
    }
    finally { $script:isUpdatingChecks = $false }
})

# Eventos dos Botoes Principais
$closeButtonMain.Add_Click({ $form.Close() })
$clearLogButton.Add_Click({ $statusBox.Clear() })
$runAllButton.Add_Click({ Start-Execution -AllTabs })
$runCurrentTabButton.Add_Click({ Start-Execution })

# --- EVENTOS DA ABA DE LIMPEZA ---

# 1. Definicao da acao de calcular tamanho (para evitar repetir codigo)
$calculateTotalSizeAction = {
    $totalBytes = 0
    function Get-CheckedSizeRecursive($nodes) {
        $sum = 0
        foreach ($node in $nodes) {
            if ($node.Checked -and ($node.Tag -is [System.Collections.IDictionary])) {
                if ($node.Tag.ContainsKey('Size')) {
                    try { $sum += [long]$node.Tag.Size } catch {}
                }
            }
            if ($node.Nodes.Count -gt 0) {
                $sum += Get-CheckedSizeRecursive -nodes $node.Nodes
            }
        }
        return $sum
    }
    $totalBytes = Get-CheckedSizeRecursive -nodes $filesPanel.Control.Nodes
    
    $formatted = ""
    if ($totalBytes -ge 1GB) { $formatted = "{0:N2} GB" -f ($totalBytes / 1GB) }
    elseif ($totalBytes -ge 1MB) { $formatted = "{0:N2} MB" -f ($totalBytes / 1MB) }
    elseif ($totalBytes -ge 1KB) { $formatted = "{0:N2} KB" -f ($totalBytes / 1KB) }
    else { $formatted = "$totalBytes B" }

    $filesPanel.SummaryLabel.Text = "Total a ser limpo: $formatted"
}

# Associacoes da Aba de Arquivos
$filesPanel.Control.Add_AfterCheck({
    param($sender, $e)
    if ($script:isUpdatingChecks) { return }
    try {
        $script:isUpdatingChecks = $true
        $node = $e.Node
        
        # Baixo
        $node.Nodes | ForEach-Object { $_.Checked = $node.Checked }

        # Cima
        $p = $node.Parent
        while ($p -ne $null) {
            $allChecked = $true
            foreach($child in $p.Nodes) { if (-not $child.Checked) { $allChecked = $false; break } }
            $p.Checked = $allChecked
            # Visual parcial por cor
            if (-not $allChecked -and ($p.Nodes | Where-Object { $_.Checked })) { $p.ForeColor = (Get-AZSemanticColor 'Bad') }
            else { $p.ForeColor = $script:themeColors.Foreground }
            $p = $p.Parent
        }
    }
    finally { 
        $script:isUpdatingChecks = $false 
        & $calculateTotalSizeAction 
    }
})
$filesPanel.AnalyzeButton.Add_Click({ Analyze-CleanableFiles; & $calculateTotalSizeAction })
$filesPanel.SimpleCleanButton.Add_Click({ Select-SafeItemsOnly -TreeView $filesPanel.Control; Update-Status "Filtro: Limpeza Segura."; & $calculateTotalSizeAction })
$filesPanel.DeepCleanButton.Add_Click({ Set-CheckedStateOnControl -Control $filesPanel.Control -State $true; Update-Status "Filtro: Selecionar Tudo."; & $calculateTotalSizeAction })
$filesPanel.CleanNowButton.Add_Click({ Clean-SelectedFiles; & $calculateTotalSizeAction })

$filesPanel.SortBox.Add_SelectedIndexChanged({
    if ($filesPanel.Control.Nodes.Count -gt 0) { Update-Status "Dica: Clique em 'Analisar' para reordenar a lista." }
})

# Associacoes da Aba de Registro
$analyzeRegButton.Add_Click({ Analyze-RegistryIssues })
$backupRegButton.Add_Click({ Backup-SelectedRegistryIssues })
$cleanRegButton.Add_Click({ Clean-SelectedRegistryIssues })
$regCleanerListView.Add_ItemChecked({ $regCleanerSummaryLabel.Text = "Total de itens selecionados: $($this.CheckedItems.Count)" })

# Associacoes da Aba de Softwares
$scanChocoButton.Add_Click({ Scan-OutdatedChocoAppsAsync -OnDone { Populate-AppsTreeView } })
$updateChocoButton.Add_Click({ Update-SelectedChocoApps })
$updateAllChocoButton.Add_Click({
    if (-not (Confirm-Action "Atualizar TODOS os aplicativos gerenciados pelo Chocolatey (choco upgrade all)?")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    $tasks.Add(@{ Name = "Atualizar Todos os Apps (Chocolatey)"; Definition = { Update-AllChocoApps } }) | Out-Null
    Start-Execution -CustomTasks $tasks -Title $Name
})
$chocoUpdatesListView.Add_ItemChecked({ $updateChocoButton.Enabled = ($this.CheckedItems.Count -gt 0) })
$scanRegButton.Add_Click({ Scan-RegistryApps })
$uninstallRegButton.Add_Click({ Uninstall-SelectedApps })
$regUpdatesListView.Add_ItemChecked({ $uninstallRegButton.Enabled = ($this.CheckedItems.Count -gt 0) })
$regUpdatesListView.Add_SelectedIndexChanged({ $searchForUpdateButton.Enabled = ($this.SelectedItems.Count -gt 0) })
$searchForUpdateButton.Add_Click({
    if ($regUpdatesListView.SelectedItems.Count -gt 0) {
        $appName = $regUpdatesListView.SelectedItems[0].SubItems[2].Text
        $encoded = [System.Web.HttpUtility]::UrlEncode("$appName download latest version")
        Start-Process "https://www.google.com/search?q=$encoded"
    }
})
$regSearchBox.Add_TextChanged({
    $txt = $this.Text
    if ($script:cachedInstalledApps) {
        $regUpdatesListView.BeginUpdate(); $regUpdatesListView.Items.Clear()
        $script:cachedInstalledApps.Values | Where-Object { $_.Name -like "*$txt*" } | Sort-Object Name | ForEach-Object {
            $itm = New-Object System.Windows.Forms.ListViewItem($_.Origin)
            $itm.SubItems.AddRange(@("0", $_.Name, "$($_.Version)", "$($_.Publisher)")); $itm.Tag = $_.UninstallString
            $regUpdatesListView.Items.Add($itm) | Out-Null
        }
        $regUpdatesListView.EndUpdate()
    }
})

# Associacoes Bloatware e Features
$bloatwarePanel.AnalyzeButton.Add_Click({ Analyze-Bloatware })
$bloatwarePanel.CleanButton.Add_Click({ Apply-BloatwareActions })
$featuresSearchBox.Add_TextChanged({
    $txt = $this.Text
    if ($script:cachedWindowsFeatures) {
        $windowsFeaturesListView.BeginUpdate(); $windowsFeaturesListView.Items.Clear()
        $script:cachedWindowsFeatures | Where-Object { $_.FeatureName -like "*$txt*" -or (Get-AZFeatureInfo $_.FeatureName) -like "*$txt*" } | ForEach-Object {
            $windowsFeaturesListView.Items.Add((New-AZFeatureItem $_)) | Out-Null
        }
        $windowsFeaturesListView.EndUpdate()
    }
})

# Troca de Abas (Auto-analise)
# Troca de Abas (Carregamento sob Demanda / Lazy Loading)
$script:manualHintShown = @{}
$tabControl.Add_SelectedIndexChanged({
    $currentTabName = $tabControl.SelectedTab.Text
    $script:uiBeat.Activity = "aba: $currentTabName"
    
    # Controle dos botoes de execucao (Run Current)
    $runnableTabs = @("Sistema e Manutenção", "Recursos do Windows (Beta)", "Personalização", "Softwares", "Otimização e Bloatware", "Endpoint Security")
    $runCurrentTabButton.Enabled = $currentTabName -in $runnableTabs

    # --- LÓGICA 1: Aba de Limpeza (Arquivos e Registro) ---
    # Os carregamentos abaixo usam try/finally: uma falha nao deixa mais o cursor preso em "aguarde"
    # e a aba pode ser analisada novamente (a flag so e marcada quando termina sem erro).
    if ($currentTabName -in @("Limpeza de Arquivos e Registros","Otimização e Bloatware") -and -not $script:settings.AutoAnalyze -and -not $script:manualHintShown[$currentTabName]) {
        # Analises pesadas so rodam quando o usuario pede (botao Analisar) ou com "Analisar abas automaticamente" ligado no Configurador
        $script:manualHintShown[$currentTabName] = $true
        Update-Status "Aba pronta. Clique em 'Analisar' para escanear (a análise automática pode ser ligada em Configurações)."
    }
    if ($currentTabName -eq "Limpeza de Arquivos e Registros" -and $script:settings.AutoAnalyze -and (-not $script:cleanupTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            Update-Status "Carregando análise de limpeza (Arquivos e Registro)..."
            [System.Windows.Forms.Application]::DoEvents()
            Analyze-CleanableFiles   # Item 3 (Analise de Arquivos)
            Analyze-RegistryIssues   # Item 4 (Analise de Registro)
            $script:cleanupTabHasBeenAnalyzed = $true
        } catch { Update-Status "ERRO ao carregar a aba de limpeza: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }

    # --- LÓGICA 2: Aba de Softwares (Lista de Apps Instalados) ---
    elseif ($currentTabName -eq "Softwares" -and (-not $script:softwaresTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            # Tudo em segundo plano: a aba abre na hora e as listas vao aparecendo (antes: janela travada)
            $script:softwaresTabHasBeenAnalyzed = $true
            Update-Status "Carregando softwares e atualizações em segundo plano..."
            Initialize-AZSoftwareData
        } catch { Update-Status "ERRO ao carregar a aba de softwares: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }
	
    # --- LÓGICA 3: Aba de Otimizacao (Bloatware) ---
    elseif ($currentTabName -eq "Otimização e Bloatware" -and $script:settings.AutoAnalyze -and (-not $script:debloatTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            Update-Status "Verificando aplicativos nativos (Bloatware)..."
            [System.Windows.Forms.Application]::DoEvents()
            Analyze-Bloatware         # Item 2 (Bloatware)
            $script:debloatTabHasBeenAnalyzed = $true
        } catch { Update-Status "ERRO ao carregar a aba de bloatware: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }
})

# =============================================================================
# LOGICA DO TIMER DE INATIVIDADE
# =============================================================================

# 1. CRIA O OBJETO TIMER (Crucial: Deve acontecer antes de definir propriedades)
$script:shutdownTimer = New-Object System.Windows.Forms.Timer
$script:shutdownTimer.Interval = 1000 

# 2. Define o alvo inicial
$script:shutdownTargetTime = (Get-Date).AddMinutes(15)

# 3. Define a acao do Timer (BLOCO CORRIGIDO)
$script:shutdownTimer.Add_Tick({
    # 1. SEGURANcA TOTAL: Se o tempo alvo for nulo, recomeca a contagem e nao faz nada.
    if (-not $script:shutdownTargetTime) { 
        $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
        return 
    }
    
    # 2. Se o Form nao estiver visivel (ainda carregando), nao faz nada.
    if (-not $form.Visible) { return }
	
    # Se estiver rodando tarefa (Job), reseta o relógio
    if (Test-AZRunsActive) {
        $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
        return
    }

    $timeDifference = $script:shutdownTargetTime - (Get-Date)
    
    if ($timeDifference.TotalSeconds -le 0) {
        $script:shutdownTimer.Stop()
        Update-Status "Temporizador de inatividade atingido. Fechando..."
        $form.Close()
    } else {
        # Atualiza Label (Lógica existente mantida)
        try {
            $lblArr = $form.Controls.Find('shutdownLabel', $true)
            if ($lblArr -and $lblArr.Count -gt 0) {
                $lbl = $lblArr[0]
                $lbl.Text = "{0:mm\:ss}" -f $timeDifference
                if ($timeDifference.TotalSeconds -le 60) { $lbl.ForeColor = (Get-AZSemanticColor 'Bad') } 
                else { $lbl.ForeColor = $script:themeColors.Foreground }
            }
        } catch {}
    }
})
# 4. Funcao de Reset
$resetShutdownTimer = {
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
    try {
        $lblArr = $form.Controls.Find('shutdownLabel', $true)
        if ($lblArr -and $lblArr.Count -gt 0) { $lblArr[0].ForeColor = $script:themeColors.Foreground }
    } catch {}
}

# 5. Associa eventos de movimento para resetar o timer
$form.Add_MouseMove($resetShutdownTimer)
$form.Add_KeyDown($resetShutdownTimer)
$mainAreaPanel.Add_MouseMove($resetShutdownTimer)
$tabControl.Add_MouseMove($resetShutdownTimer)

# ===================================================================================
# JANELA DO CONFIGURADOR
# ===================================================================================
function Test-AZImageFile([string]$Path) {
    $ext = [System.IO.Path]::GetExtension($Path).ToLower()
    if ($ext -notin @('.png', '.jpg', '.jpeg', '.bmp', '.gif', '.ico')) { throw "Formato não suportado ($ext). Use PNG, JPG, BMP, GIF ou ICO." }
    if ((Get-Item -LiteralPath $Path).Length -gt 5MB) { throw "Arquivo muito grande (máximo 5 MB)." }
    if ($ext -eq '.ico') { $t = New-Object System.Drawing.Icon($Path); $t.Dispose() }
    else { $img = [System.Drawing.Image]::FromFile($Path); $img.Dispose() }
}

function Update-AZCfgSwatches {
    foreach ($key in @($script:cfgUi.Swatches.Keys)) {
        $btn = $script:cfgUi.Swatches[$key]
        $c = [System.Drawing.ColorTranslator]::FromHtml($script:cfgWork[$key])
        $btn.BackColor = $c
        $btn.ForeColor = Get-ContrastTextColor $c
        $btn.Text = $script:cfgWork[$key].ToUpper()
    }
}

function Get-AZCfgSoundSpec([string]$Evt) {
    $row = $script:cfgUi.Sounds[$Evt]
    $sel = "$($row.Combo.SelectedItem)"
    if ($sel -eq "Nenhum" -or -not $sel) { return "None" }
    if ($sel -eq "Arquivo .wav") { if ($row.Path.Text) { return "File:$($row.Path.Text)" } else { return "None" } }
    return "System:$sel"
}

function Load-AZCfgUi {
    # Preenche os controles do configurador a partir do conjunto de trabalho
    $w = $script:cfgWork; $ui = $script:cfgUi
    $ui.Loading = $true
    $ui.ThemeCombo.SelectedItem = $(if ($script:themePresets.Contains($w.Theme)) { $w.Theme } else { "Personalizado" })
    Update-AZCfgSwatches
    $ui.LogoText.Text = "$($w.LogoPath)"
    $ui.FaviconText.Text = "$($w.FaviconPath)"
    $ui.StartupCheck.Checked = [bool]$w.StartWithWindows
    $ui.SoundsCheck.Checked = [bool]$w.SoundsEnabled
    $ui.AutoCheck.Checked = [bool]$w.AutoAnalyze
    $ui.TopCheck.Checked = [bool]$w.AlwaysOnTop
    $ui.GitRead.Text = "$($w.SharedBaseUrl)"; $ui.GitRemote.Text = "$($w.GitRemoteUrl)"; $ui.GitBranch.Text = "$($w.GitBranch)"
    $ui.RepoPath.Text = "$($w.RepoPath)"; $ui.GitKey.Text = "$($w.GitSshKeyPath)"; $ui.GitName.Text = "$($w.GitAuthorName)"; $ui.GitMail.Text = "$($w.GitAuthorEmail)"
    $ui.GitResult.Text = ""
    $ui.LayoutCombo.SelectedItem = $(if ($script:layoutModels.Contains("$($w.Layout)")) { "$($w.Layout)" } else { "Clássico" })
    foreach ($evt in @('Open', 'Start', 'Success', 'Error')) {
        $row = $ui.Sounds[$evt]; $spec = "$($w["Sound$evt"])"
        if ($spec.StartsWith("System:")) { $row.Combo.SelectedItem = $spec.Substring(7); $row.Path.Text = "" }
        elseif ($spec.StartsWith("File:")) { $row.Combo.SelectedItem = "Arquivo .wav"; $row.Path.Text = $spec.Substring(5) }
        else { $row.Combo.SelectedItem = "Nenhum"; $row.Path.Text = "" }
    }
    $ui.Loading = $false
}

function Save-AZCfgUi {
    $w = $script:cfgWork; $ui = $script:cfgUi
    try {
        # Imagens: copia para a pasta de configuracoes (somente ao salvar)
        foreach ($pair in @(@('LogoPath', 'logo'), @('FaviconPath', 'favicon'))) {
            $key = $pair[0]; $kind = $pair[1]; $p = "$($w[$key])"
            if ($p) {
                if (-not $p.StartsWith($script:settingsDir, [System.StringComparison]::OrdinalIgnoreCase)) { $w[$key] = Import-AZImage $p $kind }
            } else {
                Get-ChildItem -LiteralPath $script:settingsDir -Filter "$kind.*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            }
        }
        # Sons
        $w.SoundsEnabled = $ui.SoundsCheck.Checked
        $w.AutoAnalyze = $ui.AutoCheck.Checked
        $w.AlwaysOnTop = $ui.TopCheck.Checked
        # Repositorio Git / compartilhamento (valida antes de salvar)
        $gRead = $ui.GitRead.Text.Trim(); if ($gRead -and $gRead -notmatch '^https://\S+$') { throw "O endereco de leitura deve comecar com https:// (ou ficar vazio para usar o padrao)." }
        $gRemote = $ui.GitRemote.Text.Trim(); if ($gRemote -and $gRemote -notmatch '^(git@[\w.\-]+:[\w.\-/]+|ssh://git@[\w.\-]+(:\d+)?/[\w.\-/]+|https://[\w.\-]+/[\w.\-/]+)$') { throw "Endereço do repositório remoto inválido. Exemplo: git@github.com:usuário/repo.git" }
        $gBranch = $ui.GitBranch.Text.Trim(); if (-not $gBranch) { $gBranch = 'main' }; if ($gBranch -notmatch '^[\w./\-]{1,60}$') { throw "Nome de branch inválido." }
        $gRepo = $ui.RepoPath.Text.Trim(); if ($gRepo -and -not (Test-Path -LiteralPath $gRepo -PathType Container)) { throw "A pasta local do repositório não existe: $gRepo" }
        $gKey = $ui.GitKey.Text.Trim(); if ($gKey -and -not (Test-Path -LiteralPath $gKey -PathType Leaf)) { throw "O arquivo da chave SSH não existe: $gKey" }
        $gMail = $ui.GitMail.Text.Trim(); if ($gMail -and $gMail -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { throw "E-mail do autor inválido." }
        $w.SharedBaseUrl = $gRead.TrimEnd('/'); $w.GitRemoteUrl = $gRemote; $w.GitBranch = $gBranch; $w.RepoPath = $gRepo
        $w.GitSshKeyPath = $gKey; $w.GitAuthorName = (($ui.GitName.Text -replace '[\x00-\x1F]', '').Trim()); $w.GitAuthorEmail = $gMail
        foreach ($evt in @('Open', 'Start', 'Success', 'Error')) { $w["Sound$evt"] = Get-AZCfgSoundSpec $evt }
        # Iniciar com o Windows
        $want = $ui.StartupCheck.Checked
        if ($want -ne (Test-AZStartupEnabled)) { Set-AZStartup $want }
        $w.StartWithWindows = $want

        foreach ($k in @($w.Keys)) { $script:settings[$k] = $w[$k] }
        if (-not (Save-AZSettings)) { return }

        Apply-AZTheme
        Apply-AZLayout
        Set-AZTopMost ([bool]$w.AlwaysOnTop) $false
        Set-AZLogo
        Set-AZFavicon
        Apply-DarkTheme -Control $ui.Dialog
        Update-AZCfgSwatches
        Update-Status "Configurações salvas e aplicadas (tema: $($w.Theme); iniciar com o Windows: $(if ($want) { 'sim' } else { 'nao' }); sons: $(if ($w.SoundsEnabled) { 'ativados' } else { 'desativados' }))."
        [System.Windows.Forms.MessageBox]::Show($ui.Dialog, "Configurações salvas e aplicadas.", "Configurações", "OK", "Information") | Out-Null
    } catch {
        [System.Windows.Forms.MessageBox]::Show($ui.Dialog, "Não foi possível salvar: $($_.Exception.Message)", "Erro", "OK", "Error") | Out-Null
    }
}

function Show-AZConfigurator {
    $ui = @{ Swatches = @{}; Sounds = @{}; Loading = $false }
    $script:cfgUi = $ui
    $script:cfgWork = @{}
    foreach ($k in $script:settings.Keys) { $script:cfgWork[$k] = $script:settings[$k] }
    $script:cfgWork.StartWithWindows = Test-AZStartupEnabled

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Configurações do AZTools"
    $dlg.Size = New-Object System.Drawing.Size(640, 720)
    $dlg.StartPosition = "CenterParent"
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false
    $dlg.TopMost = $true
    $ui.Dialog = $dlg

    $bottom = New-Object System.Windows.Forms.Panel; $bottom.Height = 46; $bottom.Dock = "Bottom"
    $scroll = New-Object System.Windows.Forms.Panel; $scroll.Dock = "Fill"; $scroll.AutoScroll = $true
    $dlg.Controls.AddRange(@($scroll, $bottom))

    function New-CfgLabel($text, $x, $y, $w = 150) { $l = New-Object System.Windows.Forms.Label; $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, 22); $l.TextAlign = "MiddleLeft"; return $l }
    function New-CfgButton($text, $x, $y, $w = 90) { $b = New-Object System.Windows.Forms.Button; $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y); $b.Size = New-Object System.Drawing.Size($w, 26); return $b }

    # ---------------- Grupo: Tema e Cores ----------------
    $gTheme = New-Object System.Windows.Forms.GroupBox; $gTheme.Text = "Tema e Cores"; $gTheme.Location = New-Object System.Drawing.Point(10, 8); $gTheme.Size = New-Object System.Drawing.Size(590, 220)
    $gTheme.Controls.Add((New-CfgLabel "Tema:" 15 25 60))
    $ui.ThemeCombo = New-Object System.Windows.Forms.ComboBox; $ui.ThemeCombo.DropDownStyle = "DropDownList"; $ui.ThemeCombo.Location = New-Object System.Drawing.Point(80, 25); $ui.ThemeCombo.Width = 220
    foreach ($n in $script:themePresets.Keys) { [void]$ui.ThemeCombo.Items.Add($n) }
    [void]$ui.ThemeCombo.Items.Add("Personalizado")
    $ui.ThemeCombo.Add_SelectedIndexChanged({
        if ($script:cfgUi.Loading) { return }
        $name = "$($script:cfgUi.ThemeCombo.SelectedItem)"
        $script:cfgWork.Theme = $name
        if ($script:themePresets.Contains($name)) {
            foreach ($key in $script:themePresets[$name].Keys) { $script:cfgWork[$key] = $script:themePresets[$name][$key] }
            Update-AZCfgSwatches
        }
    })
    $gTheme.Controls.Add($ui.ThemeCombo)

    $colorRows = @(
        @('FormBackground', 'Fundo da janela'), @('ControlBackground', 'Fundo dos controles'),
        @('ControlBorder', 'Borda dos controles'), @('Foreground', 'Cor do texto'), @('Accent', 'Cor de destaque (botões)')
    )
    $y = 60
    foreach ($row in $colorRows) {
        $gTheme.Controls.Add((New-CfgLabel $row[1] 15 $y 180))
        $sw = New-CfgButton "" 200 $y 100; $sw.Tag = $row[0]; $sw.FlatStyle = "Flat"
        $sw.Add_Click({
            $key = $this.Tag
            $cd = New-Object System.Windows.Forms.ColorDialog; $cd.FullOpen = $true
            $cd.Color = [System.Drawing.ColorTranslator]::FromHtml($script:cfgWork[$key])
            if ($cd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
                $script:cfgWork[$key] = ('#{0:X2}{1:X2}{2:X2}' -f $cd.Color.R, $cd.Color.G, $cd.Color.B)
                $script:cfgWork.Theme = "Personalizado"
                $script:cfgUi.Loading = $true; $script:cfgUi.ThemeCombo.SelectedItem = "Personalizado"; $script:cfgUi.Loading = $false
                Update-AZCfgSwatches
            }
        })
        $ui.Swatches[$row[0]] = $sw
        $gTheme.Controls.Add($sw)
        $y += 30
    }
    $scroll.Controls.Add($gTheme)

    # ---------------- Grupo: Identidade Visual ----------------
    $gId = New-Object System.Windows.Forms.GroupBox; $gId.Text = "Identidade Visual (Logo e Favicon)"; $gId.Location = New-Object System.Drawing.Point(10, 236); $gId.Size = New-Object System.Drawing.Size(590, 120)
    $imgFilter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
    $gId.Controls.Add((New-CfgLabel "Logo (barra de título):" 15 28 140))
    $ui.LogoText = New-Object System.Windows.Forms.TextBox; $ui.LogoText.ReadOnly = $true; $ui.LogoText.Location = New-Object System.Drawing.Point(160, 28); $ui.LogoText.Width = 220
    $btnLogo = New-CfgButton "Procurar..." 388 26 90; $btnLogoDef = New-CfgButton "Padrão" 484 26 90
    $gId.Controls.Add((New-CfgLabel "Favicon (ícone da janela):" 15 68 145))
    $ui.FaviconText = New-Object System.Windows.Forms.TextBox; $ui.FaviconText.ReadOnly = $true; $ui.FaviconText.Location = New-Object System.Drawing.Point(160, 68); $ui.FaviconText.Width = 220
    $btnFav = New-CfgButton "Procurar..." 388 66 90; $btnFavDef = New-CfgButton "Padrão" 484 66 90
    $btnLogo.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Test-AZImageFile $ofd.FileName; $script:cfgWork.LogoPath = $ofd.FileName; $script:cfgUi.LogoText.Text = $ofd.FileName }
            catch { [System.Windows.Forms.MessageBox]::Show($script:cfgUi.Dialog, $_.Exception.Message, "Imagem inválida", "OK", "Warning") | Out-Null }
        }
    })
    $btnFav.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Test-AZImageFile $ofd.FileName; $script:cfgWork.FaviconPath = $ofd.FileName; $script:cfgUi.FaviconText.Text = $ofd.FileName }
            catch { [System.Windows.Forms.MessageBox]::Show($script:cfgUi.Dialog, $_.Exception.Message, "Imagem inválida", "OK", "Warning") | Out-Null }
        }
    })
    $btnLogoDef.Add_Click({ $script:cfgWork.LogoPath = ""; $script:cfgUi.LogoText.Text = "" })
    $btnFavDef.Add_Click({ $script:cfgWork.FaviconPath = ""; $script:cfgUi.FaviconText.Text = "" })
    $gId.Controls.AddRange(@($ui.LogoText, $btnLogo, $btnLogoDef, $ui.FaviconText, $btnFav, $btnFavDef))
    $scroll.Controls.Add($gId)

    # ---------------- Grupo: Inicializacao ----------------
    $gStart = New-Object System.Windows.Forms.GroupBox; $gStart.Text = "Inicialização"; $gStart.Location = New-Object System.Drawing.Point(10, 364); $gStart.Size = New-Object System.Drawing.Size(590, 82)
    $ui.StartupCheck = New-Object System.Windows.Forms.CheckBox; $ui.StartupCheck.Text = "Iniciar o AZTools junto com o Windows (como administrador)"; $ui.StartupCheck.Location = New-Object System.Drawing.Point(15, 24); $ui.StartupCheck.Width = 345
    $ui.StartupCheck.Text = "Iniciar com o Windows (administrador)"
    $ui.AutoCheck = New-Object System.Windows.Forms.CheckBox; $ui.AutoCheck.Text = "Analisar abas pesadas automaticamente"; $ui.AutoCheck.Location = New-Object System.Drawing.Point(365, 24); $ui.AutoCheck.Width = 215
    $lblStartInfo = New-CfgLabel "Cria uma tarefa agendada que abre o AZTools 30s após o login, baixando a versão mais recente (com verificação SHA256) ou usando a copia local se estiver offline." 15 46 565
    $lblStartInfo.Height = 30; $lblStartInfo.TextAlign = "TopLeft"
    $gStart.Controls.AddRange(@($ui.StartupCheck, $ui.AutoCheck, $lblStartInfo))
    $scroll.Controls.Add($gStart)

    # ---------------- Grupo: Sons ----------------
    $gSnd = New-Object System.Windows.Forms.GroupBox; $gSnd.Text = "Sons de Execução"; $gSnd.Location = New-Object System.Drawing.Point(10, 454); $gSnd.Size = New-Object System.Drawing.Size(590, 190)
    $ui.SoundsCheck = New-Object System.Windows.Forms.CheckBox; $ui.SoundsCheck.Text = "Ativar sons"; $ui.SoundsCheck.Location = New-Object System.Drawing.Point(15, 22); $ui.SoundsCheck.Width = 200
    $gSnd.Controls.Add($ui.SoundsCheck)
    $sndRows = @(@('Open', 'Ao abrir o AZTools'), @('Start', 'Ao iniciar execução'), @('Success', 'Concluído com sucesso'), @('Error', 'Concluído com falha'))
    $y = 52
    foreach ($sr in $sndRows) {
        $evt = $sr[0]
        $gSnd.Controls.Add((New-CfgLabel $sr[1] 15 $y 150))
        $cb = New-Object System.Windows.Forms.ComboBox; $cb.DropDownStyle = "DropDownList"; $cb.Location = New-Object System.Drawing.Point(170, $y); $cb.Width = 110
        foreach ($i in @("Nenhum", "Asterisk", "Beep", "Exclamation", "Hand", "Question", "Arquivo .wav")) { [void]$cb.Items.Add($i) }
        $tb = New-Object System.Windows.Forms.TextBox; $tb.ReadOnly = $true; $tb.Location = New-Object System.Drawing.Point(288, $y); $tb.Width = 140
        $bb = New-CfgButton "..." 434 ($y - 2) 36; $bb.Tag = $evt
        $bt = New-CfgButton "Testar" 476 ($y - 2) 98; $bt.Tag = $evt
        $bb.Add_Click({
            $e = $this.Tag
            $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Som WAV|*.wav"
            if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
                $script:cfgUi.Sounds[$e].Path.Text = $ofd.FileName
                $script:cfgUi.Sounds[$e].Combo.SelectedItem = "Arquivo .wav"
            }
        })
        $bt.Add_Click({ $e = $this.Tag; Play-AZSound -EventName $e -SpecOverride (Get-AZCfgSoundSpec $e) -Force })
        $ui.Sounds[$evt] = @{ Combo = $cb; Path = $tb }
        $gSnd.Controls.AddRange(@($cb, $tb, $bb, $bt))
        $y += 32
    }
    $scroll.Controls.Add($gSnd)

    # ---------------- Grupo: Layout ----------------
    $gLay = New-Object System.Windows.Forms.GroupBox; $gLay.Text = "Layout da Janela"; $gLay.Location = New-Object System.Drawing.Point(10, 652); $gLay.Size = New-Object System.Drawing.Size(590, 100)
    $gLay.Controls.Add((New-CfgLabel "Modelo:" 15 25 60))
    $ui.LayoutCombo = New-Object System.Windows.Forms.ComboBox; $ui.LayoutCombo.DropDownStyle = "DropDownList"; $ui.LayoutCombo.Location = New-Object System.Drawing.Point(80, 25); $ui.LayoutCombo.Width = 220
    foreach ($n in $script:layoutModels.Keys) { [void]$ui.LayoutCombo.Items.Add($n) }
    $ui.LayoutDesc = New-CfgLabel "" 15 55 560
    $ui.LayoutDesc.Height = 36; $ui.LayoutDesc.TextAlign = "TopLeft"
    $ui.LayoutCombo.Add_SelectedIndexChanged({
        $sel = "$($script:cfgUi.LayoutCombo.SelectedItem)"
        if ($sel) { $script:cfgUi.LayoutDesc.Text = $script:layoutModels[$sel]; $script:cfgWork.Layout = $sel }
    })
    $ui.TopCheck = New-Object System.Windows.Forms.CheckBox; $ui.TopCheck.Text = "Manter a janela sempre na frente"; $ui.TopCheck.Location = New-Object System.Drawing.Point(320, 25); $ui.TopCheck.Width = 260
    $gLay.Controls.AddRange(@($ui.LayoutCombo, $ui.LayoutDesc, $ui.TopCheck))
    $scroll.Controls.Add($gLay)

    # ---------------- Grupo: Repositorio Git (configuracao compartilhada) ----------------
    function New-CfgText($x, $y, $w) { $t = New-Object System.Windows.Forms.TextBox; $t.Location = New-Object System.Drawing.Point($x, $y); $t.Width = $w; return $t }
    $gGit = New-Object System.Windows.Forms.GroupBox; $gGit.Text = "Repositório Git (configuração compartilhada)"; $gGit.Location = New-Object System.Drawing.Point(10, 762); $gGit.Size = New-Object System.Drawing.Size(590, 345)
    $gGit.Controls.Add((New-CfgLabel "Leitura (https):" 15 25 130));          $ui.GitRead   = New-CfgText 150 25 420
    $gGit.Controls.Add((New-CfgLabel "Repositório remoto:" 15 55 130));       $ui.GitRemote = New-CfgText 150 55 420
    $gGit.Controls.Add((New-CfgLabel "Branch:" 15 85 130));                   $ui.GitBranch = New-CfgText 150 85 120
    $gGit.Controls.Add((New-CfgLabel "Pasta local do repo:" 15 115 130));     $ui.RepoPath  = New-CfgText 150 115 330
    $gGit.Controls.Add((New-CfgLabel "Chave SSH (arquivo):" 15 145 130));     $ui.GitKey    = New-CfgText 150 145 330
    $gGit.Controls.Add((New-CfgLabel "Autor (nome / e-mail):" 15 175 130));   $ui.GitName   = New-CfgText 150 175 200; $ui.GitMail = New-CfgText 360 175 210
    $btnRepoBrowse = New-CfgButton "Procurar..." 490 113 80; $btnKeyBrowse = New-CfgButton "Procurar..." 490 143 80
    $btnKeyImport = New-CfgButton "Importar chave..." 15 205 160; $btnKeyGen = New-CfgButton "Gerar nova chave" 183 205 160; $btnKeyPub = New-CfgButton "Copiar chave pública" 351 205 160
    $btnGitTest = New-CfgButton "Testar conexão com o git" 15 245 190
    $ui.GitResult = New-CfgLabel "" 215 245 360
    $ui.GitInfo = New-CfgLabel "Leitura: de onde todos baixam a configuração (vazio = padrão). Remoto/chave/branch/autor: usados ao PUBLICAR (admin). 'Importar' copia a sua chave privada para uma pasta protegida do AZTools (só o seu usuário lê); 'Gerar' cria uma chave nova (sem senha) e 'Copiar chave pública' leva a parte pública para você cadastrar no GitHub (Deploy keys, com permissão de escrita). A chave fica fora do código e nunca é enviada ao repositório." 15 280 560
    $ui.GitInfo.Height = 60; $ui.GitInfo.TextAlign = "TopLeft"
    $btnRepoBrowse.Add_Click({
        $fb = New-Object System.Windows.Forms.FolderBrowserDialog; $fb.Description = "Pasta local do repositório (a que contem .git)"
        if ($fb.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) { $script:cfgUi.RepoPath.Text = $fb.SelectedPath }
    })
    $btnKeyBrowse.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Title = "Arquivo da chave SSH privada"; $ofd.InitialDirectory = Join-Path $env:USERPROFILE ".ssh"; $ofd.Filter = "Todos os arquivos (*.*)|*.*"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) { $script:cfgUi.GitKey.Text = $ofd.FileName }
    })
    $btnKeyImport.Add_Click({
        $u = $script:cfgUi
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Title = "Escolha a chave SSH PRIVADA para importar (não o .pub)"; $ofd.InitialDirectory = Join-Path $env:USERPROFILE ".ssh"; $ofd.Filter = "Todos os arquivos (*.*)|*.*"
        if ($ofd.ShowDialog($u.Dialog) -ne [System.Windows.Forms.DialogResult]::OK) { return }
        try {
            $dest = Import-AZSshKey $ofd.FileName
            $u.GitKey.Text = $dest
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave importada para a pasta protegida do AZTools. Clique em 'Salvar e Aplicar' e depois em 'Testar conexão'."
            Update-Status "Chave SSH importada para $dest."
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnKeyGen.Add_Click({
        $u = $script:cfgUi
        if (-not (Confirm-Action "Gerar uma NOVA chave SSH (ed25519, sem senha) para o AZTools?`n`nIsso substitui a chave anterior guardada pelo AZTools. Depois cadastre a chave pública no GitHub (botão 'Copiar chave pública')." "Gerar chave")) { return }
        try {
            $dest = New-AZSshKey
            $u.GitKey.Text = $dest
            $pub = Get-AZSshPublicKey $dest
            try { [System.Windows.Forms.Clipboard]::SetText($pub) } catch { }
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave gerada e a chave pública foi copiada. Cadastre-a no GitHub e clique em 'Salvar e Aplicar'."
            [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Chave gerada.`n`nA chave PÚBLICA foi copiada para a área de transferência. No GitHub:`n  Repositório > Settings > Deploy keys > Add deploy key`n  Cole a chave e marque 'Allow write access'.`n`nDepois clique em 'Salvar e Aplicar' e em 'Testar conexão com o git'.`n`n$pub", "Chave SSH", "OK", "Information") | Out-Null
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnKeyPub.Add_Click({
        $u = $script:cfgUi
        try {
            $pub = Get-AZSshPublicKey $u.GitKey.Text.Trim()
            [System.Windows.Forms.Clipboard]::SetText($pub)
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave pública copiada. Cole em GitHub > Settings > Deploy keys (com escrita)."
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnGitTest.Add_Click({
        $u = $script:cfgUi
        $u.GitResult.ForeColor = $script:themeColors.Foreground; $u.GitResult.Text = "Testando (até 30 s)..."
        $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor; [System.Windows.Forms.Application]::DoEvents()
        try { $r = Test-AZGitConnection -Url $u.GitRemote.Text.Trim() -Branch $u.GitBranch.Text.Trim() -KeyPath $u.GitKey.Text.Trim() }
        finally { $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default }
        $u.GitResult.Text = $r.Message
        $u.GitResult.ForeColor = if ($r.Ok) { Get-AZSemanticColor 'Ok' } else { Get-AZSemanticColor 'Bad' }
    })
    $gGit.Controls.AddRange(@($ui.GitRead, $ui.GitRemote, $ui.GitBranch, $ui.RepoPath, $ui.GitKey, $ui.GitName, $ui.GitMail, $btnRepoBrowse, $btnKeyBrowse, $btnKeyImport, $btnKeyGen, $btnKeyPub, $btnGitTest, $ui.GitResult, $ui.GitInfo))
    $scroll.Controls.Add($gGit)
    # ---------------- Botoes inferiores ----------------
    $btnSave = New-CfgButton "Salvar e Aplicar" 10 8 150
    $btnReset = New-CfgButton "Restaurar Padrão" 168 8 150
    $btnClose = New-CfgButton "Fechar" 508 8 100
    $btnSave.Add_Click({ Save-AZCfgUi })
    $btnReset.Add_Click({
        $d = Get-AZDefaultSettings
        foreach ($k in $d.Keys) { $script:cfgWork[$k] = $d[$k] }
        $script:cfgWork.CustomApps = $script:settings.CustomApps   # "Restaurar Padrao" nao apaga os softwares personalizados
        $script:cfgWork.RepoPath = $script:settings.RepoPath
        $script:cfgWork.ActionTemplates = $script:settings.ActionTemplates   # "Restaurar Padrao" nao apaga seus templates
        $script:cfgWork.HomeHidden = $script:settings.HomeHidden
        $script:cfgWork.HomeIcons = $script:settings.HomeIcons
        Load-AZCfgUi
    })
    $btnClose.Add_Click({ $script:cfgUi.Dialog.Close() })
    $bottom.Controls.AddRange(@($btnSave, $btnReset, $btnClose))

    Load-AZCfgUi
    Apply-DarkTheme -Control $dlg
    Update-AZCfgSwatches   # reaplica as cores das amostras (o tema do dialogo as sobrescreve)
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

# --- INICIALIZACAO E EXIBICAO ---

# 1. CRIAR O TIMER AGORA (Fora do evento, garantindo que existe)
# Removemos qualquer referência anterior para garantir limpeza
if ($script:initialScanTimer) { $script:initialScanTimer.Dispose(); $script:initialScanTimer = $null }
$script:initialScanTimer = New-Object System.Windows.Forms.Timer
$script:initialScanTimer.Interval = 100
$script:initialScanTimer.Add_Tick({
    $script:initialScanTimer.Stop()
    Update-Status ">>> Interface carregada. Selecione a aba desejada. O Carregamento será feito aba a aba"
})

$form.Add_Shown({
    $form.Activate()
    Update-AZAccessUi
    Show-AZGreeting      # "Ola, <nome>" na barra de titulo e no log
    Update-Status "$($script:appVersionInfo) || CDW"
    try { $toolTipAccess.SetToolTip($titleLabel, $script:appVersionInfo) } catch { }
    try { Start-AZComplianceCheck -Silent } catch { Update-Status "AVISO: conformidade automática não iniciou: $($_.Exception.Message)" }   # score da Home: roda em paralelo ao abrir
    Start-AZSharedSync   # baixa a configuracao compartilhada (softwares/links/regras) em segundo plano
    try { Start-AZLauncherRefresh } catch { }   # troca o AZTools.exe antigo pelo publicado no GitHub (icone novo)
    Start-AZUpdateCheck  # confere se ha versao nova do proprio AZTools
    Start-AZUiWatchdog   # registra travamentos da janela em Logs\ui-stalls.log
    
    # Logo e favicon (personalizados no Configurador, ou o logo padrao online)
    Set-AZLogo
    Set-AZFavicon
    Play-AZSound "Open"

 Populate-GodModeList
    Set-FormTitleBarColor -Form $form -TitleBarBackgroundColor $script:themeColors.Accent -TitleBarTextColor $script:themeColors.ForegroundButton
    
    Update-Status "Interface pronta. Iniciando análises..."
    
    # Inicia o timer que acabamos de criar acima
    if ($script:initialScanTimer) {
        $script:initialScanTimer.Start()
    }
	
	$script:shutdownTargetTime = (Get-Date).AddMinutes(15) 
    if ($script:shutdownTimer) {
        $script:shutdownTimer.Start()
    }
    
})

Apply-DarkTheme -Control $form
Apply-AZLayout
Set-AZTopMost ([bool]$script:settings.AlwaysOnTop) $false
function Stop-AZEverything {
    # Fechar = encerrar tudo: tarefas de fundo, processos filhos (choco, reg, msiexec...) e o proprio PowerShell
    try { $script:asyncTimer.Stop(); foreach ($j in @($script:asyncJobs)) { try { [void]$j.Ps.BeginStop($null, $null) } catch {} } } catch {}
    try {
        $me = $PID
        $all = @(Get-CimInstance Win32_Process -ErrorAction Stop | Select-Object ProcessId, ParentProcessId, Name)
        $kids = New-Object System.Collections.Generic.List[int]
        $queue = New-Object System.Collections.Generic.Queue[int]; $queue.Enqueue($me)
        while ($queue.Count -gt 0) {
            $cur = $queue.Dequeue()
            foreach ($p in $all) {
                if ($p.ParentProcessId -eq $cur -and $p.ProcessId -ne $me -and -not $kids.Contains([int]$p.ProcessId) -and $p.Name -notmatch '^(explorer|csrss|wininit|services|svchost)\.exe$') {
                    $kids.Add([int]$p.ProcessId); $queue.Enqueue([int]$p.ProcessId)
                }
            }
        }
        foreach ($id in $kids) { try { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue } catch {} }
    } catch {}
}

[void]$form.ShowDialog()
$form.Dispose()
Stop-AZEverything
[Environment]::Exit(0)
