' ============================================================================
'  Antigravity Proxy Launcher
'  https://github.com/gdSHAY/antigravity-proxy-launcher
'
'  Injects proxy environment variables ONLY into Antigravity.exe and its child
'  processes (including resources\bin\language_server.exe, the Go backend that
'  performs the OAuth token exchange). System / user environment variables are
'  NOT touched, so git / npm / pip and other programs are unaffected.
'
'  Edit the three constants below, or let install.ps1 fill them in for you.
' ============================================================================
Option Explicit

' ----- Config ---------------------------------------------------------------
Const PROXY      = "http://127.0.0.1:7890"   ' your local proxy (Clash / v2rayN / ...)
Const APP_DIR    = ""                        ' empty = auto-detect install folder
Const EXTRA_ARGS = ""                        ' extra args for Antigravity.exe
' ----------------------------------------------------------------------------

Dim sh, env, fso, appDir, exe, args, i, candidates, c
Set sh  = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
Set env = sh.Environment("PROCESS")

' 1) Per-process proxy variables (inherited by every child process)
env("HTTP_PROXY")  = PROXY
env("HTTPS_PROXY") = PROXY
env("ALL_PROXY")   = PROXY
env("http_proxy")  = PROXY
env("https_proxy") = PROXY
env("all_proxy")   = PROXY
' Local traffic (UI <-> language server, sidecars, MCP) must stay direct
env("NO_PROXY")    = "localhost,127.0.0.1,::1"
env("no_proxy")    = "localhost,127.0.0.1,::1"

' 2) Locate Antigravity.exe
appDir = APP_DIR
If appDir = "" Then
    candidates = Array( _
        sh.ExpandEnvironmentStrings("%LOCALAPPDATA%\Programs\antigravity"), _
        sh.ExpandEnvironmentStrings("%LOCALAPPDATA%\Programs\Antigravity"), _
        sh.ExpandEnvironmentStrings("%ProgramFiles%\Antigravity"), _
        sh.ExpandEnvironmentStrings("%ProgramFiles%\Google\Antigravity"))
    For Each c In candidates
        If fso.FileExists(c & "\Antigravity.exe") Then
            appDir = c
            Exit For
        End If
    Next
End If

exe = appDir & "\Antigravity.exe"
If appDir = "" Or Not fso.FileExists(exe) Then
    MsgBox "Antigravity.exe not found." & vbCrLf & _
           "Set APP_DIR at the top of this script to your install folder.", _
           vbExclamation, "Antigravity Proxy Launcher"
    WScript.Quit 1
End If

' 3) Build arguments (EXTRA_ARGS + anything passed to this script)
args = EXTRA_ARGS
For i = 0 To WScript.Arguments.Count - 1
    args = args & " """ & WScript.Arguments(i) & """"
Next

' 4) Launch (window style 1 = normal, do not wait)
sh.CurrentDirectory = appDir
sh.Run """" & exe & """ " & Trim(args), 1, False
