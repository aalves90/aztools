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
    Start-AZSharedSync   # baixa a configuracao compartilhada (softwares/links/regras) em segundo plano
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
[void]$form.ShowDialog()
$form.Dispose()
