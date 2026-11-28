param(
    [ValidateSet("1", "2", "3", "4", "all")]
    [string]$Tier = "all",
    [switch]$DryRun,
    [switch]$OpenGL,
    [string]$ReportJson = "",
    [string]$ReportMd = "",
    [string]$Filter = "",
    [switch]$StrictLeaks
)

$ErrorActionPreference = "Stop"

$GodotExe = "C:\Users\kmc13\Downloads\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe"
if (-not (Test-Path $GodotExe)) {
    Write-Error "Godot console executable not found at: $GodotExe"
    exit 2
}

$GodotProjectDir = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$OrigAppData = $env:APPDATA
$TempAppData = Join-Path ([System.IO.Path]::GetTempPath()) ("lanternbound_e2e_" + $PID + "_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$StdoutFile = Join-Path $TempAppData "e2e_stdout.log"
$StderrFile = Join-Path $TempAppData "e2e_stderr.log"

New-Item -ItemType Directory -Path $TempAppData -Force | Out-Null

try {
    $env:APPDATA = $TempAppData
    Write-Host "[run_e2e.ps1] Project: $GodotProjectDir"
    Write-Host "[run_e2e.ps1] Isolated APPDATA: $TempAppData"

    $GodotArgs = @()
    if ($OpenGL) {
        $GodotArgs += @("--rendering-driver", "opengl3")
    } else {
        $GodotArgs += @("--headless")
    }
    $GodotArgs += @("--path", $GodotProjectDir, "--script", "res://tests/e2e/run_e2e.gd", "--", "--tier=$Tier")

    if ($DryRun) {
        $GodotArgs += "--dry-run"
    }
    if ($OpenGL -and ($Tier -eq "all") -and (-not $DryRun)) {
        $GodotArgs += "--opengl-smoke"
    }
    if ($Filter -ne "") {
        $GodotArgs += "--filter=$Filter"
    }
    if ($ReportJson -ne "") {
        $GodotArgs += "--report-json=$ReportJson"
    }
    if ($ReportMd -ne "") {
        $GodotArgs += "--report-md=$ReportMd"
    }

    $QuotedArgs = $GodotArgs | ForEach-Object {
        if ($_ -match '[\s"]') {
            '"' + ($_ -replace '"', '\"') + '"'
        } else {
            $_
        }
    }

    $proc = Start-Process -FilePath $GodotExe -ArgumentList $QuotedArgs -NoNewWindow -Wait -PassThru -RedirectStandardOutput $StdoutFile -RedirectStandardError $StderrFile
    $exitCode = $proc.ExitCode

    if (Test-Path $StdoutFile) {
        Get-Content -Path $StdoutFile -Encoding UTF8 | ForEach-Object { Write-Host $_ }
    }
    $stderrLines = @()
    if (Test-Path $StderrFile) {
        $stderrLines = Get-Content -Path $StderrFile -Encoding UTF8
        if ($stderrLines.Count -gt 0) {
            Write-Host "`n--- STDERR ---" -ForegroundColor Yellow
            $stderrLines | ForEach-Object { Write-Host $_ -ForegroundColor Yellow }
        }
    }

    $leakLines = $stderrLines | Where-Object { $_ -match "ObjectDB instance.*leaked" }
    if ($leakLines -and $leakLines.Count -gt 0) {
        Write-Host "`n[run_e2e.ps1] WARNING: ObjectDB leak detected in stderr:" -ForegroundColor Yellow
        $leakLines | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        if ($StrictLeaks -and $exitCode -eq 0) {
            Write-Host "[run_e2e.ps1] Failing due to -StrictLeaks." -ForegroundColor Red
            $exitCode = 1
        }
    } else {
        Write-Host "`n[run_e2e.ps1] ObjectDB leak check: 0 leak warnings." -ForegroundColor Green
    }

    Write-Host "[run_e2e.ps1] Godot Exit Code: $exitCode"
    exit $exitCode
}
finally {
    $env:APPDATA = $OrigAppData
    if (Test-Path $TempAppData) {
        Remove-Item -Path $TempAppData -Recurse -Force -ErrorAction SilentlyContinue
    }
}
