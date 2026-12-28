# คู่มือติดตั้ง CGNForce AI FinallyCore (Windows / Docker)

สถานะเอกสาร: อัปเดต 28 ธันวาคม 2026 (Asia/Bangkok)

คู่มือนี้ครอบคลุมการติดตั้ง Local Docker เท่านั้น การติดตั้งสำเร็จไม่ได้ยืนยันว่า Provider หรือ Workflow ภายนอกเชื่อมต่อครบแล้ว

## 1. ข้อกำหนด

- Windows 10/11 x64
- Git
- Docker Desktop ใช้ Linux containers และเปิด WSL2 backend
- Docker Compose v2
- อินเทอร์เน็ตสำหรับดาวน์โหลด Container Images และ npm packages

เครื่อง RAM 8 GB ให้เริ่มจาก API, Artifact Hub, PostgreSQL และ n8n เท่านั้น อย่าเปิด Android Emulator หรือ Video Rendering Worker พร้อมกันหลายตัว

## 2. ติดตั้งใหม่

เปิด PowerShell:

```powershell
git clone https://github.com/MasterofCGN/CGNForce-AI-FinallyCore.git
Set-Location CGNForce-AI-FinallyCore
git switch cgn/identity-install-hardening-20261228
docker version
docker compose version
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-windows.ps1
```

ก่อนรัน Installer ต้องเห็นทั้ง Docker Client และ Server จาก `docker version`

## 3. กรณีมีโฟลเดอร์ติดตั้งเดิม

อย่าลบโฟลเดอร์เดิม, `.env` หรือ Docker Volumes และอย่าเปลี่ยน remote ใน working tree ที่มีการแก้ไขค้างอยู่โดยไม่สำรองก่อน

สำรองไฟล์ตั้งค่าอย่างปลอดภัย:

```powershell
Copy-Item .env .env.backup -ErrorAction SilentlyContinue
git status --short
git remote -v
```

แนะนำให้ Clone Repository ใหม่นี้ลงโฟลเดอร์ใหม่เพื่อแยกข้อมูลจากระบบเดิม จากนั้นค่อยย้ายเฉพาะค่าตั้งค่าที่จำเป็นด้วยตนเอง ห้ามคัดลอก secret ลง Git

## 4. บริการและ Port

- Artifact Hub UI: http://localhost:3001
- Artifact Hub health: http://localhost:3001/api/health
- CGN AI Center health: http://localhost:<CGN_AI_CENTER_PORT>/health
- n8n: http://localhost:5678

ค่าเริ่มต้น AI Center คือ Port 3000; Windows Installer ตรวจสอบ Port และเลือก Port ว่างในช่วง 3000–3099 โดยหลีกเลี่ยง Port 3001 และ 5678 จากนั้นบันทึกค่าใน `.env`

ตรวจสอบ:

```powershell
docker compose ps
docker compose logs --tail=100 artifact-hub cgn-ai-center n8n
```

## 5. Credentials และการเชื่อมต่อภายนอก

Installer สร้าง secret ภายในเครื่องและแสดงบัญชี Owner เริ่มต้นของ Artifact Hub เมื่อเริ่มระบบครั้งแรก เก็บรหัสผ่านใน Password Manager และเปลี่ยนหลัง Login ครั้งแรก

ก่อนใช้งาน AI Center ที่ต้องอ่าน/เขียน Supabase ให้กำหนด `SUPABASE_URL` และ `SUPABASE_SERVICE_ROLE_KEY` ใน `.env` ด้วยค่าจริง จากนั้นใช้:

```powershell
docker compose up -d --force-recreate cgn-ai-center
```

ห้ามส่ง Service Role Key ให้ Frontend หรือ Commit ลง Git

n8n ต้อง Import Workflow จาก `workflows/n8n`, ตั้งค่า Credentials/Secrets และ Publish เฉพาะ Workflow ที่ตรวจสอบแล้ว การมี URL ภายใน Docker Network ไม่ได้ยืนยันว่า Workflow ถูก Activate

## 6. ขอบเขตความสามารถที่ต้องทดสอบเพิ่ม

- Worker packages เป็น adapters ไม่ใช่ AI/video engines ที่สมบูรณ์
- LLM, Shopee Affiliate, Social Publishing และ Cloud Storage ต้องใช้ Credentials และสิทธิ์จริง
- Android/Multi-device orchestration ต้องทดสอบบนอุปกรณ์จริง
- ต้องมี Integration/E2E test ก่อนประกาศว่าโมดูลเชื่อมต่อครบ

## 7. ข้อมูลและความปลอดภัย

ข้อมูล PostgreSQL และ n8n อยู่ใน Docker Volumes การใช้ `docker compose down -v` จะลบข้อมูลถาวร ห้ามใช้หากยังไม่ได้ Backup

```powershell
docker compose down
```

คำสั่งนี้หยุด Container แต่เก็บ Volumes ไว้ ห้ามเปิดพอร์ตหรือ Dashboard สู่อินเทอร์เน็ตโดยไม่มี HTTPS, Authentication, Firewall และ CORS ที่เหมาะสม
