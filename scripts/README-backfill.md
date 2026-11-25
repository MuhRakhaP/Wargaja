# Backfill Pengurus Assignments (script helper)

Script: `backfill-pengurus-assignments.js`

## Persiapan
1. Install dependency di root project (sekali):
   ```bash
   npm init -y
   npm i firebase-admin
   ```
   (atau tambahkan ke `package.json` yang sudah ada jika perlu)

2. Siapkan **Firebase service account JSON** (dari Firebase Console → Project settings → Service accounts).
3. Set environment variable (PowerShell):
   ```powershell
   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\service-account.json"
   ```

## Perintah

### 1) List user target (untuk diisi ke checklist)
```bash
node scripts/backfill-pengurus-assignments.js list
```
Output JSON berisi user dengan role: `ketua_rt`, `ketua_rw`, `treasurer`, `secretary`.

### 2) Apply assignment dari file JSON
Buat file `assignments.json`, contoh:
```json
[
  { "userId": "UID1", "level": "RT", "jabatan": "ketua_rt", "rw": "07", "rt": "01", "status": "active" },
  { "userId": "UID2", "level": "RW", "jabatan": "ketua_rw", "rw": "07", "rt": null, "status": "active" }
]
```
Lalu jalankan:
```bash
node scripts/backfill-pengurus-assignments.js apply ./assignments.json
```

Catatan:
- Script **skip** jika user sudah punya assignment `active` di `pengurus_assignments` (MVP safety).
- `rt` wajib diisi jika `level` = `RT`.
- Setelah apply, verifikasi login user tersebut (harus redirect ke `/rt` atau `/rw` sesuai assignment).
