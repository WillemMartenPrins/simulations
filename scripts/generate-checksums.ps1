#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Generates SHA256 checksum files for all deployment artifacts
    
.DESCRIPTION
    Scans devices/, algorithms/, and rules/ folders for deployment files
    and generates corresponding .sha256 files with LF line endings.
    
    NOTE: CI/CD workflows automatically generate .sha256 files during the build process.
    This script is provided for local validation and testing purposes.
    
.PARAMETER TargetDir
    Optional. Specific directory name to process (e.g., 'sample-device', 'example-algorithm')
    If not specified, processes all directories.
    
.PARAMETER BasePath
    Optional. Base path of the repository. Defaults to parent of script directory.
    
.EXAMPLE
    .\scripts\generate-checksums.ps1
    Processes all deployment files in devices/, algorithms/, and rules/
    
.EXAMPLE
    .\scripts\generate-checksums.ps1 -TargetDir sample-device
    Only processes files in directories matching 'sample-device'
    
.EXAMPLE
    .\scripts\generate-checksums.ps1 -TargetDir devices/sample-device
    Only processes files in devices/sample-device/
    
.NOTES
    Run this before committing deployment files to ensure .sha256 files are up-to-date
#>

param(
    [string]$TargetDir = "",
    [string]$BasePath = $PSScriptRoot + "\.."
)

$ErrorActionPreference = "Stop"

function Get-NormalizedSHA256 {
    param([string]$FilePath)
    
    $content = Get-Content -Path $FilePath -Raw
    $contentLF = $content -replace "`r`n", "`n"
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($contentLF)
    
    $sha256 = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $sha256.ComputeHash($bytes)
    $hash = [System.BitConverter]::ToString($hashBytes) -replace '-', ''
    
    return $hash.ToLower()
}

function Update-ChecksumFile {
    param(
        [string]$JsonFile
    )
    
    Write-Host "Processing: $JsonFile" -ForegroundColor Cyan
    
    $hash = Get-NormalizedSHA256 -FilePath $JsonFile
    $checksumFile = "$JsonFile.sha256"
    
    Set-Content -Path $checksumFile -Value $hash -NoNewline -Encoding UTF8
    
    Write-Host "  SHA256: $hash" -ForegroundColor Green
    Write-Host "  Written to: $checksumFile" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=== Generating SHA256 Checksums ===" -ForegroundColor Yellow
Write-Host "Base path: $BasePath" -ForegroundColor Gray

if ($TargetDir) {
    Write-Host "Target: $TargetDir" -ForegroundColor Cyan
} else {
    Write-Host "Target: All directories" -ForegroundColor Gray
}
Write-Host ""

$patterns = @(
    "*-task-defn.json",
    "algorithm-config.json",
    "*-rule-config.json",
    "*.drl"
)

$folders = @("devices", "algorithm", "rules")

$processedCount = 0

foreach ($folder in $folders) {
    $folderPath = Join-Path $BasePath $folder
    
    if (Test-Path $folderPath) {
        foreach ($pattern in $patterns) {
            $files = Get-ChildItem -Path $folderPath -Filter $pattern -Recurse -File
            
            foreach ($file in $files) {
                # If TargetDir is specified, filter by directory name
                if ($TargetDir) {
                    $normalizedTarget = $TargetDir -replace '[/\\]', '\'
                    $fileDir = $file.DirectoryName
                    
                    # Check if file path contains the target directory
                    if ($fileDir -notlike "*$normalizedTarget*") {
                        continue
                    }
                }
                
                Update-ChecksumFile -JsonFile $file.FullName
                $processedCount++
            }
        }
    }
}

Write-Host ""
Write-Host "Processed $processedCount file(s)" -ForegroundColor Green
Write-Host "All .sha256 files are ready for commit" -ForegroundColor Green
