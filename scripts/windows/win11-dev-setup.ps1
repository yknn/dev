#requires -Version 5.1
<#
Windows 11 开发环境安装。请在普通 PowerShell 中运行。
首次安装 Scoop 默认使用 D:\Tools\Scoop。已安装 Scoop 时沿用现有目录。
-Plan 只显示安装计划。-SkipGui 跳过可选桌面应用，保留 Android Studio。
-IncludeDocker 通过 WinGet 安装 Docker Desktop，可能需要管理员授权和 WSL 2。
-DefaultJdk 11 可保留原版的默认 JDK。新版 Gradle / Spring CLI 请切换到 17 或 21。
-NoMirrors 跳过国内镜像配置。安装完重新打开 PowerShell。
脚本也会配置本机 Codex 的 Node、npm、Python 3.12 和 Gradle 缓存。安装后重启 Codex。
脚本会把 fnm 默认 Node 目录加入 Windows 用户 Path，供新开的 PowerShell 和 CMD 使用。
#>
[CmdletBinding()]
param(
    [ValidateSet(11, 17, 21)][int]$DefaultJdk = 17,
    [switch]$SkipGui,
    [switch]$IncludeDocker,
    [switch]$NoMirrors,
    [switch]$Plan
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$scoopInstallDir = 'D:\Tools\Scoop'
$jdkPackages = @(11, 17, 21 | Where-Object { $_ -ne $DefaultJdk }) + $DefaultJdk
$cliPackages = @('gh', 'ripgrep', 'fd', 'jq', 'bat', 'fzf', 'eza', 'wget', 'tldr')
$guiPackages = @('vscode', 'idea', 'dbeaver', 'mqttx', 'bruno', 'powertoys', 'windows-terminal', 'another-redis-desktop-manager')
$failures = New-Object 'System.Collections.Generic.List[string]'

if ($Plan) {
    Write-Output "首次安装 Scoop: $scoopInstallDir（已有 Scoop 则沿用现有目录）"
    Write-Output "Scoop: Git, 7-Zip, Notepad++, Dism++, Temurin $($jdkPackages -join '/'), Maven, Gradle, Spring Boot CLI"
    Write-Output "PowerShell 默认 JDK: $DefaultJdk"
    Write-Output "fnm: Node LTS | uv: Python 3.12/3.11, HTTPie"
    Write-Output 'Windows 用户 Path: 优先使用 fnm 默认目录中的 node、npm 和 npx'
    Write-Output 'Codex: 优先使用 fnm 的默认 Node/npm 和 uv 的 Python 3.12，使用 Documents\Codex\.gradle-cache'
    Write-Output "Android Studio, adb, $($cliPackages -join ', '), Windows 自带 tree"
    if (!$SkipGui) { Write-Output "桌面应用: $($guiPackages -join ', ')" }
    if ($IncludeDocker) { Write-Output 'Docker Desktop (WinGet / WSL 2)' }
    if (!$NoMirrors) { Write-Output '国内镜像: Maven / Gradle 阿里云, npm npmmirror, uv 清华 PyPI' }
    return
}

function Invoke-Step {
    param([string]$Name, [scriptblock]$Action)
    Write-Host "[...] $Name" -ForegroundColor Cyan
    try {
        & $Action
        Write-Host "[OK] $Name" -ForegroundColor Green
    } catch {
        $failures.Add($Name)
        Write-Warning "$Name -- $($_.Exception.Message)"
    }
}

function Invoke-Checked {
    param([string]$Command, [string[]]$Arguments)
    $LASTEXITCODE = 0
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command 退出码 $LASTEXITCODE" }
}

function Import-UserPath {
    $paths = @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';') + @($env:Path -split ';')
    $env:Path = ($paths | Where-Object { $_ } | Select-Object -Unique) -join ';'
}

function Initialize-Scoop {
    Import-UserPath
    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        $scoopPrefix = & scoop prefix scoop | Select-Object -Last 1
        if ($LASTEXITCODE -eq 0 -and $scoopPrefix) {
            $appsDir = Split-Path -Parent (Split-Path -Parent $scoopPrefix)
            $root = Split-Path -Parent $appsDir
            Write-Host "沿用已有 Scoop 安装目录: $root"
        }
        return
    }

    $driveRoot = [IO.Path]::GetPathRoot($scoopInstallDir)
    if (!(Test-Path -LiteralPath $driveRoot -PathType Container)) {
        throw "找不到 $driveRoot，无法安装到 $scoopInstallDir。"
    }

    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Scoop 首次安装需要普通 PowerShell，请关闭管理员窗口后重试。'
    }

    $installer = Join-Path ([IO.Path]::GetTempPath()) ("scoop-install-{0}.ps1" -f [guid]::NewGuid())
    try {
        Invoke-WebRequest -UseBasicParsing 'https://get.scoop.sh' -OutFile $installer
        $shell = Join-Path $PSHOME $(if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' })
        Invoke-Checked $shell @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $installer, '-ScoopDir', $scoopInstallDir)
    } finally {
        if (Test-Path -LiteralPath $installer) { Remove-Item -LiteralPath $installer -Force }
    }
    Import-UserPath
    if (!(Get-Command scoop -ErrorAction SilentlyContinue)) { throw '安装后找不到 scoop。' }
    Write-Host "Scoop 安装目录: $scoopInstallDir"
}

function Add-ScoopPackage {
    param([string]$Package)
    $appName = ($Package -split '/')[-1]
    $prefix = & scoop prefix $appName 2>$null 6>$null
    if ($LASTEXITCODE -eq 0 -and $prefix -and (Test-Path -LiteralPath ($prefix | Select-Object -Last 1) -PathType Container)) {
        Write-Host "已安装 $appName"
        return
    }
    Invoke-Checked 'scoop' @('install', $Package)
    Import-UserPath
}

function Install-WinGetPackage {
    param([string]$Id)
    if (!(Get-Command winget.exe -ErrorAction SilentlyContinue)) { throw '找不到 WinGet，请先安装或更新 Microsoft App Installer。' }
    $common = @('--id', $Id, '--exact', '--source', 'winget', '--accept-source-agreements', '--disable-interactivity')
    & winget.exe list @common | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "已安装 $Id"
        return
    }
    Invoke-Checked 'winget.exe' (@('install') + $common + @('--accept-package-agreements'))
}

function Write-NewConfig {
    param([string]$Path, [string]$Content)
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force
    try {
        $stream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew)
    } catch [IO.IOException] {
        if (Test-Path -LiteralPath $Path -PathType Leaf) {
            Write-Host "保留已有配置 $Path"
            return
        }
        throw
    }
    try {
        $writer = New-Object IO.StreamWriter($stream)
        try { $writer.WriteLine($Content) } finally { $writer.Dispose() }
    } finally { $stream.Dispose() }
}

function Set-UserDefault {
    param([string]$Name, [string]$Value)
    $existing = [Environment]::GetEnvironmentVariable($Name, 'User')
    if (!$existing) {
        [Environment]::SetEnvironmentVariable($Name, $Value, 'User')
        $existing = $Value
    }
    Set-Item -LiteralPath "Env:$Name" -Value $existing
}

function Add-UserPath {
    param([string[]]$Paths, [switch]$Prepend)
    $options = [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment')
    try {
        $current = if ($key) { [string]$key.GetValue('Path', '', $options) } else { '' }
    } finally {
        if ($key) { $key.Dispose() }
    }

    $entries = $current -split ';'
    if ($Prepend) {
        $remaining = if ($current) {
            $entries | Where-Object {
                [Environment]::ExpandEnvironmentVariables($_.Trim().Trim('"')).TrimEnd('\') -notin $Paths
            }
        }
        $value = ($Paths + @($remaining | Where-Object { $null -ne $_ })) -join ';'
    } else {
        $newPaths = @($entries) + $Paths
        $value = ($newPaths | Where-Object { $_ } | Select-Object -Unique) -join ';'
    }
    if ($value -cne $current) {
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
        try {
            $kind = if ($key.GetValueNames() -contains 'Path') {
                $key.GetValueKind('Path')
            } else {
                [Microsoft.Win32.RegistryValueKind]::ExpandString
            }
            $key.SetValue('Path', $value, $kind)
        } finally {
            $key.Dispose()
        }
    }
    Import-UserPath
}

function Get-FnmDefaultNodeDirectory {
    $fnmHome = $env:FNM_DIR
    if (!$fnmHome) { $fnmHome = & scoop prefix fnm | Select-Object -Last 1 }
    if (!$fnmHome) { throw '找不到 fnm 安装目录。' }
    $nodeDir = Join-Path $fnmHome 'aliases\default'
    foreach ($file in 'node.exe', 'npm.cmd', 'npx.cmd') {
        if (!(Test-Path -LiteralPath (Join-Path $nodeDir $file) -PathType Leaf)) {
            throw "fnm 默认版本缺少 $file。"
        }
    }
    $nodeDir
}

function Set-CodexToolEnvironment {
    param(
        [string]$ConfigPath,
        [string[]]$ToolDirectories,
        [string]$GradleCache
    )

    $exists = Test-Path -LiteralPath $ConfigPath -PathType Leaf
    $original = if ($exists) { [IO.File]::ReadAllText($ConfigPath) } else { '' }
    $newline = if ($original.Contains("`r`n")) { "`r`n" } else { [Environment]::NewLine }
    $header = '(?m)^[ \t]*\[shell_environment_policy[ \t]*\.[ \t]*set\][ \t]*(?:#[^\r\n]*)?(?:\r?\n|$)'
    $table = [regex]::Match($original, $header)
    $body = ''
    $suffix = ''
    if ($table.Success) {
        $body = $original.Substring($table.Index + $table.Length)
        $nextTable = [regex]::Match($body, '(?m)^[ \t]*\[\[?[^\r\n]+\]')
        if ($nextTable.Success) {
            $suffix = $body.Substring($nextTable.Index)
            $body = $body.Substring(0, $nextTable.Index)
        }
        $prefix = $original.Substring(0, $table.Index + $table.Length).TrimEnd("`r", "`n") + $newline
    } else {
        # Inline and dotted TOML definitions could collide with a new table.
        $parent = [regex]::Match($original, '(?m)^[ \t]*\[shell_environment_policy\][^\r\n]*\r?\n(?<body>(?:(?!^[ \t]*\[)[\s\S])*)')
        if ($original -match '(?m)^[ \t]*shell_environment_policy[ \t]*(?:\.|=)|^[ \t]*\[[^\r\n]*["'']shell_environment_policy["'']' -or
            $parent.Groups['body'].Value -match '(?m)^[ \t]*(?:set|"set"|''set'')[ \t]*(?:\.|=)') {
            throw "请检查 $ConfigPath 中已有的 shell_environment_policy.set 写法。"
        }
        $prefix = $original.TrimEnd("`r", "`n")
        if ($prefix) { $prefix += $newline + $newline }
        $prefix += '[shell_environment_policy.set]' + $newline
    }

    $pathKey = '(?im)^[ \t]*(?:PATH|"PATH"|''PATH'')[ \t]*=[ \t]*(?<value>[^\r\n]*)'
    $cacheKey = '(?im)^[ \t]*(?:GRADLE_USER_HOME|"GRADLE_USER_HOME"|''GRADLE_USER_HOME'')[ \t]*=[ \t]*(?<value>[^\r\n]*)'
    $stringValue = '^(?<text>"(?:[^"\\]|\\.)*"|''[^'']*'')[ \t]*(?:#.*)?$'
    $pathMatch = [regex]::Match($body, $pathKey)
    $previousPath = ''
    foreach ($key in $pathKey, $cacheKey) {
        foreach ($entry in [regex]::Matches($body, $key)) {
            if ($entry.Groups['value'].Value -notmatch $stringValue) {
                throw "请检查 $ConfigPath 中 PATH 或 GRADLE_USER_HOME 的写法。"
            }
        }
    }
    if ($pathMatch.Success) {
        $encoded = [regex]::Match($pathMatch.Groups['value'].Value, $stringValue).Groups['text'].Value
        $previousPath = if ($encoded.StartsWith("'")) { $encoded.Substring(1, $encoded.Length - 2) } else { ConvertFrom-Json -InputObject $encoded }
    }

    $paths = $ToolDirectories + @($previousPath -split ';') + @($env:Path -split ';')
    $preferredPath = ($paths | Where-Object {
        $_ -and $_ -ne $env:FNM_MULTISHELL_PATH -and $_ -notlike '*\fnm_multishells\*' -and $_ -notlike '*\.codex\tmp\arg0-windows\*'
    } | Select-Object -Unique) -join ';'
    foreach ($key in $pathKey, $cacheKey) {
        $body = [regex]::Replace($body, $key + '(?:\r?\n|$)', '')
    }
    $overrides = @(
        'PATH = ' + (ConvertTo-Json -InputObject $preferredPath -Compress)
        'GRADLE_USER_HOME = ' + (ConvertTo-Json -InputObject $GradleCache -Compress)
    ) -join $newline
    $updated = $prefix + $overrides + $newline + $body + $suffix
    if ($updated -ceq $original) { return }

    $configDir = Split-Path -Parent $ConfigPath
    $null = New-Item -ItemType Directory -Path $configDir -Force
    $temporary = Join-Path $configDir ('.config-{0}.tmp' -f [guid]::NewGuid())
    try {
        [IO.File]::WriteAllText($temporary, $updated, [Text.UTF8Encoding]::new($false))
        if ($exists) {
            if ([IO.File]::ReadAllText($ConfigPath) -cne $original) {
                throw "Codex 配置在安装期间有变化，请重跑脚本。"
            }
            [IO.File]::Replace($temporary, $ConfigPath, [NullString]::Value)
        } else {
            [IO.File]::Move($temporary, $ConfigPath)
        }
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
    }
}

$profileLoader = @'
# >>> win11-dev-setup >>>
$win11DevConfig = Join-Path $env:LOCALAPPDATA 'Win11DevSetup\shell.ps1'
if (Test-Path -LiteralPath $win11DevConfig) { . $win11DevConfig }
# <<< win11-dev-setup <<<
'@

$shellConfig = @'
function Use-Jdk {
    param([Parameter(Mandatory)][ValidateSet(11, 17, 21)][int]$Version)
    if (!(Get-Command scoop -ErrorAction SilentlyContinue)) { throw '找不到 Scoop。' }
    $jdkHome = & scoop prefix "temurin$Version-jdk" 2>$null | Select-Object -Last 1
    if (!$jdkHome -or !(Test-Path -LiteralPath (Join-Path $jdkHome 'bin\java.exe'))) {
        throw "找不到 Scoop 的 Temurin $Version。"
    }
    $previousBin = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin' }
    $jdkBin = Join-Path $jdkHome 'bin'
    $env:JAVA_HOME = $jdkHome
    $otherPaths = $env:Path -split ';' | Where-Object { $_ -and $_ -ne $jdkBin -and $_ -ne $previousBin }
    $env:Path = (@($jdkBin) + @($otherPaths)) -join ';'
}

if (Get-Command scoop -ErrorAction SilentlyContinue) {
    $preferredJdk = [Environment]::GetEnvironmentVariable('WIN11_DEV_DEFAULT_JDK', 'User')
    if ($preferredJdk -in @('11', '17', '21')) {
        try { Use-Jdk -Version $preferredJdk } catch { Write-Warning $_.Exception.Message }
    }
}
if (Get-Command fnm.exe -ErrorAction SilentlyContinue) {
    fnm.exe env --use-on-cd --shell powershell | Out-String | Invoke-Expression
}
'@

try { Initialize-Scoop } catch {
    Write-Warning "Scoop 初始化失败：$($_.Exception.Message)"
    exit 1
}

Invoke-Step 'Git' { Add-ScoopPackage 'main/git' }
Invoke-Step '7-Zip' { Add-ScoopPackage 'main/7zip' }

foreach ($bucket in 'java', 'extras') {
    Invoke-Step "Scoop bucket: $bucket" {
        $buckets = @(scoop bucket list)
        if ($LASTEXITCODE -ne 0) { throw '读取 Scoop bucket 列表失败。' }
        if ($bucket -notin $buckets.Name) { Invoke-Checked 'scoop' @('bucket', 'add', $bucket) }
    }
}

Invoke-Step 'Notepad++' { Add-ScoopPackage 'extras/notepadplusplus' }
Invoke-Step 'Dism++' { Add-ScoopPackage 'extras/dismplusplus' }

foreach ($version in $jdkPackages) {
    Invoke-Step "Temurin JDK $version" { Add-ScoopPackage "java/temurin$version-jdk" }
}
Invoke-Step "默认 JDK $DefaultJdk" {
    $jdkHome = & scoop prefix "temurin$DefaultJdk-jdk" | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0 -or !$jdkHome -or !(Test-Path -LiteralPath (Join-Path $jdkHome 'bin\java.exe'))) {
        throw "Temurin $DefaultJdk 不可用。"
    }
    Invoke-Checked 'scoop' @('reset', "temurin$DefaultJdk-jdk")
    [Environment]::SetEnvironmentVariable('WIN11_DEV_DEFAULT_JDK', "$DefaultJdk", 'User')
}

foreach ($package in 'main/maven', 'main/gradle', 'extras/springboot', 'main/fnm', 'main/uv') {
    Invoke-Step $package { Add-ScoopPackage $package }
}

Invoke-Step 'PowerShell 配置' {
    $config = Join-Path $env:LOCALAPPDATA 'Win11DevSetup\shell.ps1'
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $config) -Force
    [IO.File]::WriteAllText($config, $shellConfig, [Text.UTF8Encoding]::new($true))
    $profilePath = $PROFILE.CurrentUserAllHosts
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $profilePath) -Force
    if (!(Test-Path -LiteralPath $profilePath)) {
        Set-Content -LiteralPath $profilePath -Value $profileLoader -Encoding UTF8
    } elseif (!(Select-String -LiteralPath $profilePath -Pattern '# >>> win11-dev-setup >>>' -SimpleMatch -Quiet)) {
        Add-Content -LiteralPath $profilePath -Value ([Environment]::NewLine + $profileLoader)
    }
}

if (!$NoMirrors) {
    Invoke-Step 'Maven 阿里云镜像' {
        Write-NewConfig (Join-Path $HOME '.m2\settings.xml') @'
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">
  <mirrors>
    <mirror>
      <id>aliyun</id>
      <mirrorOf>central</mirrorOf>
      <url>https://maven.aliyun.com/repository/public</url>
    </mirror>
  </mirrors>
</settings>
'@
    }
    Invoke-Step 'Gradle 阿里云镜像' {
        $gradleHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $HOME '.gradle' }
        Write-NewConfig (Join-Path $gradleHome 'init.d\win11-dev-mirrors.gradle') @'
def applyMirrors = { repositories ->
    repositories.withType(org.gradle.api.artifacts.repositories.MavenArtifactRepository).all { repo ->
        def url = repo.url?.toString()?.replaceAll('/+$', '')
        switch (url) {
            case 'https://repo.maven.apache.org/maven2':
            case 'https://repo1.maven.org/maven2':
                repo.url = 'https://maven.aliyun.com/repository/public'
                break
            case 'https://dl.google.com/dl/android/maven2':
            case 'https://maven.google.com':
                repo.url = 'https://maven.aliyun.com/repository/google'
                break
            case 'https://plugins.gradle.org/m2':
                repo.url = 'https://maven.aliyun.com/repository/gradle-plugin'
                break
        }
    }
}
gradle.settingsEvaluated { settings ->
    if (settings.hasProperty('dependencyResolutionManagement')) {
        applyMirrors(settings.dependencyResolutionManagement.repositories)
    }
}
gradle.beforeProject { project ->
    applyMirrors(project.repositories)
}
'@
    }
    Invoke-Step 'uv 清华 PyPI 镜像' {
        Set-UserDefault 'UV_DEFAULT_INDEX' 'https://pypi.tuna.tsinghua.edu.cn/simple'
    }
}

Invoke-Step 'Node.js LTS (fnm)' {
    $fnmDir = [Environment]::GetEnvironmentVariable('FNM_DIR', 'User')
    if ($fnmDir) { $env:FNM_DIR = $fnmDir }
    $fnmInit = & fnm.exe env --shell powershell | Out-String
    if ($LASTEXITCODE -ne 0 -or !$fnmInit.Trim()) { throw 'fnm 初始化失败。' }
    Invoke-Expression $fnmInit
    Invoke-Checked 'fnm.exe' @('install', '--lts')
    Invoke-Checked 'fnm.exe' @('default', 'lts-latest')
    Invoke-Checked 'fnm.exe' @('use', 'lts-latest')
    Add-UserPath -Paths @(Get-FnmDefaultNodeDirectory) -Prepend
    if (!$NoMirrors) {
        $npmRegistry = & npm.cmd config get registry
        if ($LASTEXITCODE -ne 0) { throw '读取 npm registry 失败。' }
        if ($npmRegistry -eq 'https://registry.npmjs.org/') {
            Invoke-Checked 'npm.cmd' @('config', 'set', 'registry', 'https://registry.npmmirror.com', '--location=user')
        } else {
            Write-Host "保留 npm registry: $npmRegistry"
        }
    }
}

Invoke-Step 'Python 3.12 / 3.11 (uv)' {
    foreach ($name in 'UV_PYTHON_INSTALL_DIR', 'UV_PYTHON_BIN_DIR', 'UV_TOOL_DIR', 'UV_TOOL_BIN_DIR', 'UV_CACHE_DIR') {
        $value = [Environment]::GetEnvironmentVariable($name, 'User')
        if ($value) { Set-Item -LiteralPath "Env:$name" -Value $value }
    }
    Invoke-Checked 'uv.exe' @('python', 'install', '3.12', '3.11')
}
Invoke-Step 'HTTPie (uv)' {
    Invoke-Checked 'uv.exe' @('tool', 'install', '--python', '3.12', 'httpie')
    $toolBin = & uv.exe tool dir --bin | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0 -or !$toolBin) { throw '无法获取 uv 工具目录。' }
    Add-UserPath @($toolBin)
}

Invoke-Step 'Android Studio' { Add-ScoopPackage 'extras/android-studio' }
Invoke-Step 'adb' { Add-ScoopPackage 'main/adb' }
Invoke-Step 'Android SDK 环境变量' {
    $sdkRoot = [Environment]::GetEnvironmentVariable('ANDROID_SDK_ROOT', 'User')
    if (!$sdkRoot) { $sdkRoot = $env:ANDROID_HOME }
    if (!$sdkRoot) { $sdkRoot = $env:ANDROID_SDK_ROOT }
    if (!$sdkRoot) { $sdkRoot = Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
    Set-UserDefault 'ANDROID_HOME' $sdkRoot
    Add-UserPath @('platform-tools', 'cmdline-tools\latest\bin', 'emulator' | ForEach-Object { Join-Path $env:ANDROID_HOME $_ })
}

foreach ($package in $cliPackages) {
    Invoke-Step $package { Add-ScoopPackage "main/$package" }
}

if (!$SkipGui) {
    foreach ($package in $guiPackages) {
        Invoke-Step $package { Add-ScoopPackage "extras/$package" }
    }
}
if ($IncludeDocker) {
    Invoke-Step 'Docker Desktop' { Install-WinGetPackage 'Docker.DockerDesktop' }
}

Invoke-Step 'Codex 开发环境' {
    Import-UserPath
    $nodeDir = Get-FnmDefaultNodeDirectory
    $python = & uv.exe --no-cache python find --managed-python 3.12 | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0 -or !$python -or !(Test-Path -LiteralPath $python -PathType Leaf)) {
        throw '找不到 uv 安装的 Python 3.12。'
    }

    $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
    $documents = [Environment]::GetFolderPath('MyDocuments')
    if (!$documents) { $documents = Join-Path $HOME 'Documents' }
    $gradleCache = Join-Path $documents 'Codex\.gradle-cache'
    $null = New-Item -ItemType Directory -Path $gradleCache -Force
    if (!$NoMirrors) {
        $gradleHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $HOME '.gradle' }
        $mirror = 'init.d\win11-dev-mirrors.gradle'
        $source = Join-Path $gradleHome $mirror
        if (Test-Path -LiteralPath $source -PathType Leaf) {
            Write-NewConfig (Join-Path $gradleCache $mirror) ([IO.File]::ReadAllText($source).TrimEnd())
        }
    }
    Set-CodexToolEnvironment -ConfigPath (Join-Path $codexHome 'config.toml') -ToolDirectories @($nodeDir, (Split-Path -Parent $python)) -GradleCache $gradleCache
    Write-Host '重启 Codex 后可运行 node --version、npm --version、python --version 和 gradle --version。'
}

Write-Host '请重新打开 PowerShell，再运行 java -version、mvn -v、gradle -v、spring --version、node -v、uv python list 和 adb version。'
Write-Host '若 Windows PowerShell 5.1 拦截 npm.ps1 或 npx.ps1，可直接运行 npm.cmd 和 npx.cmd。'
Write-Host '在 PowerShell 中运行 Use-Jdk 11、Use-Jdk 17 或 Use-Jdk 21 可切换当前会话的 JDK。'
Write-Host '首次打开 Android Studio 时，按向导安装 SDK。'
if ($IncludeDocker) { Write-Host 'Docker Desktop 首次启动时按界面提示完成 WSL 2 配置。' }
if ($failures.Count) {
    Write-Warning ("失败项（可重跑脚本）：" + ($failures -join ', '))
    exit 1
}
Write-Host '安装步骤已完成。' -ForegroundColor Green
