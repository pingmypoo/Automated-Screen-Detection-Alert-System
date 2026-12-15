#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ---------------- ตั้งค่าพื้นฐาน ----------------
CHECK_INTERVAL_MS := 1500     ; ความถี่ในการสแกนจอ (มิลลิวินาที)
COOLDOWN_SEC := 60            ; กันสแปม: จะไม่แจ้งซ้ำภาพเดิมภายในกี่วินาที
IMAGE_VARIATION := 110        ; ค่าความคลาดเคลื่อนสี (0-255)

images := [
    {name: "Market",    path: A_ScriptDir . "\black_market.png"},
    {name: "Hunting",   path: A_ScriptDir . "\kure.png"},
    {name: "Himself",   path: A_ScriptDir . "\niko.png"},
    {name: "Ancient",   path: A_ScriptDir . "\pickle.png"},
    {name: "Lightning", path: A_ScriptDir . "\rei.png"},
    {name: "His",       path: A_ScriptDir . "\wandering.png"}
]

lastAlert := Map()
for img in images
    lastAlert[img.name] := 0

global IsRunning := false
global IsPaused := false
global SavedWebhookURL := "" 
global GdipToken := 0 
global INI_FILE := A_ScriptDir . "\config.ini" ; ไฟล์สำหรับเซฟตั้งค่า

; ---------------- เตรียม GDI+ สำหรับ Screen Capture ----------------
if (!GdipToken := StartupGDIPlus()) {
    MsgBox("ไม่สามารถเริ่มต้น GDI+ ได้! สคริปต์จะไม่สามารถจับภาพหน้าจอได้", "ผิดพลาด", 16)
    ExitApp()
}
OnExit(ShutdownGDIPlus)

; ---------------- สร้างหน้าต่าง UI ----------------
MyGui := Gui("+AlwaysOnTop -MaximizeBox -MinimizeBox", "Image Detect Notifier")
MyGui.SetFont("s10", "Segoe UI")

StatusText := MyGui.Add("Text", "w250 vStatusText cRed", "🔴 ระบบ: หยุด (กด J เพื่อเริ่ม)")
StatusText.SetFont("bold")

DetectText := MyGui.Add("Text", "w250 vDetectStatus cBlue y+5", "👁️ การตรวจจับ: รอการเริ่มทำงาน")
DetectText.SetFont("bold")

MyGui.Add("Text", "w250 y+10", "Discord Webhook URL:")

; อ่าน Webhook URL ที่เคยเซฟไว้ในรอบที่แล้ว (ถ้ามี)
loadedURL := ""
try loadedURL := IniRead(INI_FILE, "Settings", "WebhookURL", "")

; สร้างช่องกรอก และเอา URL ที่โหลดมาใส่รอไว้เลย
WebhookEdit := MyGui.Add("Edit", "w250 r2 vWebhookURL", loadedURL)

SaveBtn := MyGui.Add("Button", "w250 y+5 vSaveBtn", "💾 บันทึกและล็อค Webhook")
SaveBtn.OnEvent("Click", SaveWebhook)

MyGui.SetFont("s9")
MyGui.Add("Text", "w250 y+10", "⌨️ คีย์ลัด (Hotkeys):`n[ J ] = เริ่มทำงาน (Start)`n[ K ] = พัก/ทำต่อ (Pause/Resume)`n[ L ] = ปิดโปรแกรม (Exit)")

MyGui.Show("Hide")
MyGui.GetPos(&gX, &gY, &gW, &gH)
TargetX := A_ScreenWidth - gW - 20
TargetY := A_ScreenHeight - gH - 60
MyGui.Show("x" TargetX " y" TargetY " NoActivate")

; เปิดระบบดัน UI ให้อยู่บนสุดทุกๆ 0.5 วินาที
SetTimer(ForceAlwaysOnTop, 500)
ForceAlwaysOnTop() {
    if WinExist(MyGui.Hwnd)
        WinSetAlwaysOnTop(1, MyGui.Hwnd)
}

; ---------------- ฟังก์ชันบันทึก Webhook ----------------
SaveWebhook(*) {
    global SavedWebhookURL, INI_FILE
    url := Trim(MyGui["WebhookURL"].Text)
    
    if (url = "") {
        MsgBox("กรุณาใส่ Webhook URL ลงในช่องก่อนกดบันทึก!", "แจ้งเตือน", 48)
        return
    }
    
    SavedWebhookURL := url
    
    ; เซฟ URL ลงไฟล์ config.ini
    try IniWrite(url, INI_FILE, "Settings", "WebhookURL")
    
    MyGui["WebhookURL"].Enabled := false
    MyGui["SaveBtn"].Enabled := false
    MyGui["SaveBtn"].Text := "🔒 ล็อค Webhook แล้ว"
    
    ToolTip("บันทึก Webhook เรียบร้อย!")
    SetTimer(RemoveToolTip, -2000)
}

IsEditFocused() {
    try {
        focusedHwnd := ControlGetFocus("A")
        if (focusedHwnd) {
            ctrl := GuiCtrlFromHwnd(focusedHwnd)
            if (ctrl && ctrl.Type = "Edit")
                return true
        }
    }
    return false
}

; ---------------- Hotkeys ควบคุม ----------------
#HotIf !IsEditFocused()

j:: {
    global IsRunning, IsPaused, SavedWebhookURL
    
    if (SavedWebhookURL = "") {
        MsgBox("กรุณาใส่ Webhook URL และกดปุ่มบันทึกก่อนเริ่มทำงาน!", "แจ้งเตือน", 48)
        return
    }

    if IsRunning {
        ToolTip("สคริปต์กำลังทำงานอยู่แล้ว!")
        SetTimer(RemoveToolTip, -2000)
        return
    }
    
    IsRunning := true
    IsPaused := false
    UpdateSystemStatus("🟢 ระบบ: กำลังทำงาน", "Green")
    UpdateDetectStatus("⚪ กำลังสแกน... (ยังไม่เจอ)", "Blue")
    SetTimer(ScanScreen, CHECK_INTERVAL_MS)
}

k:: {
    global IsRunning, IsPaused
    if !IsRunning {
        ToolTip("ต้องกด J เพื่อเริ่มสคริปต์ก่อน!")
        SetTimer(RemoveToolTip, -2000)
        return
    }
    
    IsPaused := !IsPaused
    if IsPaused {
        UpdateSystemStatus("🟠 ระบบ: พัก (Paused)", "D58000")
        UpdateDetectStatus("⏸️ หยุดพักการสแกน", "Gray")
    } else {
        UpdateSystemStatus("🟢 ระบบ: กำลังทำงาน", "Green")
        UpdateDetectStatus("⚪ กำลังสแกน... (ยังไม่เจอ)", "Blue")
    }
}

l:: ExitApp()

#HotIf

; ---------------- ฟังก์ชันอัปเดตสถานะ UI ----------------
UpdateSystemStatus(text, color) {
    MyGui["StatusText"].Text := text
    MyGui["StatusText"].SetFont("c" . color)
}

UpdateDetectStatus(text, color) {
    MyGui["DetectStatus"].Text := "👁️ การตรวจจับ: " . text
    MyGui["DetectStatus"].SetFont("c" . color)
}

RemoveToolTip(*) => ToolTip()

; ---------------- ลูปตรวจจับหลัก ----------------
ScanScreen() {
    global IsPaused, images, lastAlert, IMAGE_VARIATION, COOLDOWN_SEC
    
    if IsPaused
        return

    foundAny := false
    foundNames := ""

    for img in images {
        if !FileExist(img.path) {
            continue
        }
        try {
            FoundX := 0, FoundY := 0
            ; ใส่ *Trans00FF00 เพื่อลบพื้นหลังสีเขียวสะท้อนแสงออกจากการค้นหา
            ok := ImageSearch(&FoundX, &FoundY, 0, 0, A_ScreenWidth, A_ScreenHeight, "*Trans00FF00 *" . IMAGE_VARIATION . " " . img.path)
            
            if ok {
                foundAny := true
                if (foundNames != "")
                    foundNames .= ", "
                foundNames .= img.name

                nowTime := A_TickCount
                if (nowTime - lastAlert[img.name] > COOLDOWN_SEC * 1000) {
                    lastAlert[img.name] := nowTime
                    
                    ; 1) สร้างโฟลเดอร์ screen ถ้ายังไม่มี
                    screenFolder := A_ScriptDir . "\screen"
                    if !DirExist(screenFolder) {
                        DirCreate(screenFolder)
                    }

                    ; 2) จับภาพหน้าจอไปไว้ในโฟลเดอร์ screen
                    screenshotFile := screenFolder . "\screenshot.jpg"
                    if (!CaptureScreenToFile(screenshotFile)) {
                        ToolTip("ไม่สามารถจับภาพหน้าจอได้!")
                        SetTimer(RemoveToolTip, -2000)
                        continue
                    }
                    
                    ; 3) ส่ง Discord Webhook พร้อมภาพ
                    SendDiscordWebhook(img.name, FoundX, FoundY, screenshotFile, screenFolder)
                    ToolTip("Detected: " . img.name . " at " . FoundX . "," . FoundY . " (พร้อมภาพ)")
                    SetTimer(RemoveToolTip, -2000)
                }
            }
        } catch as e {
            ; ข้าม Error
        }
    }

    if foundAny {
        UpdateDetectStatus("🟢 เจอแล้ว! (" . foundNames . ")", "Green")
    } else {
        UpdateDetectStatus("⚪ กำลังสแกน... (ยังไม่เจอ)", "Blue")
    }
}

; ---------------- ฟังก์ชันส่ง Discord Webhook พร้อมภาพ ----------------
SendDiscordWebhook(imageName, x, y, screenshotFile, workingDir) {
    global SavedWebhookURL
    if (SavedWebhookURL = "")
        return
    
    try {
        msg := "🔔 ตรวจพบภาพ: **" . imageName . "** ที่ตำแหน่ง (" . x . ", " . y . ") เวลา " . FormatTime(A_Now, "yyyy-MM-dd HH:mm:ss")
        curlCmd := 'curl.exe -s -k -F "content=' . msg . '" -F "file=@screenshot.jpg" "' . SavedWebhookURL . '"'
        RunWait(curlCmd, workingDir, "Hide")
    } catch as e {
        ToolTip("Webhook error: " . e.Message)
        SetTimer(RemoveToolTip, -3000)
    } finally {
        if (FileExist(screenshotFile))
            FileDelete(screenshotFile)
    }
}

; ---------------- ฟังก์ชันจับภาพหน้าจอ (GDI+) ----------------
CaptureScreenToFile(filename, format := "jpeg", quality := 75) {
    width := A_ScreenWidth
    height := A_ScreenHeight

    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    cdc := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
    hbm := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", width, "Int", height, "Ptr")
    DllCall("SelectObject", "Ptr", cdc, "Ptr", hbm)
    DllCall("BitBlt", "Ptr", cdc, "Int", 0, "Int", 0, "Int", width, "Int", height, "Ptr", hdc, "Int", 0, "Int", 0, "Int", 0x00CC0020)
    DllCall("DeleteDC", "Ptr", cdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)

    DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", 0, "Ptr*", &pBitmap := 0)
    
    clsid := Buffer(16)
    if (format = "jpeg") {
        if (!GetEncoderClsid("image/jpeg", clsid)) {
            DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
            DllCall("DeleteObject", "Ptr", hbm)
            return false
        }
    } else {
        if (!GetEncoderClsid("image/png", clsid)) {
            DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
            DllCall("DeleteObject", "Ptr", hbm)
            return false
        }
    }

    result := DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", filename, "Ptr", clsid, "Ptr", 0)
    
    DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
    DllCall("DeleteObject", "Ptr", hbm)

    return (result = 0)
}

; ---------------- ฟังก์ชันเสริม GDI+ ----------------
StartupGDIPlus() {
    global GdipToken
    if (GdipToken)
        return GdipToken
    
    DllCall("LoadLibrary", "Str", "gdiplus.dll")
    
    struct_GdiplusStartupInput := Buffer(20, 0)
    NumPut("UInt", 1, struct_GdiplusStartupInput, 0)

    result := DllCall("gdiplus\GdiplusStartup", "Ptr*", &token := 0, "Ptr", struct_GdiplusStartupInput, "Ptr", 0)
    if (result != 0)
        return 0
    GdipToken := token
    return token
}

ShutdownGDIPlus(*) {
    global GdipToken
    if (!GdipToken)
        return
    DllCall("gdiplus\GdiplusShutdown", "Ptr", GdipToken)
    DllCall("FreeLibrary", "Str", "gdiplus.dll")
    GdipToken := 0
}

GetEncoderClsid(mime_type, pClsid) {
    DllCall("gdiplus\GdipGetImageEncodersSize", "UInt*", &numEncoders := 0, "UInt*", &size := 0)
    if (size = 0)
        return false
        
    encoders := Buffer(size)
    DllCall("gdiplus\GdipGetImageEncoders", "UInt", numEncoders, "UInt", size, "Ptr", encoders)
    
    structSize := 48 + 7 * A_PtrSize 
    mimeTypeOffset := 32 + 4 * A_PtrSize 
    
    Loop numEncoders {
        offset := (A_Index - 1) * structSize
        pMimeType := NumGet(encoders, offset + mimeTypeOffset, "Ptr")
        
        if (pMimeType) {
            str := StrGet(pMimeType, "UTF-16")
            if (str = mime_type) {
                DllCall("RtlMoveMemory", "Ptr", pClsid, "Ptr", encoders.Ptr + offset, "Ptr", 16)
                return true
            }
        }
    }
    return false
}