<div align="center">

<!-- Header Banner -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f766e,50:10b981,100:0284c7&height=190&section=header&text=Automated%20Screen%20Detection%20%26%20Alert%20System&fontSize=32&fontColor=ffffff&animation=fadeIn&fontAlignY=36&desc=Real-Time%20Visual%20Recognition%20%E2%80%A2%20Win32%20GDI%2B%20Capture%20%E2%80%A2%20Desktop%20State%20Automation%20%E2%80%A2%20Discord%20Webhooks&descAlignY=58&descSize=14" width="100%" alt="Automated Screen Detection & Alert System Banner" />

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows_10%2F11-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Windows" />
  <img src="https://img.shields.io/badge/AutoHotkey-v2.0_%26_v1.1-10b981?style=for-the-badge&logo=autohotkey&logoColor=white" alt="AutoHotkey" />
  <img src="https://img.shields.io/badge/Graphics_API-Win32_GDI%2B-0284c7?style=for-the-badge" alt="GDI+" />
  <img src="https://img.shields.io/badge/PowerShell-Build_%26_Webhook-5391FE?style=for-the-badge&logo=powershell&logoColor=white" alt="PowerShell" />
  <img src="https://img.shields.io/badge/Alerts-Discord_Webhook-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Discord Webhook" />
</p>

<p align="center">
  <b>ชุดเครื่องมือตรวจจับภาพและเหตุการณ์บนหน้าจอแบบเรียลไทม์ พร้อมระบบแจ้งเตือนอัตโนมัติผ่าน Discord Webhook และระบบควบคุมการทำงานแบบ State-Driven บน Windows</b><br/>
  <i>A modular Windows desktop utility suite combining real-time screen pattern recognition, native Win32/GDI+ screen capture, anti-spam cooldown throttling, Always-on-Top HUD/GUIs, and automated Discord Webhook alerting.</i>
</p>

</div>

---

## 📌 Overview | ภาพรวมโปรเจกต์

**Automated Screen Detection & Alert System** คือโปรเจกต์ด้าน **Desktop Automation & Visual Event Monitoring** บนระบบปฏิบัติการ Windows ที่พัฒนาขึ้นเพื่อตรวจจับภาพ ข้อความ พิกัดสี และสถานะของ UI บนหน้าจอแบบเรียลไทม์ (Real-Time Screen Monitoring) โดยไม่ต้องพึ่งพา External Vision Libraries ขนาดใหญ่ แต่ใช้การเรียกใช้งาน **FindText**, **ImageSearch / PixelSearch** และ **Win32 GDI+ (`gdiplus.dll`)** ระดับ Low-Level โดยตรง เพื่อความเร็วในการสแกนระดับมิลลิวินาทีและใช้ทรัพยากรเครื่องต่ำ

เมื่อตรวจพบเป้าหมายหรือเงื่อนไขที่กำหนด ระบบจะจัดการแจ้งเตือนและตอบสนองอัตโนมัติ ไม่ว่าจะเป็นการแคปหน้าจอส่งเข้า **Discord Webhook** (พร้อมแนบรูปภาพ พิกัด เวลา และ `<@UserID>` Mention), การแจ้งเตือนด้วยเสียงและหน้าต่าง **Always-on-Top HUD**, ระบบป้องกันการแจ้งเตือนซ้ำ (**Cooldown Throttling**), ไปจนถึงระบบตัดสินใจอัตโนมัติแบบ **State Machine** และสคริปต์ **PowerShell Build Pipeline** สำหรับคอมไพล์เป็นไฟล์ `.exe`

---

## ✨ Key Technical Features | จุดเด่นทางเทคนิค

- 🔍 **Multi-Layer Screen Recognition Engine**
  - **FindText ASCII Pattern Matching:** ตรวจจับข้อความและไอคอนความเร็วสูง (`100 ms` polling loop) โดยแปลง Bitmap เป็นข้อความต้นแบบในโค้ดโดยตรง ไม่ต้องใช้ไฟล์ภาพแยก
  - **Adaptive Template `ImageSearch`:** รองรับค่าความคลาดเคลื่อนสี (`Color Variation`) พร้อมชุดเทมเพลตย่อขนาด (`*_fast.png`) เพื่อลดเวลาค้นหาบนหน้าจอความละเอียดสูง
  - **Spatial Heuristic & `PixelSearch` Pre-Gating:** ตรวจสอบขอบเขต UI และค่าสี RGB เฉพาะจุด (เช่น แถบสถานะ, กรอบการ์ด, ระดับความยาก) พร้อมวาดกรอบ **Live Hollow Detection Overlay** แสดงตำแหน่งที่ตรวจพบบนหน้าจอจริง
- 📸 **Zero-Dependency Win32 & GDI+ Screen Capture**
  - เรียกใช้ `DllCall` ไปยัง `gdi32.dll` (`BitBlt`, `CreateCompatibleBitmap`) และ `gdiplus.dll` (`GdipCreateBitmapFromHBITMAP`, `GdipSaveImageToFile`) เพื่อจับภาพหน้าจอและเข้ารหัสไฟล์ JPEG/PNG ในหน่วยความจำโดยตรง
- 🔔 **Discord Webhook & Local Alert Pipeline**
  - ส่งการแจ้งเตือนแบบเรียลไทม์ผ่าน `WinHttp.WinHttpRequest.5.1` และ **PowerShell** (`multipart/form-data` สำหรับแนบภาพสกรีนช็อต) พร้อมระบุชื่อเป้าหมาย พิกัด `(X, Y)` เวลาที่พบ และการ Ping ผู้ใช้ (`<@UserID>`)
  - มีระบบ **Per-Target Cooldown Map** (เช่น `60s` throttling) ป้องกันการสแปม Webhook ซ้ำเมื่อภาพเดิมยังค้างอยู่บนหน้าจอ รวมถึงระบบแจ้งเตือนด้วยเสียง (`alert.mp3`)
- 🖥️ **Always-on-Top GUI & Persistent INI Profiles**
  - หน้าต่างควบคุมแบบ `Always-on-Top` (`NoActivate`) แสดงสถานะการทำงานแบบสด รองรับสองภาษา (**TH / EN**), ระบบล็อกค่าตั้งค่า และบันทึก/โหลดโปรไฟล์แยกตามไฟล์ `.ini`
- ⚙️ **Automated PowerShell Build & Packaging Pipeline**
  - สคริปต์ `build_exe.ps1` สำหรับตัดคอมเมนต์ ปรับแต่งโค้ด (Identifier Obfuscation) ฝังระบบตรวจสอบสิทธิ์เครื่อง (`HWID` แบบ Local & Online) และคอมไพล์เป็นไฟล์ `.exe` แบบ Standalone ผ่าน `Ahk2Exe`

---

## 🏗️ System Architecture | สถาปัตยกรรมการทำงาน

```mermaid
flowchart LR
    subgraph Capture["1. Screen Acquisition"]
        SCR["Windows Desktop Framebuffer"] --> GDI["Win32 GDI / BitBlt"]
    end

    subgraph Vision["2. Visual Detection Engine"]
        GDI --> FT["FindText Pattern Match (100ms)"]
        GDI --> IS["Template ImageSearch (*Var)"]
        GDI --> PS["PixelSearch & RGB Pre-Gating"]
    end

    subgraph Logic["3. State & Throttling Layer"]
        FT & IS & PS --> CD{"Cooldown & State Check"}
        CD -- "Throttled / Idle" --> GDI
        CD -- "Triggered" --> ACT["State Action / Watchdog Recovery"]
        CD -- "Alert Event" --> SNAP["GDI+ JPEG/PNG Encoder"]
    end

    subgraph Output["4. Notification & UI"]
        SNAP --> WH["Discord Webhook (WinHTTP / PowerShell)"]
        ACT --> HUD["Always-on-Top GUI / Audio Alert"]
        INI[("INI Config & Profiles")] <--> HUD
    end
```

---

## 📂 Repository Structure | โครงสร้างโมดูลในโปรเจกต์

โปรเจกต์แบ่งออกเป็น **5 โมดูลย่อย** ตามรูปแบบการตรวจจับและการประยุกต์ใช้งาน:

```text
Automated-Screen-Detection-Alert-System/
├── 📁 sukiii boss notification/             # [AHK v2] ระบบตรวจจับภาพ/ข้อความเรียลไทม์ + แจ้งเตือนเข้า Discord
│   ├── noti.ahk                             # FindText (100ms scan) + GDI+ Capture + Cooldown + Always-on-Top GUI
│   ├── FindText.ahk                         # ไลบรารีแปลงและค้นหาแพตเทิร์นภาพด้วยข้อความ ASCII
│   ├── config.ini                           # ไฟล์เก็บค่า Webhook URL และ Discord User ID
│   └── screen/
│       └── image_detect_discord.ahk         # เวอร์ชันตรวจจับจากไฟล์รูปภาพ (ImageSearch) + ส่งรูปเข้า Discord
│
├── 📁 FALLEN LINEAGE/                       # [AHK v1.1 + PS1] ระบบ State-Driven Automation & GUI เต็มรูปแบบ
│   ├── FallenLineage_Macro.ahk              # ซอร์สโค้ดหลัก (2 ภาษา TH/EN, Action Queue, HP/Danger Priority, Overlay Box)
│   ├── build_exe.ps1                        # PowerShell Build Script (Obfuscator + HWID Injection + Ahk2Exe Compiler)
│   ├── Compile_Sukiii_EXE.bat               # Batch Launcher สำหรับรัน Pipeline สร้างไฟล์ .exe
│   ├── Profiles/                            # โฟลเดอร์เก็บโปรไฟล์ลำดับคำสั่ง (.ini) แยกตามรูปแบบการใช้งาน
│   └── Stage/                               # ชุดภาพต้นแบบ (Standard & *_fast.png) สำหรับตรวจจับสถานะหน้าจอ
│
├── 📁 Sukiii macro Culling Mode/            # [AHK v1.1] ระบบตรวจจับคิวอัตโนมัติ กู้คืนเมื่อหลุด (Auto-Reconnect) และเก็บ Log
│   ├── cullingv3.5.ahk                      # ระบบ State Loop, Disconnect/Teleport Recovery, Webhook Alert & Logging
│   ├── settings.ini                         # ไฟล์ตั้งค่า Webhook URL
│   └── images/                              # ภาพต้นแบบสำหรับตรวจจับสถานะหน้าจอและรางวัลเป้าหมาย
│
├── 📁 sukiii Free For All Mode Notification/# [AHK v1.1] ระบบเฝ้าจอพร้อมเสียงแจ้งเตือน (Audio Alarm) + Anti-AFK HUD
│   ├── FFA NOTI+anti afk.ahk                # Frameless Always-on-Top HUD + ImageSearch + เสียงเตือน + นับถอยหลัง Cooldown
│   └── alert.mp3                            # ไฟล์เสียงแจ้งเตือนเมื่อตรวจพบภาพเป้าหมาย
│
└── 📁 sukiii one piece mythical/            # [AHK v1.1] เครื่องมือตรวจจับสีพิกเซล (PixelSearch) และจัดการ Cache
    ├── haki farm.ahk                        # PixelSearch feedback loop พร้อม Safety Timeout และปุ่มล้างแคช/ล็อกชั่วคราว
    └── opm juice.ahk                        # Hotbar automation ผ่าน Win32 DllCall("keybd_event") + MapVirtualKey
```

---

## 🚀 Getting Started | การติดตั้งและเริ่มต้นใช้งาน

### 1. Prerequisites (สิ่งที่ต้องมีในเครื่อง)
- ระบบปฏิบัติการ **Windows 10 / Windows 11**
- ติดตั้ง **[AutoHotkey v2.0+](https://www.autohotkey.com/)** (สำหรับโมดูล `sukiii boss notification`) และ/หรือ **AutoHotkey v1.1.33+** (สำหรับโมดูลอื่นๆ)
- **Windows PowerShell 5.1+** (มีติดมากับ Windows สำหรับระบบส่งไฟล์ภาพเข้า Discord และรันสคริปต์ `build_exe.ps1`)
- ตั้งค่า **Windows Display Scaling = `100%`** เพื่อให้พิกัดและการเทียบแพตเทิร์นพิกเซลบนหน้าจอแม่นยำที่สุด

### 2. Installation (การดาวน์โหลดโปรเจกต์)
```powershell
git clone https://github.com/pingmypoo/Automated-Screen-Detection-Alert-System.git
cd Automated-Screen-Detection-Alert-System
```

### 3. Configuration & Running (การตั้งค่าและรันโปรแกรม)
1. สร้าง **Discord Webhook URL** จากห้องแชต Discord ที่ต้องการรับแจ้งเตือน (`Server Settings` → `Integrations` → `Webhooks` → `New Webhook`)
2. เปิดสคริปต์ที่ต้องการใช้งาน เช่น `sukiii boss notification/noti.ahk`
3. วาง **Discord Webhook URL** และ **Discord User ID** (กรณีต้องการให้บอทแท็กชื่อ) ลงในหน้าต่าง GUI แล้วกด **`💾 บันทึกและล็อคค่าทั้งหมด`** (ระบบจะบันทึกลง `config.ini` อัตโนมัติ)
4. ใช้คีย์ลัดเพื่อเริ่มสแกนหน้าจอได้ทันที โดยหน้าต่างสถานะจะลอยอยู่มุมจอแบบ Always-on-Top

> **การคอมไพล์เป็นไฟล์ `.exe` (สำหรับโมดูล `FALLEN LINEAGE`):**
> รันไฟล์ `FALLEN LINEAGE/Compile_Sukiii_EXE.bat` สคริปต์ `build_exe.ps1` จะทำการประมวลผลซอร์สโค้ดและเรียก `Ahk2Exe` เพื่อสร้างไฟล์ `.exe` พร้อมใช้งานให้อัตโนมัติ

---

## ⌨️ Default Hotkeys | คีย์ลัดมาตรฐานในแต่ละโมดูล

| Module | Start / Toggle | Pause / Stop | Reset / Extra | Exit |
| :--- | :---: | :---: | :---: | :---: |
| **Boss Notification (`noti.ahk`)** | `J` | `K` *(Pause/Resume)* | — | `L` |
| **Fallen Lineage Suite** | `F1` | `F2` | `F3` *(Reset Cycle)* / `F4` *(Reload)* | Close GUI |
| **Culling Mode Monitor** | `F2` | `F3` | — | `F4` |
| **FFA Alert + Anti-AFK** | `F8` *(Toggle)* | `F8` *(Toggle)* | ปุ่มทดสอบเสียงบน HUD | `F9` |
| **Pixel Feedback (`opm juice.ahk`)** | `J` | `K` | — | `L` |

---

## 🔒 Security Best Practices | ข้อแนะนำด้านความปลอดภัย

- **ห้ามเปิดเผย Discord Webhook URL จริงบน Public Repository:** ควรเว้นค่า `WebhookURL=` ในไฟล์ `config.ini` และ `settings.ini` ให้เป็นค่าว่างก่อน `git push` หรือเพิ่มไฟล์ตั้งค่าส่วนตัวลงใน `.gitignore` เพื่อป้องกันบุคคลภายนอกยิงข้อความสแปมเข้า Discord ของคุณ:
  ```ini
  [Settings]
  WebhookURL=YOUR_DISCORD_WEBHOOK_URL_HERE
  UserId=YOUR_DISCORD_USER_ID
  ```

---

## 👨‍💻 Author | ผู้พัฒนา

**Chatmongkhon Kan (ฉัตรมงคล คาน)**  
🎓 B.Sc. in Information Technology — Udon Thani Rajabhat University (UDRU)

<p>
  <a href="https://pingmypoo.github.io" target="_blank">
    <img src="https://img.shields.io/badge/Portfolio-pingmypoo.github.io-10b981?style=flat-square&logo=google-chrome&logoColor=white" alt="Portfolio" />
  </a>
  <a href="https://github.com/pingmypoo" target="_blank">
    <img src="https://img.shields.io/badge/GitHub-@pingmypoo-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" />
  </a>
  <a href="mailto:Chatmongkhon.kan@gmail.com">
    <img src="https://img.shields.io/badge/Email-Chatmongkhon.kan%40gmail.com-EA4335?style=flat-square&logo=gmail&logoColor=white" alt="Email" />
  </a>
</p>
