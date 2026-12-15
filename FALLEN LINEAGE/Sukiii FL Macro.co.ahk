/*
================================================================================
  [LOCKED & ENCRYPTED] Sukiii FL Macro.co
  Copyright (C) 2026 Sukiii FL Macro.co - All Rights Reserved.
  Anti-Tamper & HWID Whitelist Active: Modifying this file or running on an
  unregistered machine is strictly prohibited.
  HEX-SIG: 53-75-6B-69-69-69-20-46-4C-20-4D-61-63-72-6F-2E-63-6F
================================================================================
*/
#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
CoordMode, Pixel, Screen
CoordMode, Mouse, Screen
SetBatchLines, -1
SetMouseDelay, 2
ListLines, Off
global _0x7C12 := A_ScriptDir . "\image\Stage"
global _0x7C0A := A_ScriptDir . "\Profiles"
global _0x7C08 := A_ScriptDir . "\settings.ini"
if !FileExist(_0x7C0A)
FileCreateDir, %_0x7C0A%
global _0x7C10 := false
global _0x7C0C := false
global inCombatHint := false
global _0x7C06 := 0
global _0x7C1A := false
global CombatStallStage := 0
global CombatStallStartTick := 0
global SkipPressCount := 0
global LastSkipTick := 0
global CycleCount := 0
global _0x7C02 := "Unknown"
global _0x7C03 := 0
global _0x7C0B := []
global _0x7C04 := 1
global _0x7C01 := 1
global EnableStageProgress := 1
global EnableTypePrio := 1
global EnableDangerPrio := 1
global DangerPrioMode := "Lowest"
global AskChoiceMode := "Battle ตลอด"
global EnableWebhook := 1
global WebhookURL := ""
global ImageVar := 40
global _0x7C09 := 22
global _0x7C07 := 30
global _0x7C11 := "Sukiii FL Macro.co"
global _0x7C13 := "SUKIII-457E-838C-69AE"
global _0x7C14 := "https://pastebin.com/b8QQqeuJ"
global CurrentHWID := ""
global _0x7C19 := "TH"
global _0x7C1F := "LandGrinding"
global LangHwnd := 0
global _0x7C17 := "TH"
global _0x7C20 := ""
global RadLangTH, RadLangEN
global TxtZoomPos, TxtLandPos
global ZoomPosX := -1, ZoomPosY := -1, LandPosX := -1, LandPosY := -1
global _0x7C25 := ""
global _0x7C26 := 0
global _0x7C27 := 0
global _0x7C28 := 0
global _0x7C0D := ["Elite", "Event", "Fight", "Route", "Secret", "Shop"]
global MainHwnd
global TxtBotStatus, TxtCurrentStage, TxtCycleCount, TxtCurrentAction, TxtCopyright
global DDLActionType, DDLSkillNum, EdtActionCount, DDLHPPrio, EdtActionOrder, LVActions, CBProfileName
global ChkEnableStageProgress, DDLAskMode, ChkShowDetectBox, ChkNotLatestLand, ChkMultiplayer, DDLMultiplayerRole, ChkEnableTypePrio, ChkEnableDangerPrio
global DDLSpeedMode
global MPAnimTargetShow := 0, MPAnimStep := 0
global SpdLoopMs := 20, SpdClickStepMs := 15, SpdClickHoldMs := 18
global SpdPreTurnMs := 60, SpdAtkMenuMs := 135, SpdSkillMenuMs := 150, SpdSkillChkMs := 145
global SpdAfterHPMs := 100, SpdCenterGapMs := 80, SpdPostSkillRecheckMs := 110
global SpdPostTurnMs := 160, SpdPostFocusMs := 230, SpdPostCardMs := 110
global SpdPostUiMs := 75, SpdProcConfirmMs := 220, SpdContConfirmMs := 800, SpdPostReMs := 180
global DDLType1, DDLType2, DDLType3, DDLType4, DDLType5, DDLType6, DDLDangerMode, EdtImageVar
global ChkEnableWebhook, EdtWebhookURL
global ChkAutoRejoin, EdtRejoinMin, EdtRejoinTarget, TxtRejoinStatus
global _0x7C1B := false, _0x7C1C := false, _0x7C1D := 0, _0x7C1E := ""
_0x9F01()
_0x9F3E()
_0x9F22()
mainTitle := (_0x7C1F = "LostLand") ? "Sukiii FL Macro.co - Lost Land" : "Sukiii FL Macro.co - Land Grinding"
Gui, Main:New, +AlwaysOnTop +HwndMainHwnd, %mainTitle%
Gui, Main:Font, s9, Segoe UI
Gui, Main:Add, GroupBox, x10 y8 w460 h88, % _0x9F41("สถานะการทำงาน (Status & Dashboard)", "Status & Dashboard")
Gui, Main:Add, Text, x22 y28 w60, % _0x9F41("สถานะบอท:", "Bot Status:")
Gui, Main:Add, Text, x85 y28 w150 vTxtBotStatus cRed, % _0x9F41("[ หยุดทำงาน / Stopped ]", "[ Stopped ]")
if (_0x7C1F = "LostLand") {
Gui, Main:Add, Text, x250 y28 w65, % _0x9F41("โหมด:", "Mode:")
Gui, Main:Add, Text, x320 y28 w135 vTxtCurrentStage cBlue, Lost Land
} else {
Gui, Main:Add, Text, x250 y28 w65, % _0x9F41("ด่านปัจจุบัน:", "Curr. Stage:")
Gui, Main:Add, Text, x320 y28 w135 vTxtCurrentStage cBlue, % _0x9F41("กำลังเช็ค...", "Checking...")
}
Gui, Main:Add, Text, x22 y50 w60, % _0x9F41("จำนวนรอบ:", "Cycles:")
Gui, Main:Add, Text, x85 y50 w150 vTxtCycleCount, 0 Cycle(s)
Gui, Main:Add, Text, x250 y50 w65, % _0x9F41("Action ล่าสุด:", "Last Action:")
Gui, Main:Add, Text, x320 y50 w140 vTxtCurrentAction, -
if (_0x7C1F = "LostLand") {
Gui, Main:Add, Button, x22 y70 w138 h22 g_0x8E10, % _0x9F41("เริ่ม (F1)", "Start (F1)")
Gui, Main:Add, Button, x168 y70 w138 h22 g_0x8E11, % _0x9F41("หยุด (F2)", "Stop (F2)")
Gui, Main:Add, Button, x314 y70 w146 h22 g_0x8E0C, % _0x9F41("รีเซ็ตรอบ/ลำดับ (F3)", "Reset Cycle (F3)")
} else {
Gui, Main:Add, Button, x22 y70 w100 h22 g_0x8E10, % _0x9F41("เริ่ม (F1)", "Start (F1)")
Gui, Main:Add, Button, x130 y70 w100 h22 g_0x8E11, % _0x9F41("หยุด (F2)", "Stop (F2)")
Gui, Main:Add, Button, x238 y70 w110 h22 g_0x8E0C, % _0x9F41("รีเซ็ตรอบ/ลำดับ (F3)", "Reset Cycle (F3)")
Gui, Main:Add, Button, x356 y70 w100 h22 g_0x8E13, % _0x9F41("เทสต์หาหลอดเลือด", "Test HP Scan")
}
Gui, Main:Add, GroupBox, x10 y102 w460 h295, % _0x9F41("ระบบที่ 2: Action Macro (Combat Macro)", "System 2: Action Macro (Combat Macro)")
Gui, Main:Add, Text, x22 y122 w75, % _0x9F41("รูปแบบ (Action)", "Action Type")
Gui, Main:Add, Text, x102 y122 w55, % _0x9F41("สกิล (1-4)", "Skill (1-4)")
Gui, Main:Add, Text, x162 y122 w60, % _0x9F41("จำนวนครั้ง", "Repeat")
Gui, Main:Add, Text, x227 y122 w80, HP Priority
Gui, Main:Add, Text, x312 y122 w55, % _0x9F41("ลำดับที่", "Order")
Gui, Main:Add, DropDownList, x22 y140 w75 vDDLActionType g_0x8E01, Attack||Skill|Focus
Gui, Main:Add, DropDownList, x102 y140 w55 vDDLSkillNum Disabled, 1||2|3|4
Gui, Main:Add, Edit, x162 y140 w55 h21 vEdtActionCount Number, 1
Gui, Main:Add, UpDown, Range1-99, 1
Gui, Main:Add, DropDownList, x227 y140 w80 vDDLHPPrio, MostHP||LowHP
Gui, Main:Add, Edit, x312 y140 w50 h21 vEdtActionOrder Number, 1
Gui, Main:Add, Button, x368 y139 w44 h23 g_0x8E0F, Add
Gui, Main:Add, Button, x416 y139 w44 h23 g_0x8E0D, Edit
Gui, Main:Add, ListView, x22 y170 w438 h150 vLVActions g_0x8E03 Grid -Multi NoSortHdr, % _0x9F41("ลำดับ|Action|Skill|จำนวนครั้ง|HP Priority", "Order|Action|Skill|Repeat|HP Priority")
LV_ModifyCol(1, "55 Integer Center")
LV_ModifyCol(2, "95 Center")
LV_ModifyCol(3, "65 Center")
LV_ModifyCol(4, "85 Integer Center")
LV_ModifyCol(5, "110 Center")
Gui, Main:Add, Button, x22 y326 w80 h24 g_0x8E06, % _0x9F41("ลบที่เลือก", "Delete")
Gui, Main:Add, Button, x108 y326 w80 h24 g_0x8E07, % _0x9F41("ล้างทั้งหมด", "Clear All")
Gui, Main:Add, Text, x196 y330 w48, % _0x9F41("ความเร็ว:", "Speed:")
Gui, Main:Add, DropDownList, x246 y327 w88 vDDLSpeedMode g_0x8E20, Normal|Fast||Turbo
Gui, Main:Add, Button, x340 y326 w120 h24 g_0x8E0E, % _0x9F41("เทสต์ Combat (1 เทิร์น)", "Test Combat (1 Turn)")
Gui, Main:Add, Text, x22 y362 w45, % _0x9F41("โปรไฟล์:", "Profile:")
Gui, Main:Add, ComboBox, x70 y359 w165 vCBProfileName, Default
Gui, Main:Add, Button, x242 y358 w70 h24 g_0x8E09, Save
Gui, Main:Add, Button, x316 y358 w70 h24 g_0x8E0A, Load
Gui, Main:Add, Button, x390 y358 w70 h24 g_0x8E04, % _0x9F41("ลบไฟล์", "Delete")
if (_0x7C1F = "LostLand") {
yOff := -88
Gui, Main:Add, GroupBox, x10 y403 w460 h114, % _0x9F41("ตั้งค่าโหมด Lost Land (Zoom & Land Position)", "Lost Land Setup (Zoom & Land Position)")
Gui, Main:Add, CheckBox, x22 y425 vChkShowDetectBox g_0x8E17 Checked, % _0x9F41("แสดงกรอบ Detect Box", "Show Detect Box")
Gui, Main:Add, Text, x182 y425 w110, % _0x9F41("ความคลาดเคลื่อนภาพ:", "Image Tolerance:")
Gui, Main:Add, Edit, x294 y422 w44 h21 vEdtImageVar Number, %ImageVar%
Gui, Main:Add, Button, x346 y421 w114 h23 g_0x8E08, % _0x9F41("บันทึกการตั้งค่า", "Save Settings")
Gui, Main:Add, Button, x22 y452 w126 h24 g_0x8E28, Pick Position Zoom
Gui, Main:Add, Text, x154 y456 w148 vTxtZoomPos cBlue, % _0x9F41("Zoom: ยังไม่ได้เลือก", "Zoom: Not set")
Gui, Main:Add, Button, x308 y452 w152 h24 g_0x8E2D, % _0x9F41("เทสต์ Zoom (ซูมออก)", "Test Zoom Out")
Gui, Main:Add, Button, x22 y482 w126 h24 g_0x8E29, Pick Position Land
Gui, Main:Add, Text, x154 y486 w148 vTxtLandPos cBlue, % _0x9F41("Land: ยังไม่ได้เลือก", "Land: Not set")
Gui, Main:Add, Button, x308 y482 w152 h24 g_0x8E2C, % _0x9F41("เทสต์ Map Tree / Start", "Test Map Tree / Start")
} else {
yOff := 0
Gui, Main:Add, GroupBox, x10 y403 w460 h202, % _0x9F41("ระบบที่ 4: Stage Progress & Priority", "System 4: Stage Progress & Priority")
Gui, Main:Add, CheckBox, x22 y423 vChkEnableStageProgress Checked, % _0x9F41("เปิดใช้งานระบบเลือกด่านอัตโนมัติ (Stage Progress)", "Enable Auto Stage Selection (Stage Progress)")
Gui, Main:Add, Text, x22 y447 w88, % _0x9F41("เมื่อเจอทางเลือก:", "Choice Mode:")
Gui, Main:Add, DropDownList, x112 y444 w120 vDDLAskMode, % _0x9F41("Battle ตลอด||หนีตลอด", "Always Battle||Always Flee")
Gui, Main:Add, CheckBox, x248 y446 vChkShowDetectBox g_0x8E17 Checked, % _0x9F41("แสดงกรอบ Detect Box", "Show Detect Box")
Gui, Main:Add, CheckBox, x22 y470 w165 vChkNotLatestLand Right, Not lastest Land Stage?
Gui, Main:Add, CheckBox, x248 y470 w95 vChkMultiplayer g_0x8E1E, Multiplayer?
Gui, Main:Add, DropDownList, x348 y467 w110 vDDLMultiplayerRole Hidden, Leader||Member
Gui, Main:Add, CheckBox, x22 y494 vChkEnableTypePrio Checked, % _0x9F41("เปิด Priority ประเภทด่าน (เรียงความสำคัญ 1 -> 6):", "Enable Stage Type Priority (Order 1 -> 6):")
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
Gui, Main:Add, CheckBox, x114 y544 vChkEnableDangerPrio Checked, % _0x9F41("เปิด Priority หัวกะโหลก (Danger 0-5):", "Enable Danger Skull Priority (0-5):")
Gui, Main:Add, DropDownList, x348 y541 w110 vDDLDangerMode, Lowest||Highest
Gui, Main:Add, Text, x22 y578 w115, % _0x9F41("ค่าความคลาดเคลื่อนภาพ:", "Image Tolerance:")
Gui, Main:Add, Edit, x140 y575 w45 h21 vEdtImageVar Number, %ImageVar%
Gui, Main:Add, Button, x200 y574 w125 h24 g_0x8E08, % _0x9F41("บันทึกการตั้งค่า", "Save Settings")
Gui, Main:Add, Button, x335 y574 w125 h24 g_0x8E02, % _0x9F41("เทสต์สแกนด่าน+กะโหลก", "Test Stage + Skulls")
}
y4 := 610 + yOff
Gui, Main:Add, GroupBox, % "x10 y" . y4 . " w460 h80", % _0x9F41("ระบบแจ้งเตือน Discord Webhook (Cycle Alert)", "Discord Webhook Alert (Cycle Completed)")
Gui, Main:Add, CheckBox, % "x22 y" . (y4 + 20) . " vChkEnableWebhook Checked", % _0x9F41("แจ้งเตือน Discord เมื่อจบ Cycle", "Notify Discord on Cycle complete")
Gui, Main:Add, Button, % "x252 y" . (y4 + 17) . " w102 h23 g_0x8E14", % _0x9F41("คัดลอก HWID", "Copy HWID")
Gui, Main:Add, Button, % "x360 y" . (y4 + 17) . " w100 h23 g_0x8E0B", % _0x9F41("เทสต์ Webhook", "Test Webhook")
Gui, Main:Add, Text, % "x22 y" . (y4 + 48) . " w60", Webhook:
Gui, Main:Add, Edit, % "x82 y" . (y4 + 45) . " w378 h21 vEdtWebhookURL", %WebhookURL%
y5 := 696 + yOff
rjTitle := (_0x7C1F = "LostLand") ? _0x9F41("ระบบรีจอย Roblox อัตโนมัติ (Lost Land: Play -> 335,529 -> 659,622 -> 1485,801)", "Auto Rejoin Roblox (Lost Land Anti-Lag)") : _0x9F41("ระบบรีจอย Roblox อัตโนมัติ (Kill & เข้าแมพใหม่แก้แลค)", "Auto Rejoin Roblox (Kill & Re-enter Anti-Lag)")
rjTestBtn := (_0x7C1F = "LostLand") ? _0x9F41("เทสต์ Play / Start", "Test Play / Start") : _0x9F41("เทสต์ Play/Re-enter", "Test Play/Re-enter")
Gui, Main:Add, GroupBox, % "x10 y" . y5 . " w460 h88", %rjTitle%
Gui, Main:Add, CheckBox, % "x22 y" . (y5 + 20) . " w148 vChkAutoRejoin g_0x8E21 Checked", % _0x9F41("รีจอย Roblox ทุก:", "Auto Rejoin every:")
Gui, Main:Add, Edit, % "x172 y" . (y5 + 17) . " w40 h21 vEdtRejoinMin g_0x8E21 Number", 60
Gui, Main:Add, Text, % "x216 y" . (y5 + 20) . " w32", % _0x9F41("นาที", "min")
Gui, Main:Add, Button, % "x252 y" . (y5 + 16) . " w102 h23 g_0x8E22", % _0x9F41("รีจอยทันที", "Rejoin Now")
Gui, Main:Add, Button, % "x360 y" . (y5 + 16) . " w100 h23 g_0x8E23", %rjTestBtn%
Gui, Main:Add, Text, % "x22 y" . (y5 + 47) . " w64", % _0x9F41("แมพ/ลิงก์:", "Map/Link:")
Gui, Main:Add, Edit, % "x88 y" . (y5 + 44) . " w372 h21 vEdtRejoinTarget", 107948734900810
Gui, Main:Add, Text, % "x22 y" . (y5 + 70) . " w438 vTxtRejoinStatus cBlue", % _0x9F41("พร้อมใช้งาน (เริ่มนับเวลาเมื่อกด F1 เริ่มบอท)", "Ready (Timer starts when bot runs via F1)")
yF := 790 + yOff
Gui, Main:Add, Text, % "x22 y" . yF . " w300 cGray", % _0x9F41("HWID: " . CurrentHWID . " | [F1] เริ่ม [F2] หยุด [F3] รีเซ็ต", "HWID: " . CurrentHWID . " | [F1] Start [F2] Stop [F3] Reset")
Gui, Main:Font, s8 Bold, Segoe UI
Gui, Main:Add, Text, % "x315 y" . yF . " w155 Right vTxtCopyright cNavy", © Sukiii FL Macro.co
Gui, Main:Font, s9 Norm, Segoe UI
_0x9F10()
_0x9F1E()
guiH := 814 + yOff
Gui, Main:Show, w480 h%guiH%
Gui, Main:Submit, NoHide
if (_0x7C1F = "LandGrinding")
SetTimer, _0x8E05, 2000
SetTimer, _0x8E25, 5000
_0x9F4D()
return
F1::Gosub, _0x8E10
F2::Gosub, _0x8E11
F3::Gosub, _0x8E0C
F4::Reload
MainGuiClose:
ExitApp
_0x9F41(thText, enText) {
return (_0x7C19 = "EN") ? enText : thText
}
_0x9F3F(val) {
return (val != "หนีตลอด" && val != "Always Flee")
}
_0x9F40(val) {
return (val = "หนีตลอด" || val = "Always Flee")
}
_0x9F3E() {
_0x7C17 := "TH"
_0x7C20 := ""
Gui, LangSel:New, +AlwaysOnTop -MinimizeBox -MaximizeBox +LastFound +HwndLangHwnd, Sukiii FL Macro.co
Gui, LangSel:Font, s10 Bold, Segoe UI
Gui, LangSel:Add, Text, x15 y14 w290 Center, Sukiii FL Macro.co
Gui, LangSel:Font, s9 Norm, Segoe UI
Gui, LangSel:Add, Text, x15 y38 w290 Center, 1. เลือกภาษา / Select Language
Gui, LangSel:Add, Radio, x45 y60 w125 vRadLangTH g_0x8E1C Checked, ภาษาไทย (Thai)
Gui, LangSel:Add, Radio, x185 y60 w105 vRadLangEN g_0x8E1D, English
Gui, LangSel:Add, Text, x15 y88 w290 Center, 2. เลือกโหมด / Select Mode
Gui, LangSel:Add, Button, x20 y112 w135 h38 g_0x8E26 Default, Land Grinding
Gui, LangSel:Add, Button, x165 y112 w135 h38 g_0x8E27, Lost Land
Gui, LangSel:Show, w320 h166 Center
if (!LangHwnd)
LangHwnd := WinExist()
WinWaitClose, ahk_id %LangHwnd%
if (_0x7C20 = "")
ExitApp
_0x7C19 := (_0x7C17 = "EN") ? "EN" : "TH"
_0x7C1F := _0x7C20
}
_0x8E1C:
_0x7C17 := "TH"
return
_0x8E1D:
_0x7C17 := "EN"
return
_0x8E26:
_0x7C20 := "LandGrinding"
Gui, LangSel:Destroy
return
_0x8E27:
_0x7C20 := "LostLand"
Gui, LangSel:Destroy
return
LangSelGuiClose:
LangSelGuiEscape:
_0x7C20 := ""
Gui, LangSel:Destroy
return
_0x8E10:
_0x9F01()
Gui, Main:Submit, NoHide
_0x9F46(DDLSpeedMode)
if (_0x7C10)
return
if (_0x7C1F = "LostLand" && (ZoomPosX < 0 || ZoomPosY < 0 || LandPosX < 0 || LandPosY < 0)) {
t := _0x9F41("ยังไม่ได้เลือกตำแหน่ง", "Positions Not Set")
m := _0x9F41("กรุณากดปุ่ม Pick Position Zoom และ Pick Position Land แล้วกด Esc บันทึกพิกัดให้ครบก่อนเริ่มบอทครับ", "Please use Pick Position Zoom and Pick Position Land (press Esc to save) before starting.")
MsgBox, 48, %t%, %m%
return
}
_0x7C10 := true
_0x7C1C := false
inCombatHint := false
_0x7C1A := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
_0x7C26 := 0
_0x7C27 := 0
_0x7C28 := 0
GuiControl, Main:+cGreen, TxtBotStatus
GuiControl, Main:, TxtBotStatus, % _0x9F41("[ กำลังทำงาน / Running ]", "[ Running ]")
SetTimer, _0x8E12, %SpdLoopMs%
_0x9F4B()
return
_0x8E11:
_0x7C10 := false
_0x7C1C := true
_0x7C0C := false
inCombatHint := false
_0x7C1A := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
_0x7C26 := 0
_0x7C27 := 0
_0x7C28 := 0
_0x7C1D := 0
SetTimer, _0x8E12, Off
SetTimer, _0x8E24, Off
_0x9F2C()
GuiControl, Main:+cRed, TxtBotStatus
GuiControl, Main:, TxtBotStatus, % _0x9F41("[ หยุดทำงาน / Stopped ]", "[ Stopped ]")
_0x9F4D()
return
_0x8E0C:
CycleCount := 0
_0x7C04 := 1
_0x7C01 := 1
inCombatHint := false
_0x7C1A := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
_0x7C26 := 0
_0x7C27 := 0
_0x7C28 := 0
GuiControl, Main:, TxtCycleCount, %CycleCount% Cycle(s)
GuiControl, Main:, TxtCurrentAction, % _0x9F41("รีเซ็ตแล้ว (ลำดับ 1)", "Reset (Order #1)")
return
_0x8E1E:
Gui, Main:Submit, NoHide
MPAnimTargetShow := ChkMultiplayer ? 1 : 0
MPAnimStep := 0
if (MPAnimTargetShow) {
GuiControl, Main:MoveDraw, DDLMultiplayerRole, x348 y467 w6
GuiControl, Main:Show, DDLMultiplayerRole
}
SetTimer, _0x8E1F, 12
return
_0x8E20:
Gui, Main:Submit, NoHide
_0x9F46(DDLSpeedMode)
if (_0x7C10)
SetTimer, _0x8E12, %SpdLoopMs%
return
_0x9F46(modeName := "Fast") {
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
SpdLoopMs := 20, SpdClickStepMs := 15, SpdClickHoldMs := 18
SpdPreTurnMs := 60, SpdAtkMenuMs := 135, SpdSkillMenuMs := 150, SpdSkillChkMs := 145
SpdAfterHPMs := 100, SpdCenterGapMs := 80, SpdPostSkillRecheckMs := 110
SpdPostTurnMs := 160, SpdPostFocusMs := 230, SpdPostCardMs := 110
SpdPostUiMs := 75, SpdProcConfirmMs := 220, SpdContConfirmMs := 800, SpdPostReMs := 180
}
}
_0x8E1F:
MPAnimStep++
totalSteps := 10
if (MPAnimStep >= totalSteps) {
SetTimer, _0x8E1F, Off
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
_0x8E12:
if (!_0x7C10 || _0x7C1B)
return
if (_0x7C0C)
return
_0x7C0C := true
Gui, Main:Submit, NoHide
_0x7C06++
if (_0x7C1F = "LostLand") {
_0x9F55()
_0x7C0C := false
return
}
if (_0x9F11(false)) {
_0x7C0C := false
return
}
if (ChkMultiplayer && _0x9F44()) {
_0x7C0C := false
return
}
if (inCombatHint || Mod(_0x7C06, 3) = 0) {
if (_0x9F21()) {
inCombatHint := true
if (CombatStallStartTick = 0) {
CombatStallStage := 0
CombatStallStartTick := A_TickCount
}
GuiControl, Main:, TxtCurrentAction, % _0x9F41("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
_0x9F1F(264, 990)
Sleep, %SpdPostFocusMs%
_0x7C0C := false
return
}
}
if (CombatStallStartTick > 0 && (A_TickCount - CombatStallStartTick) >= 15000) {
if (_0x9F11(true)) {
_0x7C0C := false
return
}
if (CombatStallStage = 0 || CombatStallStage = 2) {
CombatStallStage := 1
CombatStallStartTick := A_TickCount
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ไม่เจอ Continue 15 วิ -> Action ถัดไป (หลอดล่างสุด)", "No Continue 15s -> Next Action (Bottom HP)")
_0x9F06(true)
_0x7C0C := false
return
} else if (CombatStallStage = 1) {
CombatStallStage := 2
CombatStallStartTick := A_TickCount
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ไม่เจอ Continue อีก 15 วิ -> กด Focus", "No Continue +15s -> Click Focus")
_0x9F1F(264, 990)
Sleep, %SpdPostFocusMs%
_0x7C0C := false
return
}
}
if (_0x9F17()) {
inCombatHint := true
useBottomOverride := (CombatStallStage >= 1)
_0x9F06(useBottomOverride)
if (CombatStallStartTick = 0) {
CombatStallStage := 0
CombatStallStartTick := A_TickCount
} else if (CombatStallStage = 2) {
CombatStallStage := 1
CombatStallStartTick := A_TickCount
}
_0x7C0C := false
return
}
if (inCombatHint && Mod(_0x7C06, 3) != 0) {
_0x7C0C := false
return
}
if (ChkEnableStageProgress) {
if (_0x9F0E()) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
Sleep, %SpdPostCardMs%
_0x7C0C := false
return
}
}
if (_0x9F3F(DDLAskMode)) {
if (_0x9F24(batX, batY, batW, batH)) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบปุ่ม Battle -> คลิก Battle", "Found Battle -> Click Battle")
_0x9F19(batX, batY, batW, batH)
Sleep, %SpdPostUiMs%
_0x7C0C := false
return
}
}
if (_0x9F0B()) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
if (_0x9F3F(DDLAskMode)) {
foundBattle := _0x9F24(batX, batY, batW, batH)
if (!foundBattle) {
Sleep, 25
foundBattle := _0x9F24(batX, batY, batW, batH)
}
if (foundBattle) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ 1ask + Battle -> คลิก Battle", "Found 1ask + Battle -> Click Battle")
_0x9F19(batX, batY, batW, batH)
Sleep, %SpdPostUiMs%
_0x7C0C := false
return
}
}
if (_0x9F25(skX, skY, skW, skH)) {
_0x9F48()
_0x7C0C := false
return
}
if (_0x9F40(DDLAskMode))
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ 1-3ask (หนีตลอด) -> คลิก 578,877", "Found 1-3ask (Flee) -> Click 578,877")
else
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ 1-3ask/Dialog -> คลิก 578,877", "Found 1-3ask/Dialog -> Click 578,877")
_0x9F1F(578, 877)
Sleep, %SpdPostUiMs%
_0x7C0C := false
return
}
if (_0x9F25(skX, skY, skW, skH)) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
_0x9F48()
_0x7C0C := false
return
}
_0x7C0C := false
return
_0x9F48() {
now := A_TickCount
if (SkipPressCount = 0) {
SkipPressCount := 1
LastSkipTick := now
} else if ((now - LastSkipTick) >= 1200) {
SkipPressCount++
LastSkipTick := now
}
if (SkipPressCount >= 2) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบปุ่ม Skip (รอบ 2) -> กด Spacebar + โฟกัส Re/To/Continue", "Found Skip (#2) -> Space + Focus Re/To/Continue")
_0x9F47()
Sleep, %SpdPostUiMs%
SkipPressCount := 0
LastSkipTick := 0
_0x9F42(5000)
} else {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบปุ่ม Skip (รอบ 1) -> กด Spacebar", "Found Skip (#1) -> Press Space")
_0x9F47()
Sleep, 220
}
}
_0x9F47() {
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
_0x9F42(durationMs := 5000) {
Gui, Main:Submit, NoHide
GuiControl, Main:, TxtCurrentAction, % _0x9F41("กด Skip -> โฟกัสหา Re/To/Continue (5 วิ)...", "Skip -> Focusing Re/To/Continue (5s)...")
startTick := A_TickCount
while (_0x7C10 && (A_TickCount - startTick) < durationMs) {
if (_0x9F11(true))
return true
if (ChkMultiplayer && _0x9F44())
return true
Sleep, %SpdLoopMs%
}
return false
}
_0x9F44() {
if (!ChkMultiplayer)
return false
role := (DDLMultiplayerRole = "Member") ? "Member" : "Leader"
if (role = "Leader") {
if (_0x9F45("SetOut", mpX, mpY)) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Multiplayer (Leader): พบ Set out -> คลิก", "Multiplayer (Leader): Found Set out -> Click")
_0x9F19(mpX, mpY, 72, 20)
Sleep, 220
return true
}
} else {
if (_0x9F45("Rea", mpX, mpY)) {
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Multiplayer (Member): พบ Ready -> คลิก", "Multiplayer (Member): Found Ready -> Click")
_0x9F19(mpX, mpY, 64, 20)
Sleep, 220
return true
}
}
return false
}
_0x9F45(baseName, ByRef outX, ByRef outY) {
static SetOutVariants := ["SetOut", "SetOut2", "SetOut3"]
static lastSetOutName := "SetOut"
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
fastPath := _0x7C12 . "\" . curName . "_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
if (ErrorLevel = 0) {
if (baseName = "SetOut")
lastSetOutName := curName
boxW := (baseName = "SetOut") ? 85 : 75
_0x9F2B(outX, outY, boxW, 24, "00FF00", 550, 1)
return true
}
continue
}
fullPath := _0x9F0A(curName . ".png")
if (fullPath != "") {
v1 := Max(ImageVar, 55)
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *%v1% %fullPath%
if (ErrorLevel = 0) {
if (baseName = "SetOut")
lastSetOutName := curName
boxW := (baseName = "SetOut") ? 104 : 81
_0x9F2B(outX, outY, boxW, 36, "00FF00", 550, 1)
return true
}
}
}
return false
}
_0x9F0B() {
ax1 := 433, ay1 := 674
ax2 := Min(A_ScreenWidth, 535), ay2 := Min(A_ScreenHeight, 955)
for _, askName in ["1ask", "2ask", "3ask"] {
badgePath := _0x7C12 . "\" . askName . "_badge.png"
if FileExist(badgePath) {
ImageSearch, fx, fy, ax1, ay1, ax2, ay2, *TransFF00FF *60 %badgePath%
if (ErrorLevel = 0) {
_0x9F2B(fx, fy, 22, 22, "FFFF00", 500, 2)
return true
}
continue
}
fullPath := _0x9F0A(askName . ".png")
if (fullPath != "") {
ImageSearch, fx, fy, ax1, ay1, ax2, ay2, *50 %fullPath%
if (ErrorLevel = 0) {
_0x9F2B(fx, fy, 33, 33, "FFFF00", 500, 2)
return true
}
}
}
return false
}
_0x9F24(ByRef outX, ByRef outY, ByRef outW := 60, ByRef outH := 12) {
_0x9F09(ox, oy)
sx1 := Max(0, 380 + ox), sy1 := Max(0, 520 + oy)
sx2 := Min(A_ScreenWidth, 1550 + ox), sy2 := Min(A_ScreenHeight, 975 + oy)
fastPath := _0x7C12 . "\Battle_fast.png"
textFastPath := _0x7C12 . "\Battle_text_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
if (ErrorLevel = 0) {
outW := 60
outH := 12
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
}
if FileExist(textFastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %textFastPath%
if (ErrorLevel = 0) {
outW := 40
outH := 11
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
}
return false
}
_0x9F25(ByRef outX, ByRef outY, ByRef outW := 30, ByRef outH := 18) {
static SkipVariants := ["Skip", "Skip2"]
static lastSkipName := "Skip"
sx1 := 1580, sy1 := 920
sx2 := Min(A_ScreenWidth, 1918), sy2 := Min(A_ScreenHeight, 1078)
orderList := (lastSkipName = "Skip2") ? ["Skip2", "Skip"] : SkipVariants
for _, skName in orderList {
fastPath := _0x7C12 . "\" . skName . "_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
if (ErrorLevel = 0) {
lastSkipName := skName
outW := (skName = "Skip2") ? 34 : 30
outH := 18
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
continue
}
fullPath := _0x9F0A(skName . ".png")
if (fullPath != "") {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *55 %fullPath%
if (ErrorLevel = 0) {
lastSkipName := skName
outW := 50
outH := 25
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
}
}
return false
}
_0x9F1A(shotFile := "") {
CycleCount++
_0x7C04 := 1
_0x7C01 := 1
GuiControl, Main:, TxtCycleCount, %CycleCount% Cycle(s)
if (_0x7C1F = "LostLand")
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land จบรอบ (+1 Cycle)", "Lost Land Clear (+1 Cycle)")
else
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ Re.jpg (+1 Cycle)", "Found Re (+1 Cycle)")
_0x9F02(CycleCount, false, shotFile)
}
_0x9F11(fullScan := false) {
if (!_0x7C0C)
Gui, Main:Submit, NoHide
if (_0x9F18("Re.jpg", reX, reY)) {
_0x7C1A := false
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
return true
}
if (ChkNotLatestLand && _0x9F18("To.png", toX, toY)) {
_0x7C1A := false
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
toWaitEnd := A_TickCount + SpdProcConfirmMs
while (A_TickCount < toWaitEnd) {
if (!_0x7C10)
return true
if (_0x9F18("Re.jpg", reX, reY)) {
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
return true
}
Sleep, 40
}
_0x9F4A(false)
if (!_0x7C10)
return true
_0x7C04 := 1
_0x7C01 := 1
Sleep, %SpdPostUiMs%
if (_0x9F18("Re.jpg", reX, reY)) {
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
}
return true
}
if (_0x9F15(contX, contY, fullScan)) {
_0x7C1A := false
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ Continue -> รอเทียบหา Re...", "Found Continue -> Checking for Re...")
contWaitEnd := A_TickCount + SpdContConfirmMs
while (A_TickCount < contWaitEnd) {
if (!_0x7C10)
return true
if (_0x9F18("Re.jpg", reX, reY)) {
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
return true
}
Sleep, 40
}
if (_0x9F18("Re.jpg", reX, reY)) {
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
return true
}
if (ChkNotLatestLand && _0x9F18("To.png", toX, toY)) {
_0x9F4A(true)
if (!_0x7C10)
return true
_0x7C04 := 1
_0x7C01 := 1
Sleep, %SpdPostUiMs%
return true
}
GuiControl, Main:, TxtCurrentAction, % _0x9F41("คลิก Continue", "Clicking Continue")
_0x9F19(contX, contY, 100, 22)
_0x7C04 := 1
_0x7C01 := 1
Sleep, %SpdPostUiMs%
if (_0x9F18("Re.jpg", reX, reY)) {
shotFile := _0x9F26()
_0x9F19(reX, reY, 96, 20)
_0x9F1A(shotFile)
Sleep, %SpdPostReMs%
} else if (ChkNotLatestLand && _0x9F18("To.png", toX, toY)) {
_0x9F4A(false)
if (!_0x7C10)
return true
_0x7C04 := 1
_0x7C01 := 1
Sleep, %SpdPostUiMs%
}
return true
}
return false
}
_0x9F4A(isPriority := false) {
if (ChkMultiplayer) {
if (DDLMultiplayerRole = "Member") {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ To (Member) -> รอ 1.5 วิก่อนคลิก...", "Found To (Member) -> Waiting 1.5s before click...")
waitEnd := A_TickCount + 1500
while (A_TickCount < waitEnd) {
if (!_0x7C10)
return
Sleep, 50
}
}
if (isPriority)
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ To (สำคัญกว่า Continue) -> คลิก 739,662 + 774,607", "Found To (Priority > Continue) -> Click 739,662 + 774,607")
else
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ To (MP) -> คลิก 739,662 + 774,607", "Found To (MP) -> Click 739,662 + 774,607")
_0x9F20(739, 662)
Sleep, %SpdPostUiMs%
_0x9F20(774, 607)
} else {
if (isPriority)
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ To (สำคัญกว่า Continue) -> คลิก 774, 607", "Found To (Priority > Continue) -> Click 774, 607")
else
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ To -> คลิก 774, 607", "Found To -> Click 774, 607")
_0x9F20(774, 607)
}
}
_0x9F15(ByRef outX, ByRef outY, fullScan := false) {
static PrimaryVariants := ["Continuemid.png", "Continuemid8.png", "Continuemid6.png", "Continuemid7.png", "Gohomeyellow.png"]
static LegacyVariants := ["Continuemid1.png", "Continuemid2.png", "Continuemid3.png", "Continuemid4.png", "Continuemid5.png"]
static lastContFile := ""
static contTick := 0
PixelSearch, gpx, gpy, 460, 360, 1520, 995, 0xB2863E, 32, Fast RGB
if (ErrorLevel != 0)
return false
if (lastContFile != "" && _0x9F18(lastContFile, outX, outY))
return true
for _, vFile in PrimaryVariants {
if (vFile = lastContFile)
continue
if (_0x9F18(vFile, outX, outY)) {
lastContFile := vFile
return true
}
}
contTick++
if (fullScan || Mod(contTick, 2) = 0) {
for _, vFile in LegacyVariants {
if (vFile = lastContFile)
continue
if (_0x9F18(vFile, outX, outY)) {
lastContFile := vFile
return true
}
}
}
return false
}
_0x9F17() {
PixelSearch, cpx, cpy, 640, 780, 1180, 900, 0x303356, 20, Fast RGB
if (ErrorLevel != 0)
return false
static TurnButtons := ["attack", "Free", "Skills", "Focus"]
static lastTurnBtn := "attack"
if (_0x9F12(lastTurnBtn, x, y))
return true
for _, btnName in TurnButtons {
if (btnName = lastTurnBtn)
continue
if (_0x9F12(btnName, x, y)) {
lastTurnBtn := btnName
return true
}
}
return false
}
_0x9F21() {
PixelSearch, cpx, cpy, 640, 780, 1180, 900, 0x303356, 20, Fast RGB
if (ErrorLevel != 0)
return false
if (_0x9F12("NotReadyYet", x, y))
return true
if (_0x9F12("NotEnoughEnergy", x, y))
return true
if (_0x9F12("NotEnoughEnergy2", x, y))
return true
return false
}
_0x9F12(baseName, ByRef outX, ByRef outY) {
sx1 := 580, sy1 := 775, sx2 := 1240, sy2 := 905
fastPath := _0x7C12 . "\" . baseName . "_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *60 %fastPath%
if (ErrorLevel = 0) {
_0x9F2B(outX, outY, 75, 22, "00E5FF", 500, 1)
return true
}
return false
}
fullPath := _0x9F0A(baseName . ".png")
if (fullPath != "") {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
if (ErrorLevel = 0) {
_0x9F2B(outX, outY, 85, 26, "00E5FF", 500, 1)
return true
}
}
return false
}
_0x9F06(overrideBottomHP := false) {
totalActions := _0x7C0B.Length()
if (totalActions = 0) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("[ยังไม่ได้ตั้ง Action Macro]", "[No Action Macro set]")
return
}
if (_0x7C04 > totalActions || _0x7C04 < 1) {
_0x7C04 := 1
_0x7C01 := 1
}
item := _0x7C0B[_0x7C04]
actType := item.Type
actSkill := item.SkillNum
actCount := item.Count
actHPPrio := overrideBottomHP ? "BottomHP" : item.HPPrio
statusText := "#" . item.Order . " " . actType
if (actType = "Skill")
statusText .= " " . actSkill
statusText .= " (" . _0x7C01 . "/" . actCount . ")"
if (overrideBottomHP)
statusText .= _0x9F41(" [หลอดล่างสุด]", " [Bottom HP]")
GuiControl, Main:, TxtCurrentAction, % _0x9F41("เตรียมกด -> " . statusText, "Ready -> " . statusText)
Sleep, %SpdPreTurnMs%
if (!_0x7C10 && A_ThisLabel = "_0x8E12")
return
GuiControl, Main:, TxtCurrentAction, %statusText%
if (actType = "Attack") {
_0x9F1F(278, 865)
Sleep, %SpdAtkMenuMs%
_0x9F03(actHPPrio)
Sleep, %SpdAfterHPMs%
_0x9F16()
} else if (actType = "Skill") {
_0x9F1F(356, 933)
Sleep, %SpdSkillMenuMs%
if (actSkill = 1)
_0x9F1F(330, 607)
else if (actSkill = 2)
_0x9F1F(327, 640)
else if (actSkill = 3)
_0x9F1F(324, 686)
else if (actSkill = 4)
_0x9F1F(318, 731)
Sleep, %SpdSkillChkMs%
if (_0x9F21()) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
_0x9F1F(264, 990)
} else {
_0x9F03(actHPPrio)
Sleep, %SpdAfterHPMs%
_0x9F16()
Sleep, %SpdPostSkillRecheckMs%
if (_0x9F21()) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("สกิลไม่พร้อม/Energy ไม่พอ -> กด Focus", "Skill CD/No Energy -> Focus")
_0x9F1F(264, 990)
}
}
} else if (actType = "Focus") {
_0x9F1F(264, 990)
}
_0x7C01++
if (_0x7C01 > actCount) {
_0x7C01 := 1
_0x7C04++
if (_0x7C04 > totalActions)
_0x7C04 := 1
}
Sleep, % (actType = "Focus") ? SpdPostFocusMs : SpdPostTurnMs
}
_0x9F07(maxWaitMs := 1400) {
Sleep, 550
startWait := A_TickCount
while ((A_TickCount - startWait) < maxWaitMs) {
if (!_0x7C10)
return
if (_0x9F18("Re.jpg", rx, ry) || (ChkNotLatestLand && _0x9F18("To.png", tx, ty)) || _0x9F15(cx, cy))
return
if (!_0x9F17()) {
Sleep, 200
return
}
Sleep, 120
}
}
_0x9F03(prioMode := "MostHP", showDebug := false) {
if (showDebug) {
_0x9F29()
} else {
_0x9F20(1784, 836)
Sleep, %SpdPostUiMs%
}
bars := _0x9F1C(_0x7C09)
if (bars.Length() = 0) {
bars := _0x9F1C(38)
}
if (bars.Length() = 0) {
if (showDebug) {
_0x9F28(bars, 0)
hpWarn := _0x9F41("ไม่พบหลอดเลือดสี #C5513F ในกรอบสีเหลือง Screen (1511, 870) - (1866, 1050)", "No HP bars (#C5513F) found inside yellow scan box Screen (1511, 870) - (1866, 1050)")
MsgBox, 48, HP Priority Test, %hpWarn%
_0x9F29()
}
return false
}
effectivePrio := _0x7C1A ? "BottomHP" : prioMode
chosenIdx := 1
if (effectivePrio = "BottomHP") {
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
_0x9F28(bars, chosenIdx, true)
if (_0x7C19 = "EN") {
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
_0x9F29()
return true
}
if (ChkShowDetectBox) {
_0x9F28(bars, chosenIdx, false)
SetTimer, _0x8E18, -750
}
_0x9F20(target.clickX, target.clickY)
return true
}
_0x9F1C(colorVariation := 22) {
bars := []
x1 := 1511, y1 := 870
x2 := 1866, y2 := 1050
curY := y1
while (curY <= y2) {
PixelSearch, foundX, foundY, x1, curY, x2, y2, 0xC5513F, %colorVariation%, Fast RGB
if (ErrorLevel != 0)
break
rightX := foundX
PixelSearch, rx, ry, x2, foundY, foundX, foundY + 3, 0xC5513F, %colorVariation%, Fast RGB
if (ErrorLevel = 0 && rx > foundX)
rightX := rx
barWidth := rightX - foundX + 1
clickX := foundX + 35
if (clickX > rightX)
clickX := foundX + (barWidth // 2)
clickY := foundY + 7
bars.Push({leftX: foundX, rightX: rightX, y: foundY, width: barWidth, clickX: clickX, clickY: clickY})
curY := foundY + 24
}
return bars
}
_0x9F28(bars, chosenIdx := 0, forceShow := false) {
Gui, Main:Submit, NoHide
if (!forceShow && !ChkShowDetectBox)
return
_0x9F27(1, 1508, 867, 361, 186, "FFFF00", 2)
for idx, b in bars {
if (idx > 10)
break
ovlNum := idx + 1
bx := b.leftX - 3
by := b.y - 4
bw := Max(14, b.width + 6)
bh := 20
if (idx = chosenIdx) {
_0x9F27(ovlNum, bx, by, bw, bh, "00FF00", 3)
_0x9F27(12, b.clickX - 4, b.clickY - 4, 8, 8, "FF0055", 2)
} else {
_0x9F27(ovlNum, bx, by, bw, bh, "00E5FF", 2)
}
}
}
_0x9F2A(cards, bestIdx := 0, forceShow := false) {
Gui, Main:Submit, NoHide
if (!forceShow && !ChkShowDetectBox)
return
_0x9F29()
ovlCursor := 1
for idx, c in cards {
if (ovlCursor > 10)
break
if (idx = bestIdx) {
_0x9F27(ovlCursor, c.x - 4, c.y - 4, 175, 42, "00FF00", 3)
ovlCursor++
_0x9F27(12, c.clickX - 5, c.clickY - 5, 10, 10, "FF0055", 2)
} else {
_0x9F27(ovlCursor, c.x - 4, c.y - 4, 175, 42, "00E5FF", 2)
ovlCursor++
}
if (ovlCursor <= 11) {
_0x9F27(ovlCursor, c.x + 172, c.y + 172, 191, 47, "FFFF00", 2)
ovlCursor++
}
}
}
_0x9F2B(x, y, w := 80, h := 28, colorHex := "00FF00", durationMs := 550, slot := 1) {
static lastX1 := -999, lastY1 := -999, lastT1 := 0
static lastX2 := -999, lastY2 := -999, lastT2 := 0
if (!ChkShowDetectBox)
return
now := A_TickCount
if (slot = 2) {
if (Abs(x - lastX2) < 6 && Abs(y - lastY2) < 6 && (now - lastT2) < 380) {
SetTimer, _0x8E1A, -%durationMs%
return
}
lastX2 := x, lastY2 := y, lastT2 := now
} else {
if (Abs(x - lastX1) < 6 && Abs(y - lastY1) < 6 && (now - lastT1) < 380) {
SetTimer, _0x8E19, -%durationMs%
return
}
lastX1 := x, lastY1 := y, lastT1 := now
}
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
SetTimer, _0x8E1A, -%durationMs%
else
SetTimer, _0x8E19, -%durationMs%
}
_0x8E18:
_0x9F29()
return
_0x8E19:
Gui, DetOvl1:Destroy
return
_0x8E1A:
Gui, DetOvl2:Destroy
return
_0x8E17:
Gui, Main:Submit, NoHide
if (!ChkShowDetectBox)
_0x9F2C()
return
_0x9F2C() {
_0x9F29()
Gui, DetOvl1:Destroy
Gui, DetOvl2:Destroy
}
_0x9F27(ovlIdx, x, y, w, h, colorHex := "00FF00", t := 2) {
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
_0x9F29() {
Loop, 12 {
Gui, HPOvl%A_Index%:Destroy
}
}
_0x8E13:
Gui, Main:Submit, NoHide
_0x9F03(DDLHPPrio, true)
return
_0x8E0E:
Gui, Main:Submit, NoHide
ImageVar := EdtImageVar + 0
foundAttack := _0x9F12("attack", ax, ay)
foundFree   := _0x9F12("Free", frx, fry)
foundSkills := _0x9F12("Skills", sx, sy)
foundFocus  := _0x9F12("Focus", fx, fy)
foundRe     := _0x9F18("Re.png", rx, ry)
foundTo     := _0x9F18("To.png", tx, ty)
foundCont   := _0x9F15(cx, cy, true)
mpRoleTest  := (DDLMultiplayerRole = "Member") ? "Member" : "Leader"
mpTplTest   := (mpRoleTest = "Leader") ? "SetOut" : "Rea"
foundMP     := _0x9F45(mpTplTest, mpx, mpy)
bars := _0x9F1C(_0x7C09)
if (bars.Length() = 0)
bars := _0x9F1C(38)
if (_0x7C19 = "EN") {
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
if (_0x7C0B.Length() = 0) {
msg .= _0x9F41("ยังไม่มีรายการใน Action Macro กรุณา Add รายการก่อนครับ", "No actions in Action Macro yet. Please add an action first.")
MsgBox, 48, Test Combat Macro, %msg%
return
}
if (_0x7C04 > _0x7C0B.Length() || _0x7C04 < 1) {
_0x7C04 := 1
_0x7C01 := 1
}
nextItem := _0x7C0B[_0x7C04]
if (_0x7C19 = "EN") {
msg .= "Next Action: Order #" . nextItem.Order . " -> " . nextItem.Type
if (nextItem.Type = "Skill")
msg .= " (Skill " . nextItem.SkillNum . ")"
msg .= " [Step " . _0x7C01 . "/" . nextItem.Count . "] (HP: " . nextItem.HPPrio . ")`n`n"
msg .= "Do you want to test executing this Action once now?"
} else {
msg .= "Action คิวถัดไป: ลำดับ #" . nextItem.Order . " -> " . nextItem.Type
if (nextItem.Type = "Skill")
msg .= " (Skill " . nextItem.SkillNum . ")"
msg .= " [รอบที่ " . _0x7C01 . "/" . nextItem.Count . "] (HP: " . nextItem.HPPrio . ")`n`n"
msg .= "ต้องการสั่งทดลองกด Action คิวนี้เลย 1 ครั้งหรือไม่?"
}
MsgBox, 36, Test Combat Macro, %msg%
IfMsgBox, Yes
{
_0x9F06()
}
return
_0x8E05:
if (_0x7C0C || _0x7C1B)
return
_0x9F13()
return
_0x9F13() {
static _0x7C0E := ["at1.png", "at2.png", "at3.png", "at4.png", "at5.png", "at6.png", "at7.png", "at8.png", "at9.png", "BOSS.png"]
static _0x7C0F := ["Stage 1", "Stage 2", "Stage 3", "Stage 4", "Camp 5 (at5)", "Stage 6", "Stage 7", "Stage 8", "Stage 9", "BOSS (10)"]
static rrCursor := 1
if (_0x7C03 >= 1 && _0x7C03 <= 10) {
if (_0x9F0C(_0x7C0E[_0x7C03])) {
return
}
nextNum := (_0x7C03 < 10) ? (_0x7C03 + 1) : 1
if (_0x9F0C(_0x7C0E[nextNum])) {
_0x7C03 := nextNum
_0x7C02 := _0x7C0F[nextNum]
GuiControl, Main:, TxtCurrentStage, %_0x7C02%
return
}
}
Loop, 2 {
idx := rrCursor
rrCursor := (rrCursor < 10) ? (rrCursor + 1) : 1
if (_0x9F0C(_0x7C0E[idx])) {
if (_0x7C03 != idx) {
_0x7C03 := idx
_0x7C02 := _0x7C0F[idx]
GuiControl, Main:, TxtCurrentStage, %_0x7C02%
}
return
}
}
}
_0x9F0C(fileName) {
SplitPath, fileName, , , , nameNoExt
fastPath := _0x7C12 . "\" . nameNoExt . "_fast.png"
if FileExist(fastPath) {
ImageSearch, fx, fy, 400, 0, 1520, 230, *50 %fastPath%
if (ErrorLevel = 0) {
if (_0x7C10)
_0x9F2B(fx, fy, 75, 24, "00E5FF", 450, 2)
return true
}
return false
}
fullPath := _0x9F0A(fileName)
if (fullPath = "")
return false
ImageSearch, fx, fy, 400, 0, 1520, 230, *50 %fullPath%
if (ErrorLevel = 0) {
if (_0x7C10)
_0x9F2B(fx, fy, 75, 24, "00E5FF", 450, 2)
return true
}
return false
}
_0x9F0E(showDebug := false) {
if (showDebug || !_0x7C0C)
Gui, Main:Submit, NoHide
if (showDebug)
_0x9F29()
cards := _0x9F1B(showDebug)
if (cards.Length() = 0) {
if (showDebug) {
foundAsk := _0x9F0B()
foundBat := _0x9F24(bx, by, bw, bh)
foundSkp := _0x9F25(skx, sky, skw, skh)
if (_0x7C19 = "EN") {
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
_0x9F2C()
}
return false
}
bestIdx := 1
bestCard := cards[1]
for idx, c in cards {
if (idx = 1)
continue
if (_0x9F1D(c, bestCard)) {
bestCard := c
bestIdx := idx
}
}
if (showDebug) {
_0x9F2A(cards, bestIdx, true)
if (_0x7C19 = "EN") {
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
_0x9F29()
return true
}
if (ChkShowDetectBox) {
_0x9F2A(cards, bestIdx, false)
SetTimer, _0x8E18, -750
}
if (!bestCard.forceBottomHP)
bestCard.forceBottomHP := _0x9F43(bestCard.x, bestCard.y)
if (bestCard.forceBottomHP) {
_0x7C1A := true
statusMsg := _0x9F41("เลือกด่าน: " . bestCard.type . " (" . bestCard.danger . " กะโหลก) [ตีหลอดล่างสุด]", "Pick Stage: " . bestCard.type . " (" . bestCard.danger . " Skull) [Bottom HP]")
} else {
_0x7C1A := false
statusMsg := _0x9F41("เลือกด่าน: " . bestCard.type . " (" . bestCard.danger . " กะโหลก)", "Pick Stage: " . bestCard.type . " (" . bestCard.danger . " Skull)")
}
GuiControl, Main:, TxtCurrentAction, %statusMsg%
_0x9F20(bestCard.clickX, bestCard.clickY)
return true
}
_0x9F1D(cardA, cardB) {
if (cardA.type = "Secret" && cardB.type != "Secret")
return true
if (cardB.type = "Secret" && cardA.type != "Secret")
return false
if (ChkEnableTypePrio) {
if (cardA.typeRank != cardB.typeRank)
return (cardA.typeRank < cardB.typeRank)
}
if (ChkEnableDangerPrio) {
if (cardA.danger != cardB.danger) {
if (DDLDangerMode = "Lowest")
return (cardA.danger < cardB.danger)
else
return (cardA.danger > cardB.danger)
}
}
if (cardA.typeRank != cardB.typeRank)
return (cardA.typeRank < cardB.typeRank)
return (cardA.danger < cardB.danger)
}
_0x9F1B(checkAllBtmArt := false) {
prioOrder := [DDLType1, DDLType2, DDLType3, DDLType4, DDLType5, DDLType6]
cards := []
if (!_0x9F49(380, 575, 1355, 770, 16))
return cards
cardVar := Max(ImageVar, 65)
static CardStartX := {Elite: 50, Event: 38, Fight: 48, Route: 36, Secret: 41, Shop: 51}
static CardStartY := {Elite: 9,  Event: 11, Fight: 9,  Route: 11, Secret: 11, Shop: 9}
for _, sType in _0x7C0D {
cardTplPath := _0x7C12 . "\" . sType . "_card.png"
hasCardTpl := FileExist(cardTplPath)
fullPath := hasCardTpl ? "" : _0x9F0A(sType . ".png")
if (!hasCardTpl && fullPath = "")
continue
typeRank := _0x9F0D(sType, prioOrder)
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
whiteSkulls := 0
graySkulls := 0
skulls := _0x9F08(fx, fy, whiteSkulls, graySkulls)
if (!_0x9F37(fx, fy, whiteSkulls, graySkulls)) {
scanX := fx + offX + 45
continue
}
isDuplicateCard := false
for _, existing in cards {
if (Abs(existing.x - fx) < 120) {
isDuplicateCard := true
break
}
}
if (!isDuplicateCard) {
hasBtmArt := checkAllBtmArt ? _0x9F43(fx, fy) : false
cards.Push({type: sType, typeRank: typeRank, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: fx, y: fy, clickX: fx + 150, clickY: fy + 20, forceBottomHP: hasBtmArt})
}
scanX := fx + 200
}
}
static SecretSlots := [380, 790, 1200]
for _, slotX in SecretSlots {
PixelSearch, sgx, sgy, slotX + 25, 465, slotX + 140, 605, 0xF6D57A, 22, Fast RGB
if (ErrorLevel = 0) {
PixelSearch, sbx, sby, slotX + 10, 465, slotX + 160, 610, 0x1D1A0F, 15, Fast RGB
if (ErrorLevel = 0) {
secY := sgy - 10
whiteSkulls := 0
graySkulls := 0
skulls := _0x9F08(slotX, secY, whiteSkulls, graySkulls)
if (!_0x9F37(slotX, secY, whiteSkulls, graySkulls))
continue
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
hasBtmArt := checkAllBtmArt ? _0x9F43(slotX, secY) : false
cards.Push({type: "Secret", typeRank: 0, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: secY, clickX: slotX + 150, clickY: secY + 20, forceBottomHP: hasBtmArt})
}
}
}
}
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
skulls := _0x9F08(slotX, fbY, whiteSkulls, graySkulls)
if (!_0x9F37(slotX, fbY, whiteSkulls, graySkulls))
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
hasBtmArt := checkAllBtmArt ? _0x9F43(slotX, fbY) : false
cards.Push({type: fbType, typeRank: 50, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: fbY, clickX: slotX + 150, clickY: fbY + 20, forceBottomHP: hasBtmArt})
}
if (cards.Length() = 0) {
for _, slotX in Fallback2Slots {
whiteSkulls := 0, graySkulls := 0
skulls := _0x9F08(slotX, fbY, whiteSkulls, graySkulls)
if (!_0x9F37(slotX, fbY, whiteSkulls, graySkulls))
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
hasBtmArt := checkAllBtmArt ? _0x9F43(slotX, fbY) : false
cards.Push({type: fbType, typeRank: 50, danger: skulls, whiteSkulls: whiteSkulls, graySkulls: graySkulls, x: slotX, y: fbY, clickX: slotX + 150, clickY: fbY + 20, forceBottomHP: hasBtmArt})
}
}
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
_0x9F43(cardX, cardY) {
tx1 := Max(0, cardX - 10)
ty1 := Max(0, cardY - 225)
tx2 := Min(A_ScreenWidth, cardX + 365)
ty2 := Max(0, cardY - 8)
for _, tplName in ["BottomCard_fast.png", "BottomCard2_fast.png"] {
tplPath := _0x7C12 . "\" . tplName
if FileExist(tplPath) {
ImageSearch, bx, by, tx1, ty1, tx2, ty2, *TransFF00FF *55 %tplPath%
if (ErrorLevel = 0) {
_0x9F2B(bx, by, 44, 40, "FF8800", 750, 2)
return true
}
}
}
return false
}
_0x9F0D(typeName, prioArray) {
if (typeName = "Secret")
return 0
for idx, val in prioArray {
if (val = typeName)
return idx
}
return 99
}
_0x9F49(x1, y1, x2, y2, tol := 14) {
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
_0x9F37(labelX, labelY, whiteSkulls, graySkulls) {
inValidSlot := ((labelX >= 355 && labelX <= 425) || (labelX >= 560 && labelX <= 630) || (labelX >= 765 && labelX <= 835) || (labelX >= 970 && labelX <= 1040) || (labelX >= 1175 && labelX <= 1245))
if (!inValidSlot)
return false
if ((whiteSkulls + graySkulls) < 2)
return false
if (!_0x9F49(labelX + 100, labelY + 4, labelX + 150, labelY + 24, 14))
return false
if (!_0x9F49(labelX + 25, labelY + 120, labelX + 110, labelY + 155, 14))
return false
if (!_0x9F49(labelX + 85, labelY + 185, labelX + 145, labelY + 235, 14))
return false
PixelSearch, gbx, gby, labelX + 175, labelY + 175, labelX + 360, labelY + 212, 0xB2863E, 26, Fast RGB
if (ErrorLevel = 0)
return false
return true
}
_0x9F08(labelX, labelY, ByRef outWhite := 0, ByRef outGray := 0) {
searchX1 := Max(0, labelX + 185)
searchX2 := Min(A_ScreenWidth, labelX + 350)
searchY1 := Min(A_ScreenHeight, labelY + 175)
searchY2 := Min(A_ScreenHeight, labelY + 216)
whiteCount := 0
grayCount := 0
lastWhiteX := -999
lastGrayX := -999
stripX := searchX1
while (stripX <= searchX2) {
stripEnd := Min(searchX2, stripX + 20)
PixelSearch, sx, sy, stripX, searchY1, stripEnd, searchY2, 0xE9DFC3, 18, Fast RGB
if (ErrorLevel = 0) {
if ((sx - lastWhiteX) >= 22 && whiteCount < 5) {
whiteCount++
lastWhiteX := sx
}
} else {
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
if (grayCount >= 5 || whiteCount = 0)
return 0
return whiteCount
}
_0x8E02:
_0x9F0E(true)
return
_0x8E01:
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
_0x8E03:
if (A_GuiEvent = "Normal") {
row := LV_GetNext(0)
if (row > 0 && row <= _0x7C0B.Length()) {
item := _0x7C0B[row]
GuiControl, Main:ChooseString, DDLActionType, % item.Type
Gosub, _0x8E01
GuiControl, Main:ChooseString, DDLSkillNum, % item.SkillNum
GuiControl, Main:, EdtActionCount, % item.Count
GuiControl, Main:ChooseString, DDLHPPrio, % item.HPPrio
GuiControl, Main:, EdtActionOrder, % item.Order
}
}
return
_0x8E0F:
Gui, Main:Submit, NoHide
targetOrder := EdtActionOrder + 0
if (targetOrder < 1)
targetOrder := 1
actCount := EdtActionCount + 0
if (actCount < 1)
actCount := 1
skillVal := (DDLActionType = "Skill") ? (DDLSkillNum + 0) : "-"
hpVal := (DDLActionType = "Focus") ? "-" : DDLHPPrio
_0x9F04(targetOrder)
newItem := {Order: targetOrder, Type: DDLActionType, SkillNum: skillVal, Count: actCount, HPPrio: hpVal}
_0x7C0B.Push(newItem)
_0x9F05()
nextOrder := _0x7C0B.Length() + 1
GuiControl, Main:, EdtActionOrder, %nextOrder%
return
_0x8E0D:
Gui, Main:Submit, NoHide
row := LV_GetNext(0)
if (row = 0 || row > _0x7C0B.Length()) {
t := _0x9F41("แจ้งเตือน", "Warning")
m := _0x9F41("กรุณาคลิกเลือกรายการในตารางที่ต้องการแก้ไขก่อนครับ", "Please select an action in the list to edit first.")
MsgBox, 48, %t%, %m%
return
}
t := _0x9F41("ยืนยันการแก้ไข", "Confirm Edit")
m := _0x9F41("คุณแน่ใจหรือไม่ว่าต้องการแก้ไข Action ลำดับที่เลือก?", "Are you sure you want to edit the selected Action?")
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
_0x7C0B.RemoveAt(row)
_0x9F04(targetOrder)
editedItem := {Order: targetOrder, Type: DDLActionType, SkillNum: skillVal, Count: actCount, HPPrio: hpVal}
_0x7C0B.Push(editedItem)
_0x9F05()
return
_0x8E06:
row := LV_GetNext(0)
if (row = 0 || row > _0x7C0B.Length()) {
t := _0x9F41("แจ้งเตือน", "Warning")
m := _0x9F41("กรุณาคลิกเลือกรายการในตารางที่ต้องการลบก่อนครับ", "Please select an action in the list to delete first.")
MsgBox, 48, %t%, %m%
return
}
delOrder := _0x7C0B[row].Order
t := _0x9F41("ยืนยันการลบ", "Confirm Delete")
m := _0x9F41("คุณแน่ใจหรือไม่ว่าต้องการลบ Action ลำดับที่ " . delOrder . " ?", "Are you sure you want to delete Action #" . delOrder . "?")
MsgBox, 36, %t%, %m%
IfMsgBox, No
return
_0x7C0B.RemoveAt(row)
_0x9F05()
return
_0x8E07:
if (_0x7C0B.Length() = 0)
return
t := _0x9F41("ยืนยันการล้างข้อมูล", "Confirm Clear All")
m := _0x9F41("คุณแน่ใจหรือไม่ว่าต้องการลบ Action ทั้งหมดในรายการ?", "Are you sure you want to clear all actions from the list?")
MsgBox, 36, %t%, %m%
IfMsgBox, No
return
_0x7C0B := []
_0x9F05()
GuiControl, Main:, EdtActionOrder, 1
return
_0x9F04(insertOrder) {
_0x9F0F()
needShiftOrder := insertOrder
for _, item in _0x7C0B {
if (item.Order = needShiftOrder) {
item.Order += 1
needShiftOrder := item.Order
}
}
}
_0x9F0F() {
n := _0x7C0B.Length()
if (n > 1) {
Loop, % n - 1 {
i := A_Index
Loop, % n - i {
j := A_Index
if (_0x7C0B[j].Order > _0x7C0B[j + 1].Order) {
temp := _0x7C0B[j]
_0x7C0B[j] := _0x7C0B[j + 1]
_0x7C0B[j + 1] := temp
}
}
}
}
}
_0x9F05() {
_0x9F0F()
Gui, Main:Default
LV_Delete()
for _, item in _0x7C0B {
LV_Add("", item.Order, item.Type, item.SkillNum, item.Count, item.HPPrio)
}
}
_0x9F10(selectName := "Default") {
listStr := ""
Loop, Files, %_0x7C0A%\*.ini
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
_0x8E09:
Gui, Main:Submit, NoHide
profName := Trim(CBProfileName)
if (profName = "") {
t := _0x9F41("แจ้งเตือน", "Warning")
m := _0x9F41("กรุณาตั้งชื่อโปรไฟล์ก่อนกด Save ครับ", "Please enter a profile name before saving.")
MsgBox, 48, %t%, %m%
return
}
profFile := _0x7C0A . "\" . profName . ".ini"
if FileExist(profFile)
FileDelete, %profFile%
count := _0x7C0B.Length()
IniWrite, %count%, %profFile%, ActionMacro, Count
for idx, item in _0x7C0B {
sec := "Action_" . idx
IniWrite, % item.Order, %profFile%, %sec%, Order
IniWrite, % item.Type, %profFile%, %sec%, Type
IniWrite, % item.SkillNum, %profFile%, %sec%, SkillNum
IniWrite, % item.Count, %profFile%, %sec%, Count
IniWrite, % item.HPPrio, %profFile%, %sec%, HPPrio
}
IniWrite, %profName%, %_0x7C08%, General, LastProfile
_0x9F10(profName)
t := _0x9F41("บันทึกโปรไฟล์สำเร็จ", "Profile Saved")
m := _0x9F41("บันทึกโปรไฟล์ """ . profName . """ เรียบร้อยแล้ว!`n(" . profFile . ")", "Profile """ . profName . """ saved successfully!`n(" . profFile . ")")
MsgBox, 64, %t%, %m%
return
_0x8E0A:
Gui, Main:Submit, NoHide
profName := Trim(CBProfileName)
_0x9F14(profName, true)
return
_0x9F14(profName, showMsg := false) {
if (profName = "")
return
profFile := _0x7C0A . "\" . profName . ".ini"
if !FileExist(profFile) {
if (showMsg) {
t := _0x9F41("ไม่พบไฟล์", "File Not Found")
m := _0x9F41("ไม่พบไฟล์โปรไฟล์ """ . profName . ".ini"" ในโฟลเดอร์ Profiles", "Profile file """ . profName . ".ini"" was not found in the Profiles folder.")
MsgBox, 48, %t%, %m%
}
return
}
_0x7C0B := []
IniRead, count, %profFile%, ActionMacro, Count, 0
Loop, %count% {
sec := "Action_" . A_Index
IniRead, ord, %profFile%, %sec%, Order, %A_Index%
IniRead, typ, %profFile%, %sec%, Type, Attack
IniRead, skl, %profFile%, %sec%, SkillNum, -
IniRead, cnt, %profFile%, %sec%, Count, 1
IniRead, hpp, %profFile%, %sec%, HPPrio, MostHP
_0x7C0B.Push({Order: ord + 0, Type: typ, SkillNum: skl, Count: cnt + 0, HPPrio: hpp})
}
_0x9F05()
nextOrd := _0x7C0B.Length() + 1
GuiControl, Main:, EdtActionOrder, %nextOrd%
if (showMsg) {
t := _0x9F41("โหลดโปรไฟล์สำเร็จ", "Profile Loaded")
m := _0x9F41("โหลดโปรไฟล์ """ . profName . """ (" . count . " รายการ) เรียบร้อยแล้ว!", "Loaded profile """ . profName . """ (" . count . " action(s)) successfully!")
MsgBox, 64, %t%, %m%
}
}
_0x8E04:
Gui, Main:Submit, NoHide
profName := Trim(CBProfileName)
profFile := _0x7C0A . "\" . profName . ".ini"
if !FileExist(profFile) {
t := _0x9F41("แจ้งเตือน", "Warning")
m := _0x9F41("ไม่พบไฟล์โปรไฟล์ """ . profName . """", "Profile """ . profName . """ not found.")
MsgBox, 48, %t%, %m%
return
}
t := _0x9F41("ยืนยันการลบโปรไฟล์", "Confirm Delete Profile")
m := _0x9F41("คุณแน่ใจหรือไม่ว่าต้องการลบไฟล์โปรไฟล์ """ . profName . ".ini"" ?", "Are you sure you want to delete profile """ . profName . ".ini""?")
MsgBox, 36, %t%, %m%
IfMsgBox, No
return
FileDelete, %profFile%
_0x9F10("Default")
return
_0x8E08:
Gui, Main:Submit, NoHide
ImageVar := EdtImageVar + 0
WebhookURL := Trim(EdtWebhookURL)
IniWrite, %ChkShowDetectBox%, %_0x7C08%, StageProgress, ShowDetectBox
IniWrite, %DDLSpeedMode%, %_0x7C08%, General, SpeedMode
IniWrite, %ImageVar%, %_0x7C08%, StageProgress, ImageVar
if (_0x7C1F = "LostLand") {
IniWrite, %ZoomPosX%, %_0x7C08%, LostLand, ZoomPosX
IniWrite, %ZoomPosY%, %_0x7C08%, LostLand, ZoomPosY
IniWrite, %LandPosX%, %_0x7C08%, LostLand, LandPosX
IniWrite, %LandPosY%, %_0x7C08%, LostLand, LandPosY
} else {
saveAskMode := _0x9F40(DDLAskMode) ? "หนีตลอด" : "Battle ตลอด"
IniWrite, %ChkEnableStageProgress%, %_0x7C08%, StageProgress, EnableStageProgress
IniWrite, %saveAskMode%, %_0x7C08%, StageProgress, AskMode
IniWrite, %ChkNotLatestLand%, %_0x7C08%, StageProgress, NotLatestLandStage
IniWrite, %ChkMultiplayer%, %_0x7C08%, StageProgress, Multiplayer
IniWrite, %DDLMultiplayerRole%, %_0x7C08%, StageProgress, MultiplayerRole
IniWrite, %ChkEnableTypePrio%, %_0x7C08%, StageProgress, EnableTypePrio
IniWrite, %DDLType1%, %_0x7C08%, StageProgress, Type1
IniWrite, %DDLType2%, %_0x7C08%, StageProgress, Type2
IniWrite, %DDLType3%, %_0x7C08%, StageProgress, Type3
IniWrite, %DDLType4%, %_0x7C08%, StageProgress, Type4
IniWrite, %DDLType5%, %_0x7C08%, StageProgress, Type5
IniWrite, %DDLType6%, %_0x7C08%, StageProgress, Type6
IniWrite, %ChkEnableDangerPrio%, %_0x7C08%, StageProgress, EnableDangerPrio
IniWrite, %DDLDangerMode%, %_0x7C08%, StageProgress, DangerMode
}
IniWrite, %ChkEnableWebhook%, %_0x7C08%, Discord, EnableWebhook
IniWrite, %WebhookURL%, %_0x7C08%, Discord, WebhookURL
rjMinSave := EdtRejoinMin + 0
if (rjMinSave < 1)
rjMinSave := 60
else if (rjMinSave > 720)
rjMinSave := 720
rjTargetSave := Trim(EdtRejoinTarget)
if (rjTargetSave = "")
rjTargetSave := "107948734900810"
IniWrite, %ChkAutoRejoin%, %_0x7C08%, AutoRejoin, Enabled
IniWrite, %rjMinSave%, %_0x7C08%, AutoRejoin, IntervalMin
IniWrite, %rjTargetSave%, %_0x7C08%, AutoRejoin, Target
_0x9F4B()
t := _0x9F41("บันทึกสำเร็จ", "Settings Saved")
m := _0x9F41("บันทึกการตั้งค่าทั้งหมดเรียบร้อยแล้ว!", "All settings have been saved successfully!")
MsgBox, 64, %t%, %m%
return
_0x9F1E() {
if FileExist(_0x7C08) {
IniRead, sdb, %_0x7C08%, StageProgress, ShowDetectBox, 1
IniRead, iv, %_0x7C08%, StageProgress, ImageVar, 40
IniRead, lastProf, %_0x7C08%, General, LastProfile, Default
IniRead, spdMode, %_0x7C08%, General, SpeedMode, Fast
IniRead, ew, %_0x7C08%, Discord, EnableWebhook, 1
IniRead, wurl, %_0x7C08%, Discord, WebhookURL, %A_Space%
IniRead, rjEn, %_0x7C08%, AutoRejoin, Enabled, 1
IniRead, rjMin, %_0x7C08%, AutoRejoin, IntervalMin, 60
IniRead, rjTarget, %_0x7C08%, AutoRejoin, Target, 107948734900810
if (wurl = "ERROR")
wurl := ""
WebhookURL := Trim(wurl)
ImageVar := iv + 0
GuiControl, Main:, ChkShowDetectBox, %sdb%
GuiControl, Main:, EdtImageVar, %ImageVar%
GuiControl, Main:, ChkEnableWebhook, %ew%
GuiControl, Main:, EdtWebhookURL, %WebhookURL%
if (_0x7C1F = "LostLand") {
IniRead, zpx, %_0x7C08%, LostLand, ZoomPosX, -1
IniRead, zpy, %_0x7C08%, LostLand, ZoomPosY, -1
IniRead, lpx, %_0x7C08%, LostLand, LandPosX, -1
IniRead, lpy, %_0x7C08%, LostLand, LandPosY, -1
ZoomPosX := zpx + 0, ZoomPosY := zpy + 0
LandPosX := lpx + 0, LandPosY := lpy + 0
_0x9F53()
} else {
IniRead, v1, %_0x7C08%, StageProgress, EnableStageProgress, 1
IniRead, am, %_0x7C08%, StageProgress, AskMode, Battle ตลอด
IniRead, nll, %_0x7C08%, StageProgress, NotLatestLandStage, 0
IniRead, mpEn, %_0x7C08%, StageProgress, Multiplayer, 0
IniRead, mpRole, %_0x7C08%, StageProgress, MultiplayerRole, Leader
IniRead, v3, %_0x7C08%, StageProgress, EnableTypePrio, 1
IniRead, t1, %_0x7C08%, StageProgress, Type1, Elite
IniRead, t2, %_0x7C08%, StageProgress, Type2, Event
IniRead, t3, %_0x7C08%, StageProgress, Type3, Fight
IniRead, t4, %_0x7C08%, StageProgress, Type4, Route
IniRead, t5, %_0x7C08%, StageProgress, Type5, Secret
IniRead, t6, %_0x7C08%, StageProgress, Type6, Shop
IniRead, v4, %_0x7C08%, StageProgress, EnableDangerPrio, 1
IniRead, dm, %_0x7C08%, StageProgress, DangerMode, Lowest
if (_0x9F40(am))
amDisplay := _0x9F41("หนีตลอด", "Always Flee")
else
amDisplay := _0x9F41("Battle ตลอด", "Always Battle")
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
_0x9F46(spdMode)
GuiControl, Main:ChooseString, CBProfileName, %lastProf%
_0x9F14(lastProf, false)
} else {
if (_0x7C1F = "LostLand")
_0x9F53()
_0x9F46("Fast")
GuiControl, Main:ChooseString, CBProfileName, Default
_0x9F14("Default", false)
}
}
_0x8E0B:
Gui, Main:Submit, NoHide
WebhookURL := Trim(EdtWebhookURL)
if (WebhookURL = "") {
m := _0x9F41("กรุณาวางลิงก์ Discord Webhook URL ในช่อง Webhook ก่อนครับ", "Please paste your Discord Webhook URL in the Webhook field first.")
MsgBox, 48, Sukiii FL Macro.co, %m%
return
}
IniWrite, %ChkEnableWebhook%, %_0x7C08%, Discord, EnableWebhook
IniWrite, %WebhookURL%, %_0x7C08%, Discord, WebhookURL
testShot := _0x9F26()
_0x9F02(CycleCount, true, testShot)
return
_0x9F26() {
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
VarSetCapacity(clsidJpg, 16, 0)
DllCall("ole32\CLSIDFromString", "WStr", "{557CF401-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &clsidJpg)
DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", filePath, "Ptr", &clsidJpg, "Ptr", 0)
DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
DllCall("gdiplus\GdiplusShutdown", "Ptr", pToken)
DllCall("FreeLibrary", "Ptr", hModule)
return FileExist(filePath) ? filePath : ""
}
_0x9F02(cNum, isTest := false, shotFile := "") {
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
titleText := _0x9F41("🔔 [Sukiii FL Macro.co] ทดสอบการเชื่อมต่อ Webhook", "🔔 [Sukiii FL Macro.co] Webhook Connection Test")
descText := _0x9F41("เชื่อมต่อ Discord Webhook สำเร็จ! ระบบพร้อมแคปหน้าจอและแจ้งเตือนเมื่อพบ Re (จบ Cycle)", "Discord Webhook connected! Ready to capture screenshots and notify when Re is detected (Cycle Complete).")
colorVal := 3447003
} else {
titleText := (_0x7C1F = "LostLand") ? _0x9F41("🔄 [Sukiii FL Macro.co - Lost Land] ครบรอบฟาร์ม (Cycle Completed)", "🔄 [Sukiii FL Macro.co - Lost Land] Cycle Completed") : _0x9F41("🔄 [Sukiii FL Macro.co] ครบรอบฟาร์ม (Cycle Completed)", "🔄 [Sukiii FL Macro.co] Cycle Completed")
descText := (_0x7C1F = "LostLand") ? _0x9F41("✅ โหมด **Lost Land** จบรอบที่ **" . cNum . "** เรียบร้อยแล้ว! กำลังเริ่มรอบถัดไปอัตโนมัติ", "✅ **Lost Land** completed Cycle **#" . cNum . "**! Starting next cycle automatically.") : _0x9F41("✅ พบภาพ **Re** และจบรอบที่ **" . cNum . "** เรียบร้อยแล้ว! กำลังเริ่มรอบถัดไปอัตโนมัติ", "✅ Detected **Re** and completed Cycle **#" . cNum . "**! Starting next cycle automatically.")
colorVal := 5763719
}
if (shotFile = "" || !FileExist(shotFile))
shotFile := _0x9F26()
hasImage := (shotFile != "" && FileExist(shotFile))
imgField := hasImage ? ",""image"":{""url"":""attachment://cycle.jpg""}" : ""
fCycles := _0x9F41("📊 จำนวนรอบสะสม (Total Cycles)", "📊 Total Cycles")
fProfile := _0x9F41("⚔️ โปรไฟล์ (Profile)", "⚔️ Profile")
fTime := _0x9F41("🕒 เวลา (Time)", "🕒 Time")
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
m := _0x9F41("ส่งข้อความและภาพแคปหน้าจอทดสอบไปยัง Discord เรียบร้อยแล้ว!", "Test message and screenshot sent to Discord successfully!")
MsgBox, 64, Sukiii FL Macro.co, %m%
} else {
asyncWhrCycle := whr
}
} catch e {
if (isTest) {
m := _0x9F41("ไม่สามารถส่ง Webhook ได้ กรุณาเช็คลิงก์ Webhook URL อีกครั้ง", "Failed to send Webhook. Please check your Webhook URL and try again.")
MsgBox, 16, Sukiii FL Macro.co, %m%
}
}
}
_0x9F57(oldX, oldY, newX, newY, shotFile := "") {
static asyncWhrLand := ""
Gui, Main:Submit, NoHide
url := Trim(EdtWebhookURL)
if (url = "" || !InStr(url, "http"))
return
FormatTime, timeStr, , yyyy-MM-dd HH:mm:ss
titleText := _0x9F41("⚠️ [Sukiii FL Macro.co - Lost Land] อัปเดตตำแหน่ง Land ใหม่อัตโนมัติ", "⚠️ [Sukiii FL Macro.co - Lost Land] Auto-Updated Land Position")
descText := _0x9F41("ไม่พบปุ่ม **Start** ภายใน 3 วิ ระบบสุ่มหาใหม่จนเจอและบันทึกพิกัด Land ใหม่เรียบร้อยแล้ว!", "Did not find **Start** within 3s. Auto random search found a new Land position and saved it!")
colorVal := 16753920
if (shotFile = "" || !FileExist(shotFile))
shotFile := _0x9F26()
hasImage := (shotFile != "" && FileExist(shotFile))
imgField := hasImage ? ",""image"":{""url"":""attachment://landpos.jpg""}" : ""
fOld := _0x9F41("📍 พิกัดเดิม (Old Pos)", "📍 Old Position")
fNew := _0x9F41("🎯 พิกัดใหม่ (New Pos)", "🎯 New Position")
fTime := _0x9F41("🕒 เวลา (Time)", "🕒 Time")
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
_0x9F01() {
expected := Chr(83) . Chr(117) . Chr(107) . Chr(105) . Chr(105) . Chr(105) . Chr(32) . Chr(70) . Chr(76) . Chr(32) . Chr(77) . Chr(97) . Chr(99) . Chr(114) . Chr(111) . Chr(46) . Chr(99) . Chr(111)
if (_0x7C11 != expected) {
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
_0x9F23() {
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
_0x9F22() {
CurrentHWID := _0x9F23()
isAllowed := false
if InStr(_0x7C13, CurrentHWID) {
isAllowed := true
}
if (!isAllowed && _0x7C14 != "" && InStr(_0x7C14, "http")) {
try {
fetchUrl := Trim(_0x7C14)
if (InStr(fetchUrl, "pastebin.com/") && !InStr(fetchUrl, "/raw/")) {
fetchUrl := RegExReplace(fetchUrl, "pastebin\.com/([A-Za-z0-9]+)", "pastebin.com/raw/$1")
}
if InStr(fetchUrl, "gist.githubusercontent.com/") {
fetchUrl := RegExReplace(fetchUrl, "/raw/[0-9a-fA-F]{35,45}/", "/raw/")
}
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
if (_0x7C19 = "EN") {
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
_0x8E14:
Clipboard := CurrentHWID
m := _0x9F41("คัดลอกรหัส HWID ของเครื่องนี้ลง Clipboard เรียบร้อยแล้ว:`n`n" . CurrentHWID, "Copied this PC's HWID to Clipboard:`n`n" . CurrentHWID)
MsgBox, 64, Sukiii FL Macro.co, %m%
return
_0x9F0A(fileName) {
SplitPath, fileName, , , , nameNoExt
pngPath := _0x7C12 . "\" . nameNoExt . ".png"
if FileExist(pngPath)
return pngPath
jpgPath := _0x7C12 . "\" . nameNoExt . ".jpg"
if FileExist(jpgPath)
return jpgPath
return ""
}
_0x9F18(fileName, ByRef outX, ByRef outY) {
SplitPath, fileName, , , , nameNoExt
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
fastPath := _0x7C12 . "\" . nameNoExt . "_fast.png"
if FileExist(fastPath) {
varFast := (nameNoExt = "To") ? 72 : 65
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *%varFast% %fastPath%
if (ErrorLevel = 0) {
boxW := (nameNoExt = "To") ? 40 : 95
_0x9F2B(outX, outY, boxW, 24, "00FF00", 550, 1)
return true
}
return false
}
fullPath := _0x9F0A(fileName)
if (fullPath = "")
return false
v1 := Max(ImageVar, 55)
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *%v1% %fullPath%
if (ErrorLevel = 0) {
boxW := (nameNoExt = "To") ? 74 : 105
_0x9F2B(outX, outY, boxW, 28, "00FF00", 550, 1)
return true
}
return false
}
_0x9F19(imgX, imgY, imgW := 80, imgH := 35) {
cx := imgX + (imgW // 2)
cy := imgY + (imgH // 2)
_0x9F20(cx, cy)
}
_0x9F16() {
clicks := (DDLSpeedMode = "Normal") ? 2 : 4
Loop, %clicks% {
_0x9F1F(960, 540)
if (A_Index < clicks)
Sleep, %SpdCenterGapMs%
}
}
_0x9F09(ByRef offX, ByRef offY) {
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
_0x9F1F(x, y) {
_0x9F09(ox, oy)
_0x9F20(x + ox, y + oy)
}
_0x9F20(x, y) {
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
_0x8E21:
Gui, Main:Submit, NoHide
_0x9F4B()
return
_0x8E22:
Gui, Main:Submit, NoHide
if (_0x7C1B)
return
SetTimer, _0x8E24, Off
_0x9F51(true)
return
_0x8E23:
Gui, Main:Submit, NoHide
foundPlay := _0x9F50("Play", px, py, pw, ph)
if (_0x7C1F = "LostLand") {
foundSt := _0x9F54(sx, sy, sw, sh)
if (_0x7C19 = "EN") {
msg := "=== Lost Land Image Test ===`n`n"
msg .= "• Play (Play / Play2): " . (foundPlay ? "Found at (" . px . ", " . py . ")" : "Not found") . "`n"
msg .= "• Start (Lost Land): " . (foundSt ? "Found at (" . sx . ", " . sy . ")" : "Not found")
} else {
msg := "=== ผลเทสต์ภาพโหมด Lost Land ===`n`n"
msg .= "• ปุ่ม Play (Play / Play2): " . (foundPlay ? "พบที่ (" . px . ", " . py . ")" : "ไม่พบ") . "`n"
msg .= "• ปุ่ม Start (Lost Land): " . (foundSt ? "พบที่ (" . sx . ", " . sy . ")" : "ไม่พบ")
}
} else {
foundReEnt := _0x9F50("ReEnter", rx, ry, rw, rh)
if (_0x7C19 = "EN") {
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
_0x9F2C()
return
_0x8E24:
if (!_0x7C10 || !ChkAutoRejoin) {
SetTimer, _0x8E24, Off
_0x7C1D := 0
_0x9F4D()
return
}
if (_0x7C1B)
return
if (_0x7C0C) {
SetTimer, _0x8E24, -1000
return
}
_0x9F51(false)
return
_0x8E25:
if (!_0x7C1B)
_0x9F4D()
return
_0x9F4B() {
if (!_0x7C10 || !ChkAutoRejoin) {
SetTimer, _0x8E24, Off
_0x7C1D := 0
_0x9F4D()
return
}
mins := EdtRejoinMin + 0
if (mins < 1)
return
if (mins > 720)
mins := 720
intervalMs := mins * 60000
_0x7C1D := A_TickCount + intervalMs
SetTimer, _0x8E24, -%intervalMs%
_0x9F4D()
}
_0x9F4C(statusMsg) {
GuiControl, Main:, TxtRejoinStatus, %statusMsg%
GuiControl, Main:, TxtCurrentAction, %statusMsg%
}
_0x9F4D() {
static lastText := ""
if (_0x7C1B)
return
tail := (_0x7C1E != "") ? (" | " . _0x7C1E) : ""
if (!ChkAutoRejoin) {
newText := _0x9F41("ปิดระบบรีจอยอัตโนมัติ" . tail, "Auto Rejoin OFF" . tail)
} else if (!_0x7C10 || _0x7C1D <= 0) {
mins := EdtRejoinMin + 0
if (mins < 1)
mins := 60
newText := _0x9F41("พร้อมใช้งาน (รีจอยทุก " . mins . " นาทีเมื่อกด F1)" . tail, "Ready (Every " . mins . " min when F1 active)" . tail)
} else {
remMs := _0x7C1D - A_TickCount
if (remMs < 0)
remMs := 0
remMin := Ceil(remMs / 60000.0)
newText := _0x9F41("รีจอยรอบถัดไปในอีก ~" . remMin . " นาที" . tail, "Next rejoin in ~" . remMin . " min" . tail)
}
if (newText != lastText) {
GuiControl, Main:, TxtRejoinStatus, %newText%
lastText := newText
}
}
_0x9F4E(rawInput) {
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
_0x9F4F(ms, isManual := false, showCountdown := false) {
endTick := A_TickCount + ms
lastSec := -1
while (A_TickCount < endTick) {
if (_0x7C1C || (!isManual && !_0x7C10))
return false
if (showCountdown) {
remSec := Ceil((endTick - A_TickCount) / 1000.0)
if (remSec != lastSec) {
lastSec := remSec
_0x9F4C(_0x9F41("รีจอย: รอเข้าเกม " . remSec . " วิ...", "Rejoin: Waiting for game " . remSec . "s..."))
}
}
Sleep, 100
}
return true
}
_0x9F50(baseName, ByRef outX, ByRef outY, ByRef outW := 50, ByRef outH := 28) {
if (baseName = "Play") {
variants := ["Play", "Play2"]
defW := 51, defH := 28
} else {
variants := ["ReEnter"]
defW := 50, defH := 19
}
sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight
for _, vName in variants {
fastPath := _0x7C12 . "\" . vName . "_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
if (ErrorLevel = 0) {
outW := defW
outH := defH
_0x9F2B(outX, outY, outW, outH, "00FF00", 600, 1)
return true
}
}
}
for _, vName in variants {
fullPath := _0x7C12 . "\" . vName . ".png"
if FileExist(fullPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
if (ErrorLevel = 0) {
outW := (baseName = "Play") ? 67 : 91
outH := 38
_0x9F2B(outX, outY, outW, outH, "00FF00", 600, 1)
return true
}
}
}
return false
}
_0x9F5A() {
hwnd := WinExist("ahk_exe RobloxPlayerBeta.exe")
if (!hwnd)
hwnd := WinExist("Roblox")
if (!hwnd)
return false
WinActivate, ahk_id %hwnd%
Sleep, 250
WinGet, wStyle, Style, ahk_id %hwnd%
WinGetPos, wx, wy, ww, wh, ahk_id %hwnd%
VarSetCapacity(pt, 8, 0)
DllCall("User32.dll\ClientToScreen", "Ptr", hwnd, "Ptr", &pt)
clientY := NumGet(pt, 4, "Int")
isBorderlessFull := (!(wStyle & 0xC00000) || (clientY <= 2 && wh >= A_ScreenHeight && ww >= A_ScreenWidth))
if (isBorderlessFull) {
Send, {F11}
Sleep, 700
WinActivate, ahk_id %hwnd%
Sleep, 200
}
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
_0x9F51(isManual := false) {
if (_0x7C1B)
return
_0x7C1B := true
_0x7C1C := false
_0x7C1A := false
inCombatHint := false
CombatStallStage := 0
CombatStallStartTick := 0
SkipPressCount := 0
LastSkipTick := 0
_0x7C04 := 1
_0x7C01 := 1
_0x9F2C()
_0x9F4C(_0x9F41("รีจอย [1/5]: กำลังปิด Roblox...", "Rejoin [1/5]: Killing Roblox..."))
Loop, 5 {
Process, Exist, RobloxPlayerBeta.exe
if (!ErrorLevel)
break
Process, Close, RobloxPlayerBeta.exe
Sleep, 250
}
RunWait, %ComSpec% /c taskkill /F /IM RobloxPlayerBeta.exe /IM RobloxPlayerLauncher.exe /T, , Hide
if (!_0x9F4F(2500, isManual, false)) {
_0x7C1B := false
_0x9F4D()
return
}
launchUrl := _0x9F4E(EdtRejoinTarget)
_0x9F4C(_0x9F41("รีจอย [2/5]: กำลังเข้าแมพใหม่...", "Rejoin [2/5]: Launching map..."))
try {
Run, %launchUrl%
} catch {
_0x9F4C(_0x9F41("เปิดลิงก์ Roblox ไม่สำเร็จ!", "Failed to launch Roblox link!"))
_0x7C1B := false
return
}
if (!_0x9F4F(60000, isManual, true)) {
_0x7C1B := false
_0x9F4D()
return
}
_0x9F5A()
playFound := false
if (_0x9F50("Play", px, py, pw, ph)) {
_0x9F4C(_0x9F41("รีจอย [3-4/5]: พบ Play ทันที -> คลิก Play และรอ 1 วิ...", "Rejoin [3-4/5]: Found Play immediately -> Click & wait 1s..."))
_0x9F19(px, py, pw, ph)
playFound := true
} else {
_0x9F4C(_0x9F41("รีจอย [3/5]: ปรับจอ Windowed เต็มจอ & คลิกกลางจอ -> หาปุ่ม Play...", "Rejoin [3/5]: Windowed Maximized & click center -> Searching Play..."))
_0x9F20(A_ScreenWidth // 2, A_ScreenHeight // 2)
if (!_0x9F4F(600, isManual, false)) {
_0x7C1B := false
_0x9F4D()
return
}
playDeadline := A_TickCount + 60000
while (A_TickCount < playDeadline) {
if (_0x7C1C || (!isManual && !_0x7C10)) {
_0x7C1B := false
_0x9F4D()
return
}
if (_0x9F50("Play", px, py, pw, ph)) {
_0x9F4C(_0x9F41("รีจอย [4/5]: พบ Play -> คลิก Play และรอ 1 วิ...", "Rejoin [4/5]: Found Play -> Click & wait 1s..."))
_0x9F19(px, py, pw, ph)
playFound := true
break
}
Sleep, 350
}
}
if (playFound) {
if (!_0x9F4F(1000, isManual, false)) {
_0x7C1B := false
_0x9F4D()
return
}
_0x9F4C(_0x9F41("รีจอย [4/5]: คลิกพิกัด (335, 529)...", "Rejoin [4/5]: Clicking (335, 529)..."))
_0x9F20(335, 529)
if (!_0x9F4F(600, isManual, false)) {
_0x7C1B := false
_0x9F4D()
return
}
}
if (_0x7C1F = "LostLand") {
_0x9F4C(_0x9F41("รีจอย [5/5]: Lost Land -> เช็ค Re-enter (รอ 5 วิ)...", "Rejoin [5/5]: Lost Land -> Checking Re-enter (5s)..."))
reEnterClicked := false
reEnterMissCount := 0
reEnterDeadline := A_TickCount + 5000
while (A_TickCount < reEnterDeadline) {
if (_0x7C1C || (!isManual && !_0x7C10)) {
_0x7C1B := false
_0x9F4D()
return
}
if (_0x9F50("ReEnter", rx, ry, rw, rh)) {
reEnterClicked := true
reEnterMissCount := 0
reEnterDeadline := A_TickCount + 60000
_0x9F4C(_0x9F41("รีจอย [5/5]: พบ Re-enter -> คลิก (รอจนกว่าจะหาย)...", "Rejoin [5/5]: Found Re-enter -> Clicking until gone..."))
_0x9F19(rx, ry, rw, rh)
if (!_0x9F4F(800, isManual, false)) {
_0x7C1B := false
_0x9F4D()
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
_0x7C26 := 1
_0x7C27 := A_TickCount
} else {
_0x9F4C(_0x9F41("รีจอย [5/5]: ไม่เจอ Re-enter -> คลิก (659, 622)...", "Rejoin [5/5]: No Re-enter -> Click (659, 622)..."))
_0x9F20(659, 622)
if (!_0x9F4F(1000, isManual, false)) {
_0x7C1B := false
_0x9F4D()
return
}
_0x9F4C(_0x9F41("รีจอย [5/5]: Lost Land -> คลิก (1485, 801)...", "Rejoin [5/5]: Lost Land -> Click (1485, 801)..."))
_0x9F20(1485, 801)
_0x9F4F(1500, isManual, false)
_0x7C26 := 0
_0x7C27 := 0
}
} else {
_0x9F4C(_0x9F41("รีจอย [5/5]: กำลังหาปุ่ม Re-enter...", "Rejoin [5/5]: Searching Re-enter..."))
reEnterClicked := false
reEnterMissCount := 0
reEnterDeadline := A_TickCount + 60000
while (A_TickCount < reEnterDeadline) {
if (_0x7C1C || (!isManual && !_0x7C10)) {
_0x7C1B := false
_0x9F4D()
return
}
if (_0x9F50("ReEnter", rx, ry, rw, rh)) {
reEnterClicked := true
reEnterMissCount := 0
reEnterDeadline := A_TickCount + 60000
_0x9F4C(_0x9F41("รีจอย [5/5]: พบ Re-enter -> คลิก (รอจนกว่าจะหาย)...", "Rejoin [5/5]: Found Re-enter -> Clicking until gone..."))
_0x9F19(rx, ry, rw, rh)
if (!_0x9F4F(800, isManual, false)) {
_0x7C1B := false
_0x9F4D()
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
_0x7C1E := _0x9F41("รีจอยล่าสุด " . doneTime, "Last rejoin " . doneTime)
_0x7C1B := false
GuiControl, Main:, TxtCurrentAction, % _0x9F41("รีจอยเสร็จสิ้น (" . doneTime . ") -> กลับเข้าลูปฟาร์ม", "Rejoin done (" . doneTime . ") -> Resuming bot")
if (_0x7C10 && ChkAutoRejoin)
_0x9F4B()
else
_0x9F4D()
}
_0x8E28:
_0x9F52("Zoom")
return
_0x8E29:
_0x9F52("Land")
return
_0x9F52(mode) {
_0x7C25 := mode
Hotkey, Esc, _0x8E2B, On
SetTimer, _0x8E2A, 30
}
_0x8E2A:
if (_0x7C25 = "") {
SetTimer, _0x8E2A, Off
ToolTip
return
}
MouseGetPos, pmx, pmy
lbl := (_0x7C25 = "Zoom") ? "Position Zoom" : "Position Land"
tipTxt := _0x9F41("เลื่อนเมาส์ไปที่ [" . lbl . "] แล้วกดปุ่ม ESC เพื่อบันทึก`nพิกัดปัจจุบัน: " . pmx . ", " . pmy, "Move mouse to [" . lbl . "] and press ESC to save`nCurrent Pos: " . pmx . ", " . pmy)
ToolTip, %tipTxt%
return
_0x8E2B:
SetTimer, _0x8E2A, Off
ToolTip
Hotkey, Esc, Off
if (_0x7C25 = "")
return
MouseGetPos, pmx, pmy
if (_0x7C25 = "Zoom") {
ZoomPosX := pmx
ZoomPosY := pmy
IniWrite, %ZoomPosX%, %_0x7C08%, LostLand, ZoomPosX
IniWrite, %ZoomPosY%, %_0x7C08%, LostLand, ZoomPosY
} else if (_0x7C25 = "Land") {
LandPosX := pmx
LandPosY := pmy
IniWrite, %LandPosX%, %_0x7C08%, LostLand, LandPosX
IniWrite, %LandPosY%, %_0x7C08%, LostLand, LandPosY
}
_0x7C25 := ""
_0x9F53()
return
_0x9F53() {
if (_0x7C1F != "LostLand")
return
if (ZoomPosX >= 0 && ZoomPosY >= 0)
GuiControl, Main:, TxtZoomPos, % "Zoom: (" . ZoomPosX . ", " . ZoomPosY . ")"
else
GuiControl, Main:, TxtZoomPos, % _0x9F41("Zoom: ยังไม่ได้เลือก", "Zoom: Not set")
if (LandPosX >= 0 && LandPosY >= 0)
GuiControl, Main:, TxtLandPos, % "Land: (" . LandPosX . ", " . LandPosY . ")"
else
GuiControl, Main:, TxtLandPos, % _0x9F41("Land: ยังไม่ได้เลือก", "Land: Not set")
}
_0x8E2D:
Gui, Main:Submit, NoHide
if (ZoomPosX < 0 || ZoomPosY < 0) {
t := _0x9F41("ยังไม่ได้เลือกตำแหน่ง Zoom", "Zoom Position Not Set")
m := _0x9F41("กรุณากดปุ่ม Pick Position Zoom แล้วกด Esc บันทึกพิกัดก่อนทดสอบครับ", "Please use Pick Position Zoom (press Esc to save) before testing.")
MsgBox, 48, %t%, %m%
return
}
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ทดสอบซูมออกที่ (" . ZoomPosX . "," . ZoomPosY . ")", "Testing Zoom Out at (" . ZoomPosX . "," . ZoomPosY . ")")
_0x9F56(false)
return
_0x9F56(checkRunning := true) {
if WinExist("ahk_exe RobloxPlayerBeta.exe") {
WinActivate, ahk_exe RobloxPlayerBeta.exe
Sleep, 100
}
MouseMove, % (ZoomPosX - 4), %ZoomPosY%, 0
Sleep, 30
MouseMove, %ZoomPosX%, %ZoomPosY%, 0
Sleep, 70
Loop, 40 {
if (checkRunning && (!_0x7C10 || _0x7C1B))
return false
Click, WheelDown
Sleep, 18
}
return true
}
_0x8E2C:
Gui, Main:Submit, NoHide
foundMT := _0x9F58(mtx, mty, mtw, mth)
foundSt := _0x9F54(sx, sy, sw, sh)
if (_0x7C19 = "EN") {
m := "=== Lost Land Image Test ===`n`n"
m .= "• Map Tree: " . (foundMT ? "Found at (" . mtx . ", " . mty . ")" : "Not found") . "`n"
m .= "• Start button: " . (foundSt ? "Found at (" . sx . ", " . sy . ")" : "Not found")
} else {
m := "=== ผลเทสต์ภาพโหมด Lost Land ===`n`n"
m .= "• ปุ่ม Map Tree: " . (foundMT ? "พบที่ (" . mtx . ", " . mty . ")" : "ไม่พบ") . "`n"
m .= "• ปุ่ม Start (Lost Land): " . (foundSt ? "พบที่ (" . sx . ", " . sy . ")" : "ไม่พบ")
}
MsgBox, 64, Lost Land Image Test, %m%
_0x9F2C()
return
_0x9F58(ByRef outX, ByRef outY, ByRef outW := 45, ByRef outH := 18) {
if (_0x7C1F != "LostLand")
return false
sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight
variants := ["MapTree_LostLand", "MapTree2_LostLand"]
for _, vName in variants {
fastPath := _0x7C12 . "\" . vName . "_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
if (ErrorLevel = 0) {
outW := (vName = "MapTree2_LostLand") ? 37 : 45
outH := (vName = "MapTree2_LostLand") ? 22 : 18
_0x9F2B(outX, outY, outW, outH, "00E5FF", 550, 2)
return true
}
}
}
for _, vName in variants {
fullPath := _0x7C12 . "\" . vName . ".png"
if FileExist(fullPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
if (ErrorLevel = 0) {
outW := (vName = "MapTree2_LostLand") ? 53 : 108
outH := 38
_0x9F2B(outX, outY, outW, outH, "00E5FF", 550, 2)
return true
}
}
}
return false
}
_0x9F59(attemptIdx, ByRef outX, ByRef outY) {
if WinExist("ahk_exe RobloxPlayerBeta.exe") {
WinGetPos, wx, wy, ww, wh, ahk_exe RobloxPlayerBeta.exe
} else {
wx := 0, wy := 0, ww := A_ScreenWidth, wh := A_ScreenHeight
}
if (ww < 400 || wh < 300) {
wx := 0, wy := 0, ww := A_ScreenWidth, wh := A_ScreenHeight
}
safeX1 := Max(40, wx + Round(ww * 0.14))
safeX2 := Min(A_ScreenWidth - 40, wx + Round(ww * 0.86))
safeY1 := Max(80, wy + Round(wh * 0.18))
safeY2 := Min(A_ScreenHeight - 120, wy + Round(wh * 0.78))
gx := -9999, gy := -9999, gw := 0, gh := 0
if (MainHwnd)
WinGetPos, gx, gy, gw, gh, ahk_id %MainHwnd%
Loop, 25 {
if (attemptIdx <= 4 && LandPosX >= 0 && LandPosY >= 0) {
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
_0x9F54(ByRef outX, ByRef outY, ByRef outW := 38, ByRef outH := 22) {
if (_0x7C1F != "LostLand")
return false
sx1 := 0, sy1 := 0, sx2 := A_ScreenWidth, sy2 := A_ScreenHeight
PixelSearch, gpx, gpy, sx1, sy1, sx2, sy2, 0xB2863E, 36, Fast RGB
if (ErrorLevel != 0)
return false
fastPath := _0x7C12 . "\Start_LostLand_fast.png"
if FileExist(fastPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *TransFF00FF *65 %fastPath%
if (ErrorLevel = 0) {
outW := 38
outH := 22
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
}
fullPath := _0x7C12 . "\Start_LostLand.png"
if FileExist(fullPath) {
ImageSearch, outX, outY, sx1, sy1, sx2, sy2, *60 %fullPath%
if (ErrorLevel = 0) {
outW := 73
outH := 38
_0x9F2B(outX, outY, outW, outH, "00FF00", 550, 1)
return true
}
}
return false
}
_0x9F55() {
if (_0x7C26 = 0) {
if (_0x9F58(mtx, mty, mtw, mth)) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [1/4]: พบ Map Tree -> ซูมออก...", "Lost Land [1/4]: Found Map Tree -> Zooming out...")
if (!_0x9F56(true))
return
Sleep, 180
if (!_0x7C10 || _0x7C1B)
return
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [2/4]: คลิก Land Pos (" . LandPosX . "," . LandPosY . ")", "Lost Land [2/4]: Click Land (" . LandPosX . "," . LandPosY . ")")
_0x9F20(LandPosX, LandPosY)
Sleep, %SpdPostUiMs%
_0x7C26 := 1
_0x7C27 := A_TickCount
_0x7C28 := 0
return
}
if (_0x9F54(stX, stY, stW, stH)) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [3/4]: พบ Start -> คลิกเข้าต่อสู้", "Lost Land [3/4]: Found Start -> Click")
_0x9F19(stX, stY, stW, stH)
_0x7C04 := 1
_0x7C01 := 1
CombatStallStage := 0
CombatStallStartTick := 0
_0x7C1A := false
inCombatHint := true
Sleep, %SpdPostUiMs%
_0x7C26 := 2
return
}
if (_0x9F17() || _0x9F15(cx, cy, false)) {
_0x7C26 := 2
return
}
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land: รอพบปุ่ม Map Tree...", "Lost Land: Waiting for Map Tree...")
return
}
if (_0x7C26 = 1) {
if (_0x9F54(stX, stY, stW, stH)) {
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [3/4]: พบ Start -> คลิกเข้าต่อสู้", "Lost Land [3/4]: Found Start -> Click")
_0x9F19(stX, stY, stW, stH)
_0x7C04 := 1
_0x7C01 := 1
CombatStallStage := 0
CombatStallStartTick := 0
_0x7C1A := false
inCombatHint := true
Sleep, %SpdPostUiMs%
_0x7C26 := 2
return
}
if (_0x9F17() || _0x9F15(cx, cy, false)) {
_0x7C26 := 2
return
}
if ((A_TickCount - _0x7C27) >= 3000) {
_0x7C26 := 3
_0x7C28 := 0
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ไม่พบ Start 3 วิ -> สุ่มหา Land Position ใหม่...", "No Start in 3s -> Searching new Land Pos...")
}
return
}
if (_0x7C26 = 3) {
if (_0x9F17() || _0x9F15(cx, cy, false)) {
_0x7C26 := 2
_0x7C28 := 0
return
}
if (_0x9F54(stX, stY, stW, stH)) {
_0x9F19(stX, stY, stW, stH)
_0x7C04 := 1
_0x7C01 := 1
CombatStallStage := 0
CombatStallStartTick := 0
_0x7C1A := false
inCombatHint := true
Sleep, %SpdPostUiMs%
_0x7C26 := 2
_0x7C28 := 0
return
}
_0x7C28++
if (_0x7C28 > 1 && Mod(_0x7C28, 15) = 1) {
if (!_0x9F58(mtx, mty, mtw, mth)) {
_0x7C26 := 0
_0x7C28 := 0
return
}
_0x9F56(true)
if (!_0x7C10 || _0x7C1B)
return
}
_0x9F59(_0x7C28, candX, candY)
GuiControl, Main:, TxtCurrentAction, % _0x9F41("สุ่มหา Land #" . _0x7C28 . " -> (" . candX . "," . candY . ")", "Random Land #" . _0x7C28 . " -> (" . candX . "," . candY . ")")
_0x9F20(candX, candY)
chkEnd := A_TickCount + 450
while (A_TickCount < chkEnd) {
if (!_0x7C10 || _0x7C1B)
return
if (_0x9F54(stX, stY, stW, stH)) {
shotFile := _0x9F26()
oldX := LandPosX, oldY := LandPosY
LandPosX := candX, LandPosY := candY
IniWrite, %LandPosX%, %_0x7C08%, LostLand, LandPosX
IniWrite, %LandPosY%, %_0x7C08%, LostLand, LandPosY
_0x9F53()
GuiControl, Main:, TxtCurrentAction, % _0x9F41("พบ Land ใหม่ (" . candX . "," . candY . ") -> แจ้ง Webhook & กด Start!", "Found new Land (" . candX . "," . candY . ") -> Alert & Start!")
_0x9F57(oldX, oldY, candX, candY, shotFile)
_0x9F19(stX, stY, stW, stH)
_0x7C04 := 1
_0x7C01 := 1
CombatStallStage := 0
CombatStallStartTick := 0
_0x7C1A := false
inCombatHint := true
Sleep, %SpdPostUiMs%
_0x7C26 := 2
_0x7C28 := 0
return
}
if (_0x9F17() || _0x9F15(cx, cy, false)) {
_0x7C26 := 2
_0x7C28 := 0
return
}
Sleep, 90
}
return
}
if (_0x9F15(contX, contY, false)) {
_0x7C1A := false
CombatStallStage := 0
CombatStallStartTick := 0
needWebhook := (ChkEnableWebhook && Trim(EdtWebhookURL) != "" && InStr(EdtWebhookURL, "http"))
shotFile := needWebhook ? _0x9F26() : ""
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [4/4]: พบ Continue -> คลิกจนกว่าจะหาย...", "Lost Land [4/4]: Found Continue -> Clicking until gone...")
Sleep, 100
if (!_0x7C10 || _0x7C1B)
return
_0x9F19(contX, contY, 100, 22)
Loop, 15 {
Sleep, 100
if (!_0x7C10 || _0x7C1B)
return
if (_0x9F15(contX2, contY2, false)) {
_0x9F19(contX2, contY2, 100, 22)
} else {
break
}
}
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land [4/4]: เช็คหา Combat ต่อ (1 วิ)...", "Lost Land [4/4]: Checking for combat (1s)...")
foundNextCombat := false
waitEnd := A_TickCount + 1000
while (A_TickCount < waitEnd) {
if (!_0x7C10 || _0x7C1B)
return
if (_0x9F15(contX3, contY3, false)) {
Sleep, 100
if (!_0x7C10 || _0x7C1B)
return
_0x9F19(contX3, contY3, 100, 22)
Sleep, 100
waitEnd := A_TickCount + 1000
continue
}
if (_0x9F17()) {
foundNextCombat := true
break
}
if (_0x9F58(mtx, mty, mtw, mth)) {
break
}
Sleep, 60
}
if (foundNextCombat) {
inCombatHint := true
_0x7C26 := 2
GuiControl, Main:, TxtCurrentAction, % _0x9F41("Lost Land: พบ Combat ต่อ -> สู้ต่อทันที", "Lost Land: Combat active -> Continuing fight")
return
}
inCombatHint := false
_0x9F1A(shotFile)
_0x7C26 := 0
_0x7C27 := 0
return
}
if (CombatStallStartTick > 0 && (A_TickCount - CombatStallStartTick) >= 15000) {
if (_0x9F15(contX, contY, true))
return
if (CombatStallStage = 0 || CombatStallStage = 2) {
CombatStallStage := 1
CombatStallStartTick := A_TickCount
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ไม่เจอ Continue 15 วิ -> Action ถัดไป (หลอดล่างสุด)", "No Continue 15s -> Next Action (Bottom HP)")
_0x9F06(true)
return
} else if (CombatStallStage = 1) {
CombatStallStage := 2
CombatStallStartTick := A_TickCount
GuiControl, Main:, TxtCurrentAction, % _0x9F41("ไม่เจอ Continue อีก 15 วิ -> กด Focus", "No Continue +15s -> Click Focus")
_0x9F1F(264, 990)
Sleep, %SpdPostFocusMs%
return
}
}
if (_0x9F17()) {
inCombatHint := true
useBottomOverride := (CombatStallStage >= 1)
_0x9F06(useBottomOverride)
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