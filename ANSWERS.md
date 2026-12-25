# Quiz Q1 + Q2 · ส่วนปฏิบัติ · คำตอบ

ชื่อ-สกุล: โสภณ ถิ่นวัดกลาง
รหัสนักศึกษา: 67128389
ค่าของฉัน (จาก lib/config.dart): minTitle = 3 · maxPages = 600

ทุกข้อต้องอ้างโค้ดของตัวเองเป็น `ไฟล์:บรรทัด` และใช้ภาพจากแอปของตัวเอง
คำตอบที่ไม่ตรงกับโค้ดที่ส่ง ข้อนั้นได้ 0

## A1 · validation (Q1)
- วางโค้ด validateTitle ของฉัน (lib/validators.dart:5-14):
```dart
String? validateTitle(String? v) {
  final text = (v ?? '').trim();
  if (text.isEmpty) {
    return 'กรุณากรอกชื่อหนังสือ';
  }
  if (text.length < minTitle) {
    return 'ชื่อต้องยาวอย่างน้อย $minTitle ตัวอักษร';
  }
  return null;
}
```
- input ที่ถูกปฏิเสธ (ยาว minTitle − 1 หลัง trim) คือ `"ab"` ข้อความ error ที่ขึ้น: `ชื่อต้องยาวอย่างน้อย 3 ตัวอักษร`  → screenshots/s2_error.png
- input ที่ผ่านพอดีขอบ (ยาว minTitle มีช่องว่างหน้า/หลัง) คือ `"  abc  "` (ความยาวดิบ 7 ตัว แต่หลังตัดช่องว่างเหลือ 3 ตัว)
- ทำไมช่องว่างหน้า/หลังไม่ทำให้ผลผิด: เพราะบรรทัดที่ 6 เรียก `.trim()` เพื่อตัดช่องว่างหัว–ท้ายออกก่อนนำไปตรวจ `isEmpty` และเทียบความยาว `text.length < minTitle` (และตอนกดบันทึกที่หน้า Add ก็ `.trim()` ก่อนสร้าง `Book` ด้วย) ทำให้ช่องว่างที่เผลอพิมพ์เกินมาไม่ถูกนับรวมเป็นตัวอักษรของชื่อหนังสือ

## A2 · setState (Q1)
- บรรทัดที่เรียก setState หลังกด "อ่านจบแล้ว" (`lib/screens/home_screen.dart:46`): `setState(() => book.finished = true);`
- ลองลบ setState ออกเฉพาะบรรทัดนั้น (เปลี่ยน `book.finished = true;` ตรง ๆ) แล้วรันใหม่ เห็นอะไรบนจอ และทำไม:
  - สิ่งที่เห็นบนจอ: พอกด "อ่านจบแล้ว" กลับมาหน้า Home หน้าจอไม่เปลี่ยนเลย ชื่อหนังสือไม่มีขีดฆ่า ไอคอนยังเป็นรูปหนังสือเปิด และตัวนับ "อ่านจบ m/n เล่ม" ยังไม่เพิ่มขึ้น (จะเปลี่ยนให้เห็นก็ต่อเมื่อมีเหตุการณ์อื่นสั่งให้หน้าจอวาดใหม่ เช่น กดเพิ่มหนังสือเล่มใหม่)
  - ทำไม: การแก้ค่า `book.finished = true` เปลี่ยนเฉพาะค่าในหน่วยความจำ แต่ Flutter ไม่ได้คอยจับตาดูการเปลี่ยนค่า field ภายใน object ธรรมดา การเรียก `setState` คือการแจ้งให้ framework รู้ว่าสถานะเปลี่ยนแล้ว เพื่อให้เรียก `build()` วาด UI ใหม่ตามข้อมูลล่าสุด
- (ใส่ setState กลับคืนก่อนส่ง)

## A3 · รับผลลัพธ์จาก Add (Q2)
- วางโค้ดใน Home ที่รอผลจาก AddScreen (`lib/screens/home_screen.dart:28-36`):
```dart
    final created = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted) return;
    if (created == null) return;
    setState(() {
      _books.add(created);
    });
```
- ในแอปของฉัน ถ้ากด Back ที่หน้าเพิ่มหนังสือ ค่าที่ได้คืออะไร และบรรทัดไหนจัดการ: ได้ค่า `null` จัดการที่ `lib/screens/home_screen.dart:33` (`if (created == null) return;`) ซึ่งจะออกจากฟังก์ชันทันทีก่อนถึง `setState` ทำให้ไม่มีการเพิ่มหนังสือลงในรายการ
- ทำไมต้องตรวจ mounted หลัง await: เพราะ `await Navigator.push` ทำงานแบบ asynchronous ระหว่างรอผู้ใช้ปิดหน้า Add ตัว `HomeScreen` อาจถูกเอาออกจาก widget tree หรือถูกทำลายไปแล้ว หากไม่ตรวจ `if (!mounted) return;` ที่บรรทัด 32 ก่อนเรียก `setState` หรือใช้ `context` อาจเกิด error จากการอัปเดต `State` ที่ไม่ได้อยู่ในหน้าจอแล้ว

## A4 · ข้อมูลระหว่างหน้า (Q2)
- Home ส่งอะไรให้ DetailScreen และส่งทางไหน: ส่งออบเจกต์ `Book` ของแถวที่แตะผ่าน named parameter `book` ใน constructor `DetailScreen(book: book)` (`lib/screens/home_screen.dart:42`) โดยฝั่ง DetailScreen ประกาศรับไว้ที่ `lib/screens/detail_screen.dart:8` และเก็บในฟิลด์ `final Book book;` (บรรทัด 10)
- DetailScreen ส่งอะไรกลับ: ส่งค่า `true` (ชนิด `bool`) กลับผ่าน `Navigator.pop(context, true)` เมื่อกดปุ่ม "อ่านจบแล้ว" (`lib/screens/detail_screen.dart:33`) ส่วนถ้ากด Back แทน จะส่ง `null` กลับมา
- list ของหนังสืออยู่ที่ไหน ทำไมไม่เก็บใน AddScreen: อยู่ที่ตัวแปร `_books` ภายใน `_HomeScreenState` (`lib/screens/home_screen.dart:23`) ที่เดียว เพื่อให้เป็นเจ้าของข้อมูลหลักของแอป เพราะหน้า Home ต้องใช้วาดรายการ นับยอดเล่มที่อ่านจบ และส่งข้อมูลต่อให้ DetailScreen ส่วน `AddScreen` เป็นหน้าชั่วคราวที่ถูก `pop` และทำลาย `State` ทิ้งทันทีที่ปิดหน้า ถ้าเก็บ list ไว้ใน `AddScreen` ข้อมูลจะหายไปทุกครั้งที่ปิดหน้าและหน้าอื่นจะเข้าถึงรายการไม่ได้
- controller ถูก dispose ที่ไหน: ในเมธอด `dispose()` ของ `_AddScreenState` (`lib/screens/add_screen.dart:22-27`) โดยเรียก `_titleController.dispose();` ที่บรรทัด 24 และ `_pagesController.dispose();` ที่บรรทัด 25

## การใช้ AI และแหล่งข้อมูล (ต้องกรอก ไม่หักคะแนนที่ใช้)
- ใช้อะไร (เช่น docs.flutter.dev, โค้ด Lab L4, ChatGPT, Copilot) และใช้ทำส่วนไหน: ใช้ Gemini ช่วยอธิบายโครงสร้างโค้ดที่ต้องแก้ใน P1–P6, ตรวจเงื่อนไข validation (`lib/validators.dart`), ซ่อนแถบ DEBUG ใน `lib/main.dart`, วางแนวทางแก้ปัญหา Git branch และช่วยร่างคำตอบ `ANSWERS.md` จากโค้ดของตัวเอง
- ตรวจหรือแก้อะไรเองหลังได้คำตอบ: ใส่รหัสนักศึกษาของตัวเองใน `lib/config.dart`, รันแอปจริงเพื่อเช็ก error ขอบเขตและการแสดงผลชื่อยาวไม่ให้ล้นจอ, ลองลบ `setState` ใน A2 เพื่อดูผลจริงแล้วใส่กลับคืน, ถ่ายภาพหน้าจอทั้ง 4 ภาพจากแอปจริง และตรวจเทียบเลขบรรทัดกับโค้ดใน VS Code ให้ตรงกัน (และปรับสำนวนเป็นคำอธิบายของตัวเอง)