#SingleInstance Force
#Persistent
SetBatchLines, -1
CoordMode, Pixel
CoordMode, Mouse

; --- ตั้งค่ารูปภาพ ---
purpleImg := "images\purple.png"   

; --- ตั้งค่าพิกัดตรวจจับ ---
x1 := 1207
y1 := 58
x2 := 1248
y2 := 70

; ค่าเริ่มต้น
global holdTime := 600000   ; ms
global isRunning := false

; --- UI ---
Gui, Add, Text,, เลือกเวลากดค้าง (วินาที):
Gui, Add, Button, gStartLoop w100, เริ่มทำงาน
Gui, Add, Button, gStopLoop w100, หยุดทำงาน
Gui, Add, Text, vStatusText w200, สถานะ: ❌ หยุดอยู่
Gui, Show,, Macro Settings
return

; --- Hotkeys ---
j::   ; เริ่ม
    Gosub, StartLoop
return

k::   ; หยุด
    Gosub, StopLoop
return

l::   ; ออก
    ExitApp
return

StartLoop:
    Gui, Submit, NoHide
    SetTimer, CheckPurple, 100   ; ตรวจทุก 0.1 วินาที
    SetTimer, ClearRobloxJunk, 1800000   ; เคลียร์ขยะ 30นาที
    isRunning := true
    GuiControl,, StatusText, สถานะ: ✅ กำลังทำงาน
return

StopLoop:
    SetTimer, CheckPurple, Off
    SetTimer, ClearRobloxJunk, Off
    isRunning := false
    GuiControl,, StatusText, สถานะ: ❌ หยุดอยู่
return

CheckPurple:
    if (!isRunning)
        return

    ImageSearch, FoundX, FoundY, x1, y1, x2, y2, %purpleImg%
    if (ErrorLevel = 0) {
        SendEvent {r down}
        startTime := A_TickCount
        Loop {
            ; ตรวจหาสีดำในพื้นที่ 576,56 ถึง 728,72
            PixelSearch, blackX, blackY, 576, 56, 728, 72, 0x000000, 3, Fast
            if (ErrorLevel = 0) {
                SendEvent {r up}
                break
            }
            ; --- Timeout auto-release ---
            if (A_TickCount - startTime > holdTime) {
                SendEvent {r up}
                break
            }
            Sleep, 50
        }
    }
return

; --- เคลียร์ไฟล์ Roblox ---
ClearRobloxJunk:
    robloxPath := A_LocalAppData . "\Roblox"
    FileRemoveDir, %robloxPath%\logs, 1
    FileRemoveDir, %robloxPath%\http, 1
    FileRemoveDir, %robloxPath%\cache, 1
return

GuiClose:
ExitApp
