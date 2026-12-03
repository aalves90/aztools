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
