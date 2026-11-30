<#
.SYNOPSIS
  Renders the seven D2 memory maps to SVG and prints the booklet PDF
  (page 1 = A3 landscape, pages 2-7 = A4 landscape).

.EXAMPLE
  .\build.ps1                      # render SVGs + build PDF
  .\build.ps1 -SvgOnly             # only re-render the SVGs
  .\build.ps1 -D2 "C:\Tools\d2.exe"
#>
param(
  [string]$D2 = "d2",
  [switch]$SvgOnly
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$src  = Join-Path $root "d2"
$out  = Join-Path $root "svg"
New-Item -ItemType Directory -Force -Path $out | Out-Null

Write-Host "Using D2: $(& $D2 --version)"

# 1) D2 -> SVG. Every page imports d2\_style.d2 (shared colours, arrow styles).
Get-ChildItem $src -Filter "0*.d2" | Sort-Object Name | ForEach-Object {
  $svg = Join-Path $out ($_.BaseName + ".svg")
  Write-Host "Rendering $($_.Name) -> svg\$($_.BaseName).svg"
  & $D2 --layout=elk --pad=24 $_.FullName $svg
  if ($LASTEXITCODE -ne 0) { throw "D2 failed on $($_.Name)" }
}
if ($SvgOnly) { return }

# 2) booklet.html -> PDF with headless Edge (or Chrome).
$candidates = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$browser = $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $browser) { throw "Edge/Chrome not found. Open booklet.html and print to PDF manually (margins: None, background graphics: on)." }

$pdf  = Join-Path $root "DNS_AZ104_Memory_Map_Booklet.pdf"
$uri  = ([System.Uri](Join-Path $root "booklet.html")).AbsoluteUri
$prof = Join-Path $env:TEMP ("d2booklet_" + [guid]::NewGuid())   # separate profile so an open Edge window is not reused
$argList = @("--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--print-to-pdf-no-header",
          "--allow-file-access-from-files", "--user-data-dir=`"$prof`"", "--print-to-pdf=`"$pdf`"", $uri)
Write-Host "Printing PDF with $browser"
Start-Process -FilePath $browser -ArgumentList $argList -Wait -NoNewWindow
Remove-Item -Recurse -Force $prof -ErrorAction SilentlyContinue
if (Test-Path $pdf) { Write-Host "Done: $pdf" } else { throw "PDF was not created." }
