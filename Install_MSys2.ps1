if(Test-Path ".\msys64") {
  echo "Msys2 is already installed. Exiting..."
  exit
}


Invoke-WebRequest https://github.com/msys2/msys2-installer/releases/download/nightly-x86_64/msys2-base-x86_64-latest.sfx.exe -OutFile .\msys2-installer.exe
$currentDir = Get-Location
.\msys2-installer.exe x

Remove-Item .\msys2-installer.exe

# Setup MSYS2
$msys2pwd=.\msys64\usr\bin\bash.exe -c "pwd"
.\msys64\usr\bin\bash.exe -l -c "pacman -Syu --noconfirm"
.\msys64\usr\bin\bash.exe -l -c "$msys2pwd/standalone/scripts/setup_msys2.sh $msys2pwd"