#NoEnv
#SingleInstance, Force
SetWorkingDir, %A_ScriptDir%
CoordMode, Mouse, Screen
CoordMode, Pixel, Screen
SetBatchLines, -1
Process, Priority,, High

; -------------------------------------------------------------------------
; Global Variables
; -------------------------------------------------------------------------
MacroRunning := 0
; พิกัดที่ใช้คลิก (X, Y)
ClickX := 138
ClickY := 37
; ไฟล์ภาพที่ใช้ตรวจจับ
ImageFiles := ["B.png", "C.png", "D.png", "Z.png" ,"FULL.png"]
AlertSound := "alert.mp3"
WaitTime := 60000 ; 60 วินาที

; -------------------------------------------------------------------------
; GUI (สถานะมุมขวาล่าง)
; -------------------------------------------------------------------------
Gui, New, +AlwaysOnTop -Caption +ToolWindow +E0x08000000
Gui, Color, 000000
Gui, Font, S10 CFFFF00
Gui, Add, Text, vStatusText BackgroundTrans , สถานะ: **หยุดทำงาน** (F8)
Gui, Add, Button, gTestSound w100 h25 , ทดสอบเสียง

Gui, Show, AutoSize NoActivate, Macro Status
WinGetPos,,, GuiW, GuiH, Macro Status ahk_class AutoHotkeyGUI
ScreenW := A_ScreenWidth
ScreenH := A_ScreenHeight
TargetX := ScreenW - GuiW - 20
TargetY := ScreenH - GuiH - 20
WinMove, Macro Status ahk_class AutoHotkeyGUI,, %TargetX%, %TargetY%

; -------------------------------------------------------------------------
; Hotkey
; -------------------------------------------------------------------------
F8::
    MacroRunning := !MacroRunning
    If (MacroRunning) {
        GuiControl,, StatusText, สถานะ: **กำลังทำงาน** (F8)
        Gui, Show, AutoSize NoActivate, Macro Status
        SetTimer, MacroLoop, 1000    ; คลิกและตรวจจับภาพทุก 1 วินาที
    } Else {
        SetTimer, MacroLoop, Off
        GuiControl,, StatusText, สถานะ: **หยุดทำงาน** (F8)
        Gui, Show, AutoSize NoActivate, Macro Status
    }
Return

F9::ExitApp

; -------------------------------------------------------------------------
; Macro Loop (คลิกพิกัดคงที่ + ตรวจจับภาพ)
; -------------------------------------------------------------------------
MacroLoop:
    ; (1) ตรวจจับภาพ
    Loop, % ImageFiles.MaxIndex()
    {
        CurrentImage := ImageFiles[A_Index]
        ImageSearch, FoundX, FoundY, 0, 0, A_ScreenWidth, A_ScreenHeight, *30 %CurrentImage%
        
        If (!ErrorLevel) ; ถ้าเจอภาพ
        {
            ; **หยุดการทำงานของ Timer ชั่วคราว**
            SetTimer, MacroLoop, Off
            
            GuiControl,, StatusText, สถานะ: ⚠️ **เจอภาพ %CurrentImage%**
            Gui, Show, AutoSize NoActivate, Macro Status
            SoundPlay, %AlertSound%
            Sleep, 100

            ; **รอ 1 นาที (60 วินาที)**
            LoopTime := WaitTime / 1000
            Loop, %LoopTime% {
                If (!MacroRunning) ; ตรวจสอบว่าผู้ใช้กด F8 หยุดไปก่อนหรือไม่
                    Return
                RemainingTime := LoopTime - A_Index
                GuiControl,, StatusText, สถานะ: ⚠️ **รอ %RemainingTime% วินาที...**
                Gui, Show, AutoSize NoActivate, Macro Status
                Sleep, 1000
            }

            ; **กลับมาทำงานต่อ**
            GuiControl,, StatusText, สถานะ: **กำลังทำงาน** (F8)
            Gui, Show, AutoSize NoActivate, Macro Status
            SetTimer, MacroLoop, 1000
            Return
        }
    }

    ; (2) คลิกพิกัด (จะทำต่อเมื่อไม่เจอภาพใดๆ)
    GuiControl,, StatusText, สถานะ: **กำลังคลิก** (%ClickX%, %ClickY%)
    Gui, Show, AutoSize NoActivate, Macro Status

    Click, %ClickX%, %ClickY%
    ; ไม่ต้องมี Sleep หรือ SendEvent {Space} เพิ่มเติม เพราะ Timer จะทำงานซ้ำใน 1 วินาทีถัดไป
Return

; -------------------------------------------------------------------------
; GUI Functions
; -------------------------------------------------------------------------
TestSound:
    SoundPlay, %AlertSound%
Return

GuiClose:
ExitApp