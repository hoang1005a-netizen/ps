<#
.SYNOPSIS
    Bộ Công Cụ Kỹ Thuật (Launcher) - Thông Tin Hệ Thống & Office Deployment Studio
.DESCRIPTION
    Tệp kịch bản PowerShell chuẩn hóa để đưa lên GitHub (UTF-8 with BOM).
    Hỗ trợ nâng quyền Administrator, chạy STA cho WinForms/WPF, và khởi chạy từng công cụ ở tiến trình riêng.
#>

[CmdletBinding()]
param(
    [ValidateSet('', 'SystemInfo', 'OfficeStudio')]
    [string]$LaunchTool = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Đảm bảo TLS 1.2+ khi tải phụ thuộc từ xa
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.ServicePointManager]::SecurityProtocol
} catch { }

function Test-IsAdmin {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $p  = New-Object Security.Principal.WindowsPrincipal($id)
        return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        return $false
    }
}

function Ensure-AdminAndSta {
    param([string]$ToolName)

    $psExe = if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        (Get-Command pwsh -ErrorAction SilentlyContinue).Source
    } else {
        Join-Path $PSHOME 'powershell.exe'
    }

    $needsElevate = -not (Test-IsAdmin)
    $needsSta     = ([Threading.Thread]::CurrentThread.ApartmentState -ne [Threading.ApartmentState]::STA)

    if (-not $needsElevate -and -not $needsSta) {
        return
    }

    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA')
    if (-not [string]::IsNullOrWhiteSpace($PSCommandPath) -and (Test-Path -LiteralPath $PSCommandPath)) {
        $argList += @('-File', $PSCommandPath)
        if (-not [string]::IsNullOrWhiteSpace($ToolName)) {
            $argList += @('-LaunchTool', $ToolName)
        }
        Start-Process -FilePath $psExe -ArgumentList $argList -Verb RunAs | Out-Null
        exit 0
    }
}

function Invoke-OfficeStudioTool {
    try {
        # Thay thế bằng mã nguồn OfficeDeploymentStudio-v2 / OfficeSettingsScript hoàn chỉnh của bạn
        Add-Type -AssemblyName System.Windows.Forms | Out-Null
        [System.Windows.Forms.MessageBox]::Show(
            'Chèn nội dung hàm Invoke-OfficeStudioTool hoàn chỉnh vào đây trước khi phát hành.',
            'Office Deployment Studio',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
    }
    catch {
        Write-Warning ("Lỗi khởi chạy Office Deployment Studio: {0}" -f $_.Exception.Message)
    }
    finally {
        # Dọn dẹp tài nguyên tạm nếu có
    }
}

function Invoke-SystemInfoTool {
    try {
        # Thay thế bằng mã nguồn ThongTinHeThong-fast hoàn chỉnh của bạn
        Add-Type -AssemblyName System.Windows.Forms | Out-Null
        [System.Windows.Forms.MessageBox]::Show(
            'Chèn nội dung hàm Invoke-SystemInfoTool hoàn chỉnh vào đây trước khi phát hành.',
            'Thông Tin Hệ Thống',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
    }
    catch {
        Write-Warning ("Lỗi khởi chạy Thông Tin Hệ Thống: {0}" -f $_.Exception.Message)
    }
    finally {
        # Dọn dẹp tài nguyên tạm nếu có
    }
}

function Show-LauncherMenu {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    [System.Windows.Forms.Application]::EnableVisualStyles()

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Bộ Công Cụ Kỹ Thuật'
    $form.Size = New-Object System.Drawing.Size(420, 230)
    $form.StartPosition = 'CenterScreen'
    $form.FormBorderStyle = 'FixedDialog'
    $form.MaximizeBox = $false

    $btnSys = New-Object System.Windows.Forms.Button
    $btnSys.Text = '1. Thông Tin Hệ Thống'
    $btnSys.Location = New-Object System.Drawing.Point(40, 30)
    $btnSys.Size = New-Object System.Drawing.Size(325, 42)
    $btnSys.Add_Click({
        if (-not [string]::IsNullOrWhiteSpace($PSCommandPath) -and (Test-Path -LiteralPath $PSCommandPath)) {
            Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', $PSCommandPath, '-LaunchTool', 'SystemInfo') | Out-Null
        } else {
            Invoke-SystemInfoTool
        }
    })

    $btnOff = New-Object System.Windows.Forms.Button
    $btnOff.Text = '2. Office Deployment Studio'
    $btnOff.Location = New-Object System.Drawing.Point(40, 88)
    $btnOff.Size = New-Object System.Drawing.Size(325, 42)
    $btnOff.Add_Click({
        if (-not [string]::IsNullOrWhiteSpace($PSCommandPath) -and (Test-Path -LiteralPath $PSCommandPath)) {
            Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', $PSCommandPath, '-LaunchTool', 'OfficeStudio') | Out-Null
        } else {
            Invoke-OfficeStudioTool
        }
    })

    $form.Controls.AddRange(@($btnSys, $btnOff))
    [void]$form.ShowDialog()
}

# Entry point
Ensure-AdminAndSta -ToolName $LaunchTool

switch ($LaunchTool) {
    'SystemInfo'   { Invoke-SystemInfoTool }
    'OfficeStudio' { Invoke-OfficeStudioTool }
    default        { Show-LauncherMenu }
}
