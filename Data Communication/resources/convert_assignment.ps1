<#
  convert_assignment.ps1
  Converts resources/Assignment.docx -> resources/Assignment.pdf
  Tries Microsoft Word COM first; if not available, attempts LibreOffice (soffice) conversion.

  Usage: In PowerShell run:
    .\tools\convert_assignment.ps1

  Output: resources/Assignment.pdf (overwrites if exists)
#>
$cwd = Split-Path -Parent $MyInvocation.MyCommand.Path
$resources = Join-Path $cwd '..\resources' | Resolve-Path -Relative
$docx = Join-Path $resources 'Assignment.docx'
$pdf  = Join-Path $resources 'Assignment.pdf'

if (-not (Test-Path $docx)){
  Write-Error "Input file not found: $docx"
  exit 1
}

Write-Output "Converting: $docx -> $pdf"

try{
  # Try Word COM automation (Windows)
  $word = New-Object -ComObject Word.Application -ErrorAction Stop
  $word.Visible = $false
  $doc = $word.Documents.Open((Resolve-Path $docx).Path)
  $wdFormatPDF = 17
  $doc.SaveAs([ref] (Resolve-Path $pdf).Path, [ref] $wdFormatPDF)
  $doc.Close()
  $word.Quit()
  Write-Output "Saved PDF: $pdf"
  exit 0
} catch {
  Write-Warning "Word automation failed or not available. Trying LibreOffice (soffice) if installed..."
}

# Try LibreOffice headless conversion
$soffice = Get-Command soffice -ErrorAction SilentlyContinue
if ($soffice) {
  & $soffice --headless --convert-to pdf --outdir (Split-Path (Resolve-Path $pdf).Path) (Resolve-Path $docx).Path
  if (Test-Path $pdf) { Write-Output "Saved PDF: $pdf"; exit 0 }
}

Write-Error "Conversion failed. Install Microsoft Word or LibreOffice, or convert manually."
exit 2
