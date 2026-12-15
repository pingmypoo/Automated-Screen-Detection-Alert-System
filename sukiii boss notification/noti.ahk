#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

#Include FindText.ahk

CHECK_INTERVAL_MS := 100
COOLDOWN_SEC := 60

images := [
    {name: "kure",    text: "|<>**22$69.500000000000c000057U000500000cY0000c000054U0005z+5LzjxznzUcBEeUk5+1UI4we5LnjdDAyUgpEenJ5/BgI52e5I+cdEh2UcJEeVJ5+5cI52e5I+cdEh2UcJNeVJZ+5go52dtI+bdEgwccJ0eVI5+5k452bzI+TdEfyc000000000sI0000000005yU000000000U4U000000007zY"},
    {name: "Niko",    text: "|<>**50$64.s00000003XuUD000000+Me0Y000000dCc2E000002ZWzjTztzby+re3dEUw3kAe2baYwtjWSGhunOKKKUPB+I+5dFFPyjodEcKZ55kC0GZ2VOIIJzPz+I+5dFFO5gIdEcKZ55jqTGxSVOIIL0w3ApS7tllryTsTrU"},
    {name: "Pickle",  text: "|<>**50$67.1k0003k00000g00018000+0m0000Y00050JXzbySzlzyw+FES1ekAcA29cbaTJHmHnj5KKPMefB/BI6h+5c1JyZ2e2yp2o0e0GVJ30+VO0JTtEeVTpEhWegIcJMc/cKTJHuI+bI6o/UOg3+5Mi1y7Ttnz73bs"},
    {name: "Rei",     text: "|<>**50$63.000000000C00003k0001E0000G0000+00002E0001EDwzzzkzyDu30p6WiBUP0ELubnrFPxLu3zJWmfPNelEM2cIJevxI+2zJ2WZr0+VEI+cIIrfzI+2XJ2WWhMenELmcIIP/xLmv1J2WXNUP1JDysQQC7yDyw"},
    {name: "reward",  text: "|<>**50$56.00000000DVzU000003MEA000000q41U00000AVCTzzzyzzMGbXaNUtA64taNaTa2NV0taFhtbbMHC1Z/sNNq4nbwEtaKRVCNz6+NYaMGXXFamNAK7jzrzjzlzU000000000000000000U"}
]

lastAlert := Map()
for img in images
    lastAlert[img.name] := 0

global IsRunning := false
global IsPaused := false
global SavedWebhookURL := "" 
global SavedUserID := ""
global GdipToken := 0 
global INI_FILE := A_ScriptDir . "\config.ini"

if (!GdipToken := StartupGDIPlus()) {
    MsgBox("ไม่สามารถเริ่มต้น GDI+ ได้!", "ผิดพลาด", 16)
    ExitApp()
}
OnExit(ShutdownGDIPlus)

MyGui := Gui("+AlwaysOnTop -MaximizeBox -MinimizeBox", "FindText Detect Notifier")
MyGui.SetFont("s10", "Segoe UI")

StatusText := MyGui.Add("Text", "w250 vStatusText cRed", "🔴 ระบบ: หยุด (กด J เพื่อเริ่ม)")
StatusText.SetFont("bold")

DetectText := MyGui.Add("Text", "w250 vDetectStatus cBlue y+5", "👁️ การตรวจจับ: รอการเริ่มทำงาน")
DetectText.SetFont("bold")

MyGui.Add("Text", "w250 y+10", "Discord Webhook URL:")

loadedURL := ""
loadedUser := ""
try loadedURL := IniRead(INI_FILE, "Settings", "WebhookURL", "")
try loadedUser := IniRead(INI_FILE, "Settings", "UserId", "")

WebhookEdit := MyGui.Add("Edit", "w250 r2 vWebhookURL", loadedURL)

MyGui.Add("Text", "w250 y+5", "Discord User ID (สำหรับ Ping):")
UserEdit := MyGui.Add("Edit", "w250 vUserId", loadedUser)

SaveBtn := MyGui.Add("Button", "w250 y+5 vSaveBtn", "💾 บันทึกและล็อคค่าทั้งหมด")
SaveBtn.OnEvent("Click", SaveSettings)

if (loadedURL != "") {
    SavedWebhookURL := loadedURL
    SavedUserID := loadedUser
    WebhookEdit.Enabled := false
    UserEdit.Enabled := false
    SaveBtn.Enabled := false
    SaveBtn.Text := "🔒 ล็อคค่าเรียบร้อยแล้ว"
}

MyGui.SetFont("s9")
MyGui.Add("Text", "w250 y+10", "⌨️ คีย์ลัด (Hotkeys):`n[ J ] = เริ่มทำงาน (Start)`n[ K ] = พัก/ทำต่อ (Pause/Resume)`n[ L ] = ปิดโปรแกรม (Exit)")

MyGui.Show("Hide")
MyGui.GetPos(&gX, &gY, &gW, &gH)
TargetX := A_ScreenWidth - gW - 20
TargetY := A_ScreenHeight - gH - 60
MyGui.Show("x" TargetX " y" TargetY " NoActivate")

SetTimer(ForceAlwaysOnTop, 500)
ForceAlwaysOnTop() {
    if WinExist(MyGui.Hwnd)
        WinSetAlwaysOnTop(1, MyGui.Hwnd)
}

SaveSettings(*) {
    global SavedWebhookURL, SavedUserID, INI_FILE
    url := Trim(MyGui["WebhookURL"].Text)
    uid := Trim(MyGui["UserId"].Text)
    
    if (url = "") {
        MsgBox("กรุณาใส่ Webhook URL!", "แจ้งเตือน", 48)
        return
    }
    
    SavedWebhookURL := url
    SavedUserID := uid
    
    try {
        IniWrite(url, INI_FILE, "Settings", "WebhookURL")
        IniWrite(uid, INI_FILE, "Settings", "UserId")
    }
    
    MyGui["WebhookURL"].Enabled := false
    MyGui["UserId"].Enabled := false
    MyGui["SaveBtn"].Enabled := false
    MyGui["SaveBtn"].Text := "🔒 ล็อคค่าเรียบร้อยแล้ว"
    
    ToolTip("บันทึกข้อมูลเรียบร้อย!")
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

#HotIf !IsEditFocused()

j:: {
    global IsRunning, IsPaused, SavedWebhookURL
    
    if (SavedWebhookURL = "") {
        MsgBox("กรุณาใส่ Webhook URL ก่อนเริ่มทำงาน!", "แจ้งเตือน", 48)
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
    UpdateDetectStatus("⚪ กำลังสแกน...", "Blue")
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
        UpdateDetectStatus("⚪ กำลังสแกน...", "Blue")
    }
}

l:: ExitApp()

#HotIf

UpdateSystemStatus(text, color) {
    MyGui["StatusText"].Text := text
    MyGui["StatusText"].SetFont("c" . color)
}

UpdateDetectStatus(text, color) {
    MyGui["DetectStatus"].Text := "👁️ การตรวจจับ: " . text
    MyGui["DetectStatus"].SetFont("c" . color)
}

RemoveToolTip(*) => ToolTip()

ScanScreen() {
    global IsPaused, images, lastAlert, COOLDOWN_SEC
    
    if IsPaused
        return

    foundAny := false
    foundNames := ""

    for img in images {
        try {
            FoundX := 0, FoundY := 0
            ok := FindText(&FoundX, &FoundY, 0, 0, A_ScreenWidth, A_ScreenHeight, 0, 0, img.text)
            
            if ok {
                foundAny := true
                if (foundNames != "")
                    foundNames .= ", "
                foundNames .= img.name

                nowTime := A_TickCount
                if (nowTime - lastAlert[img.name] > COOLDOWN_SEC * 1000) {
                    lastAlert[img.name] := nowTime
                    
                    screenFolder := A_ScriptDir . "\screen"
                    if !DirExist(screenFolder) {
                        DirCreate(screenFolder)
                    }

                    screenshotFile := screenFolder . "\screenshot.jpg"
                    if (!CaptureScreenToFile(screenshotFile)) {
                        continue
                    }
                    
                    SendDiscordWebhook(img.name, FoundX, FoundY, screenshotFile, screenFolder)
                    ToolTip("Detected: " . img.name)
                    SetTimer(RemoveToolTip, -2000)
                }
            }
        } catch as e {
        }
    }

    if foundAny {
        UpdateDetectStatus("🟢 เจอแล้ว! (" . foundNames . ")", "Green")
    } else {
        UpdateDetectStatus("⚪ กำลังสแกน...", "Blue")
    }
}

SendDiscordWebhook(imageName, x, y, screenshotFile, workingDir) {
    global SavedWebhookURL, SavedUserID
    if (SavedWebhookURL = "")
        return
    
    try {
        mentionText := (SavedUserID != "") ? "<@" . SavedUserID . "> " : ""
        msg := mentionText . "🔔 ตรวจพบ: **" . imageName . "** ที่ตำแหน่ง (" . x . ", " . y . ") เวลา " . FormatTime(A_Now, "yyyy-MM-dd HH:mm:ss")
        
        whr := ComObject("WinHttp.WinHttpRequest.5.1")
        whr.Open("POST", SavedWebhookURL, false)
        whr.SetRequestHeader("Content-Type", "application/json")
        
        jsonBody := '{"content": "' . StrReplace(msg, '"', '\"') . '"}'
        
        whr.Send(jsonBody)
        
        ToolTip("ส่ง Webhook เข้า Discord สำเร็จ!")
        SetTimer(RemoveToolTip, -2000)
        
    } catch as e {
        MsgBox("ส่ง Webhook ไม่สำเร็จ! Error: " . e.Message, "Discord Error", 16)
    } finally {
        if (FileExist(screenshotFile))
            FileDelete(screenshotFile)
    }
}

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
    if (!GetEncoderClsid("image/jpeg", clsid)) {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
        DllCall("DeleteObject", "Ptr", hbm)
        return false
    }

    result := DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", filename, "Ptr", clsid, "Ptr", 0)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
    DllCall("DeleteObject", "Ptr", hbm)

    return (result = 0)
}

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