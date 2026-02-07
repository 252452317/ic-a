# 编译 Ink Canvas Artistry 项目
# 保存为 build.ps1 后执行: .\build.ps1

param(
    [string]$ProjectPath = "C:\Users\HiteVision\Documents\karaoke\ica\Ink-Canvas-Artistry-master",
    [string]$Configuration = "Release"
)

$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-Info { param($msg) Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Success { param($msg) Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Error { param($msg) Write-Host "[ERR] $msg" -ForegroundColor Red }

# 1. 检查 .NET SDK
Write-Info "检查 .NET SDK..."
try {
    $dotnetVersion = dotnet --version
    Write-Success "检测到 .NET SDK: $dotnetVersion"
} catch {
    Write-Error "未找到 dotnet CLI。请先安装 .NET 8.0 SDK 或更高版本:"
    Write-Host "https://dotnet.microsoft.com/download" -ForegroundColor Yellow
    exit 1
}

# 2. 定位项目文件
Write-Info "查找项目文件..."
$slnFile = Get-ChildItem -Path $ProjectPath -Filter "*.sln" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
$csprojFile = Get-ChildItem -Path $ProjectPath -Filter "*.csproj" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if ($slnFile) {
    $target = $slnFile.FullName
    Write-Success "找到解决方案: $($slnFile.Name)"
} elseif ($csprojFile) {
    $target = $csprojFile.FullName
    Write-Success "找到项目文件: $($csprojFile.Name)"
} else {
    Write-Error "未找到 .sln 或 .csproj 文件"
    exit 1
}

# 3. 还原 NuGet 包
Write-Info "还原 NuGet 包..."
dotnet restore "$target" --verbosity quiet
if ($LASTEXITCODE -ne 0) {
    Write-Error "包还原失败"
    exit 1
}
Write-Success "包还原完成"

# 4. 编译项目
Write-Info "开始编译 [$Configuration]..."
dotnet build "$target" --configuration $Configuration --no-restore

if ($LASTEXITCODE -eq 0) {
    Write-Success "编译成功!"
    
    # 5. 查找输出目录
    $projectDir = if ($slnFile) { $slnFile.DirectoryName } else { $csprojFile.DirectoryName }
    $binPath = Join-Path $projectDir "Ink Canvas\bin\$Configuration"
    
    if (Test-Path $binPath) {
        Write-Host "`n输出目录:" -ForegroundColor Cyan
        Write-Host $binPath -ForegroundColor White
        
        $exe = Get-ChildItem -Path $binPath -Filter "*.exe" -Recurse | Select-Object -First 1
        if ($exe) {
            Write-Host "`n可执行文件:" -ForegroundColor Green
            Write-Host $exe.FullName -ForegroundColor White
        }
    }
} else {
    Write-Error "编译失败 (代码: $LASTEXITCODE)"
    exit 1
}

Write-Host "`n按任意键退出..." -NoNewline
$null = [System.Console]::ReadKey()