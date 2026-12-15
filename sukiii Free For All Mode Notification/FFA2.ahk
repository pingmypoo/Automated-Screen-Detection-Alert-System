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
CoordList := [465, 277, 446, 750, 1442, 274, 1510, 875]
ImageFiles := ["B.png", "C.png", "D.png", "Z.png"]
AlertSound := "alert.mp3"
WaitTime := 60000
ClickIndex := 1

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
        SetTimer, MacroLoop, 1000    ; คลิกทุก 1 วินาที
        SetTimer, SpaceLoop, 500     ; กด Space ทุก 0.5 วินาที
    } Else {
        SetTimer, MacroLoop, Off
        SetTimer, SpaceLoop, Off
        GuiControl,, StatusText, สถานะ: **หยุดทำงาน** (F8)
        Gui, Show, AutoSize NoActivate, Macro Status
        ClickIndex := 1
    }
Return

F9::ExitApp

; -------------------------------------------------------------------------
; Macro Loop (คลิกพิกัด + ตรวจจับภาพ)
; -------------------------------------------------------------------------
MacroLoop:
    ; ตรวจจับภาพ
    Loop, % ImageFiles.MaxIndex()
    {
        CurrentImage := ImageFiles[A_Index]
        ImageSearch, FoundX, FoundY, 0, 0, A_ScreenWidth, A_ScreenHeight, *30 %CurrentImage%
        If (!ErrorLevel)
        {
            SetTimer, MacroLoop, Off
            SetTimer, SpaceLoop, Off
            GuiControl,, StatusText, สถานะ: ⚠️ **เจอภาพ %CurrentImage%**
            Gui, Show, AutoSize NoActivate, Macro Status
            SoundPlay, %AlertSound%
            Sleep, 100

            ; รอ 1 นาที
            LoopTime := WaitTime / 1000
            Loop, %LoopTime% {
                If (!MacroRunning)
                    Return
                RemainingTime := LoopTime - A_Index
                GuiControl,, StatusText, สถานะ: ⚠️ **รอ %RemainingTime% วินาที...**
                Gui, Show, AutoSize NoActivate, Macro Status
                Sleep, 1000
            }

            ; กลับมาทำงานต่อ
            ClickIndex := 1
            GuiControl,, StatusText, สถานะ: **กำลังทำงาน** (F8)
            Gui, Show, AutoSize NoActivate, Macro Status
            SetTimer, MacroLoop, 1000
            SetTimer, SpaceLoop, 500
            Return
        }
    }

    ; คลิกพิกัด
    X := CoordList[ClickIndex * 2 - 1]
    Y := CoordList[ClickIndex * 2]

    GuiControl,, StatusText, สถานะ: **คลิก %ClickIndex%** (%X%, %Y%)
    Gui, Show, AutoSize NoActivate, Macro Status

    Click, %X%, %Y%
    Sleep, 500
    SendEvent {Space}

    If (ClickIndex < 4)
        ClickIndex++
    Else
        ClickIndex := 1
Return

; -------------------------------------------------------------------------
; Space Loop (กด Space ทุก 0.5 วินาที ตลอดเวลา)
; -------------------------------------------------------------------------
SpaceLoop:
    SendEvent, {Space}
Return

; -------------------------------------------------------------------------
; GUI Functions
; -------------------------------------------------------------------------
TestSound:
    SoundPlay, %AlertSound%
Return

GuiClose:
ExitApp
