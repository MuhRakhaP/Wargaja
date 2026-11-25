# Rencana Backfill & Migrasi Pengurus Assignment (Phase 1)

## Tujuan
Memindahkan/melengkapi data pengurus dari model legacy (`users.role` + `rt/rw` teks) ke koleksi `pengurus_assignments` agar navigasi dan scoping berbasis assignment (Phase 0 sudah fallback ke legacy).

## Asumsi (sesuai keputusan saat ini)
- Scope: 1 RW (contoh RW07) memiliki beberapa RT (01,02,03). RW melihat semua RT dalam RW tersebut; RT hanya RT-nya.
- `admin` sistem tetap super admin (tidak dibuat assignment pengurus lokal kecuali keputusan lain).
- `security` adalah role **global** (diset di `users.role = 'security'`), diarahkan ke route placeholder `/security` (menunggu definisi akses lebih lanjut).
- Sekretaris: ada **Sekretaris RT** (`sekretaris_rt`, level RT, assignment di `pengurus_assignments`) dan **Sekretaris RW** (`sekretaris_rw`, level RW). Perlakuan navigasi mirip ketua RT/RW (Sekretaris RT ke shell RT, Sekretaris RW ke shell RW); detail akses data/fitur akan disesuaikan kemudian (RW dapat melihat konteks yang lebih luas sesuai kebutuhan).
- `treasurer` dan legacy `secretary` (global) **belum** dipetakan otomatis selain keputusan di atas — tetap pakai flow legacy sampai ada keputusan.
- Satu assignment aktif per user (MVP). Jabatan valid di `pengurus_assignments`: `ketua_rt`, `admin_rt`, `bendahara_rt`, `sekretaris_rt`, `ketua_rw`, `admin_rw`, `bendahara_rw`, `sekretaris_rw` (level `RT`/`RW`).

## Mapping legacy → assignment (yang bisa diotomasi)
| Legacy `users.role` / data | Kondisi data | Aksi backfill |
|---|---|---|
| `ketua_rt` | `rw` dan `rt` terisi dan valid | Buat `pengurus_assignments` aktif: `level=RT`, `jabatan=ketua_rt`, `rw`, `rt`, `status=active`. |
| `ketua_rw` | `rw` terisi | Buat assignment aktif: `level=RW`, `jabatan=ketua_rw`, `rw`, `rt=null`. |
| `secretary` (legacy global) | keputusan | Jika ingin Sekretaris RT: buat assignment `level=RT`, `jabatan=sekretaris_rt` (perlu `rt`). Jika Sekretaris RW: `level=RW`, `jabatan=sekretaris_rw`. Jika tetap global, biarkan role `secretary` (tidak pakai assignment) sampai ada keputusan final. |
| `security` | — | Set `users.role = 'security'` (global), tidak pakai `pengurus_assignments`. |
| `treasurer` | — | **Manual**: tentukan apakah bendahara RT atau RW, lalu buat assignment yang sesuai. |
| `resident`, `admin` | — | Tidak dibuat assignment pengurus (tetap). |

## Langkah eksekusi (manual / checklist)
1. **Audit data (Firestore Console / Admin SDK)**: query collection `users` dengan filter `role` in `['ketua_rt','ketua_rw','treasurer','secretary']` (jalankan beberapa query jika perlu). Untuk tiap dokumen catat minimal: `uid` (id dok), `name`/`displayName`/`email`, `role`, `rw`, `rt` (jika ada), `onboardingCompleted`.
2. **Normalisasi format**: samakan `rw` dan `rt` menjadi string 2 digit tanpa spasi (contoh: `7` → `07`, `3` → `03`). Simpan nilai final yang akan dipakai di `pengurus_assignments.rw` / `.rt`.
3. **Buat assignment untuk `ketua_rt`** (hanya jika `rw` dan `rt` valid): via Admin UI **Pengurus RT/RW** atau langsung Firestore. Pastikan belum ada assignment `active` lain untuk `userId` yang sama (MVP).
4. **Buat assignment untuk `ketua_rw`** (jika `rw` valid): `level='RW'`, `rt=null`.
5. **Daftar tindakan manual**:
   - **treasurer**: isi tabel di bawah, tentukan apakah `bendahara_rt` (perlu `rt`) atau `bendahara_rw` (tanpa `rt`), lalu buat assignment.
   - **secretary**: putuskan dulu (tetap global vs scoped) sebelum membuat assignment apa pun.
6. **Verifikasi**: login sebagai user hasil backfill → harus redirect ke `/rt` atau `/rw` sesuai assignment; cek menu sesuai jabatan (scoping data server-side belum aktif sampai rules diupdate).
7. **Setelah stabil**: Phase 2 (prioritas assignment + rules enforcement bersama @db-specialist), Phase 3 cleanup legacy.

## Checklist konkret (salin ke spreadsheet/catatan)

### A) ketua_rt
| uid | nama/email | role legacy | rw (raw) | rt (raw) | rw (final, 2 digit) | rt (final, 2 digit) | assignment dibuat? | catatan |
|---|---|---|---|---|---|---|---|---|
|  |  | ketua_rt |  |  |  |  |  |  |

Contoh isi assignment (Firestore doc di `pengurus_assignments`):
```json
{
  "userId": "<uid>",
  "level": "RT",
  "jabatan": "ketua_rt",
  "rw": "07",
  "rt": "01",
  "status": "active",
  "assignedBy": "<admin-uid>",
  "assignedAt": "<serverTimestamp>",
  "updatedAt": "<serverTimestamp>"
}
```

### B) ketua_rw
| uid | nama/email | role legacy | rw (raw) | rw (final) | assignment dibuat? | catatan |
|---|---|---|---|---|---|---|
|  |  | ketua_rw |  |  |  |  |

Contoh:
```json
{
  "userId": "<uid>",
  "level": "RW",
  "jabatan": "ketua_rw",
  "rw": "07",
  "rt": null,
  "status": "active",
  "assignedBy": "<admin-uid>",
  "assignedAt": "<serverTimestamp>",
  "updatedAt": "<serverTimestamp>"
}
```

### C) treasurer (manual — putuskan scope)
| uid | nama/email | rw/rt saat ini (jika ada) | target jabatan (`bendahara_rt` / `bendahara_rw`) | rw final | rt final (jika RT) | assignment dibuat? | catatan |
|---|---|---|---|---|---|---|---|
|  |  |  |  |  |  |  |  |

### D) secretary (keputusan)
| uid | nama/email | keputusan | catatan |
|---|---|---|---|
|  |  | tetap global / buat scoped (jelaskan level/rw/rt) |  |

## Catatan implementasi teknis
- Collection: `pengurus_assignments`. Query aktif: `userId == uid` AND `status == 'active'` (sudah didukung service).
- Hindari duplikat: sebelum insert, cek apakah sudah ada assignment aktif untuk user yang sama (MVP asumsi 1 aktif).
- Perubahan Firestore rules/indexes untuk enforce scope dilakukan oleh **@db-specialist** di fase berikutnya.
