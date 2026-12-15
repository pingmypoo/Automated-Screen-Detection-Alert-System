#Persistent
#SingleInstance force
SetTitleMatchMode, 2

macroRunning := false
SetTimer, UpdateStatus, 500

; GUI สถานะ
Gui, +AlwaysOnTop +ToolWindow -SysMenu
Gui, Font, s10 bold, Segoe UI
Gui, Add, Text, vStatusText w200 Center, หยุดอยู่
Gui, Show, x10 y10 NoActivate, Macro Status

; ปุ่มเริ่ม
j::
if (!macroRunning) {
    macroRunning := true
    SetTimer, RunMacro, 100
}
return

; ปุ่มหยุด
k::
macroRunning := false
SetTimer, RunMacro, Off
return

; ปุ่มปิด
l::
ExitApp
return

RunMacro:
if (macroRunning) {
    coords := [1,2,3,4,5,6,7,8,9,0]

    ; --- กด 2 ถึง 0 พร้อมคลิก (959, 389) ---
    Loop, % coords.Length() {
        key := coords[A_Index]
        MouseClick, left, 959, 389
        Sleep, 10
        SendEvent, %key%
        Sleep, 20
    }

    ; --- เปิดกระเป๋าด้วย ~ แบบ low-level ---
    SendTilde()
    Sleep, 40

    ; --- คลิก (664, 758) รัว ๆ 3 วินาที ---
    clickDuration := 1000
    interval := 20
    startTime := A_TickCount

    while (A_TickCount - startTime < clickDuration) {
        MouseClick, left, 664, 758
        Sleep, %interval%
    }

    ; --- ปิดกระเป๋าด้วย ~ อีกที ---
    SendTilde()
    Sleep, 20
}
return

; ฟังก์ชันส่งปุ่ม ~ แบบ Native
SendTilde() {
    ; รหัส virtual key ของ ~ คือ 0xC0
    vk := 0xC0
    scan := DllCall("MapVirtualKey", UInt, vk, UInt, 0)

    ; กดปุ่ม ~ ลง
    DllCall("keybd_event", UChar, vk, UChar, scan, UInt, 0, UInt, 0)
    Sleep, 20
    ; ปล่อยปุ่ม ~
    DllCall("keybd_event", UChar, vk, UChar, scan, UInt, 2, UInt, 0)
}

UpdateStatus:
GuiControl,, StatusText, % macroRunning ? "🔁 กำลังทำงาน..." : "⏹ หยุดอยู่"
return

GuiClose:
ExitApp
