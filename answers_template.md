# Lab L4 · answers.md (TH)

ชื่อ-สกุล: โสภณ ถิ่นวัดกลาง
รหัสนักศึกษา: 67128389
ลิงก์ repo: [https://github.com/leo0viper/lab01_profile/tree/lab-l4](https://github.com/leo0viper/lab01_profile/tree/lab-l4)

## ตาราง Story → หน้าจอ → Route

| Story | หน้าจอ (Screen) | Route / ข้อมูลที่ส่ง |
|---|---|---|
| S1 ดูรายการ task ทั้งหมด | `HomeScreen` | หน้าเริ่มต้น (Hub) เก็บรายการ `_tasks` |
| S2 เพิ่ม task ใหม่ | `AddScreen` | `push(AddScreen())` (ไม่ส่งข้อมูลเข้า) → `pop(Task(t))` เมื่อข้อความไม่ว่าง |
| S3 เปิดดู task และทำเครื่องหมายเสร็จ | `DetailScreen` | `push(DetailScreen(task: t))` → `pop(true)` เพื่ออัปเดต `t.done = true` |
| S4 กดย้อนกลับแล้วรายการไม่หาย | `HomeScreen` / `AddScreen` / `DetailScreen` | กด back คืนค่า `pop(null)` และ `HomeScreen` คงรายการเดิมไว้ |

## Q1 · Story สู่โค้ด
แต่ละหน้าจอและลูกศรตอบ Story ดังนี้: `HomeScreen` เป็นหน้าจอหลักที่ตอบ Story **S1** (แสดงรายการงานทั้งหมด) และเป็นจุดเริ่มต้นของทุกเส้นทาง; ลูกศรไป `AddScreen` และคืนค่า `Task` ตอบ **S2** (เพิ่มงานใหม่); ลูกศรส่ง `Task` ไป `DetailScreen` และคืนค่า `true` ตอบ **S3** (เปิดดูและกดทำเครื่องหมายเสร็จ); ส่วนลูกศรขากลับจากการกดปุ่ม back ที่คืนค่า `null` โดยไม่แก้รายการใน `HomeScreen` ตอบ **S4**

ตัวอย่างลูกศรบนแผนผังคือเส้น **S2 ขากลับ `pop(Task(title))`** จาก `AddScreen` กลับมายัง `HomeScreen` ซึ่งตรงกับบรรทัดส่งกลับใน `lib/screens/add_screen.dart` และบรรทัดรอรับค่าใน `lib/screens/home_screen.dart` ดังนี้:
```dart
// lib/screens/add_screen.dart
Navigator.pop(context, Task(t));

// lib/screens/home_screen.dart
final task = await Navigator.push(
  context,
  MaterialPageRoute<Task>(builder: (_) => const AddScreen()),
);
```

## Q2 · การไหลของข้อมูล
`DetailScreen` รับ `Task` ทาง constructor เพราะต้องการเพียงข้อมูลของรายการนั้นมาแสดงผลและกดยืนยันสถานะเสร็จ โดยไม่ต้องเข้าถึงหรือแก้ไขลิสต์ `_tasks` ของ `HomeScreen` โดยตรง ส่วน `HomeScreen` ใช้ `await Navigator.push(...)` เพื่อรอรับผลลัพธ์กลับมาอัปเดต state และเรียก `setState()` ในที่เดียว

เมื่อผู้ใช้กดปุ่ม back โดยไม่ได้ส่งค่ากลับ ค่าที่ได้จะเป็น `null` โค้ดใน `HomeScreen` รับมือด้วยการเช็กเงื่อนไขก่อนอัปเดต state ทำให้ไม่เกิดข้อผิดพลาดชนิด null และคงรายการเดิมไว้:
```dart
if (!mounted || task == null) return; // กรณีกลับจาก AddScreen
if (!mounted || done != true) return; // กรณีกลับจาก DetailScreen
```

## Q3 · Lifecycle
log จริงที่แสดงใน Debug Console มีลำดับดังนี้:
```text
Detail: initState
App: paused
Detail: dispose
```
ลำดับนี้เกิดขึ้นเพราะเมื่อแตะเปิดหน้า `DetailScreen` ระบบจะสร้าง State และเรียก `initState()` ทันที จากนั้นเมื่อกดปุ่ม Home เพื่อพับแอปลงพื้นหลัง `AppLifecycleListener` จะตรวจจับและเรียก `onPause()` และเมื่อเปิดแอปกลับมาแล้วกด back ออกจาก `DetailScreen` หน้าจอจะถูกทำลายและเรียก `dispose()` สำหรับแอปจริงควรใช้ `onPause` เพื่อบันทึก draft ข้อมูลที่กำลังพิมพ์หรือสถานะล่าสุดลงหน่วยความจำถาวร (เช่น local storage) ก่อนที่ระบบปฏิบัติการอาจปิดแอปในพื้นหลัง

## ตารางทดสอบ

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| Normal | + → พิมพ์ “Lab report” → Enter | แถวใหม่ “Lab report” สถานะ Open | กลับหน้า Home และเพิ่มแถวใหม่สถานะ Open สำเร็จ |
| Boundary | + → พิมพ์แต่ช่องว่าง → Enter | อยู่หน้า Add ไม่มีอะไรเพิ่ม | อยู่หน้า Add เหมือนเดิม ไม่มีรายการใหม่ถูกเพิ่ม |
| Failure | + → กดลูกศร back โดยไม่พิมพ์ | กลับ Home ลิสต์ไม่เปลี่ยน ไม่ crash | กลับหน้า Home รายการเดิมไม่เปลี่ยนแปลง และแอปไม่ crash |
| Normal | แตะแถว → Mark done | แถวนั้นแสดง Done | กลับหน้า Home และแถวนั้นเปลี่ยนสถานะเป็น Done |
| Lifecycle | เปิดแถว → ปุ่ม Home → เปิดแอปอีกครั้ง → back | initState → paused → dispose | Debug Console แสดง `Detail: initState` → `App: paused` → `Detail: dispose` |

## การใช้ AI
ใช้ Gemini ช่วยร่างโครงสร้างโค้ดและคำสั่ง Git สำหรับแตก branch ใหม่ รวมถึงช่วยเรียบเรียงคำตอบใน `answers.md` โดยได้ตรวจสอบ รันทดสอบ (`flutter test` และทดสอบหน้าจอจริง) รวมถึงปรับแก้ด้วยตนเองทั้งหมด
---

# Lab L4 · answers.md (EN)

Name: 
Student ID: 
Repo link: 

## Q1 · Story to code
Which story does each screen and arrow meet? Pick one arrow on your map and point at the matching push/pop line in your code.


## Q2 · Data flow
Why does Detail get the Task by constructor, and Home `await` a result, instead of the other screens changing Home’s list? What comes back when the user presses back, and how does your code handle it?


## Q3 · Lifecycle
What order does your log show (paste the real log), why, and what should a real app save in `onPause`?


## Test table

| Type | Input or action | Expected | Actual |
|---|---|---|---|
| Normal | + → type “Lab report” → Enter | new row “Lab report”, Open |  |
| Boundary | + → type only spaces → Enter | stays on Add, nothing added |  |
| Failure | + → back arrow, nothing typed | Home, list unchanged, no crash |  |
| Normal | tap a row → Mark done | that row shows Done |  |
| Lifecycle | open a row → Home button → reopen the app → back | initState → paused → dispose |  |

## AI use
(Did you use AI? Which tool, and for what? If not, write “none”.)
