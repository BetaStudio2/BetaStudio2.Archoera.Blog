<#
.SYNOPSIS
    xRed (XRed57) 家族专杀 / 检测工具 —— 伪装 Synaptics 驱动的 Delphi 后门。

.DESCRIPTION
    默认只扫描不改动（安全模式）。加 -Clean 才会执行清除：
      * 结束相关进程
      * 隔离（移动）恶意文件与目录
      * 删除 Run/RunOnce 自启动项（先导出 .reg 备份）
      * 删除相关服务与计划任务
      * 清理 U 盘/固定磁盘根目录的恶意 autorun.inf
      * 还原被篡改的 Office VBAWarnings

    检测依据（家族特征，非单一哈希）：
      * PE 内 ASCII 特征：XRed57 > / xred.mooo.com / SUpdate.ini /
        SSLLibrary.ddl / cachex.ini / GetCMDAccess / AUTOUPDATETIME
      * Office 宏特征：VBAWarnings + ADODB.Stream + Synaptics.rar
      * 已知 SHA-256
      * 固定落地路径与注册表键

.PARAMETER Clean
    真正执行清除。不加时仅扫描并输出报告。

.PARAMETER Quarantine
    隔离目录，默认 %ProgramData%\XRedCleaner\quarantine。
    被清除的文件会移动到这里，而不是直接删除。

.PARAMETER LogDir
    日志目录，默认 %ProgramData%\XRedCleaner。

.PARAMETER ExtraPath
    额外扫描路径（可多个）。

.PARAMETER ExtraHash
    额外 SHA-256（可多个），用于变种。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\XRedCleaner.ps1
    只扫描。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\XRedCleaner.ps1 -Clean
    扫描并清除（建议先做磁盘/系统还原点）。

.NOTES
    适用于 Windows 7 / 10 / 11，PowerShell 5.1。
    需要管理员权限才能处理 System32 与 HKLM。
    发布到博客 assets 的版本修正了原分析记录中
    “注释与 function 定义写在同一行、导致 Test-OoxmlMacro 被整体注释”
    的语法问题；脚本仍未在真实 Windows 环境回归，请先在隔离 VM 验证。
#>
[CmdletBinding()]
param(
    [switch]$Clean,
    [string]$Quarantine = (Join-Path $env:ProgramData 'XRedCleaner\quarantine'),
    [string]$LogDir     = (Join-Path $env:ProgramData 'XRedCleaner'),
    [string[]]$ExtraPath = @(),
    [string[]]$ExtraHash = @(),
    [switch]$FullScan
)

$ErrorActionPreference = 'SilentlyContinue'
$script:Findings = New-Object System.Collections.ArrayList
$script:Actions  = New-Object System.Collections.ArrayList
$script:LogFile  = Join-Path $LogDir ('xred-cleaner-{0}.log' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Write-Host $line
    if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
    Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8
}

function Add-Finding {
    param([string]$Type, [string]$Target, [string]$Detail)
    $f = [pscustomobject]@{ Type = $Type; Target = $Target; Detail = $Detail }
    [void]$script:Findings.Add($f)
    Write-Log ("FOUND {0}: {1} ({2})" -f $Type, $Target, $Detail) 'WARN'
}

function Add-Action {
    param([string]$Action, [string]$Target, [string]$Result)
    $a = [pscustomobject]@{ Action = $Action; Target = $Target; Result = $Result }
    [void]$script:Actions.Add($a)
    Write-Log ("ACTION {0}: {1} -> {2}" -f $Action, $Target, $Result) 'INFO'
}

# ---------------------------------------------------------------- signatures
$script:StrSigs = @(
    'XRed57 > ',
    'xred.mooo.com',
    'xred.site50.net',
    'SUpdate.ini',
    'SSLLibrary.ddl',
    'cachex.ini',
    'GetCMDAccess',
    'AUTOUPDATETIME',
    'Injecting -> ',
    'Server Connecting...',
    'ElReceptor'
)
$script:MacroSigs = @(
    'VBAWarnings',
    'ADODB.Stream',
    'Synaptics.rar',
    'WinHttp.WinHttpRequest.5.1'
)
$script:KnownHashes = @(
    'e651fb5086d4685615e22f9efc1e0d78803e74b0be2653fcae456de03e0090e1', # Synaptics.exe (XRed57)
    'b9eae90f8e942cc4586d31dc484f29079651ad64c49f90d99f86932630c66af2'  # SSLLibrary.dll hook
)
if ($ExtraHash) { $script:KnownHashes += $ExtraHash }

# 可选外部特征文件：与脚本同目录 signatures.txt
# 每行：hash:<sha256>  或  path:<含环境变量的路径>
$sigFile = Join-Path $PSScriptRoot 'signatures.txt'
if (Test-Path $sigFile) {
    foreach ($raw in Get-Content -LiteralPath $sigFile) {
        $line = $raw.Trim()
        if (-not $line -or $line.StartsWith('#')) { continue }
        if ($line -match '^hash:(?<h>[0-9a-fA-F]{64})$') { $script:KnownHashes += $Matches.h.ToLower() }
        elseif ($line -match '^path:(?<p>.+)$') { $script:ExtraPath += [Environment]::ExpandEnvironmentVariables($Matches.p.Trim()) }
    }
}

# Latin1 映射 1:1，可把任意字节串当文本做 IndexOf，比逐字节比较快两个数量级
$script:Latin1 = [Text.Encoding]::GetEncoding(28591)

function Test-ContainsText {
    param([string]$Hay, [string]$Needle)
    if ([string]::IsNullOrEmpty($Hay) -or [string]::IsNullOrEmpty($Needle)) { return $false }
    return $Hay.IndexOf($Needle, [StringComparison]::Ordinal) -ge 0
}

function Get-Sha256 {
    param([string]$Path)
    try { (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash.ToLower() } catch { $null }
}

# xRed 配置解密：Base64 + PRNG-XOR，key=0x1927（逆向自 0x494a18 / 0x494a8c）
function ConvertFrom-XRedB64Xor {
    param([string]$Value, [int]$Key = 0x1927)
    $s = $Value.Trim()
    if (-not $s) { return $null }
    while ($s.Length % 4 -ne 0) { $s += '=' }
    try { $raw = [Convert]::FromBase64String($s) } catch { return $null }
    $out = New-Object byte[] $raw.Length
    $state = $Key -band 0xFFFF
    for ($i = 0; $i -lt $raw.Length; $i++) {
        $c = $raw[$i]
        $out[$i] = [byte]($c -bxor (($state -shr 8) -band 0xFF))
        $state = (($state + $c) * 0xCE6D + 0x58BF) -band 0xFFFF
    }
    return [Text.Encoding]::GetEncoding(28591).GetString($out)
}

function Get-XRedConfigServer {
    param([string]$IniPath)
    try {
        foreach ($line in Get-Content -LiteralPath $IniPath -ErrorAction Stop) {
            if ($line -match '^\s*SYSADRESS\s*=\s*(\S+)\s*$') {
                $dec = ConvertFrom-XRedB64Xor $Matches[1]
                if ($dec) { return $dec }
            }
        }
    } catch { }
    return $null
}

# 解析 OOXML（xlsm/docm/xlam）里的 vbaProject.bin 并做宏特征匹配
function Test-OoxmlMacro {
    param([byte[]]$Bytes)
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
        $ms  = [IO.MemoryStream]::new($Bytes)
        $zip = [IO.Compression.ZipArchive]::new($ms, [IO.Compression.ZipArchiveMode]::Read)
        $hasVba = $false
        $hits = 0
        foreach ($e in $zip.Entries) {
            if ($e.FullName -match '(?i)vbaProject\.bin$') {
                $hasVba = $true
                $sr = [IO.StreamReader]::new($e.Open(), $script:Latin1)
                $t = $sr.ReadToEnd()
                $sr.Dispose()
                foreach ($sig in $script:MacroSigs) {
                    if ($t.IndexOf($sig, [StringComparison]::Ordinal) -ge 0) { $hits++ }
                }
            }
        }
        $zip.Dispose(); $ms.Dispose()
        return [pscustomobject]@{ HasVba = $hasVba; Hits = $hits }
    } catch { return $null }
}

function Test-MaliciousFile {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    try { $len = (Get-Item -LiteralPath $Path).Length } catch { return $null }
    if ($len -lt 1024 -or $len -gt 16MB) { return $null }

    $name = Split-Path -Leaf $Path
    $inMalDir = $false
    foreach ($d in $script:MalDirs) {
        if ($Path.StartsWith($d, [StringComparison]::OrdinalIgnoreCase)) { $inMalDir = $true; break }
    }
    $suspName = $name -imatch '^(Synaptics\.exe|SSLLibrary\.(dll|ddl)|~\$cache1(\.exe)?|cachex\.ini)$'

    $bytes = $null
    try { $bytes = [IO.File]::ReadAllBytes($Path) } catch { return $null }
    $text = $script:Latin1.GetString($bytes)
    $isPE = ($bytes.Length -ge 2 -and $bytes[0] -eq 0x4D -and $bytes[1] -eq 0x5A)

    $reasons = New-Object System.Collections.ArrayList
    $matchCount = 0
    foreach ($s in $script:StrSigs) {
        if (Test-ContainsText $text $s) { $matchCount++; [void]$reasons.Add("str:$s") }
    }
    if ($isPE -and ($matchCount -ge 2 -or ($reasons -contains 'str:XRed57 > '))) { [void]$reasons.Add('pe-xred') }

    $macroCount = 0
    foreach ($s in $script:MacroSigs) {
        if (Test-ContainsText $text $s) { $macroCount++; [void]$reasons.Add("macro:$s") }
    }
    if ($macroCount -ge 3) { [void]$reasons.Add('office-macro-dropper') }

    $ext = [IO.Path]::GetExtension($Path).ToLower()
    if ($ext -in @('.xlsm', '.xlam', '.docm') -and $bytes.Length -gt 4 -and $bytes[0] -eq 0x50 -and $bytes[1] -eq 0x4B) {
        $m = Test-OoxmlMacro $bytes
        if ($m -and $m.HasVba -and $m.Hits -ge 3) { [void]$reasons.Add('office-macro-dropper') }
    }

    if ($reasons.Count -eq 0 -and -not ($suspName -or $inMalDir)) { return $null }

    $hash = Get-Sha256 $Path
    if ($hash -and ($script:KnownHashes -contains $hash)) { [void]$reasons.Add('known-hash') }
    if ($reasons.Count -eq 0) {
        if ($suspName) { [void]$reasons.Add('suspicious-name') }
        elseif ($inMalDir) { [void]$reasons.Add('suspicious-directory') }
    }

    return [pscustomobject]@{ Path = $Path; Sha256 = $hash; Reasons = ($reasons -join ','); IsPE = $isPE }
}

# ---------------------------------------------------------------- artefacts
$script:MalDirs = @(
    (Join-Path $env:APPDATA 'Synaptics'),
    (Join-Path $env:ALLUSERSPROFILE 'Synaptics'),
    (Join-Path $env:WINDIR 'System32\Synaptics'),
    (Join-Path $env:LOCALAPPDATA 'WinSl'),
    (Join-Path $env:APPDATA 'WinSl')
)
$script:MalNames = @('Synaptics.exe', 'SSLLibrary.ddl', 'SSLLibrary.dll', 'cachex.ini', '~$cache1.exe', '~$cache1', 'Synaptics.rar', 'InjUpdate.exe', 'SUpdate.ini')
$script:RunKeys = @(
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
    'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'
)

function Get-DefaultScanPaths {
    $p = @(
        $env:APPDATA,
        $env:LOCALAPPDATA,
        $env:ProgramData,
        $env:TEMP,
        (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'),
        (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Startup')
    )
    if ($FullScan) {
        $p += @(
            (Join-Path $env:WINDIR 'System32'),
            $env:ProgramFiles,
            ${env:ProgramFiles(x86)},
            (Join-Path $env:SystemDrive '\')
        )
    }
    $p += $ExtraPath
    $p | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
}

function Invoke-FileScan {
    param([string[]]$Roots)
    $exts = @('.exe', '.dll', '.scr', '.com', '.cpl', '.xlsm', '.xlam', '.docm', '.xls', '.doc')
    foreach ($root in $Roots) {
        Write-Log "scanning $root"
        $files = Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue |
                 Where-Object { $exts -contains $_.Extension.ToLower() -and $_.FullName -notlike "$Quarantine*" }
        foreach ($f in $files) {
            $hit = Test-MaliciousFile $f.FullName
            if ($hit) { Add-Finding 'file' $hit.Path $hit.Reasons }
        }
    }
}

function Invoke-ArtifactScan {
    foreach ($d in $script:MalDirs) {
        if (Test-Path -LiteralPath $d) { Add-Finding 'directory' $d 'known xRed install path' }
    }
    foreach ($n in $script:MalNames) {
        Get-ChildItem -Path $env:APPDATA, $env:ALLUSERSPROFILE, (Join-Path $env:WINDIR 'System32'), $env:TEMP `
            -Recurse -Filter $n -File -Force -ErrorAction SilentlyContinue |
            ForEach-Object {
                $detail = 'known xRed filename'
                if ($_.Name -ieq 'cachex.ini') {
                    $srv = Get-XRedConfigServer $_.FullName
                    if ($srv) { $detail = "$detail; SYSADRESS(decrypted)=$srv" }
                }
                Add-Finding 'file' $_.FullName $detail
            }
    }
    $startups = @(
        (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'),
        (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Startup')
    )
    $shell = New-Object -ComObject WScript.Shell -ErrorAction SilentlyContinue
    foreach ($s in $startups) {
        if (-not (Test-Path -LiteralPath $s)) { continue }
        Get-ChildItem -LiteralPath $s -Filter *.lnk -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
            $target = ''
            try { if ($shell) { $target = $shell.CreateShortcut($_.FullName).TargetPath } } catch { }
            if ($_.Name -match '(?i)Synaptics|~\$cache1' -or $target -match '(?i)\\Synaptics\\') {
                Add-Finding 'file' $_.FullName "startup link -> $target"
            }
        }
    }
}

function Invoke-ProcessScan {
    Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | ForEach-Object {
        $path = $_.ExecutablePath
        $name = $_.Name
        $susp = $false
        if ($name -ieq 'Synaptics.exe' -and $path -and $path -notmatch '(?i)\\Program Files') { $susp = $true }
        if ($path -and ($path -match '(?i)\\Synaptics\\(Synaptics\.exe|SSLLibrary\.ddl)$')) { $susp = $true }
        if ($name -ieq '~$cache1.exe') { $susp = $true }
        if ($path) {
            $h = Get-Sha256 $path
            if ($h -and ($script:KnownHashes -contains $h)) { $susp = $true }
        }
        if ($susp) { Add-Finding 'process' ("{0} (PID {1})" -f $path, $_.ProcessId) "name=$name" }
    }
}

function Invoke-ModuleScan {
    # 全局键盘钩子会把 SSLLibrary.ddl 注入所有带消息队列的进程
    Get-Process -ErrorAction SilentlyContinue | ForEach-Object {
        $proc = $_
        try {
            foreach ($m in @($proc.Modules)) {
                if ($m.ModuleName -match '(?i)^SSLLibrary\.(dll|ddl)$') {
                    Add-Finding 'module' ("{0}.exe (PID {1})" -f $proc.ProcessName, $proc.Id) $m.FileName
                }
            }
        } catch { }
    }
}

function Invoke-RegistryScan {    foreach ($k in $script:RunKeys) {
        if (-not (Test-Path $k)) { continue }
        $props = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue
        if (-not $props) { continue }
        foreach ($p in $props.PSObject.Properties) {
            if ($p.Name -like 'PS*') { continue }
            $v = [string]$p.Value
            if ($p.Name -imatch 'Synaptics|~\$cache1' -or $v -match '(?i)\\Synaptics\\.*\.exe|~\$cache1') {
                Add-Finding 'registry' ("{0}\{1}" -f $k, $p.Name) $v
            }
        }
    }
    $vba = 'HKCU:\Software\Microsoft\Office\Word\Security'
    if (Test-Path $vba) {
        $val = (Get-ItemProperty -Path $vba -Name VBAWarnings -ErrorAction SilentlyContinue).VBAWarnings
        if ($null -ne $val) { Add-Finding 'registry' "$vba\VBAWarnings" "value=$val (macro security downgraded?)" }
    }
}

function Invoke-ServiceScan {
    Get-CimInstance Win32_Service -ErrorAction SilentlyContinue | Where-Object {
        $_.PathName -match '(?i)\\Synaptics\\|~\$cache1'
    } | ForEach-Object { Add-Finding 'service' $_.Name $_.PathName }
}

function Invoke-TaskScan {
    if (-not (Get-Command Get-ScheduledTask -ErrorAction SilentlyContinue)) { return }
    Get-ScheduledTask -ErrorAction SilentlyContinue | ForEach-Object {
        $task = $_
        $acts = $task.Actions | Where-Object { $_.Execute -match '(?i)Synaptics|~\$cache1' }
        if ($acts) { Add-Finding 'task' ("$($task.TaskPath)$($task.TaskName)") ($acts.Execute -join ';') }
    }
}

function Invoke-AutorunScan {
    Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | ForEach-Object {
        $root = $_.Root
        $ai = Join-Path $root 'autorun.inf'
        if (Test-Path -LiteralPath $ai) {
            $txt = Get-Content -LiteralPath $ai -Raw -ErrorAction SilentlyContinue
            if ($txt -match '(?im)^\s*\[autorun\]' -and $txt -match '(?im)^\s*(open|shellexecute)\s*=') {
                Add-Finding 'autorun' $ai ($txt.Trim() -replace "`r?`n", ' | ')
            }
        }
    }
}

# ---------------------------------------------------------------- clean
function Invoke-Quarantine {
    param([string]$Path)
    $dest = Join-Path $Quarantine (($Path -replace '^([A-Za-z]):', '$1') -replace '^\\\\', 'UNC_')
    $parent = Split-Path -Parent $dest
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Move-Item -LiteralPath $Path -Destination $dest -Force -ErrorAction Stop
    return $dest
}

function Invoke-Clean {
    Write-Log 'clean phase start' 'INFO'

    # 1) 进程
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'process' })) {
        if ($f.Target -match 'PID (\d+)') {
            $pidToKill = [int]$Matches[1]
            try {
                Stop-Process -Id $pidToKill -Force -ErrorAction Stop
                Add-Action 'kill-process' $f.Target 'ok'
            } catch { Add-Action 'kill-process' $f.Target ("failed: " + $_.Exception.Message) }
        }
    }

    # 2) 文件 / 目录
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'file' })) {
        try {
            $q = Invoke-Quarantine $f.Target
            Add-Action 'quarantine-file' $f.Target "moved to $q"
        } catch { Add-Action 'quarantine-file' $f.Target ("failed: " + $_.Exception.Message) }
    }
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'directory' })) {
        try {
            $q = Invoke-Quarantine $f.Target
            Add-Action 'quarantine-dir' $f.Target "moved to $q"
        } catch { Add-Action 'quarantine-dir' $f.Target ("failed: " + $_.Exception.Message) }
    }

    # 3) 注册表
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'registry' })) {
        if ($f.Target -match '^(?<key>HK(?:CU|LM):.*)\\(?<name>[^\\]+)$') {
            $key, $name = $Matches.key, $Matches.name
            if ($name -ieq 'VBAWarnings') {
                try {
                    Remove-ItemProperty -Path $key -Name $name -Force -ErrorAction Stop
                    Add-Action 'restore-registry' $f.Target 'removed VBAWarnings (restore Office default)'
                } catch { Add-Action 'restore-registry' $f.Target ("failed: " + $_.Exception.Message) }
            } else {
                $bak = Join-Path $LogDir ('run-backup-{0}.reg' -f (Get-Date -Format 'HHmmss-fff'))
                & reg.exe export ($key -replace ':', '') $bak /y | Out-Null
                try {
                    Remove-ItemProperty -Path $key -Name $name -Force -ErrorAction Stop
                    Add-Action 'delete-registry' $f.Target "backup=$bak"
                } catch { Add-Action 'delete-registry' $f.Target ("failed: " + $_.Exception.Message) }
            }
        }
    }

    # 4) 服务
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'service' })) {
        & sc.exe stop $f.Target | Out-Null
        & sc.exe delete $f.Target | Out-Null
        Add-Action 'delete-service' $f.Target 'requested'
    }

    # 5) 计划任务
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'task' })) {
        & schtasks.exe /delete /tn $f.Target /f | Out-Null
        Add-Action 'delete-task' $f.Target 'requested'
    }

    # 6) autorun.inf
    foreach ($f in @($script:Findings | Where-Object { $_.Type -eq 'autorun' })) {
        try {
            $q = Invoke-Quarantine $f.Target
            Add-Action 'quarantine-autorun' $f.Target "moved to $q"
        } catch { Add-Action 'quarantine-autorun' $f.Target ("failed: " + $_.Exception.Message) }
    }
}

# ---------------------------------------------------------------- main
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Log ('XRedCleaner start; mode={0}; admin={1}' -f ($(if ($Clean) {'CLEAN'} else {'SCAN'})), $isAdmin)

Invoke-ArtifactScan
Invoke-ProcessScan
Invoke-ModuleScan
Invoke-RegistryScan
Invoke-ServiceScan
Invoke-TaskScan
Invoke-AutorunScan
Invoke-FileScan (Get-DefaultScanPaths)

Write-Log ('findings: {0}' -f $script:Findings.Count)
if ($Clean -and $script:Findings.Count -gt 0) { Invoke-Clean }

# 结果汇总
if ($script:Findings.Count -gt 0) {
    Write-Log '--- findings ---'
    $script:Findings | ForEach-Object { Write-Log ("{0}`t{1}`t{2}" -f $_.Type, $_.Target, $_.Detail) }
}
if ($script:Actions.Count -gt 0) {
    Write-Log '--- actions ---'
    $script:Actions | ForEach-Object { Write-Log ("{0}`t{1}`t{2}" -f $_.Action, $_.Target, $_.Result) }
}

$csv = Join-Path $LogDir 'xred-findings.csv'
if ($script:Findings.Count -gt 0) {
    $script:Findings | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
} else {
    'Type,Target,Detail' | Set-Content -LiteralPath $csv -Encoding UTF8
}
Write-Log "log: $script:LogFile ; csv: $csv"

if ($script:Findings.Count -eq 0) { Write-Log 'CLEAN: no xRed indicators found'; exit 0 }
if ($Clean) { Write-Log 'CLEANED: review actions above and re-run scan'; exit 0 }
Write-Log 'INFECTED: indicators found (scan-only). Re-run with -Clean after backup.'; exit 1
