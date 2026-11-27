# Instalacao do AZTools (MSI)

`AZTools.msi` instala somente o launcher (`C:\Program Files\AZTools\AZTools.exe`) e um atalho no Menu Iniciar.
O proprio launcher baixa e atualiza o AZTools a partir do GitHub, entao **o MSI quase nunca precisa ser reinstalado**.

## Instalacao silenciosa
```powershell
msiexec /i AZTools.msi /qn /norestart
msiexec /x AZTools.msi /qn            # desinstalar
```
O `AZTools.exe` pede administrador (UAC) ao abrir. O cache do script fica em `C:\ProgramData\AZTools\app` (nao e removido na desinstalacao).

## Intune (app Win32)
1. Empacote com a *Microsoft Win32 Content Prep Tool* (`IntuneWinAppUtil.exe`) a partir do `AZTools.msi`.
2. Comando de instalacao: `msiexec /i AZTools.msi /qn /norestart`   |  Desinstalacao: `msiexec /x {ProductCode} /qn`
3. Regra de deteccao: arquivo `C:\Program Files\AZTools\AZTools.exe` existe (ou MSI product code).
4. Contexto de instalacao: **Sistema**.

## GPO
Software Installation (computador) apontando para o `.msi` em um compartilhamento de rede.

## Certificado de assinatura
Para evitar alertas de SmartScreen/antivirus, assine `AZTools.exe` e `AZTools.msi` com um certificado de code signing
(cadastre `CODESIGN_PFX_BASE64` e `CODESIGN_PFX_PASSWORD` nos segredos do repositorio e o `release.yml` assina sozinho).