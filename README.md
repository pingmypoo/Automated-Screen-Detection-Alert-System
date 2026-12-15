<div align="center">

<!-- Header Banner (XML-safe &amp; encoding: %26amp%3B) -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f766e,50:10b981,100:0284c7&height=195&section=header&text=Automated%20Screen%20Detection%20%26amp%3B%20Alert%20System&fontSize=31&fontColor=ffffff&animation=fadeIn&fontAlignY=36&desc=Real-Time%20Visual%20Recognition%20%E2%80%A2%20Win32%20GDI%2B%20Capture%20%E2%80%A2%20Hybrid%20HWID%20Licensing%20%E2%80%A2%20Discord%20Webhooks&descAlignY=58&descSize=14" width="100%" alt="Automated Screen Detection and Alert System Banner" />

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows_10%2F11-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Windows" />
  <img src="https://img.shields.io/badge/AutoHotkey-v2.0_%26_v1.1-10b981?style=for-the-badge&logo=autohotkey&logoColor=white" alt="AutoHotkey" />
  <img src="https://img.shields.io/badge/Graphics_API-Win32_GDI%2B-0284c7?style=for-the-badge" alt="GDI+" />
  <img src="https://img.shields.io/badge/PowerShell_%2B_C%23-PE_Builder_%26_Webhook-5391FE?style=for-the-badge&logo=powershell&logoColor=white" alt="PowerShell" />
  <img src="https://img.shields.io/badge/Alerts-Discord_Webhook-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Discord Webhook" />
</p>

<p align="center">
  <b>คลังรวมผลงานและชุดเครื่องมือตรวจจับภาพ/เหตุการณ์บนหน้าจอแบบเรียลไทม์ พร้อมระบบแจ้งเตือนอัตโนมัติ ระบบควบคุมแบบ State-Driven และระบบยืนยันสิทธิ์รายเครื่อง (Hybrid HWID Whitelist) บน Windows</b><br/>
  <i>An extensible Windows desktop automation &amp; visual monitoring collection featuring real-time screen pattern recognition, native Win32/GDI+ capture, anti-spam cooldown throttling, hybrid offline/cloud HWID licensing, and automated Discord Webhook alerting.</i>
</p>

</div>

---

## 📌 Overview | ภาพรวมโปรเจกต์

**Automated Screen Detection & Alert System** คือคลังรวบรวมผลงานด้าน **Desktop Automation, Real-Time Screen Recognition & Visual Event Alerting** บนระบบปฏิบัติการ Windows ที่ออกแบบในลักษณะ **Modular Collection** (สามารถต่อยอดและเพิ่มโปรเจกต์/โมดูลตรวจจับชุดใหม่ๆ เข้ามาได้อย่างต่อเนื่อง) โดยเน้นการประมวลผลภาพและพิกเซลระดับ Low-Level ผ่าน **FindText**, **ImageSearch / PixelSearch** และ **Win32 GDI+ (`gdiplus.dll`)** โดยตรง เพื่อความเร็วในการสแกนระดับมิลลิวินาทีและใช้ทรัพยากรเครื่องต่ำ

เมื่อระบบตรวจพบภาพ ข้อความ หรือสถานะเป้าหมายบนหน้าจอ จะสามารถทำงานตอบสนองได้โดยอัตโนมัติ ทั้งการจับภาพหน้าจอส่งแจ้งเตือนเข้า **Discord Webhook** (พร้อมพิกัด เวลา และ `<@UserID>` Mention), การแจ้งเตือนด้วยเสียงและหน้าต่าง **Always-on-Top HUD**, ระบบกันสแปมซ้ำ (**Cooldown Throttling**), ระบบตัดสินใจอัตโนมัติแบบ **State Machine**, ไปจนถึงการแจกจ่ายซอฟต์แวร์แบบ Standalone `.exe` ที่ผูกสิทธิ์การใช้งานรายเครื่องด้วยระบบ **Hybrid HWID Whitelist**

---

## ✨ Core Technical Capabilities | ความสามารถหลักทางเทคนิค

- 🔍 **Multi-Layer Visual Recognition Engine**
  - **FindText ASCII Pattern Matching:** ตรวจจับข้อความและไอคอนความเร็วสูง (`100 ms` scan loop) โดยแปลงแพตเทิร์น Bitmap เป็นข้อความ ASCII ในโค้ดโดยตรง ไม่ต้องอ่านไฟล์รูปภายนอก
  - **Adaptive Template `ImageSearch`:** รองรับค่าความคลาดเคลื่อนสี (`Color Variation`) ร่วมกับชุดภาพต้นแบบย่อส่วน (`*_fast.png`) เพื่อเพิ่มความเร็วในการค้นหาบนหน้าจอความละเอียดสูง
  - **Spatial Heuristic & `PixelSearch` Feedback:** ตรวจสอบขอบเขตองค์ประกอบ UI และค่าสี RGB เฉพาะจุดแบบเรียลไทม์ พร้อมรองรับการวาดกรอบ **Live Detection Overlay** แสดงจุดที่ตรวจพบบนหน้าจอ
- 📸 **Zero-Dependency Win32 & GDI+ Screen Capture**
  - เรียกใช้ `DllCall` ไปยัง `gdi32.dll` (`BitBlt`, `CreateCompatibleBitmap`) และ `gdiplus.dll` (`GdipCreateBitmapFromHBITMAP`, `GdipSaveImageToFile`) เพื่อแคปหน้าจอและเข้ารหัสไฟล์ภาพในหน่วยความจำโดยตรง
- 🔔 **Real-Time Discord Webhook & Audio/HUD Alerting**
  - ส่งการแจ้งเตือนและภาพสกรีนช็อตผ่าน `WinHttp.WinHttpRequest.5.1` และ **PowerShell** พร้อมระบุชื่อเหตุการณ์ พิกัด `(X, Y)` เวลาที่ตรวจพบ และการแท็กผู้ใช้ (`<@UserID>`)
  - มีระบบ **Per-Target Cooldown Throttling** ป้องกันการส่งแจ้งเตือนซ้ำซ้อน รวมถึงระบบแจ้งเตือนด้วยเสียง (`alert.mp3`) บนหน้าต่างสถานะลอยตัว
- 🛡️ **Hybrid Offline + Cloud HWID Whitelist & Standalone PE Packaging**
  - ระบบล็อกสิทธิ์การใช้งานรายเครื่องด้วยรหัส Hardware ID (`SUKIII-XXXX-XXXX-XXXX`) ตรวจสอบแบบ 2 ชั้น (Embedded Offline + Cloud Remote Whitelist) พร้อมไปป์ไลน์คอมไพล์ไฟล์ `.exe` ผ่าน Win32 PE Resource API
- 🖥️ **Always-on-Top GUI & Persistent INI Profiles**
  - หน้าต่างควบคุมแบบ `Always-on-Top` (`NoActivate`) รองรับหลายโหมดและสองภาษา (**TH / EN**) พร้อมระบบบันทึกค่าตั้งค่าและสลับโปรไฟล์ผ่านไฟล์ `.ini`

---

## 🏗️ Core Architecture | สถาปัตยกรรมการทำงานหลัก

```mermaid
flowchart LR
    subgraph Capture["1. Screen Acquisition"]
        SCR["Windows Desktop Framebuffer"] --> GDI["Win32 GDI / BitBlt"]
    end

    subgraph Vision["2. Visual Detection Engine"]
        GDI --> FT["FindText Pattern Match (100ms)"]
        GDI --> IS["Template ImageSearch (*Var)"]
        GDI --> PS["PixelSearch & RGB Heuristics"]
    end

    subgraph Logic["3. State & Throttling Layer"]
        FT & IS & PS --> CD{"Cooldown & State Check"}
        CD -- "Throttled / Idle" --> GDI
        CD -- "Triggered" --> ACT["Automated State Action / Recovery"]
        CD -- "Alert Event" --> SNAP["GDI+ JPEG/PNG Encoder"]
    end

    subgraph Output["4. Notification & UI"]
        SNAP --> WH["Discord Webhook (WinHTTP / PowerShell)"]
        ACT --> HUD["Always-on-Top GUI / Audio Alarm"]
        INI[("INI Config & Profiles")] <--> HUD
    end
```

---

## 📦 Included Modules & Projects | รายการผลงานใน Repository

> 💡 **Modular Suite:** คลังโปรเจกต์นี้ออกแบบให้รองรับการขยายตัว โดยแต่ละโฟลเดอร์เป็นโมดูลอิสระที่พัฒนาขึ้นสำหรับโจทย์การตรวจจับหน้าจอและระบบอัตโนมัติรูปแบบต่างๆ และจะมีการอัปเดตผลงานใหม่เพิ่มเติมอย่างต่อเนื่อง

| Module / Directory | Distribution & Stack | Key Highlights |
| :--- | :--- | :--- |
| 📁 **`FALLEN LINEAGE`** | Standalone `.exe` · `PowerShell` · `C# PE Builder` · `INI Profiles` | ซอฟต์แวร์ระบบ State-Driven Stage & Combat Automation แบบ 2 ภาษา (TH/EN) พร้อม Action Queue, Multi-Profile, Discord Summary Webhook และระบบล็อกสิทธิ์รายเครื่อง **Hybrid HWID Whitelist** |
| 📁 **`sukiii boss notification`** | `AutoHotkey v2` · `FindText` · `GDI+` · `Discord Webhook` | ระบบสแกนหน้าจอความเร็วสูง (`100ms` ASCII Pattern + `ImageSearch` variant) แคปภาพหน้าจอผ่าน GDI+ ส่งแจ้งเตือนเข้า Discord พร้อมระบบ Cooldown `60s` และ Always-on-Top GUI ล็อกค่าตั้งค่า |
| 📁 **`Sukiii macro Culling Mode`** | `AutoHotkey v1.1` · `ImageSearch` · `Discord Webhook` · `Telemetry Log` | ระบบเฝ้าสถานะคิวอัตโนมัติ พร้อมระบบ Watchdog กู้คืนเมื่อหลุดหรือเชื่อมต่อล้มเหลว (Auto-Reconnect), ตรวจจับไอเทมเป้าหมายแล้วหยุดอัตโนมัติ, บันทึก `bot_log.txt` และแจ้งเตือนผ่าน Discord |
| 📁 **`sukiii Free For All Mode Notification`** | `AutoHotkey v1.1` · `ImageSearch` · `Audio Alert` · `HUD Overlay` | หน้าต่าง Frameless Always-on-Top HUD มุมจอ ผสานระบบ Anti-AFK เข้ากับการสแกนหลายภาพต้นแบบ แจ้งเตือนด้วยเสียง `alert.mp3` และตัวนับเวลา Cooldown ถอยหลังแบบสด |
| 📁 **`sukiii one piece mythical`** | `AutoHotkey v1.1` · `PixelSearch` · `Win32 keybd_event` | เครื่องมือควบคุมลูปตามสีพิกเซลแบบเรียลไทม์พร้อม Safety Timeout Auto-Release, ระบบส่งคีย์ระดับ Low-Level (`DllCall`) และฟังก์ชันล้างไฟล์แคช/ล็อกชั่วคราวอัตโนมัติ |

<!-- สำหรับเพิ่มผลงานใหม่ในอนาคต สามารถเพิ่มแถวต่อท้ายตารางด้านบนและโครงสร้างโฟลเดอร์ด้านล่างได้ทันที -->

---

## 🛡️ Fallen Lineage — Hybrid HWID Whitelist & Distribution System | ระบบยืนยันสิทธิ์รายเครื่อง

โมดูล **`FALLEN LINEAGE`** จัดอยู่ในรูปแบบ **Compiled Standalone Executable (`Sukiii FL Macro.co.exe`)** เพื่อปกป้องซอร์สโค้ดหลัก และควบคุมสิทธิ์การใช้งานผ่านระบบ **Dual-Tier Hardware ID (HWID) Whitelist** ร่วมกับไปป์ไลน์ Build อัตโนมัติ:

```mermaid
flowchart TD
    subgraph Build["Build & Packaging Pipeline (Compile_Sukiii_EXE.bat -> build_exe.ps1)"]
        TXT["hwid_list.txt (Local HWIDs + ONLINE_URL)"] --> OBF["Source Obfuscation & Whitelist Injection"]
        OBF --> PE["C# Win32 PE UpdateResource -> Standalone 64-bit .exe"]
    end

    subgraph Runtime["Runtime License Verification"]
        EXE["Launch Sukiii FL Macro.co.exe"] --> HWID["Generate Machine Fingerprint (SUKIII-XXXX-XXXX-XXXX)"]
        HWID --> T1{"1. Embedded Offline Whitelist?"}
        T1 -- "Authorized" --> ALLOW["✅ Unlock Bilingual GUI (TH/EN) & Automation Engine"]
        T1 -- "Not Found" --> T2{"2. Cloud Whitelist Check (No-Cache HTTP)?"}
        T2 -- "Authorized" --> ALLOW
        T2 -- "Unauthorized" --> DENY["❌ Restrict Access & Auto-Copy HWID to Clipboard"]
    end

    PE -.-> EXE
```

### จุดเด่นของระบบ Whitelist และการสร้างไฟล์ `.exe`
1. **Unique Hardware Fingerprinting:**
   - สร้างรหัสประจำเครื่องในรูปแบบมาตรฐาน **`SUKIII-XXXX-XXXX-XXXX`** จากข้อมูลระดับระบบปฏิบัติการและฮาร์ดแวร์ของแต่ละเครื่องโดยอัตโนมัติ
2. **Dual-Tier Hybrid Verification (Offline + Cloud):**
   - **Tier 1 — Embedded Offline Whitelist:** ตรวจสอบสิทธิ์จากรายการ HWID ที่ฝังอยู่ในไบนารีของโปรแกรมตั้งแต่ขั้นตอนการ Build ช่วยให้เครื่องที่ลงทะเบียนไว้เปิดใช้งานได้รวดเร็วทันที
   - **Tier 2 — Real-Time Cloud Whitelist (`ONLINE_URL`):** หากไม่พบในรายการฝังตัว โปรแกรมจะตรวจสอบสิทธิ์ออนไลน์แบบเรียลไทม์ (รองรับลิงก์ Raw เช่น **Pastebin** และ **GitHub Gist Raw** พร้อมระบบแปลง URL อัตโนมัติและ Header ป้องกัน Cache) ช่วยให้ผู้พัฒนา **อนุมัติหรือเพิกถอนสิทธิ์ผู้ใช้งานจากระยะไกลได้ทันทีโดยไม่ต้องส่งไฟล์ `.exe` เวอร์ชันใหม่**
3. **One-Step Clipboard Onboarding:**
   - เมื่อเปิดโปรแกรมบนเครื่องที่ยังไม่ได้รับสิทธิ์ ระบบจะ **คัดลอกรหัส `SUKIII-XXXX-XXXX-XXXX` ลง Clipboard ให้อัตโนมัติ** พร้อมหน้าต่างแจ้งสถานะ (TH / EN) เพื่อให้ผู้ใช้นำรหัสไปลงทะเบียนขอรับสิทธิ์ได้สะดวก
4. **Automated Obfuscation & Win32 PE Resource Builder (`build_exe.ps1`):**
   - สคริปต์ฝั่งผู้พัฒนาสำหรับอ่านรายชื่อจาก `hwid_list.txt` ทำการ Obfuscate โค้ดต้นฉบับ และใช้คลาส C# (`kernel32.dll` `BeginUpdateResource` / `UpdateResource` / `EndUpdateResource`) คอมไพล์ฝังลงใน PE Resource ออกมาเป็นไฟล์ `.exe` แบบ 64-bit ในคลิกเดียวผ่าน `Compile_Sukiii_EXE.bat`

---

## 📂 Repository Tree | โครงสร้างไฟล์ในคลัง

```text
Automated-Screen-Detection-Alert-System/
├── 📁 FALLEN LINEAGE/                       # [Standalone .EXE + PS1/C# Builder] ระบบ Automation เต็มรูปแบบ + HWID Whitelist
│   ├── Sukiii FL Macro.co.exe               # โปรแกรมหลักแบบ Standalone 64-bit (พร้อมระบบตรวจสอบสิทธิ์ HWID)
│   ├── Sukiii_FL_Macro.co.exe               # ไบนารีสำรองสำหรับรันบน Windows
│   ├── build_exe.ps1                        # สคริปต์ PowerShell + C# PE Compiler สำหรับผู้พัฒนาใช้ฝัง HWID และสร้าง .exe
│   ├── Compile_Sukiii_EXE.bat               # ตัวรันคำสั่ง Build อัตโนมัติสำหรับผู้พัฒนา
│   ├── hwid_list.txt                        # ไฟล์กำหนดรายชื่อรหัสเครื่อง (SUKIII-XXXX-XXXX-XXXX) และ ONLINE_URL
│   ├── settings.ini                         # ไฟล์บันทึกการตั้งค่าระบบและ Discord Webhook
│   ├── Profiles/                            # โปรไฟล์ลำดับคำสั่ง (.ini) แยกตามคลาส/โหมดการเล่น
│   └── Stage/                               # ชุดภาพต้นแบบ (Standard & *_fast.png) สำหรับตรวจจับสถานะหน้าจอ
│
├── 📁 sukiii boss notification/             # [AHK v2] ระบบตรวจจับภาพ/ข้อความเรียลไทม์ + แจ้งเตือนเข้า Discord
│   ├── noti.ahk                             # FindText (100ms scan) + GDI+ Capture + Cooldown + Always-on-Top GUI
│   ├── FindText.ahk                         # ไลบรารีค้นหาแพตเทิร์นภาพด้วยข้อความ ASCII
│   ├── config.ini                           # ไฟล์เก็บค่า Webhook URL และ Discord User ID
│   ├── black_market.png                     # ภาพต้นแบบสำหรับทดสอบตรวจจับ
│   ├── sukiii boss notification.rar         # แพ็กเกจสำรองพร้อมใช้งาน
│   └── screen/
│       └── image_detect_discord.ahk         # เวอร์ชันตรวจจับจากไฟล์รูปภาพ (ImageSearch) + แนบรูปส่งเข้า Discord
│
├── 📁 Sukiii macro Culling Mode/            # [AHK v1.1] ระบบเฝ้าคิวอัตโนมัติ กู้คืนเมื่อหลุด (Auto-Reconnect) และเก็บ Log
│   ├── cullingv3.5.ahk                      # สคริปต์หลักเวอร์ชันอัปเดต (State Loop + Recovery + Webhook + Log)
│   ├── cullingv3fullversion.ahk             # สคริปต์เวอร์ชันเต็ม
│   ├── settings.ini                         # ไฟล์ตั้งค่า Webhook URL
│   ├── bot_log.txt                          # บันทึกประวัติการทำงานและเหตุการณ์ที่ตรวจพบ
│   ├── README.txt                           # คู่มือการตั้งค่าหน้าจอเบื้องต้นของโมดูล
│   └── images/                              # ภาพต้นแบบสำหรับตรวจจับสถานะคิวและไอเทมเป้าหมาย
│
├── 📁 sukiii Free For All Mode Notification/# [AHK v1.1] ระบบเฝ้าจอพร้อมเสียงแจ้งเตือน (Audio Alarm) + Anti-AFK HUD
│   ├── FFA NOTI+anti afk.ahk                # Frameless Always-on-Top HUD + ImageSearch + เสียงเตือน + Cooldown
│   ├── FFA2.ahk                             # สคริปต์ทางเลือกสำหรับโหมดแจ้งเตือน FFA
│   ├── alert.mp3                            # ไฟล์เสียงแจ้งเตือนเมื่อตรวจพบภาพเป้าหมาย
│   └── *.png                                # ชุดไฟล์ภาพต้นแบบสำหรับตรวจจับเกรด/สถานะบนหน้าจอ
│
└── 📁 sukiii one piece mythical/            # [AHK v1.1] เครื่องมือตรวจจับสีพิกเซล (PixelSearch) และจัดการ Cache
    ├── haki farm.ahk                        # PixelSearch feedback loop พร้อม Safety Timeout และปุ่มล้างแคชชั่วคราว
    ├── opm juice.ahk                        # Hotbar automation ผ่าน Win32 DllCall("keybd_event") + MapVirtualKey
    └── images/                              # โฟลเดอร์เก็บภาพสี/ต้นแบบ
```

---

## 🚀 Getting Started | การติดตั้งและเริ่มต้นใช้งาน

### 1. System Requirements (ความต้องการของระบบ)
- ระบบปฏิบัติการ **Windows 10 / Windows 11 (64-bit)**
- ตั้งค่า **Windows Display Scaling = `100%`** เพื่อให้ตำแหน่งพิกัดและการเทียบแพตเทิร์นพิกเซลตรงกับหน้าจอจริง
- สำหรับโมดูลที่เป็นสคริปต์ `.ahk`: ติดตั้ง **[AutoHotkey v2.0+](https://www.autohotkey.com/)** (สำหรับ `sukiii boss notification`) และ/หรือ **AutoHotkey v1.1.33+** (สำหรับโมดูลสคริปต์อื่นๆ)
- สำหรับโมดูล `FALLEN LINEAGE`: สามารถเปิดรันไฟล์ **`Sukiii FL Macro.co.exe`** ได้ทันทีโดยไม่ต้องติดตั้ง AutoHotkey (ต้องมีรหัสเครื่องอยู่ใน Whitelist)

### 2. Clone Repository (ดาวน์โหลดโปรเจกต์)
```powershell
git clone https://github.com/pingmypoo/Automated-Screen-Detection-Alert-System.git
cd Automated-Screen-Detection-Alert-System
```

### 3. Quick Usage (การใช้งานเบื้องต้น)
- **โมดูลแจ้งเตือนผ่าน Discord (`sukiii boss notification`, `Culling Mode`, `FALLEN LINEAGE`):** เปิดโปรแกรม นำลิงก์ **Discord Webhook URL** ไปวางในช่องตั้งค่าบนหน้าต่าง GUI แล้วกดบันทึก ระบบจะจำค่าไว้ในไฟล์ `.ini` สำหรับการเปิดใช้งานครั้งถัดไป
- **การเปิดใช้งาน `FALLEN LINEAGE`:** เปิด `Sukiii FL Macro.co.exe` เลือกภาษา (`TH` / `EN`) และโหมดการทำงาน หากเปิดใช้งานครั้งแรกและเครื่องยังไม่ได้ลงทะเบียน ระบบจะคัดลอกรหัส `SUKIII-XXXX-XXXX-XXXX` ให้อัตโนมัติเพื่อนำไปเพิ่มสิทธิ์ในระบบ Whitelist

---

## ⌨️ Default Hotkeys | คีย์ลัดมาตรฐานในแต่ละโมดูล

| Module | Start / Toggle | Pause / Stop | Reset / Extra | Exit |
| :--- | :---: | :---: | :---: | :---: |
| **Fallen Lineage (`Sukiii FL Macro.co.exe`)** | `F1` | `F2` | `F3` *(Reset Cycle)* / `F4` *(Reload)* | Close GUI |
| **Boss Notification (`noti.ahk`)** | `J` | `K` *(Pause/Resume)* | — | `L` |
| **Culling Mode (`cullingv3.5.ahk`)** | `F2` | `F3` | — | `F4` |
| **FFA Alert + Anti-AFK** | `F8` *(Toggle)* | `F8` *(Toggle)* | ปุ่มทดสอบเสียงบน HUD | `F9` |
| **Pixel Feedback (`opm juice.ahk`)** | `J` | `K` | — | `L` |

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
