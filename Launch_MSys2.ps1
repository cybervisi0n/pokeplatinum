param (
	[string]$command
)

set MSYSTEM=MINGW
$msys2pwd=.\msys64\usr\bin\bash.exe -c "pwd"
if ($command) {
	.\msys64\usr\bin\bash.exe --rcfile "$msys2pwd/standalone/scripts/env_vars_win64.sh" -ci "$command"
} else {
	.\msys64\usr\bin\bash.exe --rcfile "$msys2pwd/standalone/scripts/env_vars_win64.sh"
}