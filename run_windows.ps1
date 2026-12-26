# Run from repository root in Windows PowerShell.
$ErrorActionPreference = "Stop"
py -3 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Unable to create Python virtual environment" }
$python = ".\.venv\Scripts\python.exe"
$rfbrowser = ".\.venv\Scripts\rfbrowser.exe"
& $python -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw "Python dependency installation failed" }
& $rfbrowser init chromium
if ($LASTEXITCODE -ne 0) { throw "Chromium installation failed" }
& $python -m robot --dryrun --outputdir results-dryrun tests
if ($LASTEXITCODE -ne 0) { throw "Robot dry run failed" }
& $python -m robot --outputdir results tests
if ($LASTEXITCODE -ne 0) { throw "Robot E2E tests failed; check results/log.html" }
Write-Host "SUCCESS: See results/report.html for actual test summary"
