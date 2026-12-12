\ = Get-Content -Path \"C:\Users\PC\Desktop\notes-app\lib\screens\scanner_screen.dart\" -Raw
\ = \ -replace '\\\\\\\\\\$\{', '\$\{'
\ = \ -replace \"'Camera error: \\\\\\\\\\$\{e.toString()\}'\", \"'Camera error: \$\{e.toString()}'\"
\ = \ -replace \"'Error: \\\\\\\\\\$\{e.toString()\}'\", \"'Error: \$\{e.toString()}'\"
\ = \ -replace \"'Processing failed: \\\\\\\\\\$\{e.toString()\}'\", \"'Processing failed: \$\{e.toString()}'\"
\ = \ -replace \"'Save \\\\\\\\\\$\{_batch.length} to book'\", \"'Save \$\{_batch.length} to book'\"
Set-Content -Path \"C:\Users\PC\Desktop\notes-app\lib\screens\scanner_screen.dart\" -Value \
Write-Host \"Fixed scanner_screen.dart\"
