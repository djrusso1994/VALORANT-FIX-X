//go:build windows

package main

import (
	_ "embed"
	"encoding/base64"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"unsafe"
)

//go:embed ui.xaml
var xaml string

//go:embed repair.ps1
var script string

func alert(s string) {
	p, _ := syscall.UTF16PtrFromString(s)
	t, _ := syscall.UTF16PtrFromString("VALORANT FIX X")
	syscall.NewLazyDLL("user32.dll").NewProc("MessageBoxW").Call(0, uintptr(unsafe.Pointer(p)), uintptr(unsafe.Pointer(t)), 0x10)
}
func main() {
	exe, err := os.Executable()
	if err != nil {
		alert(err.Error())
		return
	}
	b := make([]uint16, 32768)
	n, _, _ := syscall.NewLazyDLL("kernel32.dll").NewProc("GetSystemDirectoryW").Call(uintptr(unsafe.Pointer(&b[0])), uintptr(len(b)))
	if n == 0 || n >= uintptr(len(b)) {
		alert("Windows system directory unavailable.")
		return
	}
	ps := filepath.Join(syscall.UTF16ToString(b), "WindowsPowerShell", "v1.0", "powershell.exe")
	src := strings.Replace(script, "__XAML_PAYLOAD__", base64.StdEncoding.EncodeToString([]byte(xaml)), 1)
	// Send the embedded payload through a redirected standard-input pipe.
	// Only the fixed bootstrap goes on the command line; no temporary script,
	// execution-policy override, or external download is needed.
	bootstrap := "$data=[Console]::In.ReadToEnd(); $s=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($data)); & ([ScriptBlock]::Create($s))"
	cmd := exec.Command(ps, "-NoLogo", "-NoProfile", "-NonInteractive", "-STA", "-Command", bootstrap)
	cmd.Stdin = strings.NewReader(base64.StdEncoding.EncodeToString([]byte(src)))
	// Strip any inherited variable with the same name before supplying the actual executable path.
	for _, v := range os.Environ() {
		if !strings.HasPrefix(strings.ToUpper(v), "VFX_EXE=") {
			cmd.Env = append(cmd.Env, v)
		}
	}
	cmd.Env = append(cmd.Env, "VFX_EXE="+exe)
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: 0x08000000}
	if err = cmd.Run(); err != nil {
		alert("Unable to run the Windows PowerShell interface: " + err.Error())
	}
}
