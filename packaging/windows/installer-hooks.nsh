; MeroDM NSIS installer hooks (included by Tauri's NSIS template).
; Registers the browser native messaging host and the magnet: link handler for the
; current user, and removes them again on uninstall.

; Show the install log on the progress page instead of hiding it behind "Show details".
ShowInstDetails show

; The browser keeps the native messaging host running while the extension is connected, which
; locks merodm-native-host.exe. Stop it before files are replaced or removed; the extension
; reconnects on its own afterwards. Copies moved aside by an earlier update (see below) go too.
!macro PRISM_STOP_HOST
  DetailPrint "Stopping the browser helper..."
  ; Without its output: when no browser runs it, "process not found" looked like a failed
  ; installation in the log (#458).
  nsExec::Exec '"$SYSDIR\taskkill.exe" /F /IM merodm-native-host.exe'
  Pop $R9
  Sleep 300
  Delete "$INSTDIR\merodm-native-host.old*.exe"
!macroend

; The extension starts the host again with its next message, often before the installer gets
; to the file, and writing it then fails ("Error opening file for writing"). Windows lets a
; running program be renamed, so a host that is still there is moved aside and the new one is
; written under its name. The moved copy is deleted by the next update or uninstall.
!macro PRISM_FREE_HOST_FILE
  ClearErrors
  Delete "$INSTDIR\merodm-native-host.exe"
  ${If} ${Errors}
    StrCpy $R9 0
    ${Do}
      IntOp $R9 $R9 + 1
    ${LoopWhile} ${FileExists} "$INSTDIR\merodm-native-host.old$R9.exe"
    DetailPrint "The browser helper is in use; moving it aside."
    Rename "$INSTDIR\merodm-native-host.exe" "$INSTDIR\merodm-native-host.old$R9.exe"
  ${EndIf}
!macroend

!macro NSIS_HOOK_PREINSTALL
  !insertmacro PRISM_STOP_HOST
  !insertmacro PRISM_FREE_HOST_FILE
!macroend

!macro NSIS_HOOK_POSTINSTALL
  DetailPrint "Registering browser integration..."
  nsExec::ExecToLog '"$INSTDIR\merodm-native-host.exe" register'
  WriteRegStr HKCU "Software\Classes\magnet" "" "URL:Magnet link"
  WriteRegStr HKCU "Software\Classes\magnet" "URL Protocol" ""
  WriteRegStr HKCU "Software\Classes\magnet\DefaultIcon" "" "$INSTDIR\merodm.exe,0"
  WriteRegStr HKCU "Software\Classes\magnet\shell\open\command" "" '"$INSTDIR\merodm.exe" "%1"'
  ; Windows offers only registered applications in "Select an app to open this 'magnet' link"
  ; and in Default apps, once another program has claimed magnet links (#197): MeroDM's own
  ; ProgID, its capabilities, and its entry in RegisteredApplications.
  WriteRegStr HKCU "Software\Classes\MeroDM.Magnet" "" "Magnet link"
  WriteRegStr HKCU "Software\Classes\MeroDM.Magnet" "URL Protocol" ""
  WriteRegStr HKCU "Software\Classes\MeroDM.Magnet\DefaultIcon" "" "$INSTDIR\merodm.exe,0"
  WriteRegStr HKCU "Software\Classes\MeroDM.Magnet\shell\open\command" "" '"$INSTDIR\merodm.exe" "%1"'
  WriteRegStr HKCU "Software\MeroDM\Capabilities" "ApplicationName" "MeroDM"
  WriteRegStr HKCU "Software\MeroDM\Capabilities" "ApplicationDescription" "Download manager for files, videos and torrents"
  WriteRegStr HKCU "Software\MeroDM\Capabilities" "ApplicationIcon" "$INSTDIR\merodm.exe,0"
  WriteRegStr HKCU "Software\MeroDM\Capabilities\URLAssociations" "magnet" "MeroDM.Magnet"
  WriteRegStr HKCU "Software\RegisteredApplications" "MeroDM" "Software\MeroDM\Capabilities"
!macroend

!macro NSIS_HOOK_PREUNINSTALL
  DetailPrint "Removing browser integration..."
  nsExec::ExecToLog '"$INSTDIR\merodm-native-host.exe" unregister'
  ; "Start with Windows" is MeroDM's own per-user Run entry (Settings > General writes it). Remove
  ; it so the uninstall leaves nothing pointing at a deleted exe; the next install writes it again
  ; from the setting, which is kept with his data.
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "MeroDM"
  !insertmacro PRISM_STOP_HOST
  ; Only remove the magnet handler if it still points at this installation.
  ReadRegStr $0 HKCU "Software\Classes\magnet\shell\open\command" ""
  StrCmp $0 '"$INSTDIR\merodm.exe" "%1"' 0 +2
    DeleteRegKey HKCU "Software\Classes\magnet"
  ; MeroDM's registration as a magnet handler (#197), when it belongs to this installation.
  ReadRegStr $0 HKCU "Software\Classes\MeroDM.Magnet\shell\open\command" ""
  StrCmp $0 '"$INSTDIR\merodm.exe" "%1"' 0 +4
    DeleteRegKey HKCU "Software\Classes\MeroDM.Magnet"
    DeleteRegKey HKCU "Software\MeroDM\Capabilities"
    DeleteRegValue HKCU "Software\RegisteredApplications" "MeroDM"
!macroend
