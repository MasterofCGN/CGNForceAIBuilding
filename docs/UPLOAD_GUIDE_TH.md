# คู่มืออัปโหลดไฟล์และเชื่อมบริการของ CGNForce AI FinallyCore

## ภาพรวม: ข้อมูลอยู่ที่ใด

| บริการ | สิ่งที่จัดเก็บ | วิธีเชื่อมต่อ |
|---|---|---|
| GitHub | Source code, SQL migrations, OpenAPI, n8n JSON, docs | Git CLI / GitHub Desktop / Pull Request |
| Supabase Database | Schema, seed และ project/job/artifact registry | SQL Editor หรือ Supabase CLI |
| Supabase Storage | ภาพ เสียง วิดีโอ และไฟล์ผลลัพธ์ | Storage bucket / API แล้วบันทึก URL + SHA-256 |
| n8n | Workflow และ Credentials | Import from File แล้วกำหนด Credentials |
| Base44 | UI และ API contract | Import OpenAPI แล้วเชื่อม API ด้วย user JWT |
| Google Drive / Sheets | เอกสารและ operational spreadsheet | Drive web หรือ OAuth ผ่าน n8n |
| Workers | งาน asynchronous | Source ใน GitHub และ deploy ไปยัง worker runtime |

การ push source ไป GitHub ไม่ได้อัปโหลดไฟล์ไปยัง Supabase, n8n, Base44 หรือ Drive โดยอัตโนมัติ การเชื่อมบัญชีและ deployment ต้องทำในบัญชีบริการนั้นโดยเจ้าของบัญชี

## 1. GitHub — Source และ CI

Clone repository:

```powershell
git clone https://github.com/MasterofCGN/CGNForce-AI-FinallyCore.git
Set-Location CGNForce-AI-FinallyCore
git switch cgn/identity-install-hardening-20261228
```

ทำงานผ่าน feature branch และ Pull Request ห้าม push ตรงเข้า `main`:

```powershell
git status --short
git add .
git commit -m "Describe the change"
git push -u origin HEAD
```

อัปโหลดผ่าน GitHub.com: เปิด Repository → Add file → Upload files → เลือก branch → Commit changes

ตั้งค่า CI secrets ที่ Repository → Settings → Secrets and variables → Actions เฉพาะค่าที่ workflow ใช้จริง ห้าม commit `.env` หรือใส่ secret ใน frontend

## 2. Supabase — Migration, Auth และ Storage

1. สร้างหรือเลือก Supabase project
2. เปิด SQL Editor แล้วรัน `db/supabase/migrations/0001_init_cgn_core.sql` ตาม migration order
3. รัน `db/supabase/seed.sql` เฉพาะเมื่อเหมาะกับ environment และตรวจผลก่อนรันซ้ำ
4. ตรวจตาราง registry, artifacts, jobs, schedules และ audit logs ตาม schema จริง
5. สร้าง/เชิญ operator ผ่าน Supabase Auth
6. สร้าง private Storage bucket สำหรับ assets
7. อัปโหลดไฟล์และคำนวณ SHA-256 ก่อนลงทะเบียน metadata ผ่าน Artifact Hub/API

ตัวอย่างคำนวณ hash บน PowerShell:

```powershell
Get-FileHash .\character-sheet.png -Algorithm SHA256
```

เก็บ `SUPABASE_URL` และ `SUPABASE_SERVICE_ROLE_KEY` เฉพาะ backend `.env` หรือ Secret Manager เท่านั้น Browser ต้องใช้ user access token ไม่ใช่ service-role key

## 3. n8n — Import Workflow

1. เข้า n8n แล้วเลือก Import from File
2. นำเข้า JSON จาก `workflows/n8n/`
3. ตรวจ Webhook paths และ URL ภายใน Docker Network ให้ตรงกับ service จริง
4. กำหนด worker URL, HMAC secret และ credentials ผ่าน n8n Credentials/Environment
5. ทดสอบด้วย payload ปลอมที่ไม่มีข้อมูลลับใน environment ทดสอบ
6. Publish เฉพาะ workflow ที่ตรวจสอบแล้ว

Workflow JSON เป็นเพียง workflow definition; ต้องตั้ง Credentials และ Activate/Pubish เองก่อนทำงานจริง

## 4. Base44 — ผูก UI กับ API

1. สร้าง application ใน Base44
2. นำเข้า `apps/base44-specs/openapi.yaml` หาก workspace รองรับ
3. ตั้ง API base URL เป็น HTTPS endpoint ของ CGN AI Center
4. ใช้ Supabase Auth user access token ผ่าน `Authorization: Bearer`
5. ทดสอบ GET/POST endpoints ใน preview ก่อน publish

OpenAPI เป็น contract ไม่ใช่ application ที่ deploy แล้ว ห้ามใส่ service-role key ใน client

## 5. Google Drive และ Sheets

สร้างโฟลเดอร์ Drive แยก input/approved/rendered/archive จากนั้นเชื่อม Google OAuth ผ่าน n8n Credentials และทดสอบ read/write กับไฟล์ทดสอบก่อนใช้งานจริง ใช้ record ID หรือ idempotency key ป้องกัน sync ซ้ำ

การเชื่อม Drive/Sheets ยังต้องกำหนด workflow และ OAuth credentials ในบัญชีของเจ้าของระบบ

## 6. Workers และการ deploy

Worker adapters อยู่ใน `workers/` และ callback helper อยู่ใน `packages/worker-runtime`.

ก่อน deploy worker:
- เติม processor จริงสำหรับงานที่ต้องทำ
- ตั้ง callback URL และ HMAC secret ใน Secret Manager
- กำหนด timeout, retry limit, idempotency และ dead-letter behavior
- ทดสอบ job lifecycle ตั้งแต่รับงานจน callback สำเร็จ
- ตรวจ artifact output และ audit log ก่อนเปิด schedule

การมี worker adapter ไม่ได้หมายความว่ามี model inference, video rendering, affiliate API หรือ social publishing ที่พร้อมใช้งานแล้ว

## 7. Command Deck

ติดตั้ง dependencies และเริ่ม API ตาม README จากนั้นเปิด Control Panel ผ่าน endpoint ที่ deployment กำหนด ใส่ Supabase user access token ผ่านหน้าตั้งค่าการเชื่อมต่อเท่านั้น Token ที่ใช้ใน browser ต้องเป็น user token และต้องมี RLS policy ที่ถูกต้อง

ก่อนเปิดให้เข้าจากภายนอก ต้องใช้ HTTPS, Authentication, CORS allowlist, firewall และ secret manager
