# settings.ps1 - settings and configuration window for ClipToast
$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot 'common.ps1')
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$cfg = Read-Config

# Set AppUserModelID so Windows taskbar groups and displays this window under ClipToast
try {
    Add-Type -TypeDefinition @"
    using System;
    using System.Runtime.InteropServices;
    public class ClipToastShell {
        [DllImport("shell32.dll", SetLastError = true)]
        public static extern void SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string AppID);
    }
"@ -ErrorAction SilentlyContinue
    [ClipToastShell]::SetCurrentProcessExplicitAppUserModelID("ClipToast")
} catch {}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'ClipToast - Settings'
$form.ClientSize = New-Object System.Drawing.Size(520, 525)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

# High-quality icon for titlebar, taskbar, and Alt+Tab
$iconPath = Join-Path $Root 'cliptoast.ico'
if (-not (Test-Path -LiteralPath $iconPath)) { $iconPath = Join-Path $AppDir 'cliptoast.ico' }
if (-not (Test-Path -LiteralPath $iconPath)) { $iconPath = Join-Path $PSScriptRoot 'cliptoast.ico' }
if (Test-Path -LiteralPath $iconPath) {
    try {
        $form.Icon = New-Object System.Drawing.Icon($iconPath)
    } catch {}
}

function Add-Label([string]$text, [int]$x, [int]$y, [int]$w = 480) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, 18)
    $form.Controls.Add($l); return $l
}

# Download folder
[void](Add-Label 'Download folder' 20 12)
$txtDir = New-Object System.Windows.Forms.TextBox
$txtDir.Location = New-Object System.Drawing.Point(20, 32); $txtDir.Size = New-Object System.Drawing.Size(390, 24)
$txtDir.Text = $cfg['DownloadDir']
$form.Controls.Add($txtDir)
$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = 'Browse...'; $btnBrowse.Location = New-Object System.Drawing.Point(420, 30); $btnBrowse.Size = New-Object System.Drawing.Size(80, 27)
$btnBrowse.Add_Click({
    $d = New-Object System.Windows.Forms.FolderBrowserDialog
    $d.SelectedPath = $txtDir.Text
    $d.ShowNewFolderButton = $true
    if ($d.ShowDialog() -eq 'OK') { $txtDir.Text = $d.SelectedPath }
})
$form.Controls.Add($btnBrowse)

# Max quality
[void](Add-Label 'Maximum video quality (higher = larger file size)' 20 68)
$cmbQ = New-Object System.Windows.Forms.ComboBox
$cmbQ.DropDownStyle = 'DropDownList'
$cmbQ.Location = New-Object System.Drawing.Point(20, 88); $cmbQ.Size = New-Object System.Drawing.Size(260, 24)
$qItems = @(
    @{ Text = 'Best available (up to 4K / 8K)'; Value = '0' },
    @{ Text = '1440p';                           Value = '1440' },
    @{ Text = '1080p (fast, recommended)';       Value = '1080' },
    @{ Text = '720p';                            Value = '720' }
)
foreach ($q in $qItems) { [void]$cmbQ.Items.Add($q.Text) }
$sel = 0
for ($i = 0; $i -lt $qItems.Count; $i++) { if ($qItems[$i].Value -eq [string]$cfg['MaxHeight']) { $sel = $i } }
$cmbQ.SelectedIndex = $sel
$form.Controls.Add($cmbQ)

# Cookies
[void](Add-Label 'Browser login cookies (for account-locked Instagram or YouTube links)' 20 122)
$cmbC = New-Object System.Windows.Forms.ComboBox
$cmbC.DropDownStyle = 'DropDownList'
$cmbC.Location = New-Object System.Drawing.Point(20, 142); $cmbC.Size = New-Object System.Drawing.Size(175, 24)
$cOptions = @(
    @{ Text = 'None (no auto-cookies)'; Value = '' },
    @{ Text = 'Firefox (auto-detect)';  Value = 'firefox' }
)
foreach ($opt in $cOptions) { [void]$cmbC.Items.Add($opt.Text) }
$sel = 0
for ($i = 0; $i -lt $cOptions.Count; $i++) {
    if ($cOptions[$i].Value -eq [string]$cfg['CookiesBrowser']) { $sel = $i }
}
$cmbC.SelectedIndex = $sel
$form.Controls.Add($cmbC)

$btnImportCookies = New-Object System.Windows.Forms.Button
$btnImportCookies.Location = New-Object System.Drawing.Point(205, 140)
$btnImportCookies.Size = New-Object System.Drawing.Size(155, 26)

$btnClearCookies = New-Object System.Windows.Forms.Button
$btnClearCookies.Text = 'Clear'
$btnClearCookies.Location = New-Object System.Drawing.Point(368, 140)
$btnClearCookies.Size = New-Object System.Drawing.Size(55, 26)

$btnHelpCookies = New-Object System.Windows.Forms.Button
$btnHelpCookies.Text = '? Guide'
$btnHelpCookies.Location = New-Object System.Drawing.Point(430, 140)
$btnHelpCookies.Size = New-Object System.Drawing.Size(65, 26)

$appDataCookie = Join-Path $env:LOCALAPPDATA 'ClipToast\cookies.txt'
$rootCookie    = Join-Path $Root 'cookies.txt'

$lblCookieSites = New-Object System.Windows.Forms.Label
$lblCookieSites.Location = New-Object System.Drawing.Point(20, 170)
$lblCookieSites.Size = New-Object System.Drawing.Size(480, 18)
$lblCookieSites.Font = New-Object System.Drawing.Font('Segoe UI', 8.25)
$form.Controls.Add($lblCookieSites)

function Update-CookieUi {
    $activeCookiePath = if (Test-Path -LiteralPath $appDataCookie) { $appDataCookie } elseif (Test-Path -LiteralPath $rootCookie) { $rootCookie } else { $null }
    $activeDomains = if ($activeCookiePath) { Get-ActiveCookieDomains $activeCookiePath } else { @() }

    if ($activeDomains.Count -gt 0) {
        $btnImportCookies.Text = [char]0x2714 + " Import / Merge..."
        $btnImportCookies.ForeColor = [System.Drawing.Color]::FromArgb(0, 120, 30)
        $btnClearCookies.Visible = $true
        $lblCookieSites.Text = "Active sessions: " + ($activeDomains -join ', ')
        $lblCookieSites.ForeColor = [System.Drawing.Color]::FromArgb(0, 120, 40)
    } else {
        $btnImportCookies.Text = 'Import cookies.txt...'
        $btnImportCookies.ForeColor = [System.Drawing.SystemColors]::ControlText
        $btnClearCookies.Visible = $false
        $lblCookieSites.Text = 'No imported cookies. Chromium browsers require cookies.txt.'
        $lblCookieSites.ForeColor = [System.Drawing.Color]::FromArgb(120, 120, 120)
    }
}
Update-CookieUi

$btnImportCookies.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Title = 'Select exported cookies.txt file to merge'
    $ofd.Filter = 'Text files (*.txt)|*.txt|All files (*.*)|*.*'
    if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $destDir = Split-Path -Parent $appDataCookie
            if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Force -Path $destDir | Out-Null }

            # Smart merge with existing cookies
            Merge-CookieFiles $appDataCookie $ofd.FileName $appDataCookie
            if (Test-Path -LiteralPath $Root) {
                Merge-CookieFiles $rootCookie $ofd.FileName $rootCookie
            }
            Update-CookieUi
            $newDomains = Get-ActiveCookieDomains $appDataCookie
            $domainList = if ($newDomains.Count -gt 0) { $newDomains -join ', ' } else { 'Imported file' }
            [void][System.Windows.Forms.MessageBox]::Show("cookies.txt merged successfully!`n`nActive sessions: $domainList`n`nClipToast keeps sessions across multiple sites (Instagram, YouTube, etc.) combined without overwriting.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        } catch {
            [void][System.Windows.Forms.MessageBox]::Show("Failed to merge cookies: $_", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    }
})

$btnClearCookies.Add_Click({
    if (Test-Path -LiteralPath $appDataCookie) { Remove-Item -LiteralPath $appDataCookie -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $rootCookie) { Remove-Item -LiteralPath $rootCookie -Force -ErrorAction SilentlyContinue }
    Update-CookieUi
    [void][System.Windows.Forms.MessageBox]::Show("Imported cookies cleared.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
})

$btnHelpCookies.Add_Click({
    $helpMsg = "HOW TO EXPORT COOKIES (Brave / Chrome / Edge):`n`n" +
               "1. In Brave, Chrome, or Edge, install the free extension 'Get cookies.txt LOCALLY' from the Chrome Web Store.`n" +
               "2. Go to instagram.com or youtube.com (make sure you are logged in).`n" +
               "3. Click the extension in your toolbar and click 'Export'.`n" +
               "4. In ClipToast Settings, click 'Import / Merge...' and select the file!`n`n" +
               "Multi-Site Support: You can export cookies for Instagram today and YouTube tomorrow. ClipToast automatically merges them together without overwriting!`n`n" +
               "Would you like to open the Chrome Web Store extension page now?"
    $ans = [System.Windows.Forms.MessageBox]::Show($helpMsg, "ClipToast - How to Export Cookies", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Information)
    if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) {
        try {
            Start-Process "https://chromewebstore.google.com/detail/get-cookiestxt-locally/cclelndahbckbenkjhflpdbgdldlbecc"
        } catch {}
    }
})

$form.Controls.Add($btnImportCookies)
$form.Controls.Add($btnClearCookies)
$form.Controls.Add($btnHelpCookies)

# Feature Checkboxes
$chkSubs = New-Object System.Windows.Forms.CheckBox
$chkSubs.Text = 'Save subtitles (.srt) alongside video when available'
$chkSubs.Location = New-Object System.Drawing.Point(20, 196); $chkSubs.Size = New-Object System.Drawing.Size(460, 22)
$chkSubs.Checked = ([string]$cfg['DownloadSubs'] -eq '1')
$form.Controls.Add($chkSubs)

$chkTray = New-Object System.Windows.Forms.CheckBox
$chkTray.Text = 'Run ClipToast in system tray (on Windows startup)'
$chkTray.Location = New-Object System.Drawing.Point(20, 222); $chkTray.Size = New-Object System.Drawing.Size(350, 22)
$chkTray.Checked = ([string]$cfg['StartWithWindows'] -ne '0')
$form.Controls.Add($chkTray)

$btnStartTray = New-Object System.Windows.Forms.Button
$btnStartTray.Text = 'Start Tray Now'
$btnStartTray.Location = New-Object System.Drawing.Point(380, 219); $btnStartTray.Size = New-Object System.Drawing.Size(120, 26)
$btnStartTray.Add_Click({
    Start-ClipToastScript 'tray.ps1'
    [void][System.Windows.Forms.MessageBox]::Show("ClipToast tray icon is now running near your Windows clock.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
})
$form.Controls.Add($btnStartTray)

$chkU = New-Object System.Windows.Forms.CheckBox
$chkU.Text = 'Install app updates automatically'
$chkU.Location = New-Object System.Drawing.Point(20, 248); $chkU.Size = New-Object System.Drawing.Size(460, 22)
$chkU.Checked = ([string]$cfg['AutoUpdate'] -ne '0')
$form.Controls.Add($chkU)

# Media Dependencies Section
$grpTools = New-Object System.Windows.Forms.GroupBox
$grpTools.Text = 'Media Dependencies'
$grpTools.Location = New-Object System.Drawing.Point(20, 276)
$grpTools.Size = New-Object System.Drawing.Size(480, 58)

$lblToolStatus = New-Object System.Windows.Forms.Label
$lblToolStatus.Location = New-Object System.Drawing.Point(15, 24)
$lblToolStatus.Size = New-Object System.Drawing.Size(280, 20)

function Update-ToolLabel {
    if (Test-Tools) {
        $lblToolStatus.Text = [char]0x2714 + " All tools ready (yt-dlp, FFmpeg, Deno)"
        $lblToolStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 130, 40)
    } else {
        $lblToolStatus.Text = [char]0x26A0 + " Some tools missing or incomplete"
        $lblToolStatus.ForeColor = [System.Drawing.Color]::FromArgb(180, 40, 20)
    }
}
Update-ToolLabel

$btnReinstallTools = New-Object System.Windows.Forms.Button
$btnReinstallTools.Text = 'Reinstall / Repair Tools'
$btnReinstallTools.Location = New-Object System.Drawing.Point(310, 20)
$btnReinstallTools.Size = New-Object System.Drawing.Size(155, 27)
$btnReinstallTools.Add_Click({
    $btnReinstallTools.Enabled = $false
    $lblToolStatus.Text = "Running tool installer..."
    $lblToolStatus.ForeColor = [System.Drawing.Color]::FromArgb(0, 80, 180)
    $ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $toolScript = Join-Path $AppDir 'install-tools.ps1'
    Start-Process -FilePath $ps -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $toolScript), '-Force', '-FromInstaller') -Wait
    Update-ToolLabel
    $btnReinstallTools.Enabled = $true
    if (Test-Tools) {
        [void][System.Windows.Forms.MessageBox]::Show("All media dependencies (yt-dlp, FFmpeg, Deno) are ready and verified!", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    } else {
        [void][System.Windows.Forms.MessageBox]::Show("Some tools could not be installed. Please check your internet connection.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
})
$grpTools.Controls.Add($lblToolStatus)
$grpTools.Controls.Add($btnReinstallTools)
$form.Controls.Add($grpTools)

# Quick Shortcuts Banner
$lblHotkeys = Add-Label 'Shortcuts: Ctrl+Alt+G (Video)  |  Ctrl+Alt+A / Ctrl+Alt+M (Audio MP3)' 20 344 480
$lblHotkeys.ForeColor = [System.Drawing.Color]::FromArgb(30, 90, 180)
$lblSites = Add-Label 'Supports 1,000+ sites: YouTube, Instagram, TikTok, Reddit, Twitter/X, Pinterest...' 20 364 480
$lblSites.ForeColor = [System.Drawing.Color]::FromArgb(90, 90, 90)

# Update source
[void](Add-Label 'Update source URL' 20 390)
$txtUrl = New-Object System.Windows.Forms.TextBox
$txtUrl.Location = New-Object System.Drawing.Point(20, 410); $txtUrl.Size = New-Object System.Drawing.Size(480, 24)
$txtUrl.Text = $cfg['UpdateUrl']
$form.Controls.Add($txtUrl)

# Bottom Bar
[void](Add-Label ('Version ' + $AppVersion) 20 485 120)

$btnCheck = New-Object System.Windows.Forms.Button
$btnCheck.Text = 'Check for updates'; $btnCheck.Location = New-Object System.Drawing.Point(20, 450); $btnCheck.Size = New-Object System.Drawing.Size(140, 28)
$form.Controls.Add($btnCheck)

$btnTestToast = New-Object System.Windows.Forms.Button
$btnTestToast.Text = 'Test Notification'; $btnTestToast.Location = New-Object System.Drawing.Point(170, 450); $btnTestToast.Size = New-Object System.Drawing.Size(130, 28)
$btnTestToast.Add_Click({
    $notifKey  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\ClipToast'
    $globalKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'
    $enabled   = $true
    $banners   = $true
    try {
        if (Test-Path -LiteralPath $globalKey) {
            $gp = Get-ItemProperty -LiteralPath $globalKey -ErrorAction SilentlyContinue
            if ($gp -and $null -ne $gp.ToastEnabled -and [int]$gp.ToastEnabled -eq 0) { $enabled = $false }
        }
        if (Test-Path -LiteralPath $notifKey) {
            $np = Get-ItemProperty -LiteralPath $notifKey -ErrorAction SilentlyContinue
            if ($np) {
                if ($null -ne $np.Enabled -and [int]$np.Enabled -eq 0) { $enabled = $false }
                if ($null -ne $np.ShowBanners -and [int]$np.ShowBanners -eq 0) { $banners = $false }
            }
        }
    } catch {}

    if (-not $enabled) {
        [void][System.Windows.Forms.MessageBox]::Show("Notifications are currently disabled in Windows Settings.`n`nClipToast respects your Windows notification preference. Enable notifications under Windows Settings -> System -> Notifications if you want to see toast popups.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    } else {
        Initialize-Toast
        Show-Toast 'ClipToast Notification Test' 'If you see this popup, your Windows notifications are working perfectly!'
        if (-not $banners) {
            [void][System.Windows.Forms.MessageBox]::Show("Test notification sent to Action Center, but notification banners are currently disabled for ClipToast in Windows Settings.`n`nEnable 'Show notification banners' under Windows Settings -> System -> Notifications -> ClipToast if you want popup banners.", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [void][System.Windows.Forms.MessageBox]::Show("Test notification dispatched!`n`nA toast popup should appear on your screen.`n`nIf no popup appeared, check Windows Settings -> System -> Notifications (or Focus Assist / Do Not Disturb).", "ClipToast", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        }
    }
})
$form.Controls.Add($btnTestToast)

$btnSave = New-Object System.Windows.Forms.Button
$btnSave.Text = 'Save'; $btnSave.Location = New-Object System.Drawing.Point(330, 450); $btnSave.Size = New-Object System.Drawing.Size(80, 28)
$form.Controls.Add($btnSave)

$btnCancel = New-Object System.Windows.Forms.Button
$btnCancel.Text = 'Cancel'; $btnCancel.Location = New-Object System.Drawing.Point(420, 450); $btnCancel.Size = New-Object System.Drawing.Size(80, 28)
$btnCancel.Add_Click({ $form.Close() })
$form.Controls.Add($btnCancel)

function Save-Fields {
    $c = Read-Config
    $dir = $txtDir.Text.Trim()
    if ($dir) { $c['DownloadDir'] = $dir; try { New-Item -ItemType Directory -Force -Path $dir | Out-Null } catch {} }
    $c['MaxHeight']        = if ($cmbQ.SelectedIndex -ge 0) { [string]$qItems[$cmbQ.SelectedIndex].Value } else { '0' }
    $c['CookiesBrowser']   = if ($cmbC.SelectedIndex -ge 0) { [string]$cOptions[$cmbC.SelectedIndex].Value } else { '' }
    $c['DownloadSubs']     = $(if ($chkSubs.Checked) { '1' } else { '0' })
    $c['StartWithWindows'] = $(if ($chkTray.Checked) { '1' } else { '0' })
    $c['AutoUpdate']       = $(if ($chkU.Checked) { '1' } else { '0' })
    $upd = $txtUrl.Text.Trim()
    if ($upd) { $c['UpdateUrl'] = $upd }
    Write-Config $c

    # Windows Startup integration for System Tray
    $regRun = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    if ($chkTray.Checked) {
        $launcher = Get-ClipToastLauncher
        if ($launcher) {
            $trayTarget = '"{0}" --tray' -f $launcher
        } else {
            $ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $trayTarget = '"{0}" -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "{1}"' -f $ps, (Join-Path $AppDir 'tray.ps1')
        }
        try { Set-ItemProperty -Path $regRun -Name 'ClipToastTray' -Value $trayTarget -ErrorAction SilentlyContinue } catch {}
        Start-ClipToastScript 'tray.ps1'
    } else {
        try { Remove-ItemProperty -Path $regRun -Name 'ClipToastTray' -ErrorAction SilentlyContinue } catch {}
        try {
            $launcher = Get-ClipToastLauncher
            if ($launcher) {
                Start-Process -FilePath $launcher -ArgumentList '--stop' -WindowStyle Hidden -Wait -ErrorAction SilentlyContinue
            } else {
                Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like '*tray.ps1*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
            }
        } catch {}
    }
}

$btnSave.Add_Click({ Save-Fields; $form.Close() })

$btnCheck.Add_Click({
    Save-Fields
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    $r = Invoke-AppUpdate -Force
    $form.Cursor = [System.Windows.Forms.Cursors]::Default
    switch ($r.Status) {
        'updated'  { [void][System.Windows.Forms.MessageBox]::Show("Updated to version $($r.Version).`n`n$($r.Notes)`n`nReopen Settings to see the new version.", 'ClipToast'); $form.Close() }
        'current'  { [void][System.Windows.Forms.MessageBox]::Show("You already have the latest version ($AppVersion).", 'ClipToast') }
        'disabled' { [void][System.Windows.Forms.MessageBox]::Show($r.Message, 'ClipToast') }
        default    { [void][System.Windows.Forms.MessageBox]::Show("Could not check for updates.`n`n$($r.Message)", 'ClipToast') }
    }
})

[void]$form.ShowDialog()
