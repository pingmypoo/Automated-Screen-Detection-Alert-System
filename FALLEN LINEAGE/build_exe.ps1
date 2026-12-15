$ErrorActionPreference = "Continue"
Stop-Process -Name "Sukiii FL Macro.co" -Force -ErrorAction SilentlyContinue
Stop-Process -Name "Sukiii_FL_Macro.co" -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300

$dir = $PSScriptRoot
$srcPath = Join-Path $dir "FallenLineage_Macro.ahk"
$ahkPath = Join-Path $dir "Sukiii FL Macro.co.ahk"
$hwidFile = Join-Path $dir "hwid_list.txt"
$exePath1 = Join-Path $dir "Sukiii FL Macro.co.exe"
$exePath2 = Join-Path $dir "Sukiii_FL_Macro.co.exe"
$binPath = "C:\Program Files\AutoHotkey\v1.1.37.02\Unicode 64-bit.bin"

# 1. Read hwid_list.txt and collect all SUKIII-XXXX-XXXX-XXXX codes and ONLINE_URL
$hwidList = New-Object System.Collections.Generic.List[string]
$onlineUrl = ""
if (Test-Path $hwidFile) {
    $hLines = [System.IO.File]::ReadAllLines($hwidFile, [System.Text.Encoding]::UTF8)
    foreach ($hl in $hLines) {
        $cleanLine = ($hl -replace ';.*$', '').Trim()
        if ($cleanLine -eq "") { continue }
        if ($cleanLine -match '^ONLINE_URL=(.*)$') {
            $onlineUrl = $Matches[1].Trim()
            continue
        }
        if ($cleanLine -match '(SUKIII-[A-Z0-9\-]+)') {
            $codeId = $Matches[1].ToUpper()
            if (-not $hwidList.Contains($codeId)) {
                $hwidList.Add($codeId)
            }
        }
    }
}
if ($hwidList.Count -eq 0) {
    $hwidList.Add("SUKIII-457E-838C-69AE")
}
$joinedHWIDs = $hwidList -join "|"
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Whitelisted HWIDs ($($hwidList.Count)): $joinedHWIDs" -ForegroundColor Yellow
if ($onlineUrl -ne "") {
    Write-Host "  Online HWID URL: $onlineUrl" -ForegroundColor Yellow
}
Write-Host "============================================================" -ForegroundColor Cyan

$utf8Bom = New-Object System.Text.UTF8Encoding($true)
$code = [System.IO.File]::ReadAllText($srcPath, [System.Text.Encoding]::UTF8)

# Update AllowedHWIDs and OnlineHWIDUrl in source before obfuscating
$code = [regex]::Replace($code, 'global AllowedHWIDs := "[^"]*"', "global AllowedHWIDs := ""$joinedHWIDs""")
$code = [regex]::Replace($code, 'global OnlineHWIDUrl := "[^"]*"', "global OnlineHWIDUrl := ""$onlineUrl""")
[System.IO.File]::WriteAllText($srcPath, $code, $utf8Bom)

$lines = $code -split "`r?`n"
$cleanLines = New-Object System.Collections.Generic.List[string]
foreach ($line in $lines) {
    $trimmed = $line.Trim()
    if ($trimmed -eq "" -or $trimmed.StartsWith(";")) { continue }
    $noComment = $line -replace '\s+;.*$', ''
    $cleanLines.Add($noComment.Trim())
}
$obf = $cleanLines -join "`r`n"

$identMap = [ordered]@{
    "VerifyCopyrightIntegrity" = "_0x9F01"
    "SendDiscordCycleWebhook"  = "_0x9F02"
    "SelectTargetByHPPriority" = "_0x9F03"
    "InsertAndShiftActionOrder"= "_0x9F04"
    "SortAndRefreshActionList" = "_0x9F05"
    "ExecuteNextCombatAction"  = "_0x9F06"
    "WaitTurnEndOrProcessDetect"="_0x9F07"
    "CheckNotReadyOrNoEnergy"  = "_0x9F21"
    "VerifyHWIDLicense"        = "_0x9F22"
    "GetMachineHWID"           = "_0x9F23"
    "CountDangerSkullsBelow"   = "_0x9F08"
    "GetRobloxClientOffset"    = "_0x9F09"
    "ResolveStageImagePath"    = "_0x9F0A"
    "Check1AskOrDialogBox"     = "_0x9F0B"
    "SearchBattleChoice"       = "_0x9F24"
    "SearchSkipButton"         = "_0x9F25"
    "CaptureCycleScreenshot"   = "_0x9F26"
    "DrawHollowOverlayBox"     = "_0x9F27"
    "ShowHPOverlays"           = "_0x9F28"
    "ClearHPOverlays"          = "_0x9F29"
    "ShowStageCardOverlays"    = "_0x9F2A"
    "FlashDetectBox"           = "_0x9F2B"
    "ClearAllDetectOverlays"   = "_0x9F2C"
    "IsValidStageCardPanel"    = "_0x9F37"
    "IsValidContinueButtonAt"  = "_0x9F38"
    "DetectContinueGoldButton" = "_0x9F3A"
    "DetectAttackOrFreeOnly"   = "_0x9F3B"
    "EnterSkipFocusMode"       = "_0x9F3C"
    "ExitSkipFocusMode"        = "_0x9F3D"
    "PromptSelectLanguage"     = "_0x9F3E"
    "IsAskModeBattle"          = "_0x9F3F"
    "IsAskModeFlee"            = "_0x9F40"
    "LangTxt"                  = "_0x9F41"
    "FocusProcessDetectAfterSkip" = "_0x9F42"
    "HasBottomHPCardArt"       = "_0x9F43"
    "CheckMultiplayerButton"   = "_0x9F44"
    "SearchMultiplayerImage"   = "_0x9F45"
    "ApplySpeedMode"           = "_0x9F46"
    "PressSkipSpace"           = "_0x9F47"
    "HandleSkipDetected"       = "_0x9F48"
    "HasCardPanelColorAt"      = "_0x9F49"
    "ClickToGoHome"            = "_0x9F4A"
    "ScheduleAutoRejoin"       = "_0x9F4B"
    "SetRejoinStatus"          = "_0x9F4C"
    "UpdateRejoinStatusDisplay"= "_0x9F4D"
    "BuildRobloxLaunchUrl"     = "_0x9F4E"
    "RejoinWaitMs"             = "_0x9F4F"
    "SearchRejoinImage"        = "_0x9F50"
    "RunAutoRejoinSequence"    = "_0x9F51"
    "StartPickPosition"        = "_0x9F52"
    "UpdateLostLandPosLabels"  = "_0x9F53"
    "SearchLostLandStart"      = "_0x9F54"
    "RunLostLandTick"          = "_0x9F55"
    "PerformLostLandZoomOut"   = "_0x9F56"
    "SendDiscordLandPosAlert"  = "_0x9F57"
    "SearchLostLandMapTree"    = "_0x9F58"
    "GetSafeRandomRobloxPoint" = "_0x9F59"
    "EnsureRobloxWindowedMaximized" = "_0x9F5A"
    "SearchStageBarImage"      = "_0x9F0C"
    "GetTypePriorityRank"      = "_0x9F0D"
    "TrySelectStageCard"       = "_0x9F0E"
    "SortActionListOnly"       = "_0x9F0F"
    "RefreshProfileList"       = "_0x9F10"
    "CheckProcessDetect"       = "_0x9F11"
    "SearchCombatButton"       = "_0x9F12"
    "DetectCurrentStage"       = "_0x9F13"
    "LoadProfileByName"        = "_0x9F14"
    "SearchContinueMid"        = "_0x9F15"
    "ClickCenterScreen"        = "_0x9F16"
    "DetectTurnPicSet"         = "_0x9F17"
    "SearchStageImage"         = "_0x9F18"
    "ClickImageCenter"         = "_0x9F19"
    "OnCycleCompleted"         = "_0x9F1A"
    "ScanStageCards"           = "_0x9F1B"
    "ScanAllHPBars"            = "_0x9F1C"
    "IsCardBetter"             = "_0x9F1D"
    "LoadSettings"             = "_0x9F1E"
    "ClickClient"              = "_0x9F1F"
    "ClickAt"                  = "_0x9F20"
    "OnActionTypeChange"       = "_0x8E01"
    "BtnTestStageScan"         = "_0x8E02"
    "OnLVActionClick"          = "_0x8E03"
    "BtnDeleteProfile"         = "_0x8E04"
    "StageCheckTimer"          = "_0x8E05"
    "BtnDeleteAction"          = "_0x8E06"
    "BtnClearActions"          = "_0x8E07"
    "BtnSaveSettings"          = "_0x8E08"
    "BtnSaveProfile"           = "_0x8E09"
    "BtnLoadProfile"           = "_0x8E0A"
    "BtnTestWebhook"           = "_0x8E0B"
    "BtnResetCycle"            = "_0x8E0C"
    "BtnEditAction"            = "_0x8E0D"
    "BtnTestCombat"            = "_0x8E0E"
    "BtnAddAction"             = "_0x8E0F"
    "BtnStartBot"              = "_0x8E10"
    "BtnStopBot"              = "_0x8E11"
    "MainBotLoop"              = "_0x8E12"
    "BtnTestHP"                = "_0x8E13"
    "BtnCopyMyHWID"            = "_0x8E14"
    "OnChkShowDetectBox"       = "_0x8E17"
    "AutoClearHPOverlayTimer"  = "_0x8E18"
    "AutoClearDetOvl1Timer"    = "_0x8E19"
    "AutoClearDetOvl2Timer"    = "_0x8E1A"
    "BtnLangTH"                = "_0x8E1C"
    "BtnLangEN"                = "_0x8E1D"
    "OnChkMultiplayer"         = "_0x8E1E"
    "MPDDLAnimTimer"           = "_0x8E1F"
    "OnSpeedModeChange"        = "_0x8E20"
    "OnAutoRejoinChange"       = "_0x8E21"
    "BtnRejoinNow"             = "_0x8E22"
    "BtnTestRejoinImg"         = "_0x8E23"
    "AutoRejoinTimer"          = "_0x8E24"
    "RejoinStatusTimer"        = "_0x8E25"
    "BtnModeLandGrinding"      = "_0x8E26"
    "BtnModeLostLand"          = "_0x8E27"
    "BtnPickZoomPos"           = "_0x8E28"
    "BtnPickLandPos"           = "_0x8E29"
    "PickPosTooltipTimer"      = "_0x8E2A"
    "OnPickPosConfirm"         = "_0x8E2B"
    "BtnTestStartImg"          = "_0x8E2C"
    "BtnTestZoom"              = "_0x8E2D"
    "CurrentRepeatStep"        = "_0x7C01"
    "CurrentStageName"         = "_0x7C02"
    "CurrentStageNum"          = "_0x7C03"
    "CurrentOrderIdx"          = "_0x7C04"
    "ContinueVariants"         = "_0x7C05"
    "stageScanTick"            = "_0x7C06"
    "SkullColorVar"            = "_0x7C07"
    "SettingsFile"             = "_0x7C08"
    "HPColorVar"               = "_0x7C09"
    "ProfileDir"               = "_0x7C0A"
    "ActionList"               = "_0x7C0B"
    "inMainLoop"               = "_0x7C0C"
    "StageTypes"               = "_0x7C0D"
    "StageFiles"               = "_0x7C0E"
    "StageNames"               = "_0x7C0F"
    "IsRunning"                = "_0x7C10"
    "BrandName"                = "_0x7C11"
    "ImageDir"                 = "_0x7C12"
    "AllowedHWIDs"             = "_0x7C13"
    "OnlineHWIDUrl"            = "_0x7C14"
    "SkipFocusLastActive"      = "_0x7C15"
    "SkipFocusMode"            = "_0x7C16"
    "LangChosen"               = "_0x7C17"
    "AppLang"                  = "_0x7C19"
    "ForceBottomHPMode"        = "_0x7C1A"
    "IsRejoining"              = "_0x7C1B"
    "CancelRejoin"             = "_0x7C1C"
    "NextRejoinTick"           = "_0x7C1D"
    "LastRejoinSummary"        = "_0x7C1E"
    "AppMode"                  = "_0x7C1F"
    "ModeChosen"               = "_0x7C20"
    "PickingPosMode"           = "_0x7C25"
    "LostLandState"            = "_0x7C26"
    "LostLandWaitStartTick"    = "_0x7C27"
    "LostLandRandTries"        = "_0x7C28"
}

foreach ($k in $identMap.Keys) {
    $v = $identMap[$k]
    $obf = [regex]::Replace($obf, "\b$k\b", $v)
    $obf = [regex]::Replace($obf, "\bg$k\b", "g$v")
}

$header = @"
/*
================================================================================
  [LOCKED & ENCRYPTED] Sukiii FL Macro.co
  Copyright (C) 2026 Sukiii FL Macro.co - All Rights Reserved.
  Anti-Tamper & HWID Whitelist Active: Modifying this file or running on an
  unregistered machine is strictly prohibited.
  HEX-SIG: 53-75-6B-69-69-69-20-46-4C-20-4D-61-63-72-6F-2E-63-6F
================================================================================
*/
"@

$finalObf = $header + "`r`n" + $obf
[System.IO.File]::WriteAllText($ahkPath, $finalObf, $utf8Bom)
Write-Host "[OK] Updated obfuscated Sukiii FL Macro.co.ahk" -ForegroundColor Cyan

$cs = @"
using System;
using System.Runtime.InteropServices;

public class ResBuilder {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr BeginUpdateResource(string pFileName, bool bDeleteExistingResources);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern bool UpdateResource(IntPtr hUpdate, IntPtr lpType, string lpName, ushort wLanguage, byte[] lpData, uint cbData);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool EndUpdateResource(IntPtr hUpdate, bool fDiscard);

    public static bool CompileAhk(string binFile, string exeFile, byte[] scriptBytes) {
        System.IO.File.Copy(binFile, exeFile, true);
        IntPtr hUpdate = BeginUpdateResource(exeFile, false);
        if (hUpdate == IntPtr.Zero) return false;
        bool ok = UpdateResource(hUpdate, (IntPtr)10, ">AUTOHOTKEY SCRIPT<", 0x0409, scriptBytes, (uint)scriptBytes.Length);
        if (!ok) return false;
        return EndUpdateResource(hUpdate, false);
    }
}
"@
Add-Type -TypeDefinition $cs

$scriptPayload = "; <COMPILER: v1.1.37.02>`r`n" + $finalObf
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$payloadBytes = $utf8NoBom.GetBytes($scriptPayload)

foreach ($ep in @($exePath1, $exePath2)) {
    try {
        $ok = [ResBuilder]::CompileAhk($binPath, $ep, $payloadBytes)
        Write-Host "[SUCCESS] Built $(Split-Path $ep -Leaf): $ok" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] Could not overwrite $(Split-Path $ep -Leaf) - please close the running EXE window first." -ForegroundColor Yellow
    }
}
