#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
CoordMode, Pixel, Screen
CoordMode, Mouse, Screen
SetBatchLines, -1
SetMouseDelay, 2
ListLines, Off

; ==============================================================================
; GLOBAL VARIABLES & CONFIG
; ==============================================================================
global ImageDir := A_ScriptDir . "\image\Stage"
global ProfileDir := A_ScriptDir . "\Profiles"
global SettingsFile := A_ScriptDir . "\settings.ini"

if !FileExist(ProfileDir)
    FileCreateDir, %ProfileDir%

global IsRunning := false
global inMainLoop := false
global inCombatHint := false
global stageScanTick := 0
global ForceBottomHPMode := false
global CombatStallStage := 0
global CombatStallStartTick := 0
global SkipPressCount := 0
global LastSkipTick := 0
global CycleCount := 0
global CurrentStageName := "Unknown"
global CurrentStageNum := 0

; Action Macro Data Structure
; Each element is an Object: {Order: int, Type: "Attack"|"Skill"|"Focus", SkillNum: 1..4, Count: int, HPPrio: "MostHP"|"LowHP"}
global ActionList := []
global CurrentOrderIdx := 1
global CurrentRepeatStep := 1

; Stage Progress Settings
global EnableStageProgress := 1
global EnableTypePrio := 1
global EnableDangerPrio := 1
global DangerPrioMode := "Lowest" ; "Lowest" or "Highest"
global AskChoiceMode := "Battle ตลอด" ; "Battle ตลอด" or "หนีตลอด"
global EnableWebhook := 1
global WebhookURL := ""
global ImageVar := 40             ; Default ImageSearch color variation
global HPColorVar := 22           ; Default HP bar color variation (0xC5513F)
global SkullColorVar := 30        ; Default Skull color variation (0xFDF5DA)
global BrandName := "Sukiii FL Macro.co"
global AllowedHWIDs := "SUKIII-457E-838C-69AE" ; Automatically populated from hwid_list.txt by build_exe.ps1
global OnlineHWIDUrl := "https://pastebin.com/b8QQqeuJ"                     ; Automatically populated from hwid_list.txt by build_exe.ps1
global CurrentHWID := ""
global AppLang := "TH"
global AppMode := "LandGrinding"
global LangHwnd := 0
global LangChosen := "TH"
global ModeChosen := ""
global RadLangTH, RadLangEN
global TxtZoomPos, TxtLandPos
global ZoomPosX := -1, ZoomPosY := -1, LandPosX := -1, LandPosY := -1
global PickingPosMode := ""
global LostLandState := 0
global LostLandWaitStartTick := 0
global LostLandRandTries := 0

; Stage Types List
global StageTypes := ["Elite", "Event", "Fight", "Route", "Secret", "Shop"]

; Super-global GUI Control Variables (so all functions can access them safely)
global MainHwnd
global TxtBotStatus, TxtCurrentStage, TxtCycleCount, TxtCurrentAction, TxtCopyright
global DDLActionType, DDLSkillNum, EdtActionCount, DDLHPPrio, EdtActionOrder, LVActions, CBProfileName
global ChkEnableStageProgress, DDLAskMode, ChkShowDetectBox, ChkNotLatestLand, ChkMultiplayer, DDLMultiplayerRole, ChkEnableTypePrio, ChkEnableDangerPrio
global DDLSpeedMode
global MPAnimTargetShow := 0, MPAnimStep := 0
; Speed Profile Timings (Default: Fast)
global SpdLoopMs := 20, SpdClickStepMs := 15, SpdClickHoldMs := 18
global SpdPreTurnMs := 60, SpdAtkMenuMs := 135, SpdSkillMenuMs := 150, SpdSkillChkMs := 145
global SpdAfterHPMs := 100, SpdCenterGapMs := 80, SpdPostSkillRecheckMs := 110
global SpdPostTurnMs := 160, SpdPostFocusMs := 230, SpdPostCardMs := 110
global SpdPostUiMs := 75, SpdProcConfirmMs := 220, SpdContConfirmMs := 800, SpdPostReMs := 180
global DDLType1, DDLType2, DDLType3, DDLType4, DDLType5, DDLType6, DDLDangerMode, EdtImageVar
global ChkEnableWebhook, EdtWebhookURL
global ChkAutoRejoin, EdtRejoinMin, EdtRejoinTarget, TxtRejoinStatus
global IsRejoining := false, CancelRejoin := false, NextRejoinTick := 0, LastRejoinSummary := ""

VerifyCopyrightIntegrity()
PromptSelectLanguage()
VerifyHWIDLicense()

; ==============================================================================
; BUILD GUI
; ==============================================================================
mainTitle := (AppMode = "LostLand") ? "Sukiii FL Macro.co - Lost Land" : "Sukiii FL Macro.co - Land Grinding"
Gui, Main:New, +AlwaysOnTop +HwndMainHwnd, %mainTitle%
Gui, Main:Font, s9, Segoe UI

; --- 1. STATUS DASHBOARD ---
Gui, Main:Add, GroupBox, x10 y8 w460 h88, % LangTxt("สถานะการทำงาน (Status & Dashboard)", "Status & Dashboard")
Gui, Main:Add, Text, x22 y28 w60, % LangTxt("สถานะบอท:", "Bot Status:")
Gui, Main:Add, Text, x85 y28 w150 vTxtBotStatus cRed, % LangTxt("[ หยุดทำงาน / Stopped ]", "[ Stopped ]")
if (AppMode = "LostLand") {
    Gui, Main:Add, Text, x250 y28 w65, % LangTxt("โหมด:", "Mode:")
    Gui, Main:Add, Text, x320 y28 w135 vTxtCurrentStage cBlue, Lost Land
} else {
    Gui, Main:Add, Text, x250 y28 w65, % LangTxt("ด่านปัจจุบัน:", "Curr. Stage:")
    Gui, Main:Add, Text, x320 y28 w135 vTxtCurrentStage cBlue, % LangTxt("กำลังเช็ค...", "Checking...")
}

Gui, Main:Add, Text, x22 y50 w60, % LangTxt("จำนวนรอบ:", "Cycles:")
Gui, Main:Add, Text, x85 y50 w150 vTxtCycleCount, 0 Cycle(s)
Gui, Main:Add, Text, x250 y50 w65, % LangTxt("Action ล่าสุด:", "Last Action:")
Gui, Main:Add, Text, x320 y50 w140 vTxtCurrentAction, -

if (AppMode = "LostLand") {
    Gui, Main:Add, Button, x22 y70 w138 h22 gBtnStartBot, % LangTxt("เริ่ม (F1)", "Start (F1)")
    Gui, Main:Add, Button, x168 y70 w138 h22 gBtnStopBot, % LangTxt("หยุด (F2)", "Stop (F2)")
    Gui, Main:Add, Button, x314 y70 w146 h22 gBtnResetCycle, % LangTxt("รีเซ็ตรอบ/ลำดับ (F3)", "Reset Cycle (F3)")
} else {
    Gui, Main:Add, Button, x22 y70 w100 h22 gBtnStartBot, % LangTxt("เริ่ม (F1)", "Start (F1)")
    Gui, Main:Add, Button, x130 y70 w100 h22 gBtnStopBot, % LangTxt("หยุด (F2)", "Stop (F2)")
    Gui, Main:Add, Button, x238 y70 w110 h22 gBtnResetCycle, % LangTxt("รีเซ็ตรอบ/ลำดับ (F3)", "Reset Cycle (F3)")
    Gui, Main:Add, Button, x356 y70 w100 h22 gBtnTestHP, % LangTxt("เทสต์หาหลอดเลือด", "Test HP Scan")
}

; --- 2. ACTION MACRO (COMBAT MACRO) ---
Gui, Main:Add, GroupBox, x10 y102 w460 h295, % LangTxt("ระบบที่ 2: Action Macro (Combat Macro)", "System 2: Action Macro (Combat Macro)")

; Input Row Labels
Gui, Main:Add, Text, x22 y122 w75, % LangTxt("รูปแบบ (Action)", "Action Type")
Gui, Main:Add, Text, x102 y122 w55, % LangTxt("สกิล (1-4)", "Skill (1-4)")
Gui, Main:Add, Text, x162 y122 w60, % LangTxt("จำนวนครั้ง", "Repeat")
Gui, Main:Add, Text, x227 y122 w80, HP Priority
Gui, Main:Add, Text, x312 y122 w55, % LangTxt("ลำดับที่", "Order")

; Input Controls
Gui, Main:Add, DropDownList, x22 y140 w75 vDDLActionType gOnActionTypeChange, Attack||Skill|Focus
Gui, Main:Add, DropDownList, x102 y140 w55 vDDLSkillNum Disabled, 1||2|3|4
Gui, Main:Add, Edit, x162 y140 w55 h21 vEdtActionCount Number, 1
Gui, Main:Add, UpDown, Range1-99, 1
Gui, Main:Add, DropDownList, x227 y140 w80 vDDLHPPrio, MostHP||LowHP
Gui, Main:Add, Edit, x312 y140 w50 h21 vEdtActionOrder Number, 1

; Add / Edit / Delete Buttons
Gui, Main:Add, Button, x368 y139 w44 h23 gBtnAddAction, Add
Gui, Main:Add, Button, x416 y139 w44 h23 gBtnEditAction, Edit

; ListView for Action Sequence
Gui, Main:Add, ListView, x22 y170 w438 h150 vLVActions gOnLVActionClick Grid -Multi NoSortHdr, % LangTxt("ลำดับ|Action|Skill|จำนวนครั้ง|HP Priority", "Order|Action|Skill|Repeat|HP Priority")
LV_ModifyCol(1, "55 Integer Center")
LV_ModifyCol(2, "95 Center")
LV_ModifyCol(3, "65 Center")
LV_ModifyCol(4, "85 Integer Center")
LV_ModifyCol(5, "110 Center")

;Delete & Profile Controls
Gui, Main:Add, Button, x22 y326 w80 h24 gBtnDeleteAction, % LangTxt("ลบที่เลือก", "Delete")
Gui, Main:Add, Button, x108 y326 w80 h24 gBtnClearActions, % LangTxt("ล้างทั้งหมด", "Clear All")
Gui, Main:Add, Text, x196 y330 w48, % LangTxt("ความเร็ว:", "Speed:")
Gui, Main:Add, DropDownList, x246 y327 w88 vDDLSpeedMode gOnSpeedModeChange, Normal|Fast||Turbo
Gui, Main:Add, Button, x340 y326 w120 h24 gBtnTestCombat, % LangTxt("เทสต์ Combat (1 เทิร์น)", "Test Combat (1 Turn)")

Gui, Main:Add, Text, x22 y362 w45, % LangTxt("โปรไฟล์:", "Profile:")
Gui, Main:Add, ComboBox, x70 y359 w165 vCBProfileName, Default
Gui, Main:Add, Button, x242 y358 w70 h24 gBtnSaveProfile, Save
Gui, Main:Add, Button, x316 y358 w70 h24 gBtnLoadProfile, Load
Gui, Main:Add, Button, x390 y358 w70 h24 gBtnDeleteProfile, % LangTxt("ลบไฟล์", "Delete")

; --- 3. STAGE PROGRESS & PRIORITY (SYSTEM 4) OR LOST LAND SETUP ---
if (AppMode = "LostLand") {
    yOff := -88
    Gui, Main:Add, GroupBox, x10 y403 w460 h114, % LangTxt("ตั้งค่าโหมด Lost Land (Zoom & Land Position)", "Lost Land Setup (Zoom & Land Position)")
    Gui, Main:Add, CheckBox, x22 y425 vChkShowDetectBox gOnChkShowDetectBox Checked, % LangTxt("แสดงกรอบ Detect Box", "Show Detect Box")
    Gui, Main:Add, Text, x182 y425 w110, % LangTxt("ความคลาดเคลื่อนภาพ:", "Image Tolerance:")
    Gui, Main:Add, Edit, x294 y422 w44 h21 vEdtImageVar Number, %ImageVar%
    Gui, Main:Add, Button, x346 y421 w114 h23 gBtnSaveSettings, % LangTxt("บันทึกการตั้งค่า", "Save Settings")

    Gui, Main:Add, Button, x22 y452 w126 h24 gBtnPickZoomPos, Pick Position Zoom
    Gui, Main:Add, Text, x154 y456 w148 vTxtZoomPos cBlue, % LangTxt("Zoom: ยังไม่ได้เลือก", "Zoom: Not set")
    Gui, Main:Add, Button, x308 y452 w152 h24 gBtnTestZoom, % LangTxt("เทสต์ Zoom (ซูมออก)", "Test Zoom Out")

    Gui, Main:Add, Button, x22 y482 w126 h24 gBtnPickLandPos, Pick Position Land
    Gui, Main:Add, Text, x154 y486 w148 vTxtLandPos cBlue, % LangTxt("Land: ยังไม่ได้เลือก", "Land: Not set")
    Gui, Main:Add, Button, x308 y482 w152 h24 gBtnTestStartImg, % LangTxt("เทสต์ Map Tree / Start", "Test Map Tree / Start")
} else {
    yOff := 0
    Gui, Main:Add, GroupBox, x10 y403 w460 h202, % LangTxt("ระบบที่ 4: Stage Progress & Priority", "System 4: Stage Progress & Priority")
    Gui, Main:Add, CheckBox, x22 y423 vChkEnableStageProgress Checked, % LangTxt("เปิดใช้งานระบบเลือกด่านอัตโนมัติ (Stage Progress)", "Enable Auto Stage Selection (Stage Progress)")

    Gui, Main:Add, Text, x22 y447 w88, % LangTxt("เมื่อเจอทางเลือก:", "Choice Mode:")
    Gui, Main:Add, DropDownList, x112 y444 w120 vDDLAskMode, % LangTxt("Battle ตลอด||หนีตลอด", "Always Battle||Always Flee")
    Gui, Main:Add, CheckBox, x248 y446 vChkShowDetectBox gOnChkShowDetectBox Checked, % LangTxt("แสดงกรอบ Detect Box", "Show Detect Box")

    Gui, Main:Add, CheckBox, x22 y470 w165 vChkNotLatestLand Right, Not lastest Land Stage?
    Gui, Main:Add, CheckBox, x248 y470 w95 vChkMultiplayer gOnChkMultiplayer, Multiplayer?
    Gui, Main:Add, DropDownList, x348 y467 w110 vDDLMultiplayerRole Hidden, Leader||Member

    Gui, Main:Add, CheckBox, x22 y494 vChkEnableTypePrio Checked, % LangTxt("เปิด Priority ประเภทด่าน (เรียงความสำคัญ 1 -> 6):", "Enable Stage Type Priority (Order 1 -> 6):")
    Gui, Main:Add, Text, x22 y516 w18, 1:
    Gui, Main:Add, DropDownList, x36 y513 w60 vDDLType1, Elite||Event|Fight|Route|Secret|Shop
    Gui, Main:Add, Text, x100 y516 w18, 2:
    Gui, Main:Add, DropDownList, x114 y513 w60 vDDLType2, Elite|Event||Fight|Route|Secret|Shop
    Gui, Main:Add, Text, x178 y516 w18, 3:
    Gui, Main:Add, DropDownList, x192 y513 w60 vDDLType3, Elite|Event|Fight||Route|Secret|Shop
    Gui, Main:Add, Text, x256 y516 w18, 4:
    Gui, Main:Add, DropDownList, x270 y513 w60 vDDLType4, Elite|Event|Fight|Route||Secret|Shop
    Gui, Main:Add, Text, x334 y516 w18, 5:
    Gui, Main:Add, DropDownList, x348 y513 w60 vDDLType5, Elite|Event|Fight|Route|Secret||Shop
    Gui, Main:Add, Text, x412 y516 w18, 6:
    Gui, Main:Add, DropDownList, x36 y541 w60 vDDLType6, Elite|Event|Fight|Route|Secret|Shop||
    Gui, Main:Add, Text, x22 y544 w14, 6:

    Gui, Main:Add, CheckBox, x114 y544 vChkEnableDangerPrio Checked, % LangTxt("เปิด Priority หัวกะโหลก (Danger 0-5):", "Enable Danger Skull Priority (0-5):")
    Gui, Main:Add, DropDownList, x348 y541 w110 vDDLDangerMode, Lowest||Highest

    Gui, Main:Add, Text, x22 y578 w115, % LangTxt("ค่าความคลาดเคลื่อนภาพ:", "Image Tolerance:")
    Gui, Main:Add, Edit, x140 y575 w45 h21 vEdtImageVar Number, %ImageVar%
    Gui, Main:Add, Button, x200 y574 w125 h24 gBtnSaveSettings, % LangTxt("บันทึกการตั้งค่า", "Save Settings")
    Gui, Main:Add, Button, x335 y574 w125 h24 gBtnTestStageScan, % LangTxt("เทสต์สแกนด่าน+กะโหลก", "Test Stage + Skulls")
}

; --- 4. DISCORD WEBHOOK & COPYRIGHT ---
y4 := 610 + yOff
Gui, Main:Add, GroupBox, % "x10 y" . y4 . " w460 h80", % LangTxt("ระบบแจ้งเตือน Discord Webhook (Cycle Alert)", "Discord Webhook Alert (Cycle Completed)")
Gui, Main:Add, CheckBox, % "x22 y" . (y4 + 20) . " vChkEnableWebhook Checked", % LangTxt("แจ้งเตือน Discord เมื่อจบ Cycle", "Notify Discord on Cycle complete")
Gui, Main:Add, Button, % "x252 y" . (y4 + 17) . " w102 h23 gBtnCopyMyHWID", % LangTxt("คัดลอก HWID", "Copy HWID")
Gui, Main:Add, Button, % "x360 y" . (y4 + 17) . " w100 h23 gBtnTestWebhook", % LangTxt("เทสต์ Webhook", "Test Webhook")
Gui, Main:Add, Text, % "x22 y" . (y4 + 48) . " w60", Webhook:
Gui, Main:Add, Edit, % "x82 y" . (y4 + 45) . " w378 h21 vEdtWebhookURL", %WebhookURL%

; --- 5. AUTO REJOIN ROBLOX (KILL & RE-ENTER / LOST LAND) ---
y5 := 696 + yOff
rjTitle := (AppMode = "LostLand") ? LangTxt("ระบบรีจอย Roblox อัตโนมัติ (Lost Land: Play -> 335,529 -> 659,622 -> 1485,801)", "Auto Rejoin Roblox (Lost Land Anti-Lag)") : LangTxt("ระบบรีจอย Roblox อัตโนมัติ (Kill & เข้าแมพใหม่แก้แลค)", "Auto Rejoin Roblox (Kill & Re-enter Anti-Lag)")
rjTestBtn := (AppMode = "LostLand") ? LangTxt("เทสต์ Play / Start", "Test Play / Start") : LangTxt("เทสต์ Play/Re-enter", "Test Play/Re-enter")
Gui, Main:Add, GroupBox, % "x10 y" . y5 . " w460 h88", %rjTitle%
Gui, Main:Add, CheckBox, % "x22 y" . (y5 + 20) . " w148 vChkAutoRejoin gOnAutoRejoinChange Checked", % LangTxt("รีจอย Roblox ทุก:", "Auto Rejoin every:")
Gui, Main:Add, Edit, % "x172 y" . (y5 + 17) . " w40 h21 vEdtRejoinMin gOnAutoRejoinChange Number", 60
Gui, Main:Add, Text, % "x216 y" . (y5 + 20) . " w32", % LangTxt("นาที", "min")
Gui, Main:Add, Button, % "x252 y" . (y5 + 16) . " w102 h23 gBtnRejoinNow", % LangTxt("รีจอยทันที", "Rejoin Now")
Gui, Main:Add, Button, % "x360 y" . (y5 + 16) . " w100 h23 gBtnTestRejoinImg", %rjTestBtn%
Gui, Main:Add, Text, % "x22 y" . (y5 + 47) . " w64", % LangTxt("แมพ/ลิงก์:", "Map/Link:")
Gui, Main:Add, Edit, % "x88 y" . (y5 + 44) . " w372 h21 vEdtRejoinTarget", 107948734900810
Gui, Main:Add, Text, % "x22 y" . (y5 + 70) . " w438 vTxtRejoinStatus cBlue", % LangTxt("พร้อมใช้งาน (เริ่มนับเวลาเมื่อกด F1 เริ่มบอท)", "Ready (Timer starts when bot runs via F1)")

yF := 790 + yOff
Gui, Main:Add, Text, % "x22 y" . yF . " w300 cGray", % LangTxt("HWID: " . CurrentHWID . " | [F1] เริ่ม [F2] หยุด [F3] รีเซ็ต", "HWID: " . CurrentHWID . " | [F1] Start [F2] Stop [F3] Reset")
Gui, Main:Font, s8 Bold, Segoe UI
Gui, Main:Add, Text, % "x315 y" . yF . " w155 Right vTxtCopyright cNavy", © Sukiii FL Macro.co
Gui, Main:Font, s9 Norm, Segoe UI

; Initialize Profiles & Settings
RefreshProfileList()
LoadSettings()
guiH := 814 + yOff
Gui, Main:Show, w480 h%guiH%
Gui, Main:Submit, NoHide
if (AppMode = "LandGrinding")
    SetTimer, StageCheckTimer, 2000
SetTimer, RejoinStatusTimer, 5000
UpdateRejoinStatusDisplay()
return

; ==============================================================================
; HOTKEYS
; ==============================================================================
F1::Gosub, BtnStartBot
F2::Gosub, BtnStopBot
F3::Gosub, BtnResetCycle
F4::Reload

MainGuiClose:
ExitApp

; ==============================================================================
; LANGUAGE SELECTOR (STARTUP POPUP TH / EN)
; ==============================================================================
LangTxt(thText, enText) {
    return (AppLang = "EN") ? enText : thText
}

IsAskModeBattle(val) {
    return (val != "หนีตลอด" && val != "Always Flee")
}

IsAskModeFlee(val) {
    return (val = "หนีตลอด" || val = "Always Flee")
}

PromptSelectLanguage() {
    LangChosen := "TH"
    ModeChosen := ""
    Gui, LangSel:New, +AlwaysOnTop -MinimizeBox -MaximizeBox +LastFound +HwndLangHwnd, Sukiii FL Macro.co
    Gui, LangSel:Font, s10 Bold, Segoe UI
    Gui, LangSel:Add, Text, x15 y14 w290 Center, Sukiii FL Macro.co
    Gui, LangSel:Font, s9 Norm, Segoe UI
    Gui, LangSel:Add, Text, x15 y38 w290 Center, 1. เลือกภาษา / Select Language
    Gui, LangSel:Add, Radio, x45 y60 w125 vRadLangTH gBtnLangTH Checked, ภาษาไทย (Thai)
    Gui, LangSel:Add, Radio, x185 y60 w105 vRadLangEN gBtnLangEN, English
    Gui, LangSel:Add, Text, x15 y88 w290 Center, 2. เลือกโหมด / Select Mode
    Gui, LangSel:Add, Button, x20 y112 w135 h38 gBtnModeLandGrinding Default, Land Grinding
    Gui, LangSel:Add, Button, x165 y112 w135 h38 gBtnModeLostLand, Lost Land
    Gui, LangSel:Show, w320 h166 Center
    if (!LangHwnd)
        LangHwnd := WinExist()
    WinWaitClose, ahk_id %LangHwnd%
    if (ModeChosen = "")
        ExitApp
    AppLang := (LangChosen = "EN") ? "EN" : "TH"
    AppMode := ModeChosen
}

BtnLangTH:
    LangChosen := "TH"
return

BtnLangEN:
    LangChosen := "EN"
return

BtnModeLandGrinding:
    ModeChosen := "LandGrinding"
    Gui, LangSel:Destroy
return

BtnModeLostLand:
    ModeChosen := "LostLand"
    Gui, LangSel:Destroy
return

LangSelGuiClose:
LangSelGuiEscape:
    ModeChosen := ""
    Gui, LangSel:Destroy
return

; ==============================================================================
; BOT CONTROL BUTTONS
; ==============================================================================
BtnStartBot:
    VerifyCopyrightIntegrity()
    Gui, Main:Submit, NoHide
    ApplySpeedMode(DDLSpeedMode)
    if (IsRunning)
        return
    if (AppMode = "LostLand" && (ZoomPosX < 0 || ZoomPosY < 0 || LandPosX < 0 || LandPosY < 0)) {
        t := LangTxt("ยังไม่ได้เลือกตำแหน่ง", "Positions Not Set")
        m := LangTxt("กรุณากดปุ่ม Pick Position Zoom และ Pick Position Land แล้วกด Esc บันทึกพิกัดให้ครบก่อนเริ่มบอทครับ", "Please use Pick Position Zoom and Pick Position Land (press Esc to save) before starting.")
        MsgBox, 48, %t%, %m%
        return
    }
    IsRunning := true
    CancelRejoin := false
    inCombatHint := false
    ForceBottomHPMode := false
    CombatStallStage := 0
    CombatStallStartTick := 0
    SkipPressCount := 0
    LastSkipTick := 0
    LostLandState := 0
    LostLandWaitStartTick := 0
    LostLandRandTries := 0
    GuiControl, Main:+cGreen, TxtBotStatus
    GuiControl, Main:, TxtBotStatus, % LangTxt("[ กำลังทำงาน / Running ]", "[ Running ]")
    SetTimer, MainBotLoop, %SpdLoopMs%
    ScheduleAutoRejoin()
return

BtnStopBot:
    IsRunning := false
    CancelRejoin := true
    inMainLoop := false
    inCombatHint := false
    ForceBottomHPMode := false
    CombatStallStage := 0
    CombatStallStartTick := 0
    SkipPressCount := 0
    LastSkipTick := 0
    LostLandState := 0
    LostLandWaitStartTick := 0
    LostLandRandTries := 0
    NextRejoinTick := 0
    SetTimer, MainBotLoop, Off
    SetTimer, AutoRejoinTimer, Off
    ClearAllDetectOverlays()
    GuiControl, Main:+cRed, TxtBotStatus
    GuiControl, Main:, TxtBotStatus, % LangTxt("[ หยุดทำงาน / Stopped ]", "[ Stopped ]")
    UpdateRejoinStatusDisplay()
return

BtnResetCycle:
    CycleCount := 0
    CurrentOrderIdx := 1
    CurrentRepeatStep := 1
    inCombatHint := false
    ForceBottomHPMode := false
    CombatStallStage := 0
    CombatStallStartTick := 0
    SkipPressCount := 0
    LastSkipTick := 0
    LostLandState := 0
    LostLandWaitStartTick := 0
    LostLandRandTries := 0
    GuiControl, Main:, TxtCycleCount, %CycleCount% Cycle(s)
    GuiControl, Main:, TxtCurrentAction, % LangTxt("รีเซ็ตแล้ว (ลำดับ 1)", "Reset (Order #1)")
return

OnChkMultiplayer:
    Gui, Main:Submit, NoHide
    MPAnimTargetShow := ChkMultiplayer ? 1 : 0
    MPAnimStep := 0
    if (MPAnimTargetShow) {
        GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w6
        GuiControl, Main:Show, DDLMultiplayerRole
    }
    SetTimer, MPDDLAnimTimer, 12
return

OnSpeedModeChange:
    Gui, Main:Submit, NoHide
    ApplySpeedMode(DDLSpeedMode)
    if (IsRunning)
        SetTimer, MainBotLoop, %SpdLoopMs%
return

ApplySpeedMode(modeName := "Fast") {
    if (modeName = "Normal") {
        SpdLoopMs := 45, SpdClickStepMs := 22, SpdClickHoldMs := 24
        SpdPreTurnMs := 120, SpdAtkMenuMs := 220, SpdSkillMenuMs := 240, SpdSkillChkMs := 240
        SpdAfterHPMs := 180, SpdCenterGapMs := 140, SpdPostSkillRecheckMs := 180
        SpdPostTurnMs := 260, SpdPostFocusMs := 340, SpdPostCardMs := 180
        SpdPostUiMs := 120, SpdProcConfirmMs := 300, SpdContConfirmMs := 1000, SpdPostReMs := 260
    } else if (modeName = "Turbo") {
        SpdLoopMs := 15, SpdClickStepMs := 10, SpdClickHoldMs := 14
        SpdPreTurnMs := 35, SpdAtkMenuMs := 95, SpdSkillMenuMs := 110, SpdSkillChkMs := 105
        SpdAfterHPMs := 70, SpdCenterGapMs := 55, SpdPostSkillRecheckMs := 80
        SpdPostTurnMs := 115, SpdPostFocusMs := 180, SpdPostCardMs := 80
        SpdPostUiMs := 55, SpdProcConfirmMs := 160, SpdContConfirmMs := 600, SpdPostReMs := 140
    } else {
        ; Fast (Default)
        SpdLoopMs := 20, SpdClickStepMs := 15, SpdClickHoldMs := 18
        SpdPreTurnMs := 60, SpdAtkMenuMs := 135, SpdSkillMenuMs := 150, SpdSkillChkMs := 145
        SpdAfterHPMs := 100, SpdCenterGapMs := 80, SpdPostSkillRecheckMs := 110
        SpdPostTurnMs := 160, SpdPostFocusMs := 230, SpdPostCardMs := 110
        SpdPostUiMs := 75, SpdProcConfirmMs := 220, SpdContConfirmMs := 800, SpdPostReMs := 180
    }
}

MPDDLAnimTimer:
    MPAnimStep++
    totalSteps := 10
    if (MPAnimStep >= totalSteps) {
        SetTimer, MPDDLAnimTimer, Off
        if (MPAnimTargetShow) {
            GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w110
            GuiControl, Main:Show, DDLMultiplayerRole
        } else {
            GuiControl, Main:Hide, DDLMultiplayerRole
            GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w110
        }
        return
    }
    t := MPAnimStep / totalSteps
    if (MPAnimTargetShow) {
        eased := 1 - ((1 - t) * (1 - t) * (1 - t))
        curW := Round(6 + (104 * eased))
    } else {
        eased := t * t * t
        curW := Round(110 - (104 * eased))
    }
    GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w%curW%
return

; ==============================================================================
; MAIN BOT LOOP (Coordinates System 1, System 2, System 4)
; ==============================================================================
MainBotLoop:
    if (!IsRunning || IsRejoining)
        return
    if (inMainLoop)
        return
    inMainLoop := true
    Gui, Main:Submit, NoHide
    stageScanTick++

    if (AppMode = "LostLand") {
        RunLostLandTick()
        inMainLoop := false
        return
    }

    ; --------------------------------------------------------------------------
    ; SYSTEM 1: PROCESS DETECT (RE > To [if checked] > Continuemid -> Re = 1 Cycle)
    ; --------------------------------------------------------------------------
    if (CheckProcessDetect(false)) {
        inMainLoop := false
        return
    }

    ; --------------------------------------------------------------------------
    ; MULTIPLAYER MONITOR (Leader -> Set out | Member -> Rea ตรวจจับตลอดเวลาไม่มีหยุด)
    ; --------------------------------------------------------------------------
    if (ChkMultiplayer && CheckMultiplayerButton()) {
        inMainLoop := false
        return
    }

    ; --------------------------------------------------------------------------
    ; SYSTEM 2: COMBAT MACRO (Detect NotReady/NoEnergy -> Focus, or turnpicset -> Action)
    ; --------------------------------------------------------------------------
    if (inCombatHint || Mod(stageScanTick, 3) = 0) {
        if (CheckNotReadyOrNoEnergy()) {
            inCombatHint := true
            if (CombatStallStartTick = 0) {
                CombatStallStage := 0
                CombatStallStartTick := A_TickCount
            }
            GuiControl, Main:, TxtCurrentAction, % LangTxt("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
            ClickClient(264, 990)
            Sleep, %SpdPostFocusMs%
            inMainLoop := false
            return
        }
    }

    ; ลูปแก้ศัตรูที่เลือกหลอด HP บนไม่ได้ (เช็คก่อน DetectTurnPicSet เพื่อให้สลับโหมดตรงเวลาแม้ปุ่ม attack/Free จะยังค้างบนจอ):
    ; หลัง Action เสร็จแล้วไม่เจอ Continue ครบ 15 วิ -> เริ่ม Action ถัดไปแบบเลือกหลอดล่างสุด -> ไม่เจออีก 15 วิ -> กด Focus -> วนลูปจนกว่าจะเจอ Continue/Re/To
    if (CombatStallStartTick > 0 && (A_TickCount - CombatStallStartTick) >= 15000) {
        if (CheckProcessDetect(true)) {
            inMainLoop := false
            return
        }
        if (CombatStallStage = 0 || CombatStallStage = 2) {
            CombatStallStage := 1
            CombatStallStartTick := A_TickCount
            GuiControl, Main:, TxtCurrentAction, % LangTxt("ไม่เจอ Continue 15 วิ -> Action ถัดไป (หลอดล่างสุด)", "No Continue 15s -> Next Action (Bottom HP)")
            ExecuteNextCombatAction(true)
            inMainLoop := false
            return
        } else if (CombatStallStage = 1) {
            CombatStallStage := 2
            CombatStallStartTick := A_TickCount
            GuiControl, Main:, TxtCurrentAction, % LangTxt("ไม่เจอ Continue อีก 15 วิ -> กด Focus", "No Continue +15s -> Click Focus")
            ClickClient(264, 990)
            Sleep, %SpdPostFocusMs%
            inMainLoop := false
            return
        }
    }

    if (DetectTurnPicSet()) {
        inCombatHint := true
        useBottomOverride := (CombatStallStage >= 1)
        ExecuteNextCombatAction(useBottomOverride)
        if (CombatStallStartTick = 0) {
            CombatStallStage := 0
            CombatStallStartTick := A_TickCount
        } else if (CombatStallStage = 2) {
            ; เพิ่งกลับมาจาก Focus แล้วทำ Action หลอดล่างสุดแล้ว -> เริ่มนับรอ 15 วิใหม่ก่อนกด Focus รอบถัดไป
            CombatStallStage := 1
            CombatStallStartTick := A_TickCount
        }
        inMainLoop := false
        return
    }

    ; --------------------------------------------------------------------------
    ; SYSTEM 4: STAGE PROGRESS (เลือกด่าน & 1ask / 2ask / 3ask / กล่องข้อความ)
    ; ขณะอยู่ในฉากต่อสู้ (inCombatHint) จะลดความถี่สแกนการ์ด/Dialog เหลือทุก 3 รอบเพื่อให้ลูปตัดสินใจเทิร์นเร็วสุดขีด
    ; --------------------------------------------------------------------------
    if (inCombatHint && Mod(stageScanTick, 3) != 0) {
        inMainLoop := false
        return
    }

    ; 1. เช็คการ์ดเลือกด่านทุกจังหวะทันที (มี Pre-gate สีพื้นการ์ด < 0.3ms ไม่ทำให้หน่วงตอนไม่มีการ์ด)
    if (ChkEnableStageProgress) {
        if (TrySelectStageCard()) {
            inCombatHint := false
            CombatStallStage := 0
            CombatStallStartTick := 0
            Sleep, %SpdPostCardMs%
            inMainLoop := false
            return
        }
    }

    ; 2. เช็คปุ่ม Battle โดยตรงทันทีเมื่อเลือก "Battle ตลอด" (ไม่ต้องรอให้ 1ask จับก่อน กันพลาดตอนสเกลหน้าต่าง Windowed)
    if (IsAskModeBattle(DDLAskMode)) {
        if (SearchBattleChoice(batX, batY, batW, batH)) {
            inCombatHint := false
            CombatStallStage := 0
            CombatStallStartTick := 0
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบปุ่ม Battle -> คลิก Battle", "Found Battle -> Click Battle")
            ClickImageCenter(batX, batY, batW, batH)
            Sleep, %SpdPostUiMs%
            inMainLoop := false
            return
        }
    }

    ; 3. เช็ค 1ask / 2ask / 3ask / ปุ่ม Skip (บังคับเปิดตลอด)
    ; - ถ้าเลือก "Battle ตลอด": เช็คซ้ำอีกรอบเผื่อปุ่ม Battle เพิ่งขึ้นพร้อม 1ask
    ; - ถ้าพบปุ่ม Skip (และไม่ได้กด Battle): กด Spacebar
    ; - ถ้าไม่พบปุ่ม Battle/Skip แต่เจอ 1-3ask: กดที่เดิม Client (578, 877)
    if (Check1AskOrDialogBox()) {
        inCombatHint := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        if (IsAskModeBattle(DDLAskMode)) {
            foundBattle := SearchBattleChoice(batX, batY, batW, batH)
            if (!foundBattle) {
                Sleep, 25
                foundBattle := SearchBattleChoice(batX, batY, batW, batH)
            }
            if (foundBattle) {
                GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ 1ask + Battle -> คลิก Battle", "Found 1ask + Battle -> Click Battle")
                ClickImageCenter(batX, batY, batW, batH)
                Sleep, %SpdPostUiMs%
                inMainLoop := false
                return
            }
        }
        if (SearchSkipButton(skX, skY, skW, skH)) {
            HandleSkipDetected()
            inMainLoop := false
            return
        }
        if (IsAskModeFlee(DDLAskMode))
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ 1-3ask (หนีตลอด) -> คลิก 578,877", "Found 1-3ask (Flee) -> Click 578,877")
        else
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ 1-3ask/Dialog -> คลิก 578,877", "Found 1-3ask/Dialog -> Click 578,877")
        ClickClient(578, 877)
        Sleep, %SpdPostUiMs%
        inMainLoop := false
        return
    }

    ; 4. เช็คปุ่ม Skip เดี่ยวๆ (กรณีขึ้นปุ่ม Skip บนหน้าจอโดยไม่มี 1ask)
    if (SearchSkipButton(skX, skY, skW, skH)) {
        inCombatHint := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        HandleSkipDetected()
        inMainLoop := false
        return
    }
    inMainLoop := false
return

HandleSkipDetected() {
    ; รอบแรก: กด Spacebar อย่างเดียว ยังไม่ต้องโฟกัส Re/To/Continue (มีกันเบิ้ล 1.2 วิหากปุ่มเดิมยังจางไม่หมด)
    ; รอบสอง: กด Spacebar แล้วเข้าโฟกัสหา Re/To/Continue 5 วินาที จากนั้นรีเซ็ตตัวนับกลับเป็น 0
    now := A_TickCount
    if (SkipPressCount = 0) {
        SkipPressCount := 1
        LastSkipTick := now
    } else if ((now - LastSkipTick) >= 1200) {
        SkipPressCount++
        LastSkipTick := now
    }

    if (SkipPressCount >= 2) {
        GuiControl, Main:, TxtCurrentAction, % LangTxt("พบปุ่ม Skip (รอบ 2) -> กด Spacebar + โฟกัส Re/To/Continue", "Found Skip (#2) -> Space + Focus Re/To/Continue")
        PressSkipSpace()
        Sleep, %SpdPostUiMs%
        SkipPressCount := 0
        LastSkipTick := 0
        FocusProcessDetectAfterSkip(5000)
    } else {
        GuiControl, Main:, TxtCurrentAction, % LangTxt("พบปุ่ม Skip (รอบ 1) -> กด Spacebar", "Found Skip (#1) -> Press Space")
        PressSkipSpace()
        Sleep, 220
    }
}

PressSkipSpace() {
    ; โฟกัสหน้าต่าง Roblox (ถ้ายังไม่ได้โฟกัส) แล้วกด Spacebar ค้าง 45ms เพื่อให้เกมรับปุ่ม Skip ชัวร์ 100%
    if !WinActive("ahk_exe RobloxPlayerBeta.exe") {
        if WinExist("ahk_exe RobloxPlayerBeta.exe")
            WinActivate, ahk_exe RobloxPlayerBeta.exe
        else if WinExist("Roblox")
            WinActivate, Roblox
        Sleep, 30
    }
    Send, {Space down}
    Sleep, 45
    Send, {Space up}
}

FocusProcessDetectAfterSkip(durationMs := 5000) {
    ; หลังคลิก Skip ให้โฟกัสเช็คลูป Re / To / Continuemid ต่อเนื่อง 5 วินาที (เช็คครบทุก variant ตามรอบ Speed และยังคงเช็ค Multiplayer ตลอดเวลา)
    Gui, Main:Submit, NoHide
    GuiControl, Main:, TxtCurrentAction, % LangTxt("กด Skip -> โฟกัสหา Re/To/Continue (5 วิ)...", "Skip -> Focusing Re/To/Continue (5s)...")
    startTick := A_TickCount
    while (IsRunning && (A_TickCount - startTick) < durationMs) {
        if (CheckProcessDetect(true))
            return true
        if (ChkMultiplayer && CheckMultiplayerButton())
            return true
        Sleep, %SpdLoopMs%
    }
    return false
}

CheckMultiplayerButton() {
    if (!ChkMultiplayer)
        return false
    role := (DDLMultiplayerRole = "Member") ? "Member" : "Leader"
    if (role = "Leader") {
        if (SearchMultiplayerImage("SetOut", mpX, mpY)) {
            inCombatHint := false
            CombatStallStage := 0
            CombatStallStartTick := 0
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Multiplayer (Leader): พบ Set out -> คลิก", "Multiplayer (Leader): Found Set out -> Click")
            ClickImageCenter(mpX, mpY, 72, 20)
            Sleep, 220
            return true
        }
    } else {
        if (SearchMultiplayerImage("Rea", mpX, mpY)) {
            inCombatHint := false
            CombatStallStage := 0
            CombatStallStartTick := 0
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Multiplayer (Member): พบ Ready -> คลิก", "Multiplayer (Member): Found Ready -> Click")
            ClickImageCenter(mpX, mpY, 64, 20)
            Sleep, 220
            return true
        }
    }
    return false
}

SearchMultiplayerImage(baseName, ByRef outX, ByRef outY) {
    static SetOutVariants := ["SetOut", "SetOut2", "SetOut3"]
    static lastSetOutName := "SetOut"

    ; SetOut สแกนเฉพาะโซนมุมขวาล่าง Screen (1634, 991) ถึง (1919, 1071) | Rea (Member) สแกนกว้าง (200, 180) ถึง (1919, 1071)
    if (baseName = "SetOut") {
        sx1 := 1634, sy1 := 991
        sx2 := Min(A_ScreenWidth, 1919), sy2 := Min(A_ScreenHeight, 1071)
    } else {
        sx1 := 200, sy1 := 180
        sx2 := Min(A_ScreenWidth, 1919), sy2 := Min(A_ScreenHeight, 1071)
    }
    PixelSearch, mpx, mpy, sx1, sy1, sx2, sy2, 0xB2863E, 34, Fast RGB
    if (ErrorLevel != 0)
        return false

    tplList := (baseName = "SetOut") ? SetOutVariants : [baseName]
    if (baseName = "SetOut" && lastSetOutName != "") {
        ordered := [lastSetOutName]
        for _, vName in tplList {
            if (vName != lastSetOutName)
                ordered.Push(vName)
        }
        tplList := ordered
    }

    for _, curName in tplList {
        fastPath := ImageDir . "\" . curName . "_fast.png"
        if FileExist(fastPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
            if (ErrorLevel = 0) {
                if (baseName = "SetOut")
                    lastSetOutName := curName
                boxW := (baseName = "SetOut") ? 85 : 75
                FlashDetectBox(outX, outY, boxW, 24, "00FF00", 550, 1)
                return true
            }
            continue
        }

        fullPath := ResolveStageImagePath(curName . ".png")
        if (fullPath != "") {
            v1 := Max(ImageVar, 55)
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *%v1% %fullPath%
            if (ErrorLevel = 0) {
                if (baseName = "SetOut")
                    lastSetOutName := curName
                boxW := (baseName = "SetOut") ? 104 : 81
                FlashDetectBox(outX, outY, boxW, 36, "00FF00", 550, 1)
                return true
            }
        }
    }
    return false
}

Check1AskOrDialogBox() {
    ; เช็คไอคอนตัวเลือก 1ask/2ask/3ask ในกรอบแคบ Screen (433, 674) ถึง (535, 955) (ใช้ _badge.png รองรับทั้ง Fullscreen 100% และ Windowed 97%)
    ax1 := 433, ay1 := 674
    ax2 := Min(A_ScreenWidth, 535), ay2 := Min(A_ScreenHeight, 955)
    for _, askName in ["1ask", "2ask", "3ask"] {
        badgePath := ImageDir . "\" . askName . "_badge.png"
        if FileExist(badgePath) {
            ImageSearch, fx, fy, ax1, ay1, ax2, ay2, *TransFF00FF *60 %badgePath%
            if (ErrorLevel = 0) {
                FlashDetectBox(fx, fy, 22, 22, "FFFF00", 500, 2)
                return true
            }
            continue
        }
        fullPath := ResolveStageImagePath(askName . ".png")
        if (fullPath != "") {
            ImageSearch, fx, fy, ax1, ay1, ax2, ay2, *50 %fullPath%
            if (ErrorLevel = 0) {
                FlashDetectBox(fx, fy, 33, 33, "FFFF00", 500, 2)
                return true
            }
        }
    }

    return false
}

SearchBattleChoice(ByRef outX, ByRef outY, ByRef outW := 60, ByRef outH := 12) {
    GetRobloxClientOffset(ox, oy)
    ; สแกนในโซนตัวเลือกคำตอบ (Client X: 380..1550, Y: 520..975) ด้วย _fast.png ที่รองรับทั้ง Fullscreen 100% และ Windowed 97%
    sx1 := Max(0, 380 + ox), sy1 := Max(0, 520 + oy)
    sx2 := Min(A_ScreenWidth, 1550 + ox), sy2 := Min(A_ScreenHeight, 975 + oy)

    fastPath := ImageDir . "\Battle_fast.png"
    textFastPath := ImageDir . "\Battle_text_fast.png"

    if FileExist(fastPath) {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
        if (ErrorLevel = 0) {
            outW := 60
            outH := 12
            FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
            return true
        }
    }
    if FileExist(textFastPath) {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %textFastPath%
        if (ErrorLevel = 0) {
            outW := 40
            outH := 11
            FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
            return true
        }
    }
    return false
}

SearchSkipButton(ByRef outX, ByRef outY, ByRef outW := 30, ByRef outH := 18) {
    ; ปุ่ม Skip อยู่ที่มุมขวาล่าง (Screen ~1769, 1012) -> บีบกรอบสแกนเหลือ 338x158 รองรับทั้ง Skip ปกติ และ Skip2 (มีลายน้ำ Activate Windows ทับ)
    static SkipVariants := ["Skip", "Skip2"]
    static lastSkipName := "Skip"
    sx1 := 1580, sy1 := 920
    sx2 := Min(A_ScreenWidth, 1918), sy2 := Min(A_ScreenHeight, 1078)

    orderList := (lastSkipName = "Skip2") ? ["Skip2", "Skip"] : SkipVariants
    for _, skName in orderList {
        fastPath := ImageDir . "\" . skName . "_fast.png"
        if FileExist(fastPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
            if (ErrorLevel = 0) {
                lastSkipName := skName
                outW := (skName = "Skip2") ? 34 : 30
                outH := 18
                FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
                return true
            }
            continue
        }

        fullPath := ResolveStageImagePath(skName . ".png")
        if (fullPath != "") {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *55 %fullPath%
            if (ErrorLevel = 0) {
                lastSkipName := skName
                outW := 50
                outH := 25
                FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
                return true
            }
        }
    }
    return false
}

; ==============================================================================
; SYSTEM 1: PROCESS DETECT IMPLEMENTATION
; ==============================================================================
OnCycleCompleted(shotFile := "") {
    CycleCount++
    CurrentOrderIdx := 1
    CurrentRepeatStep := 1
    GuiControl, Main:, TxtCycleCount, %CycleCount% Cycle(s)
    if (AppMode = "LostLand")
        GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land จบรอบ (+1 Cycle)", "Lost Land Clear (+1 Cycle)")
    else
        GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ Re.jpg (+1 Cycle)", "Found Re (+1 Cycle)")
    SendDiscordCycleWebhook(CycleCount, false, shotFile)
}

CheckProcessDetect(fullScan := false) {
    if (!inMainLoop)
        Gui, Main:Submit, NoHide

    ; 1. [Priority 1: RE] หา Re.jpg ก่อนเสมอ -> แคปหน้าจอตอนเจอ Re แล้วกดที่นั่น -> นับเป็น 1 Cycle แล้วส่ง Webhook พร้อมรูป
    if (SearchStageImage("Re.jpg", reX, reY)) {
        ForceBottomHPMode := false
        inCombatHint := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        SkipPressCount := 0
        LastSkipTick := 0
        shotFile := CaptureCycleScreenshot()
        ClickImageCenter(reX, reY, 96, 20)
        OnCycleCompleted(shotFile)
        Sleep, %SpdPostReMs%
        return true
    }

    ; 2. [Priority 2: To] หากติ๊ก "Not lastest Land Stage?" และเจอภาพ To -> วนเทียบหา Re ก่อนในช่วง SpdProcConfirmMs (RE > To > Continuemid)
    if (ChkNotLatestLand && SearchStageImage("To.png", toX, toY)) {
        ForceBottomHPMode := false
        inCombatHint := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        SkipPressCount := 0
        LastSkipTick := 0
        toWaitEnd := A_TickCount + SpdProcConfirmMs
        while (A_TickCount < toWaitEnd) {
            if (!IsRunning)
                return true
            if (SearchStageImage("Re.jpg", reX, reY)) {
                shotFile := CaptureCycleScreenshot()
                ClickImageCenter(reX, reY, 96, 20)
                OnCycleCompleted(shotFile)
                Sleep, %SpdPostReMs%
                return true
            }
            Sleep, 40
        }

        ; ถ้าเทียบแล้วยังไม่พบ Re ให้กดปุ่ม Go home (Solo: 774, 607 | Multiplayer: กดทั้ง 739, 662 และ 774, 607 [Screen] | Member รอ 1.5 วิก่อนกด)
        ClickToGoHome(false)
        if (!IsRunning)
            return true
        CurrentOrderIdx := 1
        CurrentRepeatStep := 1
        Sleep, %SpdPostUiMs%

        ; เช็ค Re.jpg อีกรอบเผื่อเด้งขึ้นมาหลังกดปุ่ม Go home
        if (SearchStageImage("Re.jpg", reX, reY)) {
            shotFile := CaptureCycleScreenshot()
            ClickImageCenter(reX, reY, 96, 20)
            OnCycleCompleted(shotFile)
            Sleep, %SpdPostReMs%
        }
        return true
    }

    ; 3. [Priority 3: Continuemid] หากเจอ Continuemid ให้วนรอเทียบหา Re (และ To ถ้าติ๊ก) ตลอดช่วง SpdContConfirmMs (600-1000ms) ก่อนกด Continue
    if (SearchContinueMid(contX, contY, fullScan)) {
        ForceBottomHPMode := false
        inCombatHint := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        SkipPressCount := 0
        LastSkipTick := 0
        GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ Continue -> รอเทียบหา Re...", "Found Continue -> Checking for Re...")
        contWaitEnd := A_TickCount + SpdContConfirmMs
        while (A_TickCount < contWaitEnd) {
            if (!IsRunning)
                return true
            if (SearchStageImage("Re.jpg", reX, reY)) {
                shotFile := CaptureCycleScreenshot()
                ClickImageCenter(reX, reY, 96, 20)
                OnCycleCompleted(shotFile)
                Sleep, %SpdPostReMs%
                return true
            }
            Sleep, 40
        }
        if (SearchStageImage("Re.jpg", reX, reY)) {
            shotFile := CaptureCycleScreenshot()
            ClickImageCenter(reX, reY, 96, 20)
            OnCycleCompleted(shotFile)
            Sleep, %SpdPostReMs%
            return true
        }
        if (ChkNotLatestLand && SearchStageImage("To.png", toX, toY)) {
            ClickToGoHome(true)
            if (!IsRunning)
                return true
            CurrentOrderIdx := 1
            CurrentRepeatStep := 1
            Sleep, %SpdPostUiMs%
            return true
        }

        ; ถ้าเทียบครบเวลาแล้วยังไม่พบ Re หรือ To ให้กดพิกัด Continuemid ที่เจอแล้วทันที (ไม่ต้องสแกน 9 ไฟล์ซ้ำ!)
        GuiControl, Main:, TxtCurrentAction, % LangTxt("คลิก Continue", "Clicking Continue")
        ClickImageCenter(contX, contY, 100, 22)
        CurrentOrderIdx := 1
        CurrentRepeatStep := 1
        Sleep, %SpdPostUiMs%

        ; เช็ค Re.jpg และ To อีกรอบเผื่อเด้งขึ้นมาหลังกด Continue
        if (SearchStageImage("Re.jpg", reX, reY)) {
            shotFile := CaptureCycleScreenshot()
            ClickImageCenter(reX, reY, 96, 20)
            OnCycleCompleted(shotFile)
            Sleep, %SpdPostReMs%
        } else if (ChkNotLatestLand && SearchStageImage("To.png", toX, toY)) {
            ClickToGoHome(false)
            if (!IsRunning)
                return true
            CurrentOrderIdx := 1
            CurrentRepeatStep := 1
            Sleep, %SpdPostUiMs%
        }
        return true
    }
    return false
}

ClickToGoHome(isPriority := false) {
    if (ChkMultiplayer) {
        if (DDLMultiplayerRole = "Member") {
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ To (Member) -> รอ 1.5 วิก่อนคลิก...", "Found To (Member) -> Waiting 1.5s before click...")
            waitEnd := A_TickCount + 1500
            while (A_TickCount < waitEnd) {
                if (!IsRunning)
                    return
                Sleep, 50
            }
        }
        if (isPriority)
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ To (สำคัญกว่า Continue) -> คลิก 739,662 + 774,607", "Found To (Priority > Continue) -> Click 739,662 + 774,607")
        else
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ To (MP) -> คลิก 739,662 + 774,607", "Found To (MP) -> Click 739,662 + 774,607")
        ClickAt(739, 662)
        Sleep, %SpdPostUiMs%
        ClickAt(774, 607)
    } else {
        if (isPriority)
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ To (สำคัญกว่า Continue) -> คลิก 774, 607", "Found To (Priority > Continue) -> Click 774, 607")
        else
            GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ To -> คลิก 774, 607", "Found To -> Click 774, 607")
        ClickAt(774, 607)
    }
}

SearchContinueMid(ByRef outX, ByRef outY, fullScan := false) {
    static PrimaryVariants := ["Continuemid.png", "Continuemid8.png", "Continuemid6.png", "Continuemid7.png", "Gohomeyellow.png"]
    static LegacyVariants := ["Continuemid1.png", "Continuemid2.png", "Continuemid3.png", "Continuemid4.png", "Continuemid5.png"]
    static lastContFile := ""
    static contTick := 0

    ; Pre-gate: ปุ่ม Continue/Go home ทุกแบบมีพื้นสีทอง (#B2863E) ถ้าไม่มีสีทองในโซนปุ่มเลย ให้ข้ามการสแกนทั้งหมดทันที (< 0.4ms)
    PixelSearch, gpx, gpy, 460, 360, 1520, 995, 0xB2863E, 32, Fast RGB
    if (ErrorLevel != 0)
        return false

    ; 1. ลองไฟล์ที่เพิ่งเจอล่าสุดก่อนเสมอ (ลดจาก 9 ImageSearch เหลือ 1 รอบทันที)
    if (lastContFile != "" && SearchStageImage(lastContFile, outX, outY))
        return true

    ; 2. เช็คกลุ่มปุ่มหลักทุกจังหวะ
    for _, vFile in PrimaryVariants {
        if (vFile = lastContFile)
            continue
        if (SearchStageImage(vFile, outX, outY)) {
            lastContFile := vFile
            return true
        }
    }

    ; 3. กลุ่ม variant เสริม (Continuemid1..5): เช็คทุกจังหวะเมื่อ fullScan หรือสลับเช็คทุกรอบคู่ในลูปปกติ (ทุก ~90ms)
    contTick++
    if (fullScan || Mod(contTick, 2) = 0) {
        for _, vFile in LegacyVariants {
            if (vFile = lastContFile)
                continue
            if (SearchStageImage(vFile, outX, outY)) {
                lastContFile := vFile
                return true
            }
        }
    }
    return false
}

; ==============================================================================
; SYSTEM 2: COMBAT MACRO & HP PRIORITY IMPLEMENTATION
; ==============================================================================
DetectTurnPicSet() {
    ; Pre-gate แถบหัวข้อสีกรมท่ากลางล่างรอบพิกัด (870, 846) (< 0.2ms) ถ้าไม่มีแถบนี้ข้าม ImageSearch ทั้งหมดทันที
    PixelSearch, cpx, cpy, 640, 780, 1180, 900, 0x303356, 20, Fast RGB
    if (ErrorLevel != 0)
        return false

    static TurnButtons := ["attack", "Free", "Skills", "Focus"]
    static lastTurnBtn := "attack"

    if (SearchCombatButton(lastTurnBtn, x, y))
        return true
    for _, btnName in TurnButtons {
        if (btnName = lastTurnBtn)
            continue
        if (SearchCombatButton(btnName, x, y)) {
            lastTurnBtn := btnName
            return true
        }
    }
    return false
}

CheckNotReadyOrNoEnergy() {
    PixelSearch, cpx, cpy, 640, 780, 1180, 900, 0x303356, 20, Fast RGB
    if (ErrorLevel != 0)
        return false

    if (SearchCombatButton("NotReadyYet", x, y))
        return true
    if (SearchCombatButton("NotEnoughEnergy", x, y))
        return true
    if (SearchCombatButton("NotEnoughEnergy2", x, y))
        return true
    return false
}

SearchCombatButton(baseName, ByRef outX, ByRef outY) {
    ; แถบข้อความ Combat (attack / Free / Skills / Focus / NotReady / NoEnergy) อยู่ที่แถบสีกรมท่ากลางล่างรอบ (870, 846)
    ; บีบกรอบเหลือ (580, 775) ถึง (1240, 905) = 85k พิกเซล (เล็กกว่าเดิม 5-7 เท่า! รองรับทั้ง Fullscreen และ Windowed)
    sx1 := 580, sy1 := 775, sx2 := 1240, sy2 := 905

    fastPath := ImageDir . "\" . baseName . "_fast.png"
    if FileExist(fastPath) {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
        if (ErrorLevel = 0) {
            FlashDetectBox(outX, outY, 75, 22, "00E5FF", 500, 1)
            return true
        }
        return false
    }

    fullPath := ResolveStageImagePath(baseName . ".png")
    if (fullPath != "") {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
        if (ErrorLevel = 0) {
            FlashDetectBox(outX, outY, 85, 26, "00E5FF", 500, 1)
            return true
        }
    }
    return false
}

ExecuteNextCombatAction(overrideBottomHP := false) {
    totalActions := ActionList.Length()
    if (totalActions = 0) {
        GuiControl, Main:, TxtCurrentAction, % LangTxt("[ยังไม่ได้ตั้ง Action Macro]", "[No Action Macro set]")
        return
    }

    ; วนซ้ำหากครบลำดับที่ตั้งไว้แล้ว
    if (CurrentOrderIdx > totalActions || CurrentOrderIdx < 1) {
        CurrentOrderIdx := 1
        CurrentRepeatStep := 1
    }

    item := ActionList[CurrentOrderIdx]
    actType := item.Type
    actSkill := item.SkillNum
    actCount := item.Count
    actHPPrio := overrideBottomHP ? "BottomHP" : item.HPPrio

    statusText := "#" . item.Order . " " . actType
    if (actType = "Skill")
        statusText .= " " . actSkill
    statusText .= " (" . CurrentRepeatStep . "/" . actCount . ")"
    if (overrideBottomHP)
        statusText .= LangTxt(" [หลอดล่างสุด]", " [Bottom HP]")
    GuiControl, Main:, TxtCurrentAction, % LangTxt("เตรียมกด -> " . statusText, "Ready -> " . statusText)

    ; หน่วงสั้นตาม Speed Mode ให้ปุ่มพร้อมรับคลิกแล้วกดทันที
    Sleep, %SpdPreTurnMs%
    if (!IsRunning && A_ThisLabel = "MainBotLoop")
        return

    GuiControl, Main:, TxtCurrentAction, %statusText%

    ; ทำการกดตามประเภท Action ที่ตั้งไว้ (จังหวะเวลาปรับอัตโนมัติตามโหมด Speed: Normal / Fast / Turbo)
    if (actType = "Attack") {
        ; กดที่ Client 278, 865 -> เลือก HP Priority -> คลิกกลางจอ 2 ครั้ง
        ClickClient(278, 865)
        Sleep, %SpdAtkMenuMs%
        SelectTargetByHPPriority(actHPPrio)
        Sleep, %SpdAfterHPMs%
        ClickCenterScreen()
    } else if (actType = "Skill") {
        ; กดที่ Client 356, 933 -> กดสกิล 1-4 -> เลือก HP Priority -> คลิกกลางจอ 2 ครั้ง
        ClickClient(356, 933)
        Sleep, %SpdSkillMenuMs%
        if (actSkill = 1)
            ClickClient(330, 607)
        else if (actSkill = 2)
            ClickClient(327, 640)
        else if (actSkill = 3)
            ClickClient(324, 686)
        else if (actSkill = 4)
            ClickClient(318, 731)
        Sleep, %SpdSkillChkMs%

        ; หากพอกดเลือกสกิลแล้วขึ้น Not ready yet หรือ Not enough Energy ให้กด Focus ทันที
        if (CheckNotReadyOrNoEnergy()) {
            GuiControl, Main:, TxtCurrentAction, % LangTxt("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
            ClickClient(264, 990)
        } else {
            SelectTargetByHPPriority(actHPPrio)
            Sleep, %SpdAfterHPMs%
            ClickCenterScreen()
            Sleep, %SpdPostSkillRecheckMs%
            ; เช็คซ้ำหลังกดใช้สกิล เผื่อข้อความเด้งตอนกดเป้า
            if (CheckNotReadyOrNoEnergy()) {
                GuiControl, Main:, TxtCurrentAction, % LangTxt("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
                ClickClient(264, 990)
            }
        }
    } else if (actType = "Focus") {
        ; กดที่ Client 264, 990 และจบ
        ClickClient(264, 990)
    }

    ; คำนวณลำดับถัดไป (หากจำนวนครั้ง > 1 จะกดซ้ำในเทิร์นถัดไปจนครบ Count ก่อนไปลำดับต่อไป)
    CurrentRepeatStep++
    if (CurrentRepeatStep > actCount) {
        CurrentRepeatStep := 1
        CurrentOrderIdx++
        if (CurrentOrderIdx > totalActions)
            CurrentOrderIdx := 1
    }

    ; หน่วงจังหวะหลังจบเทิร์นตามโหมด Speed
    Sleep, % (actType = "Focus") ? SpdPostFocusMs : SpdPostTurnMs
}

WaitTurnEndOrProcessDetect(maxWaitMs := 1400) {
    ; รออย่างน้อย 500ms ให้เกมรับคำสั่งและเริ่มอนิเมชั่น
    Sleep, 550
    startWait := A_TickCount
    while ((A_TickCount - startWait) < maxWaitMs) {
        if (!IsRunning)
            return
        ; หากจบการต่อสู้แล้วเจอ Process Detect (Re / To / Continue) ให้หลุดออกทันที
        if (SearchStageImage("Re.jpg", rx, ry) || (ChkNotLatestLand && SearchStageImage("To.png", tx, ty)) || SearchContinueMid(cx, cy))
            return
        ; หากปุ่ม turnpicset หายไปแล้ว (เข้าสู่อนิเมชั่น) รออีกนิดแล้วพร้อมตรวจเทิร์นถัดไป
        if (!DetectTurnPicSet()) {
            Sleep, 200
            return
        }
        Sleep, 120
    }
}

; ------------------------------------------------------------------------------
; HP PRIORITY: สแกนหาหลอดเลือดทั้งหมดในโซน Screen Position (1511, 870) ถึง (1866, 1050) ด้วยสี 0xC5513F
; ------------------------------------------------------------------------------
SelectTargetByHPPriority(prioMode := "MostHP", showDebug := false) {
    if (showDebug) {
        ClearHPOverlays()
    } else {
        ; กดที่ Screen Position (1784, 836) [แท็บ Enemies] ก่อนสแกนและเลือกหลอดเลือดทุกครั้ง
        ClickAt(1784, 836)
        Sleep, %SpdPostUiMs%
    }

    bars := ScanAllHPBars(HPColorVar)
    if (bars.Length() = 0) {
        ; Fallback: ลองขยายค่าความคลาดเคลื่อนของสีเป็น 38 เผื่อแสงหน้าจอดรอป
        bars := ScanAllHPBars(38)
    }

    if (bars.Length() = 0) {
        if (showDebug) {
            ShowHPOverlays(bars, 0)
            hpWarn := LangTxt("ไม่พบหลอดเลือดสี #C5513F ในกรอบสีเหลือง Screen (1511, 870) - (1866, 1050)", "No HP bars (#C5513F) found inside yellow scan box Screen (1511, 870) - (1866, 1050)")
            MsgBox, 48, HP Priority Test, %hpWarn%
            ClearHPOverlays()
        }
        return false
    }

    effectivePrio := ForceBottomHPMode ? "BottomHP" : prioMode
    chosenIdx := 1
    if (effectivePrio = "BottomHP") {
        ; โหมดพิเศษ (เลือกการ์ดภาพเป้าหมาย): เลือกหลอดเลือดล่างสุดเสมอ (ค่า Y สูงสุด) จนกว่าจะจบไฟต์เจอ Re/Continue
        maxY := -1
        for idx, b in bars {
            if (b.y > maxY) {
                maxY := b.y
                chosenIdx := idx
            }
        }
    } else if (effectivePrio = "MostHP") {
        maxW := -1
        for idx, b in bars {
            if (b.width > maxW) {
                maxW := b.width
                chosenIdx := idx
            }
        }
    } else {
        ; LowHP
        minW := 99999
        for idx, b in bars {
            if (b.width < minW) {
                minW := b.width
                chosenIdx := idx
            }
        }
    }

    target := bars[chosenIdx]
    if (showDebug) {
        ShowHPOverlays(bars, chosenIdx, true)
        if (AppLang = "EN") {
            info := "Total HP bars found: " . bars.Length() . " (in yellow zone 1511,870 - 1866,1050)`n"
            info .= "• Green box = Selected target | Cyan box = Other bars | Red dot = Click point`n`n"
            for idx, b in bars
                info .= "Bar #" . idx . ": Y=" . b.y . " | Width=" . b.width . " px (X=" . b.leftX . ".." . b.rightX . ")`n"
            info .= "`nMode " . effectivePrio . " selected Bar #" . chosenIdx . " -> Click (" . target.clickX . ", " . target.clickY . ")"
        } else {
            info := "พบหลอดเลือดทั้งหมด: " . bars.Length() . " หลอด (ในกรอบสีเหลือง 1511,870 - 1866,1050)`n"
            info .= "• กรอบสีเขียว = เป้าหมายที่เลือก | กรอบสีฟ้า = หลอดอื่นที่ตรวจพบ | จุดสีแดง = จุดคลิก`n`n"
            for idx, b in bars
                info .= "หลอดที่ " . idx . ": Y=" . b.y . " | ความยาวเลือด=" . b.width . " px (X=" . b.leftX . ".." . b.rightX . ")`n"
            info .= "`nโหมด " . effectivePrio . " เลือกหลอดที่ " . chosenIdx . " -> คลิกพิกัด (" . target.clickX . ", " . target.clickY . ")"
        }
        MsgBox, 64, HP Priority Test, %info%
        ClearHPOverlays()
        return true
    }

    if (ChkShowDetectBox) {
        ShowHPOverlays(bars, chosenIdx, false)
        SetTimer, AutoClearHPOverlayTimer, -750
    }

    ClickAt(target.clickX, target.clickY)
    return true
}

ScanAllHPBars(colorVariation := 22) {
    bars := []
    ; ใช้ Screen Position โดยตรงตามที่กำหนด: (1511, 870) ถึง (1866, 1050)
    x1 := 1511, y1 := 870
    x2 := 1866, y2 := 1050
    curY := y1

    while (curY <= y2) {
        PixelSearch, foundX, foundY, x1, curY, x2, y2, 0xC5513F, %colorVariation%, Fast RGB
        if (ErrorLevel != 0)
            break

        ; หาจุดขวาสุดของหลอดเลือดแถวเดียวกัน (ค้นจากขวา 1866 ย้อนกลับมาซ้าย foundX)
        rightX := foundX
        PixelSearch, rx, ry, x2, foundY, foundX, foundY + 3, 0xC5513F, %colorVariation%, Fast RGB
        if (ErrorLevel = 0 && rx > foundX)
            rightX := rx

        barWidth := rightX - foundX + 1
        ; จุดคลิกให้อยู่กึ่งกลางแนวตั้งของหลอดเลือดนั้น (foundY + 7) และขยับเข้าในหลอด
        clickX := foundX + 35
        if (clickX > rightX)
            clickX := foundX + (barWidth // 2)
        clickY := foundY + 7

        bars.Push({leftX: foundX, rightX: rightX, y: foundY, width: barWidth, clickX: clickX, clickY: clickY})

        ; ข้ามความสูงของหลอดเลือดนี้ไป ~24px เพื่อหาหลอดถัดไปด้านล่าง
        curY := foundY + 24
    }
    return bars
}

ShowHPOverlays(bars, chosenIdx := 0, forceShow := false) {
    Gui, Main:Submit, NoHide
    if (!forceShow && !ChkShowDetectBox)
        return

    ; 1. วาดกรอบพื้นที่สแกนทั้งหมด Screen (1511, 870) ถึง (1866, 1050) สีเหลือง (ขยายออก 3px ไม่ให้ทับพิกเซลด้านใน)
    DrawHollowOverlayBox(1, 1508, 867, 361, 186, "FFFF00", 2)

    ; 2. วาดกรอบรอบหลอดเลือดทุกหลอดที่มาโครมองเห็น
    for idx, b in bars {
        if (idx > 10)
            break
        ovlNum := idx + 1
        bx := b.leftX - 3
        by := b.y - 4
        bw := Max(14, b.width + 6)
        bh := 20
        if (idx = chosenIdx) {
            DrawHollowOverlayBox(ovlNum, bx, by, bw, bh, "00FF00", 3)
            DrawHollowOverlayBox(12, b.clickX - 4, b.clickY - 4, 8, 8, "FF0055", 2)
        } else {
            DrawHollowOverlayBox(ovlNum, bx, by, bw, bh, "00E5FF", 2)
        }
    }
}

ShowStageCardOverlays(cards, bestIdx := 0, forceShow := false) {
    Gui, Main:Submit, NoHide
    if (!forceShow && !ChkShowDetectBox)
        return

    ClearHPOverlays()
    ovlCursor := 1
    for idx, c in cards {
        if (ovlCursor > 10)
            break
        ; กรอบรอบป้ายประเภทด่าน (Elite/Event/Fight/Route/Secret/Shop)
        if (idx = bestIdx) {
            DrawHollowOverlayBox(ovlCursor, c.x - 4, c.y - 4, 175, 42, "00FF00", 3)
            ovlCursor++
            DrawHollowOverlayBox(12, c.clickX - 5, c.clickY - 5, 10, 10, "FF0055", 2)
        } else {
            DrawHollowOverlayBox(ovlCursor, c.x - 4, c.y - 4, 175, 42, "00E5FF", 2)
            ovlCursor++
        }
        ; กรอบโซนตรวจจับหัวกะโหลก Danger ด้านล่างขวาของการ์ดใบนี้
        if (ovlCursor <= 11) {
            DrawHollowOverlayBox(ovlCursor, c.x + 172, c.y + 172, 191, 47, "FFFF00", 2)
            ovlCursor++
        }
    }
}

FlashDetectBox(x, y, w := 80, h := 28, colorHex := "00FF00", durationMs := 550, slot := 1) {
    static lastX1 := -999, lastY1 := -999, lastT1 := 0
    static lastX2 := -999, lastY2 := -999, lastT2 := 0

    if (!ChkShowDetectBox)
        return

    ; ป้องกันการสร้าง/ทำลายหน้าต่าง GUI ซ้ำๆ ที่ตำแหน่งเดิมทุก 160ms ซึ่งทำให้ Windows DWM กระตุก
    now := A_TickCount
    if (slot = 2) {
        if (Abs(x - lastX2) < 6 && Abs(y - lastY2) < 6 && (now - lastT2) < 380) {
            SetTimer, AutoClearDetOvl2Timer, -%durationMs%
            return
        }
        lastX2 := x, lastY2 := y, lastT2 := now
    } else {
        if (Abs(x - lastX1) < 6 && Abs(y - lastY1) < 6 && (now - lastT1) < 380) {
            SetTimer, AutoClearDetOvl1Timer, -%durationMs%
            return
        }
        lastX1 := x, lastY1 := y, lastT1 := now
    }

    ; ขยายกรอบออกด้านนอก 4px เพื่อไม่ให้เส้นกรอบไปบังพิกเซลของรูปภาพเวลาสแกนรอบถัดไป
    bx := Max(0, x - 4)
    by := Max(0, y - 4)
    bw := Max(14, w + 8)
    bh := Max(14, h + 8)
    t := 2
    iw := bw - t
    ih := bh - t

    guiId := "DetOvl" . slot
    Gui, %guiId%:Destroy
    Gui, %guiId%:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x20
    Gui, %guiId%:Color, %colorHex%
    Gui, %guiId%:Show, x%bx% y%by% w%bw% h%bh% NoActivate
    WinSet, Region, 0-0 %bw%-0 %bw%-%bh% 0-%bh% 0-0 %t%-%t% %iw%-%t% %iw%-%ih% %t%-%ih% %t%-%t%

    if (slot = 2)
        SetTimer, AutoClearDetOvl2Timer, -%durationMs%
    else
        SetTimer, AutoClearDetOvl1Timer, -%durationMs%
}

AutoClearHPOverlayTimer:
    ClearHPOverlays()
return

AutoClearDetOvl1Timer:
    Gui, DetOvl1:Destroy
return

AutoClearDetOvl2Timer:
    Gui, DetOvl2:Destroy
return

OnChkShowDetectBox:
    Gui, Main:Submit, NoHide
    if (!ChkShowDetectBox)
        ClearAllDetectOverlays()
return

ClearAllDetectOverlays() {
    ClearHPOverlays()
    Gui, DetOvl1:Destroy
    Gui, DetOvl2:Destroy
}

DrawHollowOverlayBox(ovlIdx, x, y, w, h, colorHex := "00FF00", t := 2) {
    if (w < t * 2 + 2)
        w := t * 2 + 2
    if (h < t * 2 + 2)
        h := t * 2 + 2
    iw := w - t
    ih := h - t
    Gui, HPOvl%ovlIdx%:Destroy
    Gui, HPOvl%ovlIdx%:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x20
    Gui, HPOvl%ovlIdx%:Color, %colorHex%
    Gui, HPOvl%ovlIdx%:Show, x%x% y%y% w%w% h%h% NoActivate
    WinSet, Region, 0-0 %w%-0 %w%-%h% 0-%h% 0-0 %t%-%t% %iw%-%t% %iw%-%ih% %t%-%ih% %t%-%t%
}

ClearHPOverlays() {
    Loop, 12 {
        Gui, HPOvl%A_Index%:Destroy
    }
}

BtnTestHP:
    Gui, Main:Submit, NoHide
    SelectTargetByHPPriority(DDLHPPrio, true)
return

BtnTestCombat:
    Gui, Main:Submit, NoHide
    ImageVar := EdtImageVar + 0
    foundAttack := SearchCombatButton("attack", ax, ay)
    foundFree   := SearchCombatButton("Free", frx, fry)
    foundSkills := SearchCombatButton("Skills", sx, sy)
    foundFocus  := SearchCombatButton("Focus", fx, fy)
    foundRe     := SearchStageImage("Re.png", rx, ry)
    foundTo     := SearchStageImage("To.png", tx, ty)
    foundCont   := SearchContinueMid(cx, cy, true)
    mpRoleTest  := (DDLMultiplayerRole = "Member") ? "Member" : "Leader"
    mpTplTest   := (mpRoleTest = "Leader") ? "SetOut" : "Rea"
    foundMP     := SearchMultiplayerImage(mpTplTest, mpx, mpy)
    bars := ScanAllHPBars(HPColorVar)
    if (bars.Length() = 0)
        bars := ScanAllHPBars(38)

    if (AppLang = "EN") {
        msg := "=== Combat & Process Detect Scan Result ===`n`n"
        msg .= "• attack : " . (foundAttack ? "Found at (" . ax . ", " . ay . ")" : "Not found") . "`n"
        msg .= "• Free (variant) : " . (foundFree ? "Found at (" . frx . ", " . fry . ")" : "Not found") . "`n"
        msg .= "• Skills : " . (foundSkills ? "Found at (" . sx . ", " . sy . ")" : "Not found") . "`n"
        msg .= "• Focus  : " . (foundFocus  ? "Found at (" . fx . ", " . fy . ")" : "Not found") . "`n"
        msg .= "• Re (Priority 1) : " . (foundRe ? "Found at (" . rx . ", " . ry . ")" : "Not found") . "`n"
        msg .= "• To (Priority 2, " . (ChkNotLatestLand ? "ON" : "OFF") . ") : " . (foundTo ? "Found at (" . tx . ", " . ty . ")" : "Not found") . "`n"
        msg .= "• Continuemid (Priority 3) : " . (foundCont ? "Found at (" . cx . ", " . cy . ")" : "Not found") . "`n"
        msg .= "• Multiplayer (" . (ChkMultiplayer ? "ON - " . mpRoleTest . "/" . mpTplTest : "OFF") . ") : " . (foundMP ? "Found at (" . mpx . ", " . mpy . ")" : "Not found") . "`n"
        msg .= "• Enemy HP Bars : Found " . bars.Length() . " bar(s)`n`n"
    } else {
        msg := "=== ผลการตรวจจับหน้าจอ Combat & Process Detect ===`n`n"
        msg .= "• attack : " . (foundAttack ? "พบที่ (" . ax . ", " . ay . ")" : "ไม่พบ") . "`n"
        msg .= "• Free (variant) : " . (foundFree ? "พบที่ (" . frx . ", " . fry . ")" : "ไม่พบ") . "`n"
        msg .= "• Skills : " . (foundSkills ? "พบที่ (" . sx . ", " . sy . ")" : "ไม่พบ") . "`n"
        msg .= "• Focus  : " . (foundFocus  ? "พบที่ (" . fx . ", " . fy . ")" : "ไม่พบ") . "`n"
        msg .= "• Re (อันดับ 1) : " . (foundRe ? "พบที่ (" . rx . ", " . ry . ")" : "ไม่พบ") . "`n"
        msg .= "• To (อันดับ 2, " . (ChkNotLatestLand ? "เปิด" : "ปิด") . ") : " . (foundTo ? "พบที่ (" . tx . ", " . ty . ")" : "ไม่พบ") . "`n"
        msg .= "• Continuemid (อันดับ 3) : " . (foundCont ? "พบที่ (" . cx . ", " . cy . ")" : "ไม่พบ") . "`n"
        msg .= "• Multiplayer (" . (ChkMultiplayer ? "เปิด - " . mpRoleTest . "/" . mpTplTest : "ปิด") . ") : " . (foundMP ? "พบที่ (" . mpx . ", " . mpy . ")" : "ไม่พบ") . "`n"
        msg .= "• หลอดเลือดมอนสเตอร์ : พบ " . bars.Length() . " หลอด`n`n"
    }

    if (ActionList.Length() = 0) {
        msg .= LangTxt("ยังไม่มีรายการใน Action Macro กรุณา Add รายการก่อนครับ", "No actions in Action Macro yet. Please add an action first.")
        MsgBox, 48, Test Combat Macro, %msg%
        return
    }

    if (CurrentOrderIdx > ActionList.Length() || CurrentOrderIdx < 1) {
        CurrentOrderIdx := 1
        CurrentRepeatStep := 1
    }
    nextItem := ActionList[CurrentOrderIdx]
    if (AppLang = "EN") {
        msg .= "Next Action: Order #" . nextItem.Order . " -> " . nextItem.Type
        if (nextItem.Type = "Skill")
            msg .= " (Skill " . nextItem.SkillNum . ")"
        msg .= " [Step " . CurrentRepeatStep . "/" . nextItem.Count . "] (HP: " . nextItem.HPPrio . ")`n`n"
        msg .= "Do you want to test executing this Action once now?"
    } else {
        msg .= "Action คิวถัดไป: ลำดับ #" . nextItem.Order . " -> " . nextItem.Type
        if (nextItem.Type = "Skill")
            msg .= " (Skill " . nextItem.SkillNum . ")"
        msg .= " [รอบที่ " . CurrentRepeatStep . "/" . nextItem.Count . "] (HP: " . nextItem.HPPrio . ")`n`n"
        msg .= "ต้องการสั่งทดลองกด Action คิวนี้เลย 1 ครั้งหรือไม่?"
    }

    MsgBox, 36, Test Combat Macro, %msg%
    IfMsgBox, Yes
    {
        ExecuteNextCombatAction()
    }
return

; ==============================================================================
; SYSTEM 3: STAGE CHECK (at1..at9, BOSS)
; ==============================================================================
StageCheckTimer:
    if (inMainLoop || IsRejoining)
        return
    DetectCurrentStage()
return

DetectCurrentStage() {
    static StageFiles := ["at1.png", "at2.png", "at3.png", "at4.png", "at5.png", "at6.png", "at7.png", "at8.png", "at9.png", "BOSS.png"]
    static StageNames := ["Stage 1", "Stage 2", "Stage 3", "Stage 4", "Camp 5 (at5)", "Stage 6", "Stage 7", "Stage 8", "Stage 9", "BOSS (10)"]
    static rrCursor := 1

    ; เช็คด่านปัจจุบันและด่านถัดไปก่อนเพื่อลดภาระ CPU
    if (CurrentStageNum >= 1 && CurrentStageNum <= 10) {
        if (SearchStageBarImage(StageFiles[CurrentStageNum])) {
            return
        }
        nextNum := (CurrentStageNum < 10) ? (CurrentStageNum + 1) : 1
        if (SearchStageBarImage(StageFiles[nextNum])) {
            CurrentStageNum := nextNum
            CurrentStageName := StageNames[nextNum]
            GuiControl, Main:, TxtCurrentStage, %CurrentStageName%
            return
        }
    }

    ; ถ้ายังไม่เจอ ให้ไล่ตรวจแบบ Round-Robin รอบละ 2 ด่าน
    Loop, 2 {
        idx := rrCursor
        rrCursor := (rrCursor < 10) ? (rrCursor + 1) : 1
        if (SearchStageBarImage(StageFiles[idx])) {
            if (CurrentStageNum != idx) {
                CurrentStageNum := idx
                CurrentStageName := StageNames[idx]
                GuiControl, Main:, TxtCurrentStage, %CurrentStageName%
            }
            return
        }
    }
}

SearchStageBarImage(fileName) {
    SplitPath, fileName, , , , nameNoExt
    fastPath := ImageDir . "\" . nameNoExt . "_fast.png"
    if FileExist(fastPath) {
        ImageSearch, fx, fy, 400, 0, 1520, 230, *50 %fastPath%
        if (ErrorLevel = 0) {
            if (IsRunning)
                FlashDetectBox(fx, fy, 75, 24, "00E5FF", 450, 2)
            return true
        }
        return false
    }
    fullPath := ResolveStageImagePath(fileName)
    if (fullPath = "")
        return false
    ImageSearch, fx, fy, 400, 0, 1520, 230, *50 %fullPath%
    if (ErrorLevel = 0) {
        if (IsRunning)
            FlashDetectBox(fx, fy, 75, 24, "00E5FF", 450, 2)
        return true
    }
    return false
}

; ==============================================================================
; SYSTEM 4: STAGE PROGRESS (Stage Type Priority + Danger Skulls 0-5)
; ==============================================================================
TrySelectStageCard(showDebug := false) {
    if (showDebug || !inMainLoop)
        Gui, Main:Submit, NoHide
    if (showDebug)
        ClearHPOverlays()

    cards := ScanStageCards(showDebug)
    if (cards.Length() = 0) {
        if (showDebug) {
            foundAsk := Check1AskOrDialogBox()
            foundBat := SearchBattleChoice(bx, by, bw, bh)
            foundSkp := SearchSkipButton(skx, sky, skw, skh)
            if (AppLang = "EN") {
                extraMsg := "`n`n• 1ask / Dialog detect: " . (foundAsk ? "Found" : "Not found")
                extraMsg .= "`n• Battle button detect: " . (foundBat ? "Found at (" . bx . ", " . by . ")" : "Not found")
                extraMsg .= "`n• Skip button detect: " . (foundSkp ? "Found at (" . skx . ", " . sky . ")" : "Not found")
                noCardMsg := "No stage cards (Elite, Event, Fight, Route, Secret, Shop) found on screen." . extraMsg
            } else {
                extraMsg := "`n`n• ตรวจจับ 1ask / Dialog: " . (foundAsk ? "พบ" : "ไม่พบ")
                extraMsg .= "`n• ตรวจจับปุ่ม Battle: " . (foundBat ? "พบที่ (" . bx . ", " . by . ")" : "ไม่พบ")
                extraMsg .= "`n• ตรวจจับปุ่ม Skip: " . (foundSkp ? "พบที่ (" . skx . ", " . sky . ")" : "ไม่พบ")
                noCardMsg := "ไม่พบป้ายประเภทด่าน (Elite, Event, Fight, Route, Secret, Shop) บนหน้าจอ" . extraMsg
            }
            MsgBox, 48, Stage Scan Test, %noCardMsg%
            ClearAllDetectOverlays()
        }
        return false
    }

    ; เลือกด่านที่ดีที่สุดตาม Priority ประเภทด่าน และ Danger Priority
    bestIdx := 1
    bestCard := cards[1]

    for idx, c in cards {
        if (idx = 1)
            continue
        if (IsCardBetter(c, bestCard)) {
            bestCard := c
            bestIdx := idx
        }
    }

    if (showDebug) {
        ShowStageCardOverlays(cards, bestIdx, true)
        if (AppLang = "EN") {
            msg := "Total stage cards found: " . cards.Length() . "`n"
            msg .= "• Green box = Selected card | Cyan box = Other cards | Yellow box = Skull zone`n`n"
            for idx, c in cards {
                btmTag := c.forceBottomHP ? " [BottomHP Card!]" : ""
                msg .= idx . ") " . c.type . " (TypeRank=" . c.typeRank . ") | Danger=" . c.danger . " (White=" . c.whiteSkulls . ", Gray=" . c.graySkulls . ") | Pos=(" . c.x . ", " . c.y . ")" . btmTag . "`n"
            }
            selBtm := bestCard.forceBottomHP ? " -> Will lock Bottom HP!" : ""
            msg .= "`n--> Selected Card #" . bestIdx . ": [" . bestCard.type . " | Danger " . bestCard.danger . "] at (" . bestCard.clickX . ", " . bestCard.clickY . ")" . selBtm
        } else {
            msg := "พบตัวเลือกด่านทั้งหมด: " . cards.Length() . " ด่าน`n"
            msg .= "• กรอบสีเขียว = ด่านที่เลือก | กรอบสีฟ้า = ด่านอื่น | กรอบสีเหลือง = โซนหัวกะโหลก`n`n"
            for idx, c in cards {
                btmTag := c.forceBottomHP ? " [การ์ดตีหลอดล่างสุด!]" : ""
                msg .= idx . ") " . c.type . " (TypeRank=" . c.typeRank . ") | Danger=" . c.danger . " (ขาว=" . c.whiteSkulls . ", เทา=" . c.graySkulls . ") | พิกัด=(" . c.x . ", " . c.y . ")" . btmTag . "`n"
            }
            selBtm := bestCard.forceBottomHP ? " -> จะล็อกตีหลอดล่างสุด!" : ""
            msg .= "`n--> ระบบเลือกด่านที่ " . bestIdx . ": [" . bestCard.type . " | Danger " . bestCard.danger . "] ที่พิกัด (" . bestCard.clickX . ", " . bestCard.clickY . ")" . selBtm
        }
        MsgBox, 64, Stage Scan Test, %msg%
        ClearHPOverlays()
        return true
    }

    if (ChkShowDetectBox) {
        ShowStageCardOverlays(cards, bestIdx, false)
        SetTimer, AutoClearHPOverlayTimer, -750
    }

    ; เช็คภาพการ์ดเป้าหมาย (Ice Mage -> ล็อกตีหลอดล่างสุด) เฉพาะบนการ์ดใบที่เลือกจริง เพื่อไม่ต้องสแกนการ์ดใบอื่นที่ไม่ได้เลือก
    if (!bestCard.forceBottomHP)
        bestCard.forceBottomHP := HasBottomHPCardArt(bestCard.x, bestCard.y)

    if (bestCard.forceBottomHP) {
        ForceBottomHPMode := true
        statusMsg := LangTxt("เลือกด่าน: " . bestCard.type . " (" . bestCard.danger . " กะโหลก) [ตีหลอดล่างสุด]", "Pick Stage: " . bestCard.type . " (" . bestCard.danger . " Skull) [Bottom HP]")
    } else {
        ForceBottomHPMode := false
        statusMsg := LangTxt("เลือกด่าน: " . bestCard.type . " (" . bestCard.danger . " กะโหลก)", "Pick Stage: " . bestCard.type . " (" . bestCard.danger . " Skull)")
    }
    GuiControl, Main:, TxtCurrentAction, %statusMsg%
    ClickAt(bestCard.clickX, bestCard.clickY)
    return true
}

IsCardBetter(cardA, cardB) {
    ; 0. Secret สำคัญที่สุดเสมอโดยไม่ต้องเลือก (แม้จะปิด Priority ประเภทด่านไว้ ถ้าเจอ Secret จะเลือก Secret ก่อนเสมอ!)
    if (cardA.type = "Secret" && cardB.type != "Secret")
        return true
    if (cardB.type = "Secret" && cardA.type != "Secret")
        return false

    ; 1. เทียบความสำคัญของประเภทด่านก่อน (ถ้าเปิดใช้งาน)
    if (ChkEnableTypePrio) {
        if (cardA.typeRank != cardB.typeRank)
            return (cardA.typeRank < cardB.typeRank)
    }

    ; 2. เทียบระดับหัวกะโหลก Danger 0-5 (ถ้าเปิดใช้งาน)
    if (ChkEnableDangerPrio) {
        if (cardA.danger != cardB.danger) {
            if (DDLDangerMode = "Lowest")
                return (cardA.danger < cardB.danger)
            else
                return (cardA.danger > cardB.danger)
        }
    }

    ; 3. หากเปิดแต่ Danger อย่างเดียวแล้วเท่ากัน หรือเปิด Type อย่างเดียวแล้วเท่ากัน ให้ใช้ค่าที่เหลือช่วยตัดสิน
    if (cardA.typeRank != cardB.typeRank)
        return (cardA.typeRank < cardB.typeRank)
    return (cardA.danger < cardB.danger)
}

ScanStageCards(checkAllBtmArt := false) {
    prioOrder := [DDLType1, DDLType2, DDLType3, DDLType4, DDLType5, DDLType6]
    cards := []

    ; Pre-gate (Lossless 100%): การ์ดด่านทุกใบต้องมีพื้นเข้ม #1F1F27 (ปกติ), #1D1A0F (Secret) หรือ #1F130B (Camp) ในโซนกลางการ์ด
    if (!HasCardPanelColorAt(380, 575, 1355, 770, 16))
        return cards

    cardVar := Max(ImageVar, 65)

    ; สแกนหาภาพประเภทด่านแต่ละชนิดในแถบป้ายชื่อด่าน (X=340..1520, Y=465..550) โดยใช้ _card.png (< 0.2ms)
    static CardStartX := {Elite: 50, Event: 38, Fight: 48, Route: 36, Secret: 41, Shop: 51}
    static CardStartY := {Elite: 9,  Event: 11, Fight: 9,  Route: 11, Secret: 11, Shop: 9}

    for _, sType in StageTypes {
        cardTplPath := ImageDir . "\" . sType . "_card.png"
        hasCardTpl := FileExist(cardTplPath)
        fullPath := hasCardTpl ? "" : ResolveStageImagePath(sType . ".png")
        if (!hasCardTpl && fullPath = "")
            continue

        typeRank := GetTypePriorityRank(sType, prioOrder)
        offX := CardStartX[sType] ? CardStartX[sType] : 0
        offY := CardStartY[sType] ? CardStartY[sType] : 0

        scanX := 340
        while (scanX < 1520) {
            foundThis := false
            if (hasCardTpl) {
                ImageSearch, fx, fy, scanX, 455, 1520, 615, *TransFF00FF *78 %cardTplPath%
                if (ErrorLevel = 0) {
                    foundThis := true
                    fx -= offX
                    fy -= offY
                }
            } else if (fullPath != "") {
                ImageSearch, fx, fy, scanX, 455, 1520, 615, *%cardVar% %fullPath%
                if (ErrorLevel = 0)
                    foundThis := true
            }
            if (!foundThis)
                break

            ; ยืนยันว่าเป็นแผ่นการ์ดด่านจริง (มีหัวกะโหลก Danger และพื้นการ์ดเข้มครบ 3 ระดับ ไม่ใช่หน้าต่าง Campfire / รูปปั้น)
            whiteSkulls := 0
            graySkulls := 0
            skulls := CountDangerSkullsBelow(fx, fy, whiteSkulls, graySkulls)
            if (!IsValidStageCardPanel(fx, fy, whiteSkulls, graySkulls)) {
                scanX := fx + offX + 45
                continue
            }

            ; เช็คว่าพิกัด X นี้มีการ์ดถูกบันทึกไปหรือยัง (กันซ้ำในใบเดียวกัน)
            isDuplicateCard := false
            for _, existing in cards {
                if (Abs(existing.x - fx) < 120) {
                    isDuplicateCard := true
                    break
                }
            }

            if (!isDuplicateCard) {
                hasBtmArt := checkAllBtmArt ? HasBottomHPCardArt(fx, fy) : false
                cards.Push({type: sType, typeRank: typeRank, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: fx, y: fy, clickX: fx + 150, clickY: fy + 20, forceBottomHP: hasBtmArt})
            }

            ; ขยับ scanX ข้ามการ์ดใบนี้ไปทางขวา 200px เพื่อหาใบถัดไป
            scanX := fx + 200
        }
    }

    ; ระบบตรวจจับการ์ด Secret เสริมด้วยสีเฉพาะตัว (ตัวหนังสือสีทอง #F6D57A บนพื้นการ์ดสีน้ำตาลทอง #1D1A0F)
    ; ป้องกันพลาด 100% แม้เมาส์จะชี้การ์ด Secret อยู่ — และต้องผ่าน IsValidStageCardPanel เพื่อไม่ให้หลงจับปุ่มทองบนหน้า Campfire!
    static SecretSlots := [380, 790, 1200]
    for _, slotX in SecretSlots {
        ; เช็คตัวอักษรสีทองคำว่า Secret ในช่องป้ายชื่อด่าน (X: slotX+25..slotX+140, Y: 465..605)
        PixelSearch, sgx, sgy, slotX + 25, 465, slotX + 140, 605, 0xF6D57A, 22, Fast RGB
        if (ErrorLevel = 0) {
            ; ยืนยันพื้นหลังการ์ดสีน้ำตาลทองเข้ม (#1D1A0F) ของการ์ด Secret
            PixelSearch, sbx, sby, slotX + 10, 465, slotX + 160, 610, 0x1D1A0F, 15, Fast RGB
            if (ErrorLevel = 0) {
                secY := sgy - 10
                whiteSkulls := 0
                graySkulls := 0
                skulls := CountDangerSkullsBelow(slotX, secY, whiteSkulls, graySkulls)
                if (!IsValidStageCardPanel(slotX, secY, whiteSkulls, graySkulls))
                    continue

                ; เช็คว่าช่องการ์ดนี้ถูกตรวจพบไปแล้วหรือยัง ถ้าพบเป็นชนิดอื่นให้เปลี่ยนเป็น Secret (Rank 0) ทันที
                alreadyIdx := 0
                for idx, existing in cards {
                    if (Abs(existing.x - slotX) < 130) {
                        alreadyIdx := idx
                        break
                    }
                }
                if (alreadyIdx > 0) {
                    cards[alreadyIdx].type := "Secret"
                    cards[alreadyIdx].typeRank := 0
                } else {
                    hasBtmArt := checkAllBtmArt ? HasBottomHPCardArt(slotX, secY) : false
                    cards.Push({type: "Secret", typeRank: 0, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: secY, clickX: slotX + 150, clickY: secY + 20, forceBottomHP: hasBtmArt})
                }
            }
        }
    }

    ; ระบบตรวจจับการ์ดเสริม (เช่น Treasure / Camp หรือการ์ด 0 กะโหลกที่ไม่มีชื่อใน 6 ประเภทหลัก)
    ; ยืนยันด้วยพื้นการ์ดเข้ม 3 ระดับ + แถวกะโหลก Danger (>= 2 ดวง) + เหรียญทอง Reward ด้านล่าง + ป้ายคำว่า Danger ซ้ายล่าง (0 FP บนหน้า Campfire/Event/Combat)
    static Fallback3Slots := [380, 790, 1200]
    static Fallback2Slots := [585, 995]
    fbY := 495
    for _, slotX in Fallback3Slots {
        slotExists := false
        for _, existing in cards {
            if (Abs(existing.x - slotX) < 130) {
                slotExists := true
                break
            }
        }
        if (slotExists)
            continue
        whiteSkulls := 0, graySkulls := 0
        skulls := CountDangerSkullsBelow(slotX, fbY, whiteSkulls, graySkulls)
        if (!IsValidStageCardPanel(slotX, fbY, whiteSkulls, graySkulls))
            continue
        ; การ์ดจริงกว้าง ~360px หากเลยขอบขวา (slotX+378) ทั้ง 2 จุดยังเป็นสีพื้นหน้าต่าง #1F1F27 แปลว่าเป็นหน้าต่างใหญ่ (เช่น Victory) ไม่ใช่การ์ด
        PixelSearch, mx1, my1, slotX + 376, 558, slotX + 380, 562, 0x1F1F27, 10, Fast RGB
        if (ErrorLevel = 0) {
            PixelSearch, mx2, my2, slotX + 376, 628, slotX + 380, 632, 0x1F1F27, 10, Fast RGB
            if (ErrorLevel = 0)
                continue
        }
        PixelSearch, rgx, rgy, slotX + 175, fbY + 220, slotX + 360, fbY + 265, 0xE8B845, 32, Fast RGB
        if (ErrorLevel != 0)
            continue
        PixelSearch, dlx, dly, slotX + 5, fbY + 178, slotX + 80, fbY + 214, 0x909098, 28, Fast RGB
        if (ErrorLevel != 0)
            continue
        PixelSearch, cbx, cby, slotX + 25, fbY + 120, slotX + 110, fbY + 155, 0x1F130B, 14, Fast RGB
        fbType := (ErrorLevel = 0) ? "Camp" : "Treasure/Other"
        hasBtmArt := checkAllBtmArt ? HasBottomHPCardArt(slotX, fbY) : false
        cards.Push({type: fbType, typeRank: 50, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: fbY, clickX: slotX + 150, clickY: fbY + 20, forceBottomHP: hasBtmArt})
    }
    if (cards.Length() = 0) {
        for _, slotX in Fallback2Slots {
            whiteSkulls := 0, graySkulls := 0
            skulls := CountDangerSkullsBelow(slotX, fbY, whiteSkulls, graySkulls)
            if (!IsValidStageCardPanel(slotX, fbY, whiteSkulls, graySkulls))
                continue
            PixelSearch, mx1, my1, slotX + 376, 558, slotX + 380, 562, 0x1F1F27, 10, Fast RGB
            if (ErrorLevel = 0) {
                PixelSearch, mx2, my2, slotX + 376, 628, slotX + 380, 632, 0x1F1F27, 10, Fast RGB
                if (ErrorLevel = 0)
                    continue
            }
            PixelSearch, rgx, rgy, slotX + 175, fbY + 220, slotX + 360, fbY + 265, 0xE8B845, 32, Fast RGB
            if (ErrorLevel != 0)
                continue
            PixelSearch, dlx, dly, slotX + 5, fbY + 178, slotX + 80, fbY + 214, 0x909098, 28, Fast RGB
            if (ErrorLevel != 0)
                continue
            PixelSearch, cbx, cby, slotX + 25, fbY + 120, slotX + 110, fbY + 155, 0x1F130B, 14, Fast RGB
            fbType := (ErrorLevel = 0) ? "Camp" : "Treasure/Other"
            hasBtmArt := checkAllBtmArt ? HasBottomHPCardArt(slotX, fbY) : false
            cards.Push({type: fbType, typeRank: 50, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: fbY, clickX: slotX + 150, clickY: fbY + 20, forceBottomHP: hasBtmArt})
        }
    }

    ; เรียงการ์ดที่พบจากซ้ายไปขวา (ตามพิกัด X) เพื่อให้อ่านง่ายเวลาแสดงผล
    n := cards.Length()
    if (n > 1) {
        Loop, % n - 1 {
            i := A_Index
            Loop, % n - i {
                j := A_Index
                if (cards[j].x > cards[j + 1].x) {
                    tmp := cards[j]
                    cards[j] := cards[j + 1]
                    cards[j + 1] := tmp
                }
            }
        }
    }
    return cards
}

HasBottomHPCardArt(cardX, cardY) {
    ; ตรวจจับภาพการ์ดเป้าหมาย (Ice Mage + Crystal) เฉพาะในกรอบรูปภาพด้านบนของการ์ดใบนี้ (cardY-225 .. cardY-8)
    tx1 := Max(0, cardX - 10)
    ty1 := Max(0, cardY - 225)
    tx2 := Min(A_ScreenWidth, cardX + 365)
    ty2 := Max(0, cardY - 8)
    for _, tplName in ["BottomCard_fast.png", "BottomCard2_fast.png"] {
        tplPath := ImageDir . "\" . tplName
        if FileExist(tplPath) {
            ImageSearch, bx, by, tx1, ty1, tx2, ty2, *TransFF00FF *55 %tplPath%
            if (ErrorLevel = 0) {
                FlashDetectBox(bx, by, 44, 40, "FF8800", 750, 2)
                return true
            }
        }
    }
    return false
}

GetTypePriorityRank(typeName, prioArray) {
    ; Secret สำคัญที่สุดเสมอ (Rank 0) โดยไม่ต้องเลือก
    if (typeName = "Secret")
        return 0
    for idx, val in prioArray {
        if (val = typeName)
            return idx
    }
    return 99
}

HasCardPanelColorAt(x1, y1, x2, y2, tol := 14) {
    PixelSearch, px, py, x1, y1, x2, y2, 0x1F1F27, %tol%, Fast RGB
    if (ErrorLevel = 0)
        return true
    PixelSearch, px, py, x1, y1, x2, y2, 0x1D1A0F, %tol%, Fast RGB
    if (ErrorLevel = 0)
        return true
    PixelSearch, px, py, x1, y1, x2, y2, 0x1F130B, %tol%, Fast RGB
    if (ErrorLevel = 0)
        return true
    return false
}

IsValidStageCardPanel(labelX, labelY, whiteSkulls, graySkulls) {
    ; 1. พิกัด X ของป้ายชื่อการ์ดต้องตรงกับช่องการ์ดจริง 1 ใน 5 ช่องเท่านั้น
    inValidSlot := ((labelX >= 355 && labelX <= 425) || (labelX >= 560 && labelX <= 630) || (labelX >= 765 && labelX <= 835) || (labelX >= 970 && labelX <= 1040) || (labelX >= 1175 && labelX <= 1245))
    if (!inValidSlot)
        return false

    ; 2. บนการ์ดด่านจริง แถว Danger ต้องตรวจพบหัวกะโหลก (สีขาวหรือสีเทา) รวมกันอย่างน้อย 2 ดวง (หน้า Campfire / รูปปั้น จะเป็น 0 ดวง)
    if ((whiteSkulls + graySkulls) < 2)
        return false

    ; 3. พื้นหลังของการ์ดต้องเป็นสีเข้ม (#1F1F27, #1D1A0F หรือ #1F130B) ครบทั้ง 3 ระดับความสูง (ข้างป้ายชื่อ, กลางการ์ด, และท้ายการ์ดระดับ Danger/Reward)
    if (!HasCardPanelColorAt(labelX + 100, labelY + 4, labelX + 150, labelY + 24, 14))
        return false
    if (!HasCardPanelColorAt(labelX + 25, labelY + 120, labelX + 110, labelY + 155, 14))
        return false
    if (!HasCardPanelColorAt(labelX + 85, labelY + 185, labelX + 145, labelY + 235, 14))
        return false

    ; 4. ห้ามมีพื้นปุ่มสีทอง (#B2863E) อยู่ในแถวหัวกะโหลก Danger (กันหน้าต่าง Victory / ปุ่ม Continue ถูกหลงจับเป็นการ์ดด่าน!)
    PixelSearch, gbx, gby, labelX + 175, labelY + 175, labelX + 360, labelY + 212, 0xB2863E, 26, Fast RGB
    if (ErrorLevel = 0)
        return false
    return true
}

CountDangerSkullsBelow(labelX, labelY, ByRef outWhite := 0, ByRef outGray := 0) {
    ; จากโครงสร้างการ์ดจริง (1920x1080):
    ; ป้ายชื่อด่าน (Event/Route/Fight/Shop) อยู่ที่ (labelX, labelY) ด้านซ้ายของการ์ด (Y~495)
    ; แถวหัวกะโหลก Danger 5 ดวง อยู่ฝั่งขวาของการ์ดใบเดียวกัน (ห่างกันดวงละ ~30px):
    ;   X: labelX + 185 ถึง labelX + 350 (ไม่แตะเส้นขอบขวาของการ์ดที่ +360)
    ;   Y: labelY + 175 ถึง labelY + 216 (เหนือแถวเหรียญทอง Reward ซึ่งอยู่ที่ labelY + 225)
    searchX1 := Max(0, labelX + 185)
    searchX2 := Min(A_ScreenWidth, labelX + 350)
    searchY1 := Min(A_ScreenHeight, labelY + 175)
    searchY2 := Min(A_ScreenHeight, labelY + 216)

    ; สแกนแบ่งเป็นแถบแนวตั้งแคบทีละ 20px จากซ้ายไปขวา
    ; (แก้บั๊ก PixelSearch Fast แบบไล่แถวแนวนอนที่กระโดดไปจับจุดขวาสุดก่อนแล้วข้ามกะโหลก 4 ดวงแรกทำให้นับได้แค่ 1 ดวง!)
    whiteCount := 0
    grayCount := 0
    lastWhiteX := -999
    lastGrayX := -999
    stripX := searchX1
    while (stripX <= searchX2) {
        stripEnd := Min(searchX2, stripX + 20)
        ; 1. เช็คกะโหลกสีขาวครีม (#E9DFC3) ในแถบแคบนี้ก่อน
        PixelSearch, sx, sy, stripX, searchY1, stripEnd, searchY2, 0xE9DFC3, 18, Fast RGB
        if (ErrorLevel = 0) {
            if ((sx - lastWhiteX) >= 22 && whiteCount < 5) {
                whiteCount++
                lastWhiteX := sx
            }
        } else {
            ; 2. ถ้าแถบนี้ไม่มีกะโหลกขาว ให้เช็คกะโหลกสีเทา (#32302A) และยืนยันว่าไม่มีสีขาวอยู่ติดกันในรัศมี +-12px
            PixelSearch, gx, gy, stripX, searchY1, stripEnd, searchY2, 0x32302A, 16, Fast RGB
            if (ErrorLevel = 0) {
                chkX1 := Max(searchX1, gx - 12)
                chkX2 := Min(searchX2, gx + 12)
                PixelSearch, wx, wy, chkX1, searchY1, chkX2, searchY2, 0xE9DFC3, 18, Fast RGB
                if (ErrorLevel != 0 && (gx - lastGrayX) >= 22 && grayCount < 5) {
                    grayCount++
                    lastGrayX := gx
                }
            }
        }
        stripX += 20
    }

    outWhite := whiteCount
    outGray := grayCount

    ; ถ้าตรวจพบกะโหลกเทาครบ 5 ดวง (หรือไม่มีกะโหลกขาวเลย) ให้เป็น Danger 0
    if (grayCount >= 5 || whiteCount = 0)
        return 0
    return whiteCount
}

BtnTestStageScan:
    TrySelectStageCard(true)
return

; ==============================================================================
; ACTION MACRO UI MANAGEMENT (ADD / EDIT / DELETE / SHIFT ORDERS / PROFILES)
; ==============================================================================
OnActionTypeChange:
    Gui, Main:Submit, NoHide
    if (DDLActionType = "Skill") {
        GuiControl, Main:Enable, DDLSkillNum
        GuiControl, Main:Enable, DDLHPPrio
    } else if (DDLActionType = "Attack") {
        GuiControl, Main:Disable, DDLSkillNum
        GuiControl, Main:Enable, DDLHPPrio
    } else if (DDLActionType = "Focus") {
        GuiControl, Main:Disable, DDLSkillNum
        GuiControl, Main:Disable, DDLHPPrio
    }
return

OnLVActionClick:
    if (A_GuiEvent = "Normal") {
        row := LV_GetNext(0)
        if (row > 0 && row <= ActionList.Length()) {
            item := ActionList[row]
            GuiControl, Main:ChooseString, DDLActionType, % item.Type
            Gosub, OnActionTypeChange
            GuiControl, Main:ChooseString, DDLSkillNum, % item.SkillNum
            GuiControl, Main:, EdtActionCount, % item.Count
            GuiControl, Main:ChooseString, DDLHPPrio, % item.HPPrio
            GuiControl, Main:, EdtActionOrder, % item.Order
        }
    }
return

BtnAddAction:
    Gui, Main:Submit, NoHide
    targetOrder := EdtActionOrder + 0
    if (targetOrder < 1)
        targetOrder := 1

    actCount := EdtActionCount + 0
    if (actCount < 1)
        actCount := 1

    skillVal := (DDLActionType = "Skill") ? (DDLSkillNum + 0) : "-"
    hpVal := (DDLActionType = "Focus") ? "-" : DDLHPPrio

    ; หากลำดับที่ใส่มีอยู่แล้ว ให้เลื่อนลำดับเดิมที่มีอยู่แล้ว (และลำดับถัดๆ ไปที่ชนกัน) ไปเป็นลำดับถัดไป (+1)
    InsertAndShiftActionOrder(targetOrder)

    newItem := {Order: targetOrder, Type: DDLActionType, SkillNum: skillVal, Count: actCount, HPPrio: hpVal}
    ActionList.Push(newItem)
    SortAndRefreshActionList()

    ; ตั้งค่าช่องลำดับถัดไปให้อัตโนมัติเพื่อความสะดวก
    nextOrder := ActionList.Length() + 1
    GuiControl, Main:, EdtActionOrder, %nextOrder%
return

BtnEditAction:
    Gui, Main:Submit, NoHide
    row := LV_GetNext(0)
    if (row = 0 || row > ActionList.Length()) {
        t := LangTxt("แจ้งเตือน", "Warning")
        m := LangTxt("กรุณาคลิกเลือกรายการในตารางที่ต้องการแก้ไขก่อนครับ", "Please select an action in the list to edit first.")
        MsgBox, 48, %t%, %m%
        return
    }

    t := LangTxt("ยืนยันการแก้ไข", "Confirm Edit")
    m := LangTxt("คุณแน่ใจหรือไม่ว่าต้องการแก้ไข Action ลำดับที่เลือก?", "Are you sure you want to edit the selected Action?")
    MsgBox, 36, %t%, %m%
    IfMsgBox, No
        return

    targetOrder := EdtActionOrder + 0
    if (targetOrder < 1)
        targetOrder := 1

    actCount := EdtActionCount + 0
    if (actCount < 1)
        actCount := 1

    skillVal := (DDLActionType = "Skill") ? (DDLSkillNum + 0) : "-"
    hpVal := (DDLActionType = "Focus") ? "-" : DDLHPPrio

    ; เอาตัวเดิมออกก่อน แล้วเช็คว่าลำดับใหม่ไปทับตัวอื่นไหม ถ้าทับให้เลื่อนตัวอื่นลงไป +1
    ActionList.RemoveAt(row)
    InsertAndShiftActionOrder(targetOrder)

    editedItem := {Order: targetOrder, Type: DDLActionType, SkillNum: skillVal, Count: actCount, HPPrio: hpVal}
    ActionList.Push(editedItem)
    SortAndRefreshActionList()
return

BtnDeleteAction:
    row := LV_GetNext(0)
    if (row = 0 || row > ActionList.Length()) {
        t := LangTxt("แจ้งเตือน", "Warning")
        m := LangTxt("กรุณาคลิกเลือกรายการในตารางที่ต้องการลบก่อนครับ", "Please select an action in the list to delete first.")
        MsgBox, 48, %t%, %m%
        return
    }

    delOrder := ActionList[row].Order
    t := LangTxt("ยืนยันการลบ", "Confirm Delete")
    m := LangTxt("คุณแน่ใจหรือไม่ว่าต้องการลบ Action ลำดับที่ " . delOrder . " ?", "Are you sure you want to delete Action #" . delOrder . "?")
    MsgBox, 36, %t%, %m%
    IfMsgBox, No
        return

    ActionList.RemoveAt(row)
    SortAndRefreshActionList()
return

BtnClearActions:
    if (ActionList.Length() = 0)
        return
    t := LangTxt("ยืนยันการล้างข้อมูล", "Confirm Clear All")
    m := LangTxt("คุณแน่ใจหรือไม่ว่าต้องการลบ Action ทั้งหมดในรายการ?", "Are you sure you want to clear all actions from the list?")
    MsgBox, 36, %t%, %m%
    IfMsgBox, No
        return
    ActionList := []
    SortAndRefreshActionList()
    GuiControl, Main:, EdtActionOrder, 1
return

InsertAndShiftActionOrder(insertOrder) {
    ; เรียงลำดับก่อนเช็คการชนกัน
    SortActionListOnly()
    ; ถ้ามีรายการที่มี Order == insertOrder อยู่แล้ว ให้เลื่อนลำดับเดิมเป็นลำดับถัดไป (+1) และไล่เลื่อนตัวที่ชนต่อเนื่องกัน
    needShiftOrder := insertOrder
    for _, item in ActionList {
        if (item.Order = needShiftOrder) {
            item.Order += 1
            needShiftOrder := item.Order
        }
    }
}

SortActionListOnly() {
    n := ActionList.Length()
    if (n > 1) {
        Loop, % n - 1 {
            i := A_Index
            Loop, % n - i {
                j := A_Index
                if (ActionList[j].Order > ActionList[j + 1].Order) {
                    temp := ActionList[j]
                    ActionList[j] := ActionList[j + 1]
                    ActionList[j + 1] := temp
                }
            }
        }
    }
}

SortAndRefreshActionList() {
    SortActionListOnly()

    ; อัปเดตตาราง ListView
    Gui, Main:Default
    LV_Delete()
    for _, item in ActionList {
        LV_Add("", item.Order, item.Type, item.SkillNum, item.Count, item.HPPrio)
    }
}

; ==============================================================================
; PROFILE SAVE / LOAD / DELETE (แยกเป็นไฟล์ Profile Action Macro)
; ==============================================================================
RefreshProfileList(selectName := "Default") {
    listStr := ""
    Loop, Files, %ProfileDir%\*.ini
    {
        SplitPath, A_LoopFileName, , , , nameNoExt
        listStr .= "|" . nameNoExt
    }
    if (listStr = "") {
        listStr := "|Default"
    }
    GuiControl, Main:, CBProfileName, %listStr%
    GuiControl, Main:ChooseString, CBProfileName, %selectName%
}

BtnSaveProfile:
    Gui, Main:Submit, NoHide
    profName := Trim(CBProfileName)
    if (profName = "") {
        t := LangTxt("แจ้งเตือน", "Warning")
        m := LangTxt("กรุณาตั้งชื่อโปรไฟล์ก่อนกด Save ครับ", "Please enter a profile name before saving.")
        MsgBox, 48, %t%, %m%
        return
    }
    profFile := ProfileDir . "\" . profName . ".ini"
    if FileExist(profFile)
        FileDelete, %profFile%

    count := ActionList.Length()
    IniWrite, %count%, %profFile%, ActionMacro, Count
    for idx, item in ActionList {
        sec := "Action_" . idx
        IniWrite, % item.Order, %profFile%, %sec%, Order
        IniWrite, % item.Type, %profFile%, %sec%, Type
        IniWrite, % item.SkillNum, %profFile%, %sec%, SkillNum
        IniWrite, % item.Count, %profFile%, %sec%, Count
        IniWrite, % item.HPPrio, %profFile%, %sec%, HPPrio
    }
    IniWrite, %profName%, %SettingsFile%, General, LastProfile
    RefreshProfileList(profName)
    t := LangTxt("บันทึกโปรไฟล์สำเร็จ", "Profile Saved")
    m := LangTxt("บันทึกโปรไฟล์ """ . profName . """ เรียบร้อยแล้ว!`n(" . profFile . ")", "Profile """ . profName . """ saved successfully!`n(" . profFile . ")")
    MsgBox, 64, %t%, %m%
return

BtnLoadProfile:
    Gui, Main:Submit, NoHide
    profName := Trim(CBProfileName)
    LoadProfileByName(profName, true)
return

LoadProfileByName(profName, showMsg := false) {
    if (profName = "")
        return
    profFile := ProfileDir . "\" . profName . ".ini"
    if !FileExist(profFile) {
        if (showMsg) {
            t := LangTxt("ไม่พบไฟล์", "File Not Found")
            m := LangTxt("ไม่พบไฟล์โปรไฟล์ """ . profName . ".ini"" ในโฟลเดอร์ Profiles", "Profile file """ . profName . ".ini"" was not found in the Profiles folder.")
            MsgBox, 48, %t%, %m%
        }
        return
    }

    ActionList := []
    IniRead, count, %profFile%, ActionMacro, Count, 0
    Loop, %count% {
        sec := "Action_" . A_Index
        IniRead, ord, %profFile%, %sec%, Order, %A_Index%
        IniRead, typ, %profFile%, %sec%, Type, Attack
        IniRead, skl, %profFile%, %sec%, SkillNum, -
        IniRead, cnt, %profFile%, %sec%, Count, 1
        IniRead, hpp, %profFile%, %sec%, HPPrio, MostHP
        ActionList.Push({Order: ord + 0, Type: typ, SkillNum: skl, Count: cnt + 0, HPPrio: hpp})
    }
    SortAndRefreshActionList()
    nextOrd := ActionList.Length() + 1
    GuiControl, Main:, EdtActionOrder, %nextOrd%
    if (showMsg) {
        t := LangTxt("โหลดโปรไฟล์สำเร็จ", "Profile Loaded")
        m := LangTxt("โหลดโปรไฟล์ """ . profName . """ (" . count . " รายการ) เรียบร้อยแล้ว!", "Loaded profile """ . profName . """ (" . count . " action(s)) successfully!")
        MsgBox, 64, %t%, %m%
    }
}

BtnDeleteProfile:
    Gui, Main:Submit, NoHide
    profName := Trim(CBProfileName)
    profFile := ProfileDir . "\" . profName . ".ini"
    if !FileExist(profFile) {
        t := LangTxt("แจ้งเตือน", "Warning")
        m := LangTxt("ไม่พบไฟล์โปรไฟล์ """ . profName . """", "Profile """ . profName . """ not found.")
        MsgBox, 48, %t%, %m%
        return
    }
    t := LangTxt("ยืนยันการลบโปรไฟล์", "Confirm Delete Profile")
    m := LangTxt("คุณแน่ใจหรือไม่ว่าต้องการลบไฟล์โปรไฟล์ """ . profName . ".ini"" ?", "Are you sure you want to delete profile """ . profName . ".ini""?")
    MsgBox, 36, %t%, %m%
    IfMsgBox, No
        return
    FileDelete, %profFile%
    RefreshProfileList("Default")
return

; ==============================================================================
; SETTINGS SAVE / LOAD & DISCORD WEBHOOK & COPYRIGHT PROTECTION
; ==============================================================================
BtnSaveSettings:
    Gui, Main:Submit, NoHide
    ImageVar := EdtImageVar + 0
    WebhookURL := Trim(EdtWebhookURL)
    IniWrite, %ChkShowDetectBox%, %SettingsFile%, StageProgress, ShowDetectBox
    IniWrite, %DDLSpeedMode%, %SettingsFile%, General, SpeedMode
    IniWrite, %ImageVar%, %SettingsFile%, StageProgress, ImageVar
    if (AppMode = "LostLand") {
        IniWrite, %ZoomPosX%, %SettingsFile%, LostLand, ZoomPosX
        IniWrite, %ZoomPosY%, %SettingsFile%, LostLand, ZoomPosY
        IniWrite, %LandPosX%, %SettingsFile%, LostLand, LandPosX
        IniWrite, %LandPosY%, %SettingsFile%, LostLand, LandPosY
    } else {
        saveAskMode := IsAskModeFlee(DDLAskMode) ? "หนีตลอด" : "Battle ตลอด"
        IniWrite, %ChkEnableStageProgress%, %SettingsFile%, StageProgress, EnableStageProgress
        IniWrite, %saveAskMode%, %SettingsFile%, StageProgress, AskMode
        IniWrite, %ChkNotLatestLand%, %SettingsFile%, StageProgress, NotLatestLandStage
        IniWrite, %ChkMultiplayer%, %SettingsFile%, StageProgress, Multiplayer
        IniWrite, %DDLMultiplayerRole%, %SettingsFile%, StageProgress, MultiplayerRole
        IniWrite, %ChkEnableTypePrio%, %SettingsFile%, StageProgress, EnableTypePrio
        IniWrite, %DDLType1%, %SettingsFile%, StageProgress, Type1
        IniWrite, %DDLType2%, %SettingsFile%, StageProgress, Type2
        IniWrite, %DDLType3%, %SettingsFile%, StageProgress, Type3
        IniWrite, %DDLType4%, %SettingsFile%, StageProgress, Type4
        IniWrite, %DDLType5%, %SettingsFile%, StageProgress, Type5
        IniWrite, %DDLType6%, %SettingsFile%, StageProgress, Type6
        IniWrite, %ChkEnableDangerPrio%, %SettingsFile%, StageProgress, EnableDangerPrio
        IniWrite, %DDLDangerMode%, %SettingsFile%, StageProgress, DangerMode
    }
    IniWrite, %ChkEnableWebhook%, %SettingsFile%, Discord, EnableWebhook
    IniWrite, %WebhookURL%, %SettingsFile%, Discord, WebhookURL
    rjMinSave := EdtRejoinMin + 0
    if (rjMinSave < 1)
        rjMinSave := 60
    else if (rjMinSave > 720)
        rjMinSave := 720
    rjTargetSave := Trim(EdtRejoinTarget)
    if (rjTargetSave = "")
        rjTargetSave := "107948734900810"
    IniWrite, %ChkAutoRejoin%, %SettingsFile%, AutoRejoin, Enabled
    IniWrite, %rjMinSave%, %SettingsFile%, AutoRejoin, IntervalMin
    IniWrite, %rjTargetSave%, %SettingsFile%, AutoRejoin, Target
    ScheduleAutoRejoin()
    t := LangTxt("บันทึกสำเร็จ", "Settings Saved")
    m := LangTxt("บันทึกการตั้งค่าทั้งหมดเรียบร้อยแล้ว!", "All settings have been saved successfully!")
    MsgBox, 64, %t%, %m%
return

LoadSettings() {
    if FileExist(SettingsFile) {
        IniRead, sdb, %SettingsFile%, StageProgress, ShowDetectBox, 1
        IniRead, iv, %SettingsFile%, StageProgress, ImageVar, 40
        IniRead, lastProf, %SettingsFile%, General, LastProfile, Default
        IniRead, spdMode, %SettingsFile%, General, SpeedMode, Fast
        IniRead, ew, %SettingsFile%, Discord, EnableWebhook, 1
        IniRead, wurl, %SettingsFile%, Discord, WebhookURL, %A_Space%
        IniRead, rjEn, %SettingsFile%, AutoRejoin, Enabled, 1
        IniRead, rjMin, %SettingsFile%, AutoRejoin, IntervalMin, 60
        IniRead, rjTarget, %SettingsFile%, AutoRejoin, Target, 107948734900810

        if (wurl = "ERROR")
            wurl := ""
        WebhookURL := Trim(wurl)
        ImageVar := iv + 0
        GuiControl, Main:, ChkShowDetectBox, %sdb%
        GuiControl, Main:, EdtImageVar, %ImageVar%
        GuiControl, Main:, ChkEnableWebhook, %ew%
        GuiControl, Main:, EdtWebhookURL, %WebhookURL%

        if (AppMode = "LostLand") {
            IniRead, zpx, %SettingsFile%, LostLand, ZoomPosX, -1
            IniRead, zpy, %SettingsFile%, LostLand, ZoomPosY, -1
            IniRead, lpx, %SettingsFile%, LostLand, LandPosX, -1
            IniRead, lpy, %SettingsFile%, LostLand, LandPosY, -1
            ZoomPosX := zpx + 0, ZoomPosY := zpy + 0
            LandPosX := lpx + 0, LandPosY := lpy + 0
            UpdateLostLandPosLabels()
        } else {
            IniRead, v1, %SettingsFile%, StageProgress, EnableStageProgress, 1
            IniRead, am, %SettingsFile%, StageProgress, AskMode, Battle ตลอด
            IniRead, nll, %SettingsFile%, StageProgress, NotLatestLandStage, 0
            IniRead, mpEn, %SettingsFile%, StageProgress, Multiplayer, 0
            IniRead, mpRole, %SettingsFile%, StageProgress, MultiplayerRole, Leader
            IniRead, v3, %SettingsFile%, StageProgress, EnableTypePrio, 1
            IniRead, t1, %SettingsFile%, StageProgress, Type1, Elite
            IniRead, t2, %SettingsFile%, StageProgress, Type2, Event
            IniRead, t3, %SettingsFile%, StageProgress, Type3, Fight
            IniRead, t4, %SettingsFile%, StageProgress, Type4, Route
            IniRead, t5, %SettingsFile%, StageProgress, Type5, Secret
            IniRead, t6, %SettingsFile%, StageProgress, Type6, Shop
            IniRead, v4, %SettingsFile%, StageProgress, EnableDangerPrio, 1
            IniRead, dm, %SettingsFile%, StageProgress, DangerMode, Lowest
            if (IsAskModeFlee(am))
                amDisplay := LangTxt("หนีตลอด", "Always Flee")
            else
                amDisplay := LangTxt("Battle ตลอด", "Always Battle")
            GuiControl, Main:, ChkEnableStageProgress, %v1%
            GuiControl, Main:ChooseString, DDLAskMode, %amDisplay%
            GuiControl, Main:, ChkNotLatestLand, %nll%
            GuiControl, Main:, ChkMultiplayer, %mpEn%
            if (mpRole != "Leader" && mpRole != "Member")
                mpRole := "Leader"
            GuiControl, Main:ChooseString, DDLMultiplayerRole, %mpRole%
            if (mpEn) {
                GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w110
                GuiControl, Main:Show, DDLMultiplayerRole
            } else {
                GuiControl, Main:Hide, DDLMultiplayerRole
            }
            GuiControl, Main:, ChkEnableTypePrio, %v3%
            GuiControl, Main:ChooseString, DDLType1, %t1%
            GuiControl, Main:ChooseString, DDLType2, %t2%
            GuiControl, Main:ChooseString, DDLType3, %t3%
            GuiControl, Main:ChooseString, DDLType4, %t4%
            GuiControl, Main:ChooseString, DDLType5, %t5%
            GuiControl, Main:ChooseString, DDLType6, %t6%
            GuiControl, Main:, ChkEnableDangerPrio, %v4%
            GuiControl, Main:ChooseString, DDLDangerMode, %dm%
        }

        rjMin := rjMin + 0
        if (rjMin < 1 || rjMin > 720)
            rjMin := 60
        if (rjTarget = "" || rjTarget = "ERROR")
            rjTarget := "107948734900810"
        GuiControl, Main:, ChkAutoRejoin, %rjEn%
        GuiControl, Main:, EdtRejoinMin, %rjMin%
        GuiControl, Main:, EdtRejoinTarget, %rjTarget%

        if (spdMode != "Normal" && spdMode != "Fast" && spdMode != "Turbo")
            spdMode := "Fast"
        GuiControl, Main:ChooseString, DDLSpeedMode, %spdMode%
        ApplySpeedMode(spdMode)
        GuiControl, Main:ChooseString, CBProfileName, %lastProf%
        LoadProfileByName(lastProf, false)
    } else {
        if (AppMode = "LostLand")
            UpdateLostLandPosLabels()
        ApplySpeedMode("Fast")
        GuiControl, Main:ChooseString, CBProfileName, Default
        LoadProfileByName("Default", false)
    }
}

BtnTestWebhook:
    Gui, Main:Submit, NoHide
    WebhookURL := Trim(EdtWebhookURL)
    if (WebhookURL = "") {
        m := LangTxt("กรุณาวางลิงก์ Discord Webhook URL ในช่อง Webhook ก่อนครับ", "Please paste your Discord Webhook URL in the Webhook field first.")
        MsgBox, 48, Sukiii FL Macro.co, %m%
        return
    }
    IniWrite, %ChkEnableWebhook%, %SettingsFile%, Discord, EnableWebhook
    IniWrite, %WebhookURL%, %SettingsFile%, Discord, WebhookURL
    testShot := CaptureCycleScreenshot()
    SendDiscordCycleWebhook(CycleCount, true, testShot)
return

CaptureCycleScreenshot() {
    filePath := A_Temp . "\sukiii_cycle_shot.jpg"
    if FileExist(filePath)
        FileDelete, %filePath%

    w := A_ScreenWidth
    h := A_ScreenHeight
    hModule := DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
    VarSetCapacity(si, 24, 0)
    NumPut(1, si, 0, "UInt")
    DllCall("gdiplus\GdiplusStartup", "Ptr*", pToken, "Ptr", &si, "Ptr", 0)
    if (!pToken)
        return ""

    hdcScreen := DllCall("GetDC", "Ptr", 0, "Ptr")
    hdcMem := DllCall("CreateCompatibleDC", "Ptr", hdcScreen, "Ptr")
    hbm := DllCall("CreateCompatibleBitmap", "Ptr", hdcScreen, "Int", w, "Int", h, "Ptr")
    hbmOld := DllCall("SelectObject", "Ptr", hdcMem, "Ptr", hbm, "Ptr")
    DllCall("BitBlt", "Ptr", hdcMem, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", hdcScreen, "Int", 0, "Int", 0, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", hdcMem, "Ptr", hbmOld, "Ptr")

    DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", 0, "Ptr*", pBitmap)
    DllCall("DeleteObject", "Ptr", hbm)
    DllCall("DeleteDC", "Ptr", hdcMem)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdcScreen)

    ; CLSID for image/jpeg: {557CF401-1A04-11D3-9A73-0000F81EF32E}
    VarSetCapacity(clsidJpg, 16, 0)
    DllCall("ole32\CLSIDFromString", "WStr", "{557CF401-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &clsidJpg)
    DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", filePath, "Ptr", &clsidJpg, "Ptr", 0)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
    DllCall("gdiplus\GdiplusShutdown", "Ptr", pToken)
    DllCall("FreeLibrary", "Ptr", hModule)

    return FileExist(filePath) ? filePath : ""
}

SendDiscordCycleWebhook(cNum, isTest := false, shotFile := "") {
    static asyncWhrCycle := ""
    Gui, Main:Submit, NoHide
    if (!isTest && !ChkEnableWebhook)
        return
    url := Trim(EdtWebhookURL)
    if (url = "" || !InStr(url, "http"))
        return

    FormatTime, timeStr, , yyyy-MM-dd HH:mm:ss
    profName := Trim(CBProfileName)
    if (profName = "")
        profName := "Default"

    if (isTest) {
        titleText := LangTxt("🔔 [Sukiii FL Macro.co] ทดสอบการเชื่อมต่อ Webhook", "🔔 [Sukiii FL Macro.co] Webhook Connection Test")
        descText := LangTxt("เชื่อมต่อ Discord Webhook สำเร็จ! ระบบพร้อมแคปหน้าจอและแจ้งเตือนเมื่อพบ Re (จบ Cycle)", "Discord Webhook connected! Ready to capture screenshots and notify when Re is detected (Cycle Complete).")
        colorVal := 3447003
    } else {
        titleText := (AppMode = "LostLand") ? LangTxt("🔄 [Sukiii FL Macro.co - Lost Land] ครบรอบฟาร์ม (Cycle Completed)", "🔄 [Sukiii FL Macro.co - Lost Land] Cycle Completed") : LangTxt("🔄 [Sukiii FL Macro.co] ครบรอบฟาร์ม (Cycle Completed)", "🔄 [Sukiii FL Macro.co] Cycle Completed")
        descText := (AppMode = "LostLand") ? LangTxt("✅ โหมด **Lost Land** จบรอบที่ **" . cNum . "** เรียบร้อยแล้ว! กำลังเริ่มรอบถัดไปอัตโนมัติ", "✅ **Lost Land** completed Cycle **#" . cNum . "**! Starting next cycle automatically.") : LangTxt("✅ พบภาพ **Re** และจบรอบที่ **" . cNum . "** เรียบร้อยแล้ว! กำลังเริ่มรอบถัดไปอัตโนมัติ", "✅ Detected **Re** and completed Cycle **#" . cNum . "**! Starting next cycle automatically.")
        colorVal := 5763719
    }

    if (shotFile = "" || !FileExist(shotFile))
        shotFile := CaptureCycleScreenshot()

    hasImage := (shotFile != "" && FileExist(shotFile))
    imgField := hasImage ? ",""image"":{""url"":""attachment://cycle.jpg""}" : ""
    fCycles := LangTxt("📊 จำนวนรอบสะสม (Total Cycles)", "📊 Total Cycles")
    fProfile := LangTxt("⚔️ โปรไฟล์ (Profile)", "⚔️ Profile")
    fTime := LangTxt("🕒 เวลา (Time)", "🕒 Time")
    json := "{""username"":""Sukiii FL Macro.co"",""embeds"":[{""title"":""" . titleText . """,""description"":""" . descText . """,""color"":" . colorVal . ",""fields"":[{""name"":""" . fCycles . """,""value"":""**" . cNum . " Cycle(s)**"",""inline"":true},{""name"":""" . fProfile . """,""value"":""`" . profName . "`"",""inline"":true},{""name"":""" . fTime . """,""value"":""" . timeStr . """,""inline"":false}]" . imgField . ",""footer"":{""text"":""© Sukiii FL Macro.co • Fallen Lineage Automation""}}]}"

    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.SetTimeouts(4000, 4000, 4000, 4000)
        whr.Open("POST", url, true)

        if (hasImage) {
            boundary := "----SukiiiBoundary" . A_TickCount
            crlf := "`r`n"
            part1 := "--" . boundary . crlf
            part1 .= "Content-Disposition: form-data; name=""payload_json""" . crlf
            part1 .= "Content-Type: application/json; charset=utf-8" . crlf . crlf
            part1 .= json . crlf
            part1 .= "--" . boundary . crlf
            part1 .= "Content-Disposition: form-data; name=""files[0]""; filename=""cycle.jpg""" . crlf
            part1 .= "Content-Type: image/jpeg" . crlf . crlf
            part2 := crlf . "--" . boundary . "--" . crlf

            sMain := ComObjCreate("ADODB.Stream")
            sMain.Type := 1
            sMain.Open()

            sTxt1 := ComObjCreate("ADODB.Stream")
            sTxt1.Type := 2
            sTxt1.Charset := "utf-8"
            sTxt1.Open()
            sTxt1.WriteText(part1)
            sTxt1.Position := 3
            sTxt1.CopyTo(sMain)
            sTxt1.Close()

            sFile := ComObjCreate("ADODB.Stream")
            sFile.Type := 1
            sFile.Open()
            sFile.LoadFromFile(shotFile)
            sFile.CopyTo(sMain)
            sFile.Close()

            sTxt2 := ComObjCreate("ADODB.Stream")
            sTxt2.Type := 2
            sTxt2.Charset := "utf-8"
            sTxt2.Open()
            sTxt2.WriteText(part2)
            sTxt2.Position := 3
            sTxt2.CopyTo(sMain)
            sTxt2.Close()

            sMain.Position := 0
            bodyBytes := sMain.Read()
            sMain.Close()

            whr.SetRequestHeader("Content-Type", "multipart/form-data; boundary=" . boundary)
            whr.Send(bodyBytes)
        } else {
            whr.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
            whr.Send(json)
        }

        if (isTest) {
            whr.WaitForResponse(4)
            m := LangTxt("ส่งข้อความและภาพแคปหน้าจอทดสอบไปยัง Discord เรียบร้อยแล้ว!", "Test message and screenshot sent to Discord successfully!")
            MsgBox, 64, Sukiii FL Macro.co, %m%
        } else {
            ; เก็บอ้างอิง COM ไว้ในตัวแปร static เพื่อให้ส่งแบบ Async พื้นหลังได้โดยไม่บล็อกลูปบอท (ลดดีเลย์ 0.5-4 วิ!)
            asyncWhrCycle := whr
        }
    } catch e {
        if (isTest) {
            m := LangTxt("ไม่สามารถส่ง Webhook ได้ กรุณาเช็คลิงก์ Webhook URL อีกครั้ง", "Failed to send Webhook. Please check your Webhook URL and try again.")
            MsgBox, 16, Sukiii FL Macro.co, %m%
        }
    }
}

SendDiscordLandPosAlert(oldX, oldY, newX, newY, shotFile := "") {
    static asyncWhrLand := ""
    Gui, Main:Submit, NoHide
    url := Trim(EdtWebhookURL)
    if (url = "" || !InStr(url, "http"))
        return

    FormatTime, timeStr, , yyyy-MM-dd HH:mm:ss
    titleText := LangTxt("⚠️ [Sukiii FL Macro.co - Lost Land] อัปเดตตำแหน่ง Land ใหม่อัตโนมัติ", "⚠️ [Sukiii FL Macro.co - Lost Land] Auto-Updated Land Position")
    descText := LangTxt("ไม่พบปุ่ม **Start** ภายใน 3 วิ ระบบสุ่มหาใหม่จนเจอและบันทึกพิกัด Land ใหม่เรียบร้อยแล้ว!", "Did not find **Start** within 3s. Auto random search found a new Land position and saved it!")
    colorVal := 16753920

    if (shotFile = "" || !FileExist(shotFile))
        shotFile := CaptureCycleScreenshot()

    hasImage := (shotFile != "" && FileExist(shotFile))
    imgField := hasImage ? ",""image"":{""url"":""attachment://landpos.jpg""}" : ""
    fOld := LangTxt("📍 พิกัดเดิม (Old Pos)", "📍 Old Position")
    fNew := LangTxt("🎯 พิกัดใหม่ (New Pos)", "🎯 New Position")
    fTime := LangTxt("🕒 เวลา (Time)", "🕒 Time")
    json := "{""username"":""Sukiii FL Macro.co"",""embeds"":[{""title"":""" . titleText . """,""description"":""" . descText . """,""color"":" . colorVal . ",""fields"":[{""name"":""" . fOld . """,""value"":""`(" . oldX . ", " . oldY . ")`"",""inline"":true},{""name"":""" . fNew . """,""value"":""**`(" . newX . ", " . newY . ")`**"",""inline"":true},{""name"":""" . fTime . """,""value"":""" . timeStr . """,""inline"":false}]" . imgField . ",""footer"":{""text"":""© Sukiii FL Macro.co • Lost Land Failsafe""}}]}"

    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.SetTimeouts(4000, 4000, 4000, 4000)
        whr.Open("POST", url, true)

        if (hasImage) {
            boundary := "----SukiiiLandBoundary" . A_TickCount
            crlf := "`r`n"
            part1 := "--" . boundary . crlf
            part1 .= "Content-Disposition: form-data; name=""payload_json""" . crlf
            part1 .= "Content-Type: application/json; charset=utf-8" . crlf . crlf
            part1 .= json . crlf
            part1 .= "--" . boundary . crlf
            part1 .= "Content-Disposition: form-data; name=""files[0]""; filename=""landpos.jpg""" . crlf
            part1 .= "Content-Type: image/jpeg" . crlf . crlf
            part2 := crlf . "--" . boundary . "--" . crlf

            sMain := ComObjCreate("ADODB.Stream")
            sMain.Type := 1
            sMain.Open()

            sTxt1 := ComObjCreate("ADODB.Stream")
            sTxt1.Type := 2
            sTxt1.Charset := "utf-8"
            sTxt1.Open()
            sTxt1.WriteText(part1)
            sTxt1.Position := 3
            sTxt1.CopyTo(sMain)
            sTxt1.Close()

            sFile := ComObjCreate("ADODB.Stream")
            sFile.Type := 1
            sFile.Open()
            sFile.LoadFromFile(shotFile)
            sFile.CopyTo(sMain)
            sFile.Close()

            sTxt2 := ComObjCreate("ADODB.Stream")
            sTxt2.Type := 2
            sTxt2.Charset := "utf-8"
            sTxt2.Open()
            sTxt2.WriteText(part2)
            sTxt2.Position := 3
            sTxt2.CopyTo(sMain)
            sTxt2.Close()

            sMain.Position := 0
            bodyBytes := sMain.Read()
            sMain.Close()

            whr.SetRequestHeader("Content-Type", "multipart/form-data; boundary=" . boundary)
            whr.Send(bodyBytes)
        } else {
            whr.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
            whr.Send(json)
        }
        asyncWhrLand := whr
    } catch e {
    }
}

VerifyCopyrightIntegrity() {
    ; ตรวจสอบลิขสิทธิ์ Sukiii FL Macro.co ด้วยรหัสตัวอักษร ป้องกันการแก้ชื่อในโค้ด
    expected := Chr(83) . Chr(117) . Chr(107) . Chr(105) . Chr(105) . Chr(105) . Chr(32) . Chr(70) . Chr(76) . Chr(32) . Chr(77) . Chr(97) . Chr(99) . Chr(114) . Chr(111) . Chr(46) . Chr(99) . Chr(111)
    if (BrandName != expected) {
        MsgBox, 16, Copyright Violation, Unauthorized modification detected! Protected by %expected%.
        ExitApp
    }
    if (MainHwnd) {
        WinGetTitle, curTitle, ahk_id %MainHwnd%
        if (curTitle != "" && !InStr(curTitle, expected)) {
            MsgBox, 16, Copyright Violation, Window title tampered! Protected by %expected%.
            ExitApp
        }
    }
}

GetMachineHWID() {
    SetRegView, 64
    RegRead, mGuid, HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography, MachineGuid
    if (mGuid = "") {
        DriveGet, mGuid, Serial, C:\
    }
    StringUpper, mGuid, mGuid
    cleanGuid := StrReplace(mGuid, "-", "")
    if (StrLen(cleanGuid) >= 32) {
        return "SUKIII-" . SubStr(cleanGuid, 1, 4) . "-" . SubStr(cleanGuid, 9, 4) . "-" . SubStr(cleanGuid, 29, 4)
    }
    return "SUKIII-" . cleanGuid
}

VerifyHWIDLicense() {
    CurrentHWID := GetMachineHWID()
    isAllowed := false

    ; 1. เช็คจากรายชื่อ HWID ที่ฝังและเข้ารหัสอยู่ในตัวโปรแกรม (Embedded Whitelist จาก hwid_list.txt ตอนกด Compile)
    if InStr(AllowedHWIDs, CurrentHWID) {
        isAllowed := true
    }

    ; 2. เช็คจากลิงก์ Online Whitelist (เช่น Pastebin / GitHub Gist / GitHub Raw ถ้าตั้งค่าไว้)
    if (!isAllowed && OnlineHWIDUrl != "" && InStr(OnlineHWIDUrl, "http")) {
        try {
            fetchUrl := Trim(OnlineHWIDUrl)
            ; แปลงลิงก์ Pastebin ปกติให้เป็น /raw/ อัตโนมัติ (เผื่อลืมก๊อปปี้ลิงก์ raw)
            if (InStr(fetchUrl, "pastebin.com/") && !InStr(fetchUrl, "/raw/")) {
                fetchUrl := RegExReplace(fetchUrl, "pastebin\.com/([A-Za-z0-9]+)", "pastebin.com/raw/$1")
            }
            ; หากเป็นลิงก์ GitHub Gist Raw ที่มีเลข Commit Hash คั่นอยู่ ให้ตัด Hash ออกเพื่อให้ดึงข้อมูลล่าสุดเสมอเวลาแก้ไฟล์บนเว็บ
            if InStr(fetchUrl, "gist.githubusercontent.com/") {
                fetchUrl := RegExReplace(fetchUrl, "/raw/[0-9a-fA-F]{35,45}/", "/raw/")
            }
            ; เติมตัวกัน Cache เพื่อให้เห็นรายชื่อใหม่ทันทีที่กด Save บนเว็บ
            sep := InStr(fetchUrl, "?") ? "&" : "?"
            fetchUrl .= sep . "nocache=" . A_Now . A_TickCount

            whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
            whr.SetTimeouts(3000, 3000, 3000, 3000)
            whr.Open("GET", fetchUrl, true)
            whr.SetRequestHeader("Cache-Control", "no-cache, no-store, must-revalidate")
            whr.SetRequestHeader("Pragma", "no-cache")
            whr.Send()
            whr.WaitForResponse(3)
            onlineText := whr.ResponseText
            if InStr(onlineText, CurrentHWID)
                isAllowed := true
        } catch e {
        }
    }

    if (!isAllowed) {
        Clipboard := CurrentHWID
        if (AppLang = "EN") {
            msg := "🔒 [Sukiii FL Macro.co - HWID License Lock]`n`n"
            msg .= "This PC is not authorized to use this program!`n`n"
            msg .= "Your Machine HWID is:`n" . CurrentHWID . "`n`n"
            msg .= "(Your HWID has been copied to the Clipboard.`nPress Ctrl+V to send this code to the owner for activation.)"
        } else {
            msg := "🔒 [Sukiii FL Macro.co - HWID License Lock]`n`n"
            msg .= "เครื่องนี้ยังไม่ได้รับอนุญาตให้ใช้งานโปรแกรม!`n`n"
            msg .= "HWID ของเครื่องคุณคือ:`n" . CurrentHWID . "`n`n"
            msg .= "(ระบบได้คัดลอกรหัส HWID ลง Clipboard ให้แล้ว`nกด Ctrl+V ส่งรหัสนี้ให้เจ้าของโปรแกรมเพื่อเปิดสิทธิ์ได้เลยครับ)"
        }
        MsgBox, 16, Sukiii FL Macro.co - Unauthorized HWID, %msg%
        ExitApp
    }
}

BtnCopyMyHWID:
    Clipboard := CurrentHWID
    m := LangTxt("คัดลอกรหัส HWID ของเครื่องนี้ลง Clipboard เรียบร้อยแล้ว:`n`n" . CurrentHWID, "Copied this PC's HWID to Clipboard:`n`n" . CurrentHWID)
    MsgBox, 64, Sukiii FL Macro.co, %m%
return

; ==============================================================================
; HELPER FUNCTIONS (IMAGE SEARCH & CLICKING)
; ==============================================================================
ResolveStageImagePath(fileName) {
    SplitPath, fileName, , , , nameNoExt
    ; ให้ความสำคัญกับไฟล์ .png แท้ (24-bit) ก่อนเสมอเพื่อความเร็วและแม่นยำ
    pngPath := ImageDir . "\" . nameNoExt . ".png"
    if FileExist(pngPath)
        return pngPath
    jpgPath := ImageDir . "\" . nameNoExt . ".jpg"
    if FileExist(jpgPath)
        return jpgPath
    return ""
}

SearchStageImage(fileName, ByRef outX, ByRef outY) {
    SplitPath, fileName, , , , nameNoExt

    ; กระชับโซนค้นหาให้เหมาะกับตำแหน่งจริงของแต่ละปุ่มเพื่อลดพื้นที่ BitBlt และตัดสินใจเร็วขึ้น
    if (nameNoExt = "To") {
        sx1 := 850, sy1 := 490, sx2 := 1450, sy2 := 780
        PixelSearch, tpx, tpy, sx1, sy1, sx2, sy2, 0xB2863E, 32, Fast RGB
        if (ErrorLevel != 0)
            return false
    } else if (nameNoExt = "Re") {
        sx1 := 520, sy1 := 360, sx2 := 1460, sy2 := 990
    } else if (SubStr(nameNoExt, 1, 8) = "Continue" || nameNoExt = "Gohomeyellow") {
        sx1 := 460, sy1 := 360, sx2 := 1520, sy2 := 995
    } else {
        sx1 := 380, sy1 := 320, sx2 := 1540, sy2 := 1020
    }

    ; ถ้ามีไฟล์ _fast.png (ซึ่งพิกเซล (0,0) เป็นจุดตัวอักษรสีสว่าง ไม่ทำให้ AHK ค้าง และเจาะเฉพาะขอบฟุ้ง 1px รอบตัวอักษร) ให้ใช้ค้นหารอบเดียวจบ
    fastPath := ImageDir . "\" . nameNoExt . "_fast.png"
    if FileExist(fastPath) {
        varFast := (nameNoExt = "To") ? 72 : 65
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *%varFast% %fastPath%
        if (ErrorLevel = 0) {
            boxW := (nameNoExt = "To") ? 40 : 95
            FlashDetectBox(outX, outY, boxW, 24, "00FF00", 550, 1)
            return true
        }
        return false
    }

    fullPath := ResolveStageImagePath(fileName)
    if (fullPath = "")
        return false

    v1 := Max(ImageVar, 55)
    ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *%v1% %fullPath%
    if (ErrorLevel = 0) {
        boxW := (nameNoExt = "To") ? 74 : 105
        FlashDetectBox(outX, outY, boxW, 28, "00FF00", 550, 1)
        return true
    }
    return false
}

ClickImageCenter(imgX, imgY, imgW := 80, imgH := 35) {
    cx := imgX + (imgW // 2)
    cy := imgY + (imgH // 2)
    ClickAt(cx, cy)
}

ClickCenterScreen() {
    ; คลิกกลางจอเพื่อยืนยันเป้าพร้อมเขย่าเมาส์ (โหมด Normal = 2 รอบ, โหมด Fast / Turbo = 4 รอบ)
    clicks := (DDLSpeedMode = "Normal") ? 2 : 4
    Loop, %clicks% {
        ClickClient(960, 540)
        if (A_Index < clicks)
            Sleep, %SpdCenterGapMs%
    }
}

; อ่านระยะชดเชย (Offset) ของพื้นที่ Client ของหน้าต่างเกม Roblox เทียบกับหน้าจอ Screen จริง (Cache ไว้ 2 วินาทีเพื่อลดการเรียก WinAPI ซ้ำๆ)
GetRobloxClientOffset(ByRef offX, ByRef offY) {
    static cachedX := 0, cachedY := 0, lastCheckTick := -9999
    now := A_TickCount
    if ((now - lastCheckTick) < 2000) {
        offX := cachedX
        offY := cachedY
        return
    }
    lastCheckTick := now
    offX := 0
    offY := 0
    hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe")
    if (!hwnd)
        hwnd := WinExist("Roblox")
    if (hwnd) {
        VarSetCapacity(pt, 8, 0)
        DllCall("User32.dll\ClientToScreen", "Ptr", hwnd, "Ptr", &pt)
        cx := NumGet(pt, 0, "Int")
        cy := NumGet(pt, 4, "Int")
        if (cx > -100 && cx < 500 && cy >= 0 && cy < 200) {
            offX := cx
            offY := cy
        }
    }
    cachedX := offX
    cachedY := offY
}

; คลิกด้วยพิกัดที่ดูจากบรรทัด Client: ใน Window Spy (แปลงเป็นจุดจริงบนหน้าจอให้อัตโนมัติ)
ClickClient(x, y) {
    GetRobloxClientOffset(ox, oy)
    ClickAt(x + ox, y + oy)
}

ClickAt(x, y) {
    ; เขย่าเมาส์ซ้าย-ขวาแบบวาร์ปทันที (speed 0) ครบ 3 เฟรมตาม Speed Mode (~48-95ms/คลิก ไวกว่าเดิม 2-4 เท่าและยังรับ Hover ชัวร์!)
    MouseMove, % (x - 8), % (y - 1), 0
    Sleep, %SpdClickStepMs%
    MouseMove, % (x + 8), % (y + 1), 0
    Sleep, %SpdClickStepMs%
    MouseMove, %x%, %y%, 0
    Sleep, %SpdClickHoldMs%
    Click, Down
    Sleep, %SpdClickHoldMs%
    Click, Up
}

Max(a, b) {
    return (a > b) ? a : b
}

Min(a, b) {
    return (a < b) ? a : b
}

; ==============================================================================
; AUTO REJOIN ROBLOX (KILL ROBLOX -> LAUNCH MAP -> WAIT 1 MIN -> CENTER x2 -> PLAY -> 335,529 -> RE-ENTER)
; ==============================================================================
OnAutoRejoinChange:
    Gui, Main:Submit, NoHide
    ScheduleAutoRejoin()
return

BtnRejoinNow:
    Gui, Main:Submit, NoHide
    if (IsRejoining)
        return
    SetTimer, AutoRejoinTimer, Off
    RunAutoRejoinSequence(true)
return

BtnTestRejoinImg:
    Gui, Main:Submit, NoHide
    foundPlay := SearchRejoinImage("Play", px, py, pw, ph)
    if (AppMode = "LostLand") {
        foundSt := SearchLostLandStart(sx, sy, sw, sh)
        if (AppLang = "EN") {
            msg := "=== Lost Land Image Test ===`n`n"
            msg .= "• Play (Play / Play2): " . (foundPlay ? "Found at (" . px . ", " . py . ")" : "Not found") . "`n"
            msg .= "• Start (Lost Land): " . (foundSt ? "Found at (" . sx . ", " . sy . ")" : "Not found")
        } else {
            msg := "=== ผลเทสต์ภาพโหมด Lost Land ===`n`n"
            msg .= "• ปุ่ม Play (Play / Play2): " . (foundPlay ? "พบที่ (" . px . ", " . py . ")" : "ไม่พบ") . "`n"
            msg .= "• ปุ่ม Start (Lost Land): " . (foundSt ? "พบที่ (" . sx . ", " . sy . ")" : "ไม่พบ")
        }
    } else {
        foundReEnt := SearchRejoinImage("ReEnter", rx, ry, rw, rh)
        if (AppLang = "EN") {
            msg := "=== Auto Rejoin Image Test ===`n`n"
            msg .= "• Play (Play / Play2): " . (foundPlay ? "Found at (" . px . ", " . py . ")" : "Not found") . "`n"
            msg .= "• Re-enter: " . (foundReEnt ? "Found at (" . rx . ", " . ry . ")" : "Not found")
        } else {
            msg := "=== ผลเทสต์ภาพระบบ Auto Rejoin ===`n`n"
            msg .= "• ปุ่ม Play (Play / Play2): " . (foundPlay ? "พบที่ (" . px . ", " . py . ")" : "ไม่พบ") . "`n"
            msg .= "• ปุ่ม Re-enter: " . (foundReEnt ? "พบที่ (" . rx . ", " . ry . ")" : "ไม่พบ")
        }
    }
    MsgBox, 64, Auto Rejoin Test, %msg%
    ClearAllDetectOverlays()
return

AutoRejoinTimer:
    if (!IsRunning || !ChkAutoRejoin) {
        SetTimer, AutoRejoinTimer, Off
        NextRejoinTick := 0
        UpdateRejoinStatusDisplay()
        return
    }
    if (IsRejoining)
        return
    if (inMainLoop) {
        ; รอให้เทิร์นปัจจุบันจบก่อนแล้วค่อยรีจอย
        SetTimer, AutoRejoinTimer, -1000
        return
    }
    RunAutoRejoinSequence(false)
return

RejoinStatusTimer:
    if (!IsRejoining)
        UpdateRejoinStatusDisplay()
return

ScheduleAutoRejoin() {
    if (!IsRunning || !ChkAutoRejoin) {
        SetTimer, AutoRejoinTimer, Off
        NextRejoinTick := 0
        UpdateRejoinStatusDisplay()
        return
    }
    mins := EdtRejoinMin + 0
    if (mins < 1)
        return
    if (mins > 720)
        mins := 720
    intervalMs := mins * 60000
    NextRejoinTick := A_TickCount + intervalMs
    SetTimer, AutoRejoinTimer, -%intervalMs%
    UpdateRejoinStatusDisplay()
}

SetRejoinStatus(statusMsg) {
    GuiControl, Main:, TxtRejoinStatus, %statusMsg%
    GuiControl, Main:, TxtCurrentAction, %statusMsg%
}

UpdateRejoinStatusDisplay() {
    static lastText := ""
    if (IsRejoining)
        return
    tail := (LastRejoinSummary != "") ? (" | " . LastRejoinSummary) : ""
    if (!ChkAutoRejoin) {
        newText := LangTxt("ปิดระบบรีจอยอัตโนมัติ" . tail, "Auto Rejoin OFF" . tail)
    } else if (!IsRunning || NextRejoinTick <= 0) {
        mins := EdtRejoinMin + 0
        if (mins < 1)
            mins := 60
        newText := LangTxt("พร้อมใช้งาน (รีจอยทุก " . mins . " นาทีเมื่อกด F1)" . tail, "Ready (Every " . mins . " min when F1 active)" . tail)
    } else {
        remMs := NextRejoinTick - A_TickCount
        if (remMs < 0)
            remMs := 0
        remMin := Ceil(remMs / 60000.0)
        newText := LangTxt("รีจอยรอบถัดไปในอีก ~" . remMin . " นาที" . tail, "Next rejoin in ~" . remMin . " min" . tail)
    }
    if (newText != lastText) {
        GuiControl, Main:, TxtRejoinStatus, %newText%
        lastText := newText
    }
}

BuildRobloxLaunchUrl(rawInput) {
    t := Trim(rawInput)
    if (t = "")
        return "roblox://placeId=107948734900810"
    if (SubStr(t, 1, 9) = "roblox://")
        return t
    if RegExMatch(t, "^\d+$")
        return "roblox://placeId=" . t
    if RegExMatch(t, "i)roblox\.com/games/(\d+).*?[?&]privateServerLinkCode=([A-Za-z0-9_\-]+)", m)
        return "roblox://placeId=" . m1 . "&linkCode=" . m2
    if RegExMatch(t, "i)roblox\.com/games/(\d+)", m)
        return "roblox://placeId=" . m1
    return t
}

RejoinWaitMs(ms, isManual := false, showCountdown := false) {
    endTick := A_TickCount + ms
    lastSec := -1
    while (A_TickCount < endTick) {
        if (CancelRejoin || (!isManual && !IsRunning))
            return false
        if (showCountdown) {
            remSec := Ceil((endTick - A_TickCount) / 1000.0)
            if (remSec != lastSec) {
                lastSec := remSec
                SetRejoinStatus(LangTxt("รีจอย: รอเข้าเกม " . remSec . " วิ...", "Rejoin: Waiting for game " . remSec . "s..."))
            }
        }
        Sleep, 100
    }
    return true
}

SearchRejoinImage(baseName, ByRef outX, ByRef outY, ByRef outW := 50, ByRef outH := 28) {
    if (baseName = "Play") {
        variants := ["Play", "Play2"]
        defW := 51, defH := 28
    } else {
        variants := ["ReEnter"]
        defW := 50, defH := 19
    }
    sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight

    ; 1. ใช้ _fast.png ก่อน (รองรับสเกล 93.4%-100% ทั้ง Fullscreen & Windowed)
    for _, vName in variants {
        fastPath := ImageDir . "\" . vName . "_fast.png"
        if FileExist(fastPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
            if (ErrorLevel = 0) {
                outW := defW
                outH := defH
                FlashDetectBox(outX, outY, outW, outH, "00FF00", 600, 1)
                return true
            }
        }
    }
    ; 2. Fallback ไฟล์ต้นฉบับ .png
    for _, vName in variants {
        fullPath := ImageDir . "\" . vName . ".png"
        if FileExist(fullPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
            if (ErrorLevel = 0) {
                outW := (baseName = "Play") ? 67 : 91
                outH := 38
                FlashDetectBox(outX, outY, outW, outH, "00FF00", 600, 1)
                return true
            }
        }
    }
    return false
}

EnsureRobloxWindowedMaximized() {
    hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe")
    if (!hwnd)
        hwnd := WinExist("Roblox")
    if (!hwnd)
        return false

    WinActivate, ahk_id %hwnd%
    Sleep, 250

    ; เช็คว่า Roblox กำลังเป็น Fullscreen ไร้ขอบหรือไม่ (ไม่มี WS_CAPTION 0xC00000 หรือ Client Y=0 เต็มความสูงจอ)
    WinGet, wStyle, Style, ahk_id %hwnd%
    WinGetPos, wx, wy, ww, wh, ahk_id %hwnd%
    VarSetCapacity(pt, 8, 0)
    DllCall("User32.dll\ClientToScreen", "Ptr", hwnd, "Ptr", &pt)
    clientY := NumGet(pt, 4, "Int")

    isBorderlessFull := (!(wStyle & 0xC00000) || (clientY <= 2 && wh >= A_ScreenHeight && ww >= A_ScreenWidth))
    if (isBorderlessFull) {
        ; กด F11 เพื่อสลับ Roblox ออกจากโหมด Fullscreen มาเป็นหน้าต่าง Windowed
        Send, {F11}
        Sleep, 700
        WinActivate, ahk_id %hwnd%
        Sleep, 200
    }

    ; ขยายหน้าต่าง Windowed ให้เต็มจอ (Maximized)
    WinGet, minMax, MinMax, ahk_id %hwnd%
    if (minMax = -1) {
        WinRestore, ahk_id %hwnd%
        Sleep, 250
    }
    WinGet, minMax, MinMax, ahk_id %hwnd%
    if (minMax != 1) {
        WinMaximize, ahk_id %hwnd%
        Sleep, 350
        WinGet, minMax2, MinMax, ahk_id %hwnd%
        if (minMax2 != 1) {
            PostMessage, 0x0112, 0xF030, , , ahk_id %hwnd%
            Sleep, 350
        }
    }
    return true
}

RunAutoRejoinSequence(isManual := false) {
    if (IsRejoining)
        return
    IsRejoining := true
    CancelRejoin := false

    ; รีเซ็ตสถานะ Combat/Stage เพื่อให้พร้อมเริ่มฟาร์มใหม่ทันทีหลังเข้าเกม
    ForceBottomHPMode := false
    inCombatHint := false
    CombatStallStage := 0
    CombatStallStartTick := 0
    SkipPressCount := 0
    LastSkipTick := 0
    CurrentOrderIdx := 1
    CurrentRepeatStep := 1
    ClearAllDetectOverlays()

    ; 1. Kill Roblox ทั้งหมด
    SetRejoinStatus(LangTxt("รีจอย [1/5]: กำลังปิด Roblox...", "Rejoin [1/5]: Killing Roblox..."))
    Loop, 5 {
        Process, Exist, RobloxPlayerBeta.exe
        if (!ErrorLevel)
            break
        Process, Close, RobloxPlayerBeta.exe
        Sleep, 250
    }
    RunWait, %ComSpec% /c taskkill /F /IM RobloxPlayerBeta.exe /IM RobloxPlayerLauncher.exe /T, , Hide
    if (!RejoinWaitMs(2500, isManual, false)) {
        IsRejoining := false
        UpdateRejoinStatusDisplay()
        return
    }

    ; 2. เปิด Roblox เข้าแมพ Fallen Lineage ใหม่
    launchUrl := BuildRobloxLaunchUrl(EdtRejoinTarget)
    SetRejoinStatus(LangTxt("รีจอย [2/5]: กำลังเข้าแมพใหม่...", "Rejoin [2/5]: Launching map..."))
    try {
        Run, %launchUrl%
    } catch {
        SetRejoinStatus(LangTxt("เปิดลิงก์ Roblox ไม่สำเร็จ!", "Failed to launch Roblox link!"))
        IsRejoining := false
        return
    }

    ; 3. รอ 1 นาที (60 วินาที) พร้อมนับถอยหลัง
    if (!RejoinWaitMs(60000, isManual, true)) {
        IsRejoining := false
        UpdateRejoinStatusDisplay()
        return
    }

    ; โฟกัสหน้าต่าง Roblox -> ปรับเป็นหน้าต่าง Windowed เต็มจอ (Maximized)
    ; เช็คหาปุ่ม Play ก่อนเลย -> ถ้าเจอ Play อยู่แล้วให้กด Play ทันทีโดยไม่ต้องคลิกกลางจอ / ถ้ายังไม่เจอค่อยคลิกกลางจอ 1 รอบแล้วหา Play ต่อ
    EnsureRobloxWindowedMaximized()
    playFound := false
    if (SearchRejoinImage("Play", px, py, pw, ph)) {
        SetRejoinStatus(LangTxt("รีจอย [3-4/5]: พบ Play ทันที -> คลิก Play และรอ 1 วิ...", "Rejoin [3-4/5]: Found Play immediately -> Click & wait 1s..."))
        ClickImageCenter(px, py, pw, ph)
        playFound := true
    } else {
        SetRejoinStatus(LangTxt("รีจอย [3/5]: ปรับจอ Windowed เต็มจอ & คลิกกลางจอ -> หาปุ่ม Play...", "Rejoin [3/5]: Windowed Maximized & click center -> Searching Play..."))
        ClickAt(A_ScreenWidth // 2, A_ScreenHeight // 2)
        if (!RejoinWaitMs(600, isManual, false)) {
            IsRejoining := false
            UpdateRejoinStatusDisplay()
            return
        }

        ; 4. หาปุ่ม Play (Play / Play2) แล้วกด -> รอ 1 วิ -> กดที่ Screen (335, 529)
        playDeadline := A_TickCount + 60000
        while (A_TickCount < playDeadline) {
            if (CancelRejoin || (!isManual && !IsRunning)) {
                IsRejoining := false
                UpdateRejoinStatusDisplay()
                return
            }
            if (SearchRejoinImage("Play", px, py, pw, ph)) {
                SetRejoinStatus(LangTxt("รีจอย [4/5]: พบ Play -> คลิก Play และรอ 1 วิ...", "Rejoin [4/5]: Found Play -> Click & wait 1s..."))
                ClickImageCenter(px, py, pw, ph)
                playFound := true
                break
            }
            Sleep, 350
        }
    }

    if (playFound) {
        if (!RejoinWaitMs(1000, isManual, false)) {
            IsRejoining := false
            UpdateRejoinStatusDisplay()
            return
        }
        SetRejoinStatus(LangTxt("รีจอย [4/5]: คลิกพิกัด (335, 529)...", "Rejoin [4/5]: Clicking (335, 529)..."))
        ClickAt(335, 529)
        if (!RejoinWaitMs(600, isManual, false)) {
            IsRejoining := false
            UpdateRejoinStatusDisplay()
            return
        }
    }

    ; 5. ขั้นตอนสุดท้ายหลังกด (335, 529):
    ; - โหมด Lost Land: หา Re-enter ก่อน 5 วิ -> ถ้าเจอให้กดจนหาย / ถ้าไม่เจอภายใน 5 วิ กด (659, 622) -> กด (1485, 801) แล้วเข้าลูปหลักทันที
    ; - โหมด Land Grinding: หาปุ่ม Re-enter และคลิกซ้ำจนกว่าจะหาย (ยืนยัน 3 รอบติด ~1 วิ)
    if (AppMode = "LostLand") {
        SetRejoinStatus(LangTxt("รีจอย [5/5]: Lost Land -> เช็ค Re-enter (รอ 5 วิ)...", "Rejoin [5/5]: Lost Land -> Checking Re-enter (5s)..."))
        reEnterClicked := false
        reEnterMissCount := 0
        reEnterDeadline := A_TickCount + 5000
        while (A_TickCount < reEnterDeadline) {
            if (CancelRejoin || (!isManual && !IsRunning)) {
                IsRejoining := false
                UpdateRejoinStatusDisplay()
                return
            }
            if (SearchRejoinImage("ReEnter", rx, ry, rw, rh)) {
                reEnterClicked := true
                reEnterMissCount := 0
                reEnterDeadline := A_TickCount + 60000
                SetRejoinStatus(LangTxt("รีจอย [5/5]: พบ Re-enter -> คลิก (รอจนกว่าจะหาย)...", "Rejoin [5/5]: Found Re-enter -> Clicking until gone..."))
                ClickImageCenter(rx, ry, rw, rh)
                if (!RejoinWaitMs(800, isManual, false)) {
                    IsRejoining := false
                    UpdateRejoinStatusDisplay()
                    return
                }
                continue
            }
            if (reEnterClicked) {
                reEnterMissCount++
                if (reEnterMissCount >= 3)
                    break
            }
            Sleep, 300
        }

        if (reEnterClicked) {
            ; กลับเข้าฉากเดิมแล้ว -> ให้ State 1 เช็ค Combat/Continue ต่อทันที
            LostLandState := 1
            LostLandWaitStartTick := A_TickCount
        } else {
            ; ไม่เจอ Re-enter ภายใน 5 วิ -> กด (659, 622) -> กด (1485, 801) -> เข้าลูป Lost Land หลัก
            SetRejoinStatus(LangTxt("รีจอย [5/5]: ไม่เจอ Re-enter -> คลิก (659, 622)...", "Rejoin [5/5]: No Re-enter -> Click (659, 622)..."))
            ClickAt(659, 622)
            if (!RejoinWaitMs(1000, isManual, false)) {
                IsRejoining := false
                UpdateRejoinStatusDisplay()
                return
            }
            SetRejoinStatus(LangTxt("รีจอย [5/5]: Lost Land -> คลิก (1485, 801)...", "Rejoin [5/5]: Lost Land -> Click (1485, 801)..."))
            ClickAt(1485, 801)
            RejoinWaitMs(1500, isManual, false)
            LostLandState := 0
            LostLandWaitStartTick := 0
        }
    } else {
        SetRejoinStatus(LangTxt("รีจอย [5/5]: กำลังหาปุ่ม Re-enter...", "Rejoin [5/5]: Searching Re-enter..."))
        reEnterClicked := false
        reEnterMissCount := 0
        reEnterDeadline := A_TickCount + 60000
        while (A_TickCount < reEnterDeadline) {
            if (CancelRejoin || (!isManual && !IsRunning)) {
                IsRejoining := false
                UpdateRejoinStatusDisplay()
                return
            }
            if (SearchRejoinImage("ReEnter", rx, ry, rw, rh)) {
                reEnterClicked := true
                reEnterMissCount := 0
                reEnterDeadline := A_TickCount + 60000
                SetRejoinStatus(LangTxt("รีจอย [5/5]: พบ Re-enter -> คลิก (รอจนกว่าจะหาย)...", "Rejoin [5/5]: Found Re-enter -> Clicking until gone..."))
                ClickImageCenter(rx, ry, rw, rh)
                if (!RejoinWaitMs(800, isManual, false)) {
                    IsRejoining := false
                    UpdateRejoinStatusDisplay()
                    return
                }
                continue
            }
            if (reEnterClicked) {
                reEnterMissCount++
                if (reEnterMissCount >= 3)
                    break
            }
            Sleep, 350
        }
    }

    FormatTime, doneTime, , HH:mm
    LastRejoinSummary := LangTxt("รีจอยล่าสุด " . doneTime, "Last rejoin " . doneTime)
    IsRejoining := false
    GuiControl, Main:, TxtCurrentAction, % LangTxt("รีจอยเสร็จสิ้น (" . doneTime . ") -> กลับเข้าลูปฟาร์ม", "Rejoin done (" . doneTime . ") -> Resuming bot")
    if (IsRunning && ChkAutoRejoin)
        ScheduleAutoRejoin()
    else
        UpdateRejoinStatusDisplay()
}

; ==============================================================================
; LOST LAND MODE ENGINE (ZOOM OUT -> CLICK LAND -> START -> COMBAT -> CONTINUE + 3s)
; ==============================================================================
BtnPickZoomPos:
    StartPickPosition("Zoom")
return

BtnPickLandPos:
    StartPickPosition("Land")
return

StartPickPosition(mode) {
    PickingPosMode := mode
    Hotkey, Esc, OnPickPosConfirm, On
    SetTimer, PickPosTooltipTimer, 30
}

PickPosTooltipTimer:
    if (PickingPosMode = "") {
        SetTimer, PickPosTooltipTimer, Off
        ToolTip
        return
    }
    MouseGetPos, pmx, pmy
    lbl := (PickingPosMode = "Zoom") ? "Position Zoom" : "Position Land"
    tipTxt := LangTxt("เลื่อนเมาส์ไปที่ [" . lbl . "] แล้วกดปุ่ม ESC เพื่อบันทึก`nพิกัดปัจจุบัน: " . pmx . ", " . pmy, "Move mouse to [" . lbl . "] and press ESC to save`nCurrent Pos: " . pmx . ", " . pmy)
    ToolTip, %tipTxt%
return

OnPickPosConfirm:
    SetTimer, PickPosTooltipTimer, Off
    ToolTip
    Hotkey, Esc, Off
    if (PickingPosMode = "")
        return
    MouseGetPos, pmx, pmy
    if (PickingPosMode = "Zoom") {
        ZoomPosX := pmx
        ZoomPosY := pmy
        IniWrite, %ZoomPosX%, %SettingsFile%, LostLand, ZoomPosX
        IniWrite, %ZoomPosY%, %SettingsFile%, LostLand, ZoomPosY
    } else if (PickingPosMode = "Land") {
        LandPosX := pmx
        LandPosY := pmy
        IniWrite, %LandPosX%, %SettingsFile%, LostLand, LandPosX
        IniWrite, %LandPosY%, %SettingsFile%, LostLand, LandPosY
    }
    PickingPosMode := ""
    UpdateLostLandPosLabels()
return

UpdateLostLandPosLabels() {
    if (AppMode != "LostLand")
        return
    if (ZoomPosX >= 0 && ZoomPosY >= 0)
        GuiControl, Main:, TxtZoomPos, % "Zoom: (" . ZoomPosX . ", " . ZoomPosY . ")"
    else
        GuiControl, Main:, TxtZoomPos, % LangTxt("Zoom: ยังไม่ได้เลือก", "Zoom: Not set")
    if (LandPosX >= 0 && LandPosY >= 0)
        GuiControl, Main:, TxtLandPos, % "Land: (" . LandPosX . ", " . LandPosY . ")"
    else
        GuiControl, Main:, TxtLandPos, % LangTxt("Land: ยังไม่ได้เลือก", "Land: Not set")
}

BtnTestZoom:
    Gui, Main:Submit, NoHide
    if (ZoomPosX < 0 || ZoomPosY < 0) {
        t := LangTxt("ยังไม่ได้เลือกตำแหน่ง Zoom", "Zoom Position Not Set")
        m := LangTxt("กรุณากดปุ่ม Pick Position Zoom แล้วกด Esc บันทึกพิกัดก่อนทดสอบครับ", "Please use Pick Position Zoom (press Esc to save) before testing.")
        MsgBox, 48, %t%, %m%
        return
    }
    GuiControl, Main:, TxtCurrentAction, % LangTxt("ทดสอบซูมออกที่ (" . ZoomPosX . "," . ZoomPosY . ")", "Testing Zoom Out at (" . ZoomPosX . "," . ZoomPosY . ")")
    PerformLostLandZoomOut(false)
return

PerformLostLandZoomOut(checkRunning := true) {
    if WinExist("ahk_exe RobloxPlayerBeta.exe") {
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Sleep, 100
    }
    ; ขยับเมาส์เข้าจุด Zoom พร้อมสะกิดเล็กน้อยให้ Roblox รับโฟกัสหน้าจอแล้วหมุนซูมออกเยอะๆ (40 ขั้น)
    MouseMove, % (ZoomPosX - 4), %ZoomPosY%, 0
    Sleep, 30
    MouseMove, %ZoomPosX%, %ZoomPosY%, 0
    Sleep, 70
    Loop, 40 {
        if (checkRunning && (!IsRunning || IsRejoining))
            return false
        Click, WheelDown
        Sleep, 18
    }
    return true
}

BtnTestStartImg:
    Gui, Main:Submit, NoHide
    foundMT := SearchLostLandMapTree(mtx, mty, mtw, mth)
    foundSt := SearchLostLandStart(sx, sy, sw, sh)
    if (AppLang = "EN") {
        m := "=== Lost Land Image Test ===`n`n"
        m .= "• Map Tree: " . (foundMT ? "Found at (" . mtx . ", " . mty . ")" : "Not found") . "`n"
        m .= "• Start button: " . (foundSt ? "Found at (" . sx . ", " . sy . ")" : "Not found")
    } else {
        m := "=== ผลเทสต์ภาพโหมด Lost Land ===`n`n"
        m .= "• ปุ่ม Map Tree: " . (foundMT ? "พบที่ (" . mtx . ", " . mty . ")" : "ไม่พบ") . "`n"
        m .= "• ปุ่ม Start (Lost Land): " . (foundSt ? "พบที่ (" . sx . ", " . sy . ")" : "ไม่พบ")
    }
    MsgBox, 64, Lost Land Image Test, %m%
    ClearAllDetectOverlays()
return

SearchLostLandMapTree(ByRef outX, ByRef outY, ByRef outW := 45, ByRef outH := 18) {
    ; ใช้เฉพาะในโหมด Lost Land เท่านั้น! สแกนหาปุ่ม Map Tree (รองรับทุก variant: MapTree_LostLand, MapTree2_LostLand สเกล 93.4%-100%)
    if (AppMode != "LostLand")
        return false
    sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight
    variants := ["MapTree_LostLand", "MapTree2_LostLand"]
    for _, vName in variants {
        fastPath := ImageDir . "\" . vName . "_fast.png"
        if FileExist(fastPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
            if (ErrorLevel = 0) {
                outW := (vName = "MapTree2_LostLand") ? 37 : 45
                outH := (vName = "MapTree2_LostLand") ? 22 : 18
                FlashDetectBox(outX, outY, outW, outH, "00E5FF", 550, 2)
                return true
            }
        }
    }
    for _, vName in variants {
        fullPath := ImageDir . "\" . vName . ".png"
        if FileExist(fullPath) {
            ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
            if (ErrorLevel = 0) {
                outW := (vName = "MapTree2_LostLand") ? 53 : 108
                outH := 38
                FlashDetectBox(outX, outY, outW, outH, "00E5FF", 550, 2)
                return true
            }
        }
    }
    return false
}

GetSafeRandomRobloxPoint(attemptIdx, ByRef outX, ByRef outY) {
    if WinExist("ahk_exe RobloxPlayerBeta.exe") {
        WinGetPos, wx, wy, ww, wh, ahk_exe RobloxPlayerBeta.exe
    } else {
        wx := 0, wy := 0, ww := A_ScreenWidth, wh := A_ScreenHeight
    }
    if (ww < 400 || wh < 300) {
        wx := 0, wy := 0, ww := A_ScreenWidth, wh := A_ScreenHeight
    }
    ; โซนปลอดภัยในจอ Roblox (หลบแถบบน เมนูซ้ายบน ตัวละครขวาบน และปุ่ม Character/Tree/Map Tree ด้านล่าง)
    safeX1 := Max(40, wx + Round(ww * 0.14))
    safeX2 := Min(A_ScreenWidth - 40, wx + Round(ww * 0.86))
    safeY1 := Max(80, wy + Round(wh * 0.18))
    safeY2 := Min(A_ScreenHeight - 120, wy + Round(wh * 0.78))

    ; อ่านตำแหน่งหน้าต่างมาโครเพื่อไม่ให้สุ่มไปกดโดนปุ่มของตัวมาโครเอง
    gx := -9999, gy := -9999, gw := 0, gh := 0
    if (MainHwnd)
        WinGetPos, gx, gy, gw, gh, ahk_id %MainHwnd%

    Loop, 25 {
        if (attemptIdx <= 4 && LandPosX >= 0 && LandPosY >= 0) {
            ; 4 ครั้งแรกสุ่มรอบๆ ตำแหน่ง Land เดิม (±180px) เผื่อแมพเลื่อนแค่เล็กน้อย
            bx1 := Max(safeX1, LandPosX - 180)
            bx2 := Min(safeX2, LandPosX + 180)
            by1 := Max(safeY1, LandPosY - 180)
            by2 := Min(safeY2, LandPosY + 180)
            Random, rx, %bx1%, %bx2%
            Random, ry, %by1%, %by2%
        } else {
            Random, rx, %safeX1%, %safeX2%
            Random, ry, %safeY1%, %safeY2%
        }
        if (gw > 0 && rx >= (gx - 12) && rx <= (gx + gw + 12) && ry >= (gy - 12) && ry <= (gy + gh + 12))
            continue
        outX := rx
        outY := ry
        return true
    }
    outX := (safeX1 + safeX2) // 2
    outY := (safeY1 + safeY2) // 2
    return true
}

SearchLostLandStart(ByRef outX, ByRef outY, ByRef outW := 38, ByRef outH := 22) {
    ; ใช้เฉพาะในโหมด Lost Land เท่านั้น! มี Pre-gate สีทอง (#B2863E) และใช้ Start_LostLand_fast.png รองรับสเกล 93.4%-100%
    if (AppMode != "LostLand")
        return false
    sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight
    PixelSearch, gpx, gpy, sx1, sy1, sx2, sy2, 0xB2863E, 36, Fast RGB
    if (ErrorLevel != 0)
        return false

    fastPath := ImageDir . "\Start_LostLand_fast.png"
    if FileExist(fastPath) {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
        if (ErrorLevel = 0) {
            outW := 38
            outH := 22
            FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
            return true
        }
    }
    fullPath := ImageDir . "\Start_LostLand.png"
    if FileExist(fullPath) {
        ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
        if (ErrorLevel = 0) {
            outW := 73
            outH := 38
            FlashDetectBox(outX, outY, outW, outH, "00FF00", 550, 1)
            return true
        }
    }
    return false
}

RunLostLandTick() {
    ; State 0: รอจนกว่าจะเจอภาพ Map Tree -> ค่อยซูมออกที่ Zoom Position -> คลิกที่ Land Position -> เปลี่ยนไปรอปุ่ม Start (State 1)
    if (LostLandState = 0) {
        if (SearchLostLandMapTree(mtx, mty, mtw, mth)) {
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [1/4]: พบ Map Tree -> ซูมออก...", "Lost Land [1/4]: Found Map Tree -> Zooming out...")
            if (!PerformLostLandZoomOut(true))
                return
            Sleep, 180
            if (!IsRunning || IsRejoining)
                return

            GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [2/4]: คลิก Land Pos (" . LandPosX . "," . LandPosY . ")", "Lost Land [2/4]: Click Land (" . LandPosX . "," . LandPosY . ")")
            ClickAt(LandPosX, LandPosY)
            Sleep, %SpdPostUiMs%
            LostLandState := 1
            LostLandWaitStartTick := A_TickCount
            LostLandRandTries := 0
            return
        }
        ; เผื่อกดเริ่มบอทตอนที่มีปุ่ม Start / อยู่ในฉากต่อสู้ / จบด่านอยู่แล้ว
        if (SearchLostLandStart(stX, stY, stW, stH)) {
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [3/4]: พบ Start -> คลิกเข้าต่อสู้", "Lost Land [3/4]: Found Start -> Click")
            ClickImageCenter(stX, stY, stW, stH)
            CurrentOrderIdx := 1
            CurrentRepeatStep := 1
            CombatStallStage := 0
            CombatStallStartTick := 0
            ForceBottomHPMode := false
            inCombatHint := true
            Sleep, %SpdPostUiMs%
            LostLandState := 2
            return
        }
        if (DetectTurnPicSet() || SearchContinueMid(cx, cy, false)) {
            LostLandState := 2
            return
        }
        GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land: รอพบปุ่ม Map Tree...", "Lost Land: Waiting for Map Tree...")
        return
    }

    ; State 1: หาปุ่ม Start (Lost Land) ภายใน 3 วิ -> ถ้าเจอให้คลิกเข้าต่อสู้ / ถ้าไม่เจอภายใน 3 วิ เข้าโหมดสุ่มหา Land Position ใหม่ (State 3)
    if (LostLandState = 1) {
        if (SearchLostLandStart(stX, stY, stW, stH)) {
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [3/4]: พบ Start -> คลิกเข้าต่อสู้", "Lost Land [3/4]: Found Start -> Click")
            ClickImageCenter(stX, stY, stW, stH)
            CurrentOrderIdx := 1
            CurrentRepeatStep := 1
            CombatStallStage := 0
            CombatStallStartTick := 0
            ForceBottomHPMode := false
            inCombatHint := true
            Sleep, %SpdPostUiMs%
            LostLandState := 2
            return
        }
        if (DetectTurnPicSet() || SearchContinueMid(cx, cy, false)) {
            LostLandState := 2
            return
        }
        if ((A_TickCount - LostLandWaitStartTick) >= 3000) {
            LostLandState := 3
            LostLandRandTries := 0
            GuiControl, Main:, TxtCurrentAction, % LangTxt("ไม่พบ Start 3 วิ -> สุ่มหา Land Position ใหม่...", "No Start in 3s -> Searching new Land Pos...")
        }
        return
    }

    ; State 3 (Failsafe): สุ่มกดในจอ Roblox จนกว่าจะเจอปุ่ม Start -> บันทึกพิกัดใหม่ + แจ้งเตือน Discord Webhook + กด Start เข้าต่อสู้
    if (LostLandState = 3) {
        if (DetectTurnPicSet() || SearchContinueMid(cx, cy, false)) {
            LostLandState := 2
            LostLandRandTries := 0
            return
        }
        ; ถ้าระหว่างสุ่มหาปุ่ม Start โผล่มาแล้ว ให้กดเข้าต่อสู้ทันที
        if (SearchLostLandStart(stX, stY, stW, stH)) {
            ClickImageCenter(stX, stY, stW, stH)
            CurrentOrderIdx := 1
            CurrentRepeatStep := 1
            CombatStallStage := 0
            CombatStallStartTick := 0
            ForceBottomHPMode := false
            inCombatHint := true
            Sleep, %SpdPostUiMs%
            LostLandState := 2
            LostLandRandTries := 0
            return
        }

        LostLandRandTries++
        ; ทุกๆ 15 ครั้งที่ยังไม่เจอ ให้เช็ค Map Tree และซูมออกซ้ำอีกรอบเพื่อความชัวร์
        if (LostLandRandTries > 1 && Mod(LostLandRandTries, 15) = 1) {
            if (!SearchLostLandMapTree(mtx, mty, mtw, mth)) {
                LostLandState := 0
                LostLandRandTries := 0
                return
            }
            PerformLostLandZoomOut(true)
            if (!IsRunning || IsRejoining)
                return
        }

        GetSafeRandomRobloxPoint(LostLandRandTries, candX, candY)
        GuiControl, Main:, TxtCurrentAction, % LangTxt("สุ่มหา Land #" . LostLandRandTries . " -> (" . candX . "," . candY . ")", "Random Land #" . LostLandRandTries . " -> (" . candX . "," . candY . ")")
        ClickAt(candX, candY)

        ; เช็คหาปุ่ม Start หลังคลิกสุ่ม (รอเช็ค 450ms)
        chkEnd := A_TickCount + 450
        while (A_TickCount < chkEnd) {
            if (!IsRunning || IsRejoining)
                return
            if (SearchLostLandStart(stX, stY, stW, stH)) {
                shotFile := CaptureCycleScreenshot()
                oldX := LandPosX, oldY := LandPosY
                LandPosX := candX, LandPosY := candY
                IniWrite, %LandPosX%, %SettingsFile%, LostLand, LandPosX
                IniWrite, %LandPosY%, %SettingsFile%, LostLand, LandPosY
                UpdateLostLandPosLabels()
                GuiControl, Main:, TxtCurrentAction, % LangTxt("พบ Land ใหม่ (" . candX . "," . candY . ") -> แจ้ง Webhook & กด Start!", "Found new Land (" . candX . "," . candY . ") -> Alert & Start!")
                SendDiscordLandPosAlert(oldX, oldY, candX, candY, shotFile)
                ClickImageCenter(stX, stY, stW, stH)
                CurrentOrderIdx := 1
                CurrentRepeatStep := 1
                CombatStallStage := 0
                CombatStallStartTick := 0
                ForceBottomHPMode := false
                inCombatHint := true
                Sleep, %SpdPostUiMs%
                LostLandState := 2
                LostLandRandTries := 0
                return
            }
            if (DetectTurnPicSet() || SearchContinueMid(cx, cy, false)) {
                LostLandState := 2
                LostLandRandTries := 0
                return
            }
            Sleep, 90
        }
        return
    }

    ; State 2: ลูปต่อสู้จนกว่าจะเจอ Continuemid -> รอ 100ms แล้วกด Continue (เขย่าเมาส์) ซ้ำจนกว่าจะหายก่อน -> เช็คหา attack/Free ภายใน 1 วิ
    ; - ถ้าระหว่างเช็คยังเจอ Continuemid โผล่มาอีก -> รอ 100ms กดซ้ำจนหายแล้วนับ 1 วิใหม่
    ; - ถ้าเจอ attack/Free -> กลับเข้า Combat ต่อทันที (State 2)
    ; - ถ้าไม่เจอภายใน 1 วิ -> เริ่มลูปหลักซูมออกใหม่ (State 0)
    if (SearchContinueMid(contX, contY, false)) {
        ForceBottomHPMode := false
        CombatStallStage := 0
        CombatStallStartTick := 0
        needWebhook := (ChkEnableWebhook && Trim(EdtWebhookURL) != "" && InStr(EdtWebhookURL, "http"))
        shotFile := needWebhook ? CaptureCycleScreenshot() : ""
        GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [4/4]: พบ Continue -> คลิกจนกว่าจะหาย...", "Lost Land [4/4]: Found Continue -> Clicking until gone...")

        ; รอ 100ms แล้วคลิก Continuemid ซ้ำจนกว่าจะหายจากหน้าจอ
        Sleep, 100
        if (!IsRunning || IsRejoining)
            return
        ClickImageCenter(contX, contY, 100, 22)
        Loop, 15 {
            Sleep, 100
            if (!IsRunning || IsRejoining)
                return
            if (SearchContinueMid(contX2, contY2, false)) {
                ClickImageCenter(contX2, contY2, 100, 22)
            } else {
                break
            }
        }

        ; เมื่อ Continue หายแล้ว ให้เช็คหา attack / Free / Skills / Focus ภายใน 1 วินาที
        ; - ถ้า Continue เด้งมาอีก -> รอ 100ms กดให้หายก่อนแล้วนับ 1 วิใหม่
        ; - ถ้า Map Tree โผล่มาแล้ว -> แปลว่ากลับหน้าแมพแล้ว ออกลูปเช็คทันทีไม่ต้องรอจนครบ 1 วิ!
        GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land [4/4]: เช็คหา Combat ต่อ (1 วิ)...", "Lost Land [4/4]: Checking for combat (1s)...")
        foundNextCombat := false
        waitEnd := A_TickCount + 1000
        while (A_TickCount < waitEnd) {
            if (!IsRunning || IsRejoining)
                return
            if (SearchContinueMid(contX3, contY3, false)) {
                Sleep, 100
                if (!IsRunning || IsRejoining)
                    return
                ClickImageCenter(contX3, contY3, 100, 22)
                Sleep, 100
                waitEnd := A_TickCount + 1000
                continue
            }
            if (DetectTurnPicSet()) {
                foundNextCombat := true
                break
            }
            if (SearchLostLandMapTree(mtx, mty, mtw, mth)) {
                break
            }
            Sleep, 60
        }

        if (foundNextCombat) {
            inCombatHint := true
            LostLandState := 2
            GuiControl, Main:, TxtCurrentAction, % LangTxt("Lost Land: พบ Combat ต่อ -> สู้ต่อทันที", "Lost Land: Combat active -> Continuing fight")
            return
        }

        inCombatHint := false
        OnCycleCompleted(shotFile)
        LostLandState := 0
        LostLandWaitStartTick := 0
        return
    }

    ; ลูปกันค้าง 15 วิ (สลับหลอดล่างสุด <-> Focus) เหมือนโหมดหลัก
    if (CombatStallStartTick > 0 && (A_TickCount - CombatStallStartTick) >= 15000) {
        if (SearchContinueMid(contX, contY, true))
            return
        if (CombatStallStage = 0 || CombatStallStage = 2) {
            CombatStallStage := 1
            CombatStallStartTick := A_TickCount
            GuiControl, Main:, TxtCurrentAction, % LangTxt("ไม่เจอ Continue 15 วิ -> Action ถัดไป (หลอดล่างสุด)", "No Continue 15s -> Next Action (Bottom HP)")
            ExecuteNextCombatAction(true)
            return
        } else if (CombatStallStage = 1) {
            CombatStallStage := 2
            CombatStallStartTick := A_TickCount
            GuiControl, Main:, TxtCurrentAction, % LangTxt("ไม่เจอ Continue อีก 15 วิ -> กด Focus", "No Continue +15s -> Click Focus")
            ClickClient(264, 990)
            Sleep, %SpdPostFocusMs%
            return
        }
    }

    if (DetectTurnPicSet()) {
        inCombatHint := true
        useBottomOverride := (CombatStallStage >= 1)
        ExecuteNextCombatAction(useBottomOverride)
        if (CombatStallStartTick = 0) {
            CombatStallStage := 0
            CombatStallStartTick := A_TickCount
        } else if (CombatStallStage = 2) {
            CombatStallStage := 1
            CombatStallStartTick := A_TickCount
        }
        return
    }
}
