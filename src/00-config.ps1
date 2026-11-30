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

