; SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
; SPDX-License-Identifier: GPL-3.0-or-later
;
; This file is part of ADLplug-Next. The SPDX lines name its copyright holder
; and its license, in the machine-readable form of the REUSE specification: the
; GNU General Public License, version 3 or any later version
; (LICENSES/GPL-3.0-or-later.txt).
;
; The installer of ADLplug-Next and OPNplug-Next for Windows, which Inno Setup 7
; compiles in CI (ci/installer-windows.sh). It holds the builds of both plugins
; for AVX2 (x86-64-v3) and for AVX-512 (x86-64-v4), and installs those that the
; processor runs: cpu-level.exe says which, before anything else, and Setup
; stops on a processor without AVX2, where every build would crash the host
; that loads it. The command-line parameter /BUILD=avx2 or /BUILD=avx512 makes
; the choice instead, where the processor runs it.
;
; The plugins go where hosts look for them, the standalone programs into
; Program Files, with a shortcut each in the folder Yuma Kakei of the Start
; menu. Before Setup installs a plugin, it deletes what is in its place, so
; that nothing of a copy put there by hand or by an older installer is left
; over, and the copies of it in the places of the user's own, which a host
; would find as well: %LOCALAPPDATA%\Programs\Common\VST3 and %APPDATA%\LV2.
; Those are deleted as the user who started Setup, whose places they are; an
; administrator who confirmed the elevation may be someone else. Setup also
; installs the Visual C++ Redistributable that it carries, the latest at the
; time it was compiled, unless the system has that version or a newer one.
;
; AppId never changes: Windows lists one entry for it in its installed apps,
; which every version of this installer replaces, and Setup always installs in
; 64-bit mode, so that the entry is never written in the registry's 32-bit view
; as well.
;
; ci/installer-windows.sh defines:
;   Stage:           the directory with avx2\ and avx512\, the packs of
;                    ci/package.sh for both chips unpacked, and cpu-level.exe
;                    and vc_redist.x64.exe
;   VCRedistVersion: the file version of that vc_redist.x64.exe, a.b.c.d
;   Version:         the version, such as 2.2.0
;   Display:         the version to show, such as 2.2.0 or
;                    2.1.42+20261130.0728.git7ef754d
;   Output:          the directory to write Setup to
;   OutputName:      the name of Setup, without .exe

[Setup]
AppId={{1D189638-6513-40D4-87EA-603B6D98B6E5}
AppName=ADLplug-Next
AppVersion={#Version}
AppVerName=ADLplug-Next {#Display}
UninstallDisplayName=ADLplug-Next
AppPublisher=Yuma Kakei
AppPublisherURL=https://github.com/yumakakei/ADLplug-Next
AppSupportURL=https://github.com/yumakakei/ADLplug-Next/issues
AppUpdatesURL=https://github.com/yumakakei/ADLplug-Next/releases
VersionInfoVersion={#Version}
VersionInfoDescription=ADLplug-Next and OPNplug-Next Setup
DefaultDirName={autopf}\ADLplug-Next
DefaultGroupName=Yuma Kakei
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupArchitecture=x64
MinVersion=10.0.22000
WizardStyle=modern dynamic
SetupIconFile=..\..\resources\application\ADLplug.ico
OutputDir={#Output}
OutputBaseFilename={#OutputName}
Compression=lzma2/ultra64
SolidCompression=yes
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"

[CustomMessages]
english.TypeFull=Every format of both plugins
english.TypeCustom=The formats chosen below
english.FormatVST3=VST3
english.FormatLV2=LV2
english.FormatAAX=AAX (without a PACE signature, so only Pro Tools Developer loads it)
english.FormatStandalone=Standalone program
english.NeedsAVX2=ADLplug-Next and OPNplug-Next need a processor with AVX2 (x86-64-v3): Intel Haswell, AMD Zen or later. This processor has not, and a host that loaded them would crash.
english.NeedsAVX512=The builds for AVX-512, which /BUILD=avx512 asks for, need a processor with AVX-512 (x86-64-v4). This processor has not.
english.UnknownBuild=/BUILD takes avx2 or avx512, not %1.
english.UnknownLevel=Setup could not tell which builds this processor runs (cpu-level.exe gave %1).
english.ReadyBuild=Builds:
english.BuildAVX512=for processors with AVX-512 (x86-64-v4)
english.BuildAVX2=for processors with AVX2 (x86-64-v3)
english.ReadyCopies=Copies in the user's own places, which Setup deletes if they are there:
english.InstallingRuntime=Installing the Microsoft Visual C++ Redistributable...
english.RuntimeFailed=The Microsoft Visual C++ Redistributable, which the plugins need, did not install (code %1). Install it from Microsoft: https://aka.ms/vc14/vc_redist.x64.exe
japanese.TypeFull=両方のプラグインのすべての形式
japanese.TypeCustom=下で選んだ形式
japanese.FormatVST3=VST3
japanese.FormatLV2=LV2
japanese.FormatAAX=AAX（PACE の署名がないため，Pro Tools Developer でしか読み込めません）
japanese.FormatStandalone=スタンドアロンのプログラム
japanese.NeedsAVX2=ADLplug-Next と OPNplug-Next には，AVX2（x86-64-v3）に対応した CPU が必要です（Intel は Haswell 以降，AMD は Zen 以降）．この CPU は対応していないため，読み込んだホストがクラッシュしてしまいます．
japanese.NeedsAVX512=/BUILD=avx512 で指定された AVX-512 向けのビルドには，AVX-512（x86-64-v4）に対応した CPU が必要です．この CPU は対応していません．
japanese.UnknownBuild=/BUILD に指定できるのは avx2 か avx512 で，%1 は指定できません．
japanese.UnknownLevel=この CPU で動くビルドを判定できませんでした（cpu-level.exe の結果: %1）．
japanese.ReadyBuild=ビルド:
japanese.BuildAVX512=AVX-512（x86-64-v4）に対応した CPU 向け
japanese.BuildAVX2=AVX2（x86-64-v3）に対応した CPU 向け
japanese.ReadyCopies=ユーザーごとの場所にあれば削除するコピー:
japanese.InstallingRuntime=Microsoft Visual C++ 再頒布可能パッケージをインストールしています...
japanese.RuntimeFailed=プラグインに必要な Microsoft Visual C++ 再頒布可能パッケージをインストールできませんでした（コード %1）．Microsoft のサイトからインストールしてください: https://aka.ms/vc14/vc_redist.x64.exe

[Types]
Name: "full"; Description: "{cm:TypeFull}"
Name: "custom"; Description: "{cm:TypeCustom}"; Flags: iscustom

[Components]
Name: "adl"; Description: "ADLplug-Next"; Types: full
Name: "adl\vst3"; Description: "{cm:FormatVST3}"; Types: full
Name: "adl\lv2"; Description: "{cm:FormatLV2}"; Types: full
Name: "adl\aax"; Description: "{cm:FormatAAX}"; Types: full
Name: "adl\standalone"; Description: "{cm:FormatStandalone}"; Types: full
Name: "opn"; Description: "OPNplug-Next"; Types: full
Name: "opn\vst3"; Description: "{cm:FormatVST3}"; Types: full
Name: "opn\lv2"; Description: "{cm:FormatLV2}"; Types: full
Name: "opn\aax"; Description: "{cm:FormatAAX}"; Types: full
Name: "opn\standalone"; Description: "{cm:FormatStandalone}"; Types: full

[InstallDelete]
Type: filesandordirs; Name: "{commoncf64}\VST3\ADLplug-Next.vst3"; Components: adl\vst3
Type: filesandordirs; Name: "{commoncf64}\LV2\ADLplug-Next.lv2"; Components: adl\lv2
Type: filesandordirs; Name: "{commoncf64}\Avid\Audio\Plug-Ins\ADLplug-Next.aaxplugin"; Components: adl\aax
Type: filesandordirs; Name: "{commoncf64}\VST3\OPNplug-Next.vst3"; Components: opn\vst3
Type: filesandordirs; Name: "{commoncf64}\LV2\OPNplug-Next.lv2"; Components: opn\lv2
Type: filesandordirs; Name: "{commoncf64}\Avid\Audio\Plug-Ins\OPNplug-Next.aaxplugin"; Components: opn\aax

[Files]
Source: "{#Stage}\cpu-level.exe"; Flags: dontcopy
Source: "{#Stage}\vc_redist.x64.exe"; Flags: dontcopy
Source: "{#Stage}\avx2\ADLplug-Next.vst3\*"; DestDir: "{commoncf64}\VST3\ADLplug-Next.vst3"; Components: adl\vst3; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\ADLplug-Next.vst3\*"; DestDir: "{commoncf64}\VST3\ADLplug-Next.vst3"; Components: adl\vst3; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\ADLplug-Next.lv2\*"; DestDir: "{commoncf64}\LV2\ADLplug-Next.lv2"; Components: adl\lv2; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\ADLplug-Next.lv2\*"; DestDir: "{commoncf64}\LV2\ADLplug-Next.lv2"; Components: adl\lv2; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\ADLplug-Next.aaxplugin\*"; DestDir: "{commoncf64}\Avid\Audio\Plug-Ins\ADLplug-Next.aaxplugin"; Components: adl\aax; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\ADLplug-Next.aaxplugin\*"; DestDir: "{commoncf64}\Avid\Audio\Plug-Ins\ADLplug-Next.aaxplugin"; Components: adl\aax; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\ADLplug-Next.exe"; DestDir: "{app}"; Components: adl\standalone; Check: IsBuild('avx2'); Flags: ignoreversion
Source: "{#Stage}\avx512\ADLplug-Next.exe"; DestDir: "{app}"; Components: adl\standalone; Check: IsBuild('avx512'); Flags: ignoreversion
Source: "{#Stage}\avx2\ADLplug-Next-banks.txt"; DestDir: "{app}"; Components: adl; Flags: ignoreversion
Source: "{#Stage}\avx2\OPNplug-Next.vst3\*"; DestDir: "{commoncf64}\VST3\OPNplug-Next.vst3"; Components: opn\vst3; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\OPNplug-Next.vst3\*"; DestDir: "{commoncf64}\VST3\OPNplug-Next.vst3"; Components: opn\vst3; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\OPNplug-Next.lv2\*"; DestDir: "{commoncf64}\LV2\OPNplug-Next.lv2"; Components: opn\lv2; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\OPNplug-Next.lv2\*"; DestDir: "{commoncf64}\LV2\OPNplug-Next.lv2"; Components: opn\lv2; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\OPNplug-Next.aaxplugin\*"; DestDir: "{commoncf64}\Avid\Audio\Plug-Ins\OPNplug-Next.aaxplugin"; Components: opn\aax; Check: IsBuild('avx2'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx512\OPNplug-Next.aaxplugin\*"; DestDir: "{commoncf64}\Avid\Audio\Plug-Ins\OPNplug-Next.aaxplugin"; Components: opn\aax; Check: IsBuild('avx512'); Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Stage}\avx2\OPNplug-Next.exe"; DestDir: "{app}"; Components: opn\standalone; Check: IsBuild('avx2'); Flags: ignoreversion
Source: "{#Stage}\avx512\OPNplug-Next.exe"; DestDir: "{app}"; Components: opn\standalone; Check: IsBuild('avx512'); Flags: ignoreversion
Source: "{#Stage}\avx2\OPNplug-Next-banks.txt"; DestDir: "{app}"; Components: opn; Flags: ignoreversion
Source: "{#Stage}\avx2\licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\ADLplug-Next"; Filename: "{app}\ADLplug-Next.exe"; Components: adl\standalone
Name: "{group}\OPNplug-Next"; Filename: "{app}\OPNplug-Next.exe"; Components: opn\standalone

[Code]
var
  CpuLevel: Integer;
  ChosenBuild: String;
  RuntimeNeedsRestart: Boolean;

// What cpu-level.exe says of this processor, and the builds to install.
function InitializeSetup(): Boolean;
var
  ResultCode: Integer;
  Forced: String;
begin
  Result := False;
  ExtractTemporaryFile('cpu-level.exe');
  if not Exec(ExpandConstant('{tmp}\cpu-level.exe'), '', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  CpuLevel := ResultCode;
  Log(Format('cpu-level.exe exited with %d', [CpuLevel]));
  Forced := Lowercase(ExpandConstant('{param:BUILD|}'));
  if (CpuLevel < 2) or (CpuLevel > 4) then
    SuppressibleMsgBox(FmtMessage(CustomMessage('UnknownLevel'), [IntToStr(CpuLevel)]), mbCriticalError, MB_OK, IDOK)
  else if CpuLevel < 3 then
    SuppressibleMsgBox(CustomMessage('NeedsAVX2'), mbCriticalError, MB_OK, IDOK)
  else if (Forced <> '') and (Forced <> 'avx2') and (Forced <> 'avx512') then
    SuppressibleMsgBox(FmtMessage(CustomMessage('UnknownBuild'), [Forced]), mbCriticalError, MB_OK, IDOK)
  else if (Forced = 'avx512') and (CpuLevel < 4) then
    SuppressibleMsgBox(CustomMessage('NeedsAVX512'), mbCriticalError, MB_OK, IDOK)
  else begin
    if Forced <> '' then
      ChosenBuild := Forced
    else if CpuLevel = 4 then
      ChosenBuild := 'avx512'
    else
      ChosenBuild := 'avx2';
    Log('Installing the builds for ' + ChosenBuild);
    Result := True;
  end;
end;

function IsBuild(const Name: String): Boolean;
begin
  Result := ChosenBuild = Name;
end;

// The copies of the plugins chosen, in the places of the user's own, as the
// user's environment names them.
function UserCopies(): String;
begin
  Result := '';
  if WizardIsComponentSelected('adl\vst3') then
    Result := Result + ' "%LOCALAPPDATA%\Programs\Common\VST3\ADLplug-Next.vst3"';
  if WizardIsComponentSelected('adl\lv2') then
    Result := Result + ' "%APPDATA%\LV2\ADLplug-Next.lv2"';
  if WizardIsComponentSelected('opn\vst3') then
    Result := Result + ' "%LOCALAPPDATA%\Programs\Common\VST3\OPNplug-Next.vst3"';
  if WizardIsComponentSelected('opn\lv2') then
    Result := Result + ' "%APPDATA%\LV2\OPNplug-Next.lv2"';
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo,
  MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: String): String;
var
  Build, Copies: String;
begin
  if ChosenBuild = 'avx512' then
    Build := CustomMessage('BuildAVX512')
  else
    Build := CustomMessage('BuildAVX2');
  Result := MemoDirInfo + NewLine + NewLine + MemoTypeInfo + NewLine + NewLine + MemoComponentsInfo +
    NewLine + NewLine + CustomMessage('ReadyBuild') + NewLine + Space + Build;
  Copies := Trim(UserCopies());
  if Copies <> '' then begin
    StringChangeEx(Copies, '" "', '"' + NewLine + Space + '"', True);
    Result := Result + NewLine + NewLine + CustomMessage('ReadyCopies') + NewLine + Space + Copies;
  end;
end;

// Deletes the copies of the user's own as the user who started Setup.
procedure DeleteUserCopies();
var
  Copies: String;
  ResultCode: Integer;
begin
  Copies := UserCopies();
  if Copies = '' then
    Exit;
  Log('Deleting, as the user who started Setup, whichever of these is there:' + Copies);
  if not ExecAsOriginalUser(ExpandConstant('{cmd}'),
      '/d /c for %P in (' + Copies + ') do if exist %P rmdir /s /q %P', '', SW_HIDE,
      ewWaitUntilTerminated, ResultCode) then
    Log('Could not run the deletion: ' + SysErrorMessage(ResultCode))
  else
    Log(Format('The deletion exited with %d', [ResultCode]));
end;

// Whether the system lacks the Visual C++ Redistributable that Setup carries, or
// has an older one: Microsoft's installers of it write their version here.
function RuntimeNeeded(): Boolean;
var
  Key: String;
  Installed, Major, Minor, Build, Revision: Cardinal;
  Have, Carried: Int64;
begin
  Result := True;
  Key := 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64';
  if not StrToVersion('{#VCRedistVersion}', Carried) then
    Exit;
  if RegQueryDWordValue(HKLM64, Key, 'Installed', Installed) and (Installed = 1) and
     RegQueryDWordValue(HKLM64, Key, 'Major', Major) and RegQueryDWordValue(HKLM64, Key, 'Minor', Minor) and
     RegQueryDWordValue(HKLM64, Key, 'Bld', Build) and RegQueryDWordValue(HKLM64, Key, 'Rbld', Revision) then begin
    Have := PackVersionComponents(Word(Major), Word(Minor), Word(Build), Word(Revision));
    Log(Format('The system has the Visual C++ Redistributable %s; Setup carries {#VCRedistVersion}', [VersionToStr(Have)]));
    Result := ComparePackedVersion(Have, Carried) < 0;
  end else
    Log('The system has no Visual C++ Redistributable; Setup carries {#VCRedistVersion}');
end;

procedure InstallRuntime();
var
  ResultCode: Integer;
begin
  if not RuntimeNeeded() then
    Exit;
  WizardForm.StatusLabel.Caption := CustomMessage('InstallingRuntime');
  ExtractTemporaryFile('vc_redist.x64.exe');
  if not Exec(ExpandConstant('{tmp}\vc_redist.x64.exe'), '/install /quiet /norestart', '', SW_HIDE,
      ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  Log(Format('vc_redist.x64.exe exited with %d', [ResultCode]));
  // 1638: a newer one is there already. 3010: it needs a restart.
  if ResultCode = 3010 then
    RuntimeNeedsRestart := True
  else if (ResultCode <> 0) and (ResultCode <> 1638) then
    SuppressibleMsgBox(FmtMessage(CustomMessage('RuntimeFailed'), [IntToStr(ResultCode)]), mbError, MB_OK, IDOK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
    DeleteUserCopies()
  else if CurStep = ssPostInstall then
    InstallRuntime();
end;

function NeedRestart(): Boolean;
begin
  Result := RuntimeNeedsRestart;
end;
