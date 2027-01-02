Unicode True
SetCompressor /SOLID lzma

!include "MUI2.nsh"
!include "FileFunc.nsh"

Name "DEAD ALTITUDE"
OutFile "..\..\dist\DEAD_ALTITUDE_Setup.exe"
InstallDir "$PROGRAMFILES64\DEAD ALTITUDE"
InstallDirRegKey HKLM "Software\DEAD ALTITUDE" "InstallDir"
RequestExecutionLevel admin
BrandingText "DEAD ALTITUDE 0.1.1"

!define MUI_ABORTWARNING
!define MUI_ICON "..\..\assets\branding\icon.ico"
!define MUI_UNICON "..\..\assets\branding\icon.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Russian"
!insertmacro MUI_LANGUAGE "English"

Section "Игра" SecGame
  SetOutPath "$INSTDIR"
  File "..\..\build\windows\DEAD_ALTITUDE.exe"
  File "..\..\build\windows\DEAD_ALTITUDE.pck"
  File /nonfatal "..\..\build\windows\DEAD_ALTITUDE.console.exe"
  File /nonfatal "..\..\build\windows\libEGL.dll"
  File /nonfatal "..\..\build\windows\libGLESv2.dll"
  File /nonfatal "..\..\assets\branding\icon.ico"
  File /nonfatal "..\..\README.md"

  CreateDirectory "$SMPROGRAMS\DEAD ALTITUDE"
  CreateShortCut "$SMPROGRAMS\DEAD ALTITUDE\DEAD ALTITUDE.lnk" "$INSTDIR\DEAD_ALTITUDE.exe" "" "$INSTDIR\icon.ico"
  CreateShortCut "$DESKTOP\DEAD ALTITUDE.lnk" "$INSTDIR\DEAD_ALTITUDE.exe" "" "$INSTDIR\icon.ico"
  IfFileExists "$INSTDIR\DEAD_ALTITUDE.console.exe" 0 +2
  CreateShortCut "$SMPROGRAMS\DEAD ALTITUDE\DEAD ALTITUDE (диагностика).lnk" "$INSTDIR\DEAD_ALTITUDE.console.exe" "" "$INSTDIR\icon.ico"

  WriteRegStr HKLM "Software\DEAD ALTITUDE" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "DisplayName" "DEAD ALTITUDE"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "UninstallString" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "DisplayIcon" "$INSTDIR\DEAD_ALTITUDE.exe"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "Publisher" "DEAD ALTITUDE"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "DisplayVersion" "0.1.1"
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "NoModify" 1
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE" "EstimatedSize" "$0"
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\DEAD ALTITUDE.lnk"
  Delete "$SMPROGRAMS\DEAD ALTITUDE\DEAD ALTITUDE.lnk"
  Delete "$SMPROGRAMS\DEAD ALTITUDE\DEAD ALTITUDE (диагностика).lnk"
  RMDir "$SMPROGRAMS\DEAD ALTITUDE"
  Delete "$INSTDIR\DEAD_ALTITUDE.exe"
  Delete "$INSTDIR\DEAD_ALTITUDE.pck"
  Delete "$INSTDIR\DEAD_ALTITUDE.console.exe"
  Delete "$INSTDIR\libEGL.dll"
  Delete "$INSTDIR\libGLESv2.dll"
  Delete "$INSTDIR\icon.ico"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\DEAD ALTITUDE"
  DeleteRegKey HKLM "Software\DEAD ALTITUDE"
SectionEnd
