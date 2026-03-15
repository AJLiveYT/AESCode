[CmdletBinding()]
param(
    [string]$RepoRoot = "M:\Users\andre\OneDrive\Documents\GitHub\AESCode",
    [string]$ZipPath  = "C:\Users\andre\Downloads\AESCode_roblox_starter.zip"
)

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Ensure-Folder {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
        Write-Host "Created: $Path" -ForegroundColor Green
    }
    else {
        Write-Host "Exists:   $Path" -ForegroundColor DarkGray
    }
}

function Copy-FolderContents {
    param(
        [string]$Source,
        [string]$Destination
    )

    if (-not (Test-Path -LiteralPath $Source)) {
        throw "Source path not found: $Source"
    }

    Ensure-Folder -Path $Destination

    Get-ChildItem -LiteralPath $Source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $Destination -Recurse -Force
        Write-Host "Copied:   $($_.FullName) -> $Destination" -ForegroundColor Yellow
    }
}

Write-Step "Validating paths"

if (-not (Test-Path -LiteralPath $RepoRoot)) {
    throw "Repo root does not exist: $RepoRoot"
}

if (-not (Test-Path -LiteralPath $ZipPath)) {
    throw "Zip file does not exist: $ZipPath"
}

$repoRootResolved = (Resolve-Path -LiteralPath $RepoRoot).Path
$zipPathResolved  = (Resolve-Path -LiteralPath $ZipPath).Path

Write-Host "RepoRoot: $repoRootResolved"
Write-Host "ZipPath:  $zipPathResolved"

Write-Step "Creating repo folder structure"

$pathsToCreate = @(
    (Join-Path $repoRootResolved "docs"),
    (Join-Path $repoRootResolved "src"),
    (Join-Path $repoRootResolved "src\ReplicatedStorage"),
    (Join-Path $repoRootResolved "src\ReplicatedStorage\Shared"),
    (Join-Path $repoRootResolved "src\ReplicatedStorage\Shared\Configs"),
    (Join-Path $repoRootResolved "src\ReplicatedStorage\Shared\Util"),
    (Join-Path $repoRootResolved "src\ReplicatedStorage\Remotes"),
    (Join-Path $repoRootResolved "src\ServerScriptService"),
    (Join-Path $repoRootResolved "src\ServerScriptService\Services"),
    (Join-Path $repoRootResolved "src\StarterPlayer"),
    (Join-Path $repoRootResolved "src\StarterPlayer\StarterPlayerScripts"),
    (Join-Path $repoRootResolved "src\Workspace"),
    (Join-Path $repoRootResolved "src\Workspace\Ignore")
)

foreach ($path in $pathsToCreate) {
    Ensure-Folder -Path $path
}

Write-Step "Extracting zip package"

$tempRoot = Join-Path $env:TEMP ("AESCode_Extract_" + [guid]::NewGuid().ToString("N"))
Ensure-Folder -Path $tempRoot

Expand-Archive -LiteralPath $zipPathResolved -DestinationPath $tempRoot -Force
Write-Host "Extracted to: $tempRoot" -ForegroundColor Green

$packageRoot = Join-Path $tempRoot "aes_package"
if (-not (Test-Path -LiteralPath $packageRoot)) {
    throw "Expected package root not found: $packageRoot"
}

Write-Step "Copying package contents into repo"

# Root docs/readme
$readmeSource = Join-Path $packageRoot "README.md"
if (Test-Path -LiteralPath $readmeSource) {
    Copy-Item -LiteralPath $readmeSource -Destination (Join-Path $repoRootResolved "README.md") -Force
    Write-Host "Copied:   README.md" -ForegroundColor Yellow
}

Copy-FolderContents -Source (Join-Path $packageRoot "docs") -Destination (Join-Path $repoRootResolved "docs")

# Source tree
Copy-FolderContents -Source (Join-Path $packageRoot "src\ReplicatedStorage\Shared\Configs") `
                    -Destination (Join-Path $repoRootResolved "src\ReplicatedStorage\Shared\Configs")

Copy-FolderContents -Source (Join-Path $packageRoot "src\ReplicatedStorage\Shared\Util") `
                    -Destination (Join-Path $repoRootResolved "src\ReplicatedStorage\Shared\Util")

Copy-FolderContents -Source (Join-Path $packageRoot "src\ServerScriptService\Services") `
                    -Destination (Join-Path $repoRootResolved "src\ServerScriptService\Services")

$mainServerSource = Join-Path $packageRoot "src\ServerScriptService\Main.server.lua"
if (Test-Path -LiteralPath $mainServerSource) {
    Copy-Item -LiteralPath $mainServerSource `
              -Destination (Join-Path $repoRootResolved "src\ServerScriptService\Main.server.lua") `
              -Force
    Write-Host "Copied:   Main.server.lua" -ForegroundColor Yellow
}

$uiControllerSource = Join-Path $packageRoot "src\StarterPlayer\StarterPlayerScripts\UIController.client.lua"
if (Test-Path -LiteralPath $uiControllerSource) {
    Copy-Item -LiteralPath $uiControllerSource `
              -Destination (Join-Path $repoRootResolved "src\StarterPlayer\StarterPlayerScripts\UIController.client.lua") `
              -Force
    Write-Host "Copied:   UIController.client.lua" -ForegroundColor Yellow
}

Write-Step "Creating helper file for Studio object setup"

$studioTodoPath = Join-Path $repoRootResolved "docs\STUDIO_OBJECTS_TO_CREATE.txt"
@"
Create these manually in Roblox Studio Explorer:

ReplicatedStorage
  Shared
    Configs
    Util
  Remotes

ServerScriptService
  Services
  Main

StarterPlayer
  StarterPlayerScripts
    UIController

Workspace
  Ignore

Then paste/import these files from the repo:

ReplicatedStorage > Shared > Configs
  src\ReplicatedStorage\Shared\Configs\*.lua

ReplicatedStorage > Shared > Util
  src\ReplicatedStorage\Shared\Util\*.lua

ServerScriptService > Services
  src\ServerScriptService\Services\*.lua

ServerScriptService > Main
  src\ServerScriptService\Main.server.lua

StarterPlayer > StarterPlayerScripts > UIController
  src\StarterPlayer\StarterPlayerScripts\UIController.client.lua

Also enable:
Home > Game Settings > Security > Enable Studio Access to API Services
"@ | Set-Content -LiteralPath $studioTodoPath -Encoding UTF8

Write-Host "Created:  $studioTodoPath" -ForegroundColor Green

Write-Step "Done"

Write-Host "Your repo has been prepared at:" -ForegroundColor Green
Write-Host $repoRootResolved -ForegroundColor White

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Review the files in the repo"
Write-Host "2. Commit them to GitHub"
Write-Host "3. Create the matching objects in Roblox Studio"
Write-Host "4. Paste/import the script contents into Studio"
Write-Host "5. Enable API Services in Studio for DataStore testing"