; ============================================================
; Roblox Queue Automation Bot
; Version: 3.0
;
; Copyright (c) 2025 [Sukiii]
; All rights reserved.
;
; This script is protected by copyright law. 
; You may not copy, distribute, or modify this script 
; without explicit permission from the author.
;
; ============================================================



#SingleInstance Force
#Persistent
SetBatchLines, -1
CoordMode, Pixel
CoordMode, Mouse

; --- ตั้งค่ารูปภาพ ---
queueImg := "images\queue.png"              ; ใช้ไฟล์ที่ครอปแล้ว
stopQueueImg := "images\stopqueuing.png"
startImg := "images\start.png"
matchmakingImg := "images\matchmaking.png"
teleportFailedImg := "images\teleportfailed.png"
disconnectedImg := "images\disconnected.png"
hogballImg := "images\hogballreal.png"
raceImg := "images\race.png"

; ✅หลายภาพของ Hogyoku
hogyokuImgs := ["images\hogyoku1.png", "images\hogyoku2.png", "images\hogyoku3.png", "images\hogyoku4.png", "images\hogyoku5.png"]

waittimeImgs := ["images\waittime.png", "images\waittime2.png", "images\waittime3.png", "images\waittime4.png"]

webhookURL := ""
robloxPath := "C:\Users\USER\AppData\Local\Roblox\Versions\RobloxPlayerLauncher.exe"
mapLink := "roblox://placeId=14067600077"


; --- ค่าความต่างสี ---
imgVariation := 75
imgVarTeleportFailed := 20
imgVarHogyoku := 90
imgVarDisconnected := 30   
imgVarWaittime := 80

; --- ค่าพิกัดต่าง ๆ ---
posQueueClickX := 1374
posQueueClickY := 1029

posReset1X := 1508
posReset1Y := 97

posReset2X := 820
posReset2Y := 606

posMatchClickX := 203
posMatchClickY := 499

posMatchClick2X := 604
posMatchClick2Y := 508

posMatchClick3X := 989
posMatchClick3Y := 526

posMatchClick4X := 1354
posMatchClick4Y := 927

posDisconX := 1058
posDisconY := 628

posNextClickX := 1701
posNextClickY := 876

; ---โซนค้นหา race
searchraceX1 := 851
searchraceY1 := 135
searchraceX2 := 1084
searchraceY2 := 191

; ---โซนค้นหา menulsit 
searchMenulistX1 := 1456
searchMenulsitY1 := 866
searchMenulistX2 := 1524
searchMenulistY2 := 896


; --- โซนค้นหา waittime ---
posWaitX1 := 1256
posWaitY1 := 956
posWait2X := 1447
posWait2Y := 1080
; --- โซนค้นหา queue ---
searchQueueX1 := 150
searchQueueY1 := 1000
searchQueueX2 := 250
searchQueueY2 := 1040
; --- โซนตรวจหา disconect + teleport failed ---
disconX1 := 760
disconY1 := 414
disconX2 := 1158
disconY2 := 664
; --- โซนตรวจหา Hogyoku ---
hogyokuX1 := 663
hogyokuY1 := 112
hogyokuX2 := 1252
hogyokuY2 := 419

; --- สถานะการทำงาน ---
isRunning := false
logFile := A_ScriptDir "\bot_log.txt"

; --- ฟังก์ชันเพิ่ม Log ---
AddLog(msg) {
    global logFile
    FormatTime, now, , yyyy-MM-dd HH:mm:ss
    FileAppend, [%now%] %msg%`n, %logFile%
    GuiControlGet, oldLog, , LogBox
    newLog := oldLog "`n" msg
    GuiControl,, LogBox, %newLog%
}


; ========================
; ฟังก์ชันโหลด/เซฟ Webhook
; ========================

settingsFile := A_ScriptDir "\settings.ini"

; โหลด webhook ตอนเริ่มสคริปต์
if FileExist(settingsFile) {
    IniRead, savedWebhook, %settingsFile%, Config, WebhookURL, 
    if (savedWebhook != "ERROR") {
        webhookURL := savedWebhook
    }
}

; ฟังก์ชันบันทึก webhook ตอนปิดโปรแกรม
SaveWebhook() {
    global settingsFile, webhookURL
    GuiControlGet, webhookURL,, WebhookEdit
    IniWrite, %webhookURL%, %settingsFile%, Config, WebhookURL
    AddLog("บันทึก Webhook URL เรียบร้อย")
}


; --- ฟังก์ชันส่ง Discord ---
SendDiscord(msg) {
    global webhookURL
    GuiControlGet, webhookURL,, WebhookEdit
    if (webhookURL = "")
    {
        AddLog("ไม่ได้ตั้งค่า Webhook URL → ข้ามการส่ง Discord")
        return
    }
    http := ComObjCreate("WinHttp.WinHttpRequest.5.1")
    http.Open("POST", webhookURL, false)
    http.SetRequestHeader("Content-Type", "application/json")
    msg := StrReplace(msg, """", "\""")
        data := "{""content"":""" msg """}"
    http.Send(data)
    AddLog("ส่งข้อความไป Discord: " msg)
}

; --- ฟังก์ชันตรวจ Hogyoku ---
CheckHogyoku() {
    global hogyokuImgs, imgVarHogyoku
    global hogyokuX1, hogyokuY1, hogyokuX2, hogyokuY2

    for index, img in hogyokuImgs {
        ImageSearch, hx, hy, %hogyokuX1%, %hogyokuY1%, %hogyokuX2%, %hogyokuY2%, *%imgVarHogyoku% %img%
        if (ErrorLevel = 0) {
            AddLog("เจอ Hogyoku (" img ") → ปิด Roblox และแจ้ง Discord")
            Process, Close, RobloxPlayerBeta.exe
            Sleep, 2000
            SendDiscord("มึงได้ HOGKYOKU BALL ไอ้สาสสสสสสสสสสส")
            return true
        }
    }
    return false
}

; --- UI ใหม่ ---
Gui, Font, s10, Segoe UI
Gui, Add, Text, x10 y0 w380 h20 Center, © 2025 Sukiii
; สถานะและปุ่มควบคุม
Gui, Add, GroupBox, x10 y10 w380 h70, ⚙️ การทำงาน
Gui, Add, Text, x20 y30 w200 h20 vStatusText, สถานะ: หยุดทำงาน
Gui, Add, Text, x20 y50 w200 h20 , Press F4 to Exit
Gui, Add, Button, x230 y25 w70 h30 gStartBot,  เริ่ม (F2)
Gui, Add, Button, x310 y25 w70 h30 gStopBot,  หยุด (F3)

; ตัวเลือก Slot
Gui, Add, GroupBox, x10 y90 w380 h60, 🎮 เลือก Slot
Gui, Add, Text, x20 y110 w120 h20, Slot ไหนจ๊ะ:
Gui, Add, DropDownList, x230 y108 w100 vClickslot Choose1, slot1|slot2|slot3|slot4

; ตัวเลือกเวลาหลัง Disconnect
Gui, Add, GroupBox, x10 y160 w380 h60, ⏳ หน่วงเวลา
Gui, Add, Text, x20 y180 w180 h20, รอกี่วิ หลัง Disconnect:
Gui, Add, DropDownList, x230 y178 w120 vDisconSleep Choose3, 10 วิ|1 นาที|5 นาที|30 นาที|1 ชม.

; Webhook
Gui, Add, GroupBox, x10 y230 w380 h60, 🌐 Discord Webhook
Gui, Add, Text, x20 y250 w80 h20, Webhook: 
Gui, Add, Edit, x100 y248 w280 h22 vWebhookEdit, %webhookURL%

; Log
Gui, Add, GroupBox, x10 y300 w380 h100, 📜 Log
Gui, Add, Edit, x20 y320 w360 h70 vLogBox ReadOnly -Wrap

; แสดงหน้าต่าง
Gui, Show, w400 h420, Roblox Queue Bot

AddLog("© 2025 Sukiii - All rights reserved")

return

; --- ปุ่มลัด ---
F2::Gosub, StartBot
F3::Gosub, StopBot
F4::
SaveWebhook()   ; 
ExitApp 
return

; =====================
StartBot:
if (isRunning)
    return
isRunning := true
GuiControl,, StatusText, สถานะ: กำลังทำงาน...
AddLog("เริ่มทำงานบอท")
SetTimer, BotLoop, 100
SetTimer, CheckHogyoku, 200   ; ✅ ตรวจ Hogyoku ทุก 0.2 วินาที
SetTimer, CheckTeleportFailed, 500 ; ✅ ตรวจ Teleport Failed ทุก 0.5 วินาที
SetTimer, CheckDisconnected, 500   ; ✅ ตรวจ Disconnected ทุก 0.5 วิ
SetTimer, CheckWaittime, 200   ; ✅ ตรวจ Waittime ทุก 0.2 วิ
SetTimer, CheckHogball, 200    ; ตรวจ Hogball ทุก 0.2 วิ
SetTimer, Checkrace, 200       ; ตรวจ race ทุก 0.2วิ

SetTimer, ClearRobloxLogs, 3600000  ; ทุก 1 ชั่วโมง
return

StopBot:
isRunning := false
GuiControl,, StatusText, สถานะ: หยุดทำงาน
AddLog("หยุดทำงานบอท")
SetTimer, BotLoop, Off
SetTimer, CheckHogyoku, Off
SetTimer, CheckTeleportFailed, Off
SetTimer, CheckDisconnected, Off
SetTimer, CheckWaittime, Off
SetTimer, CheckHogball, Off
SetTimer, Checkrace, Off
return

; =====================
BotLoop:
if (!isRunning)
    return

; --- หาภาพ queue ---
ImageSearch, qx, qy, %searchQueueX1%, %searchQueueY1%, %searchQueueX2%, %searchQueueY2%, *%imgVariation% %queueImg%
if (ErrorLevel = 0) {
    AddLog("พบปุ่ม Queue → คลิก")
    Click, %posQueueClickX%, %posQueueClickY%

    ; รอ 0.5 วิ ก่อนหา Stop Queuing
    AddLog("รอ 0.5 วินาที ก่อนตรวจสอบ Stop Queuing")
    Sleep, 500

    ; หา stopqueuing
    ImageSearch, sx, sy, 0, 0, A_ScreenWidth, A_ScreenHeight, *%imgVariation% %stopQueueImg%
    if (ErrorLevel = 0) {
        AddLog("พบปุ่ม Stop Queuing → กลับไปวนลูปใหม่")
        return
    } else {
        ; ไม่เจอ stop -> ลองคลิกใหม่ 3 ครั้ง
        attempts := 0
        Loop, 3 {
            attempts++
            AddLog("ไม่พบ Stop Queuing → ลองคลิกซ้ำ #" attempts)
            Click, %posQueueClickX%, %posQueueClickY%
            Sleep, 500
            ImageSearch, sx, sy, 0, 0, A_ScreenWidth, A_ScreenHeight, *%imgVariation% %stopQueueImg%
            if (ErrorLevel = 0) {
                AddLog("พบ Stop Queuing หลังพยายาม #" attempts)
                return
            }
        }

        ; ถ้ายังไม่เจอเลย -> reset
        AddLog("ไม่พบ Stop Queuing → ทำการ Reset")
        Click, %posReset1X%, %posReset1Y%
        Sleep, 1000
        Click, %posReset2X%, %posReset2Y%
        Sleep, 500

        ; เข้าหน้า matchmaking ใหม่
        FindMatchmakingAndSelectSlot()
    }
}
return

; =====================
CheckTeleportFailed:
if (!isRunning)
    return
ImageSearch, tx, ty, %disconX1%, %disconY1%, %disconX2%, %disconY2%, *%imgVarTeleportFailed% %teleportFailedImg%
if (ErrorLevel = 0) {
    AddLog("เจอ Teleport Failed → ปิด Roblox และเข้าใหม่")

    Process, Close, RobloxPlayerBeta.exe
    Sleep, 2000

        Run, %mapLink%
    Sleep, 10000

    FindMatchmakingAndSelectSlot()
}
return

; =====================
CheckHogball:
if (!isRunning)
    return

    ; ตรวจสอบภาพ Hogball
	ImageSearch, dx, dy, 622, 264, 966, 352, *100 %hogballImg%
    if (ErrorLevel = 0) {

    Process, Close, RobloxPlayerBeta.exe
    Sleep, 500
     AddLog("เจอ HOGBALL โว้ยยยยยยยยยยยยยยยยย")
     SendDiscord("มึงได้ HOGKYOKU BALL ไอ้สาสสสสสสสสสสส")
        ExitApp
}
return
;======================
Checkrace:
if (!isRunning)
    return

    ; ตรวจสอบภาพ race
	ImageSearch, rx, ry, 851, 135, 1084, 191, *75 %raceImg%
    if (ErrorLevel = 0) {
	AddLog("เจอrace เริ่มกด")
	SendEvent, {N down}
	Sleep, 50
	SendEvent, {N up}
	Sleep, 500

	SendEvent, {Y down}
	Sleep, 50
	SendEvent, {Y up}
	Sleep, 3000
	
	SendEvent, {1 down}
	Sleep, 50
	SendEvent, {1 up}
	Sleep, 2000

	SendEvent, {2 down}
	Sleep, 50
	SendEvent, {2 up}
	Sleep, 2000

	SendEvent, {4 down}
	Sleep, 50
	SendEvent, {4 up}
	Sleep, 2000

	SendEvent, {3 down}
	Sleep, 50
	SendEvent, {3 up}
	Sleep, 2000
	AddLog("กดหมดละสัส")
	Sleep, 10000
    }
return
;====================
CheckDisconnected:
if (!isRunning)
    return

    ; ตรวจสอบภาพ disconnected
    ImageSearch, dx, dy, %disconX1%, %disconY1%, %disconX2%, %disconY2%, *%imgVarDisconnected% %disconnectedImg%
    if (ErrorLevel = 0) {

    AddLog("เจอ disconected → ปิด Roblox และเข้าใหม่")

    Process, Close, RobloxPlayerBeta.exe
    
    ; อ่านค่าจาก DropDownList
    GuiControlGet, sleepOpt,, DisconSleep
    
    ; แปลงค่าเป็น ms
    if (sleepOpt = "10 วิ")
        sleepTime := 10000
    else if (sleepOpt = "1 นาที")
        sleepTime := 60000
    else if (sleepOpt = "5 นาที")
        sleepTime := 300000
    else if (sleepOpt = "30 นาที")
        sleepTime := 1800000
    else if (sleepOpt = "1 ชม.")
        sleepTime := 3600000
    else
        sleepTime := 30000   ; fallback

    AddLog("รอ " sleepTime " ms (" sleepOpt ") ก่อนเข้าเกมใหม่")
    Sleep, %sleepTime%

    Run, %mapLink%
    Sleep, 15000

    FindMatchmakingAndSelectSlot()
}
return
;======================

; --- เคลียร์ขยะของroblox ---  ลบ Log Roblox จากทุก path ที่เจอ
ClearRobloxLogs:

FileDelete, C:\Users\%A_UserName%\AppData\Local\Roblox\logs\*.*
FileDelete, %A_AppData%\Roblox\logs\*.*
FileDelete, %A_LocalAppData%\Roblox\logs\*.*

return

; =====================
; =====================
CheckWaittime:
if (!isRunning)
    return

; --- ตรวจหา menu3 ก่อน ---
ImageSearch, mx, my, %searchMenulistX1%, %searchMenulistY1%, %searchMenulistX2%, %searchMenulistY2%, *%imgVarWaittime% images\menu3.png
if (ErrorLevel = 0) {
    SkipWaittime("menu3.png")
    return
}

; --- ตรวจหา waittime ---
for index, img in waittimeImgs {
    ImageSearch, wx, wy, %posWaitX1%, %posWaitY1%, %posWait2X%, %posWait2Y%, *75 %img%
    if (ErrorLevel = 0) {
        AddLog("เจอ Waittime (" img ") → กด N และ Next")

        ; ส่งปุ่ม N
        AddLog("ส่งปุ่ม N → รอ 1s")
        SendEvent, {n down}
        Sleep, 50
        SendEvent, {n up}

        ; คลิก Next 2 ครั้ง
        Click, %posNextClickX%, %posNextClickY%
        Sleep, 1000
        Click, %posNextClickX%, %posNextClickY%
        Sleep, 1000
        AddLog("กด Next เรียบร้อย → กลับไป Loop หลัก")
        return
    }
}
return

; =====================
; --- ฟังก์ชันข้ามการตรวจ waittime ---
SkipWaittime(name) {
    AddLog("เจอ " name " → ข้ามการตรวจ Waittime ไป 1 นาที")
    SetTimer, CheckWaittime, Off
    SetTimer, ResumeWaittime, -60000
}

; --- ฟังก์ชันเปิดการตรวจ waittime กลับ ---
ResumeWaittime:
SetTimer, CheckWaittime, On
AddLog("ครบ 1 นาที → เปิดตรวจ Waittime ต่อ")
return


;======================
FindMatchmakingAndSelectSlot() {
    global imgVariation, matchmakingImg
    global posMatchClickX, posMatchClickY, posMatchClick2X, posMatchClick2Y
    global posMatchClick3X, posMatchClick3Y, posMatchClick4X, posMatchClick4Y
    global posReset2X, posReset2Y

    attempts := 0
    Loop {
        attempts++
        AddLog("พยายามหา Matchmaking ครั้งที่ #" attempts)
        Sleep, 1000
        ImageSearch, mx, my, 0, 0, A_ScreenWidth, A_ScreenHeight, *%imgVariation% %matchmakingImg%
        if (ErrorLevel = 0) {
            AddLog("พบหน้าจอ Matchmaking → กดเลือกโหมด")
            Click, %posMatchClickX%, %posMatchClickY%
            Sleep, 3000

            ; --- ตรวจสอบว่าผู้ใช้เลือก slot ไหน ---
            GuiControlGet, slot,, Clickslot
            if (slot = "slot1") {
                Click, %posMatchClickX%, %posMatchClickY%
                AddLog("คลิกครั้งที่สองที่ slot 1")
            } else if (slot = "slot2"){
                Click, %posMatchClick2X%, %posMatchClick2Y%
                AddLog("คลิกครั้งที่สองที่ slot 2")
            } else if (slot = "slot3"){
                Click, %posMatchClick3X%, %posMatchClick3Y%
                AddLog("คลิกครั้งที่สองที่ slot 3")
            } else if (slot = "slot4"){
                Click, %posMatchClick4X%, %posMatchClick4Y%
                AddLog("คลิกครั้งที่สองที่ slot 4")
            }
            break
        } else {
            Click, %posReset2X%, %posReset2Y%
        }

        if (attempts >= 99) {
            AddLog("พยายามหา Matchmaking เกิน 99 ครั้ง → หยุดความพยายาม")
            break
        }
    }
}

; --- ปิดโปรแกรมเมื่อปิดหน้าต่าง ---
GuiClose:
SaveWebhook()   ; ✅ เซฟก่อนออก
ExitApp
