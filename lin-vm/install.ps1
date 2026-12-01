# far builds as its own account, in its own folder. lin-vm looks for QEMU in
# the home of the user who runs the VM, so an admin copies the result there.
$source = Join-Path (Split-Path $PSScriptRoot) "dist"
$target = Join-Path $env:USERPROFILE "dev\forks\winq-emu-qemu\dist"
if (-not (Test-Path "$source\qemu-system-x86_64.exe")) { throw "$source holds no build, run lin-vm/build.sh first" }
New-Item -ItemType Directory -Force $target | Out-Null
robocopy $source $target /MIR /NJH /NJS /NFL /NDL /NP | Out-Null
# robocopy counts in bits, from 8 up something failed.
if ($LASTEXITCODE -ge 8) { throw "robocopy failed with code $LASTEXITCODE" }
Write-Output "QEMU is in $target"
exit 0
