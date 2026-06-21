$ErrorActionPreference = "Stop"
$ProjectDir = $PSScriptRoot

Write-Host "============================================="
Write-Host " Setting up Local Environment for Ship_Paper "
Write-Host "============================================="

# 1. Download and install R locally
$RInstallerUrls = @(
    "https://cran.r-project.org/bin/windows/base/R-4.6.0-win.exe",
    "https://cran.r-project.org/bin/windows/base/old/4.6.0/R-4.6.0-win.exe",
    "https://cran.r-project.org/bin/windows/base/R-4.5.3-win.exe",
    "https://cran.r-project.org/bin/windows/base/R-4.4.1-win.exe",
    "https://cran.r-project.org/bin/windows/base/old/4.4.1/R-4.4.1-win.exe",
    "https://cran.r-project.org/bin/windows/base/R-4.4.2-win.exe",
    "https://cran.r-project.org/bin/windows/base/R-release.exe"
)
$RInstallerPath = Join-Path $ProjectDir "R-installer.exe"
$RLocalDir = Join-Path $ProjectDir "R_local"

if (-Not (Test-Path $RLocalDir)) {
    Write-Host "Downloading R installer..."
    $success = $false
    foreach ($url in $RInstallerUrls) {
        try {
            Write-Host "Trying $url ..."
            Invoke-WebRequest -Uri $url -OutFile $RInstallerPath -ErrorAction Stop
            $success = $true
            break
        } catch {
            Write-Host "Not found at $url, trying next..."
        }
    }
    
    if (-Not $success) {
        throw "Could not download R from any known URLs."
    }

    Write-Host "Installing R locally to $RLocalDir (this may take a few minutes)..."
    Start-Process -FilePath $RInstallerPath -ArgumentList "/VERYSILENT", "/DIR=$RLocalDir" -Wait -NoNewWindow
    Write-Host "Cleaning up R installer..."
    Remove-Item $RInstallerPath
} else {
    Write-Host "R is already installed at $RLocalDir."
}

# 2. Setup R local library and .Renviron
$RLibsDir = Join-Path $ProjectDir "R_libs"
if (-Not (Test-Path $RLibsDir)) {
    New-Item -ItemType Directory -Path $RLibsDir | Out-Null
}

$RenvironPath = Join-Path $ProjectDir ".Renviron"
$RLibsDirUnix = $RLibsDir -replace "\\", "/"
Set-Content -Path $RenvironPath -Value "R_LIBS_USER=""$RLibsDirUnix"""

# 3. Download uv for Python
$UvExePath = Join-Path $ProjectDir "uv.exe"
if (-Not (Test-Path $UvExePath)) {
    Write-Host "Downloading uv package manager..."
    Invoke-WebRequest -Uri "https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-pc-windows-msvc.zip" -OutFile "uv.zip"
    Expand-Archive -Path "uv.zip" -DestinationPath "uv_extracted" -Force
    Move-Item -Path "uv_extracted\uv.exe" -Destination $UvExePath -Force
    Remove-Item -Path "uv.zip"
    Remove-Item -Path "uv_extracted" -Recurse -Force
}

# 4. Set up Python with uv
Write-Host "Setting up Python environment using uv..."
$VenvDir = Join-Path $ProjectDir ".venv"
if (-Not (Test-Path $VenvDir)) {
    & $UvExePath venv --python 3.10 $VenvDir
}

# 5. Modify Activation script to include R_HOME
$ActivateScript = Join-Path $VenvDir "Scripts\activate.ps1"
if (Test-Path $ActivateScript) {
    $RHomeAdd = "`n`$env:R_HOME = `"$RLocalDir`""
    if (-Not ((Get-Content $ActivateScript) -match "R_HOME")) {
        Add-Content -Path $ActivateScript -Value $RHomeAdd
    }
}

# 6. Install Python packages
Write-Host "Installing Python dependencies..."
& $UvExePath pip install numpy scipy pandas matplotlib platypus-opt pymoo pymetaheuristic rpy2 jupyter notebook nbformat PyMuPDF pyproj

# 7. Install R packages INLA and Matrix
Write-Host "Installing R packages INLA and Matrix into $RLibsDir..."
$RScriptExe = Join-Path $RLocalDir "bin\Rscript.exe"
$RInstallScript = @"
options(timeout = 600)
options(repos = c(CRAN = 'https://cloud.r-project.org/'))

if (!requireNamespace('BiocManager', quietly = TRUE)) {
  install.packages('BiocManager', lib='$RLibsDirUnix')
}
# R-INLA requires these Bioconductor packages which are not on standard CRAN
BiocManager::install(c('graph', 'Rgraphviz'), update = FALSE, ask = FALSE, lib='$RLibsDirUnix')

if (!requireNamespace('Matrix', quietly = TRUE)) {
  install.packages('Matrix', lib='$RLibsDirUnix')
}
if (!requireNamespace('INLA', quietly = TRUE)) {
  install.packages('INLA', repos=c(getOption('repos'), INLA='https://inla.r-inla-download.org/R/testing'), dep=TRUE, lib='$RLibsDirUnix')
}
"@
$RInstallScriptPath = Join-Path $ProjectDir "install_packages.R"
Set-Content -Path $RInstallScriptPath -Value $RInstallScript
$env:R_HOME = $RLocalDir
& $RScriptExe $RInstallScriptPath
Remove-Item $RInstallScriptPath

# 8. Create .env file for VS Code Jupyter
Write-Host "Creating .env file for VS Code..."
$DotEnvPath = Join-Path $ProjectDir ".env"
Set-Content -Path $DotEnvPath -Value "R_HOME=$RLocalDir"

Write-Host "============================================="
Write-Host " Setup Complete! "
Write-Host " To start, activate the environment: "
Write-Host " .\.venv\Scripts\activate.ps1 "
Write-Host " Then launch the notebook: "
Write-Host " jupyter notebook "
Write-Host "============================================="
