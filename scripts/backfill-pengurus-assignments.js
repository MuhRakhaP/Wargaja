#!/usr/bin/env node
/**
 * Backfill helper for pengurus_assignments (Wargaja).
 *
 * Prerequisites:
 * - Node.js 18+
 * - npm i firebase-admin
 * - Set GOOGLE_APPLICATION_CREDENTIALS to your Firebase service account JSON path
 *   (or place service-account.json next to this script and set env accordingly)
 *
 * Usage:
 *   node scripts/backfill-pengurus-assignments.js list
 *     -> Prints users with role in [ketua_rt, ketua_rw, treasurer, secretary]
 *
 *   node scripts/backfill-pengurus-assignments.js apply ./assignments.json
 *     -> Reads JSON array and writes to pengurus_assignments (adds assignedAt/updatedAt)
 *        Skips if there is already an active assignment for the same userId (MVP safety).
 *
 * Example assignments.json:
 * [
 *   { "userId":"UID1", "level":"RT", "jabatan":"ketua_rt", "rw":"07", "rt":"01", "status":"active" },
 *   { "userId":"UID2", "level":"RW", "jabatan":"ketua_rw", "rw":"07", "rt": null, "status":"active" }
 * ]
 */

const fs = require('fs');
const path = require('path');

async function main() {
  // eslint-disable-next-line @typescript-eslint/no-var-requires
  const admin = require('firebase-admin');

  if (!admin.apps.length) {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(),
    });
  }

  const db = admin.firestore();
  const cmd = process.argv[2];

  if (cmd === 'list') {
    const roles = ['ketua_rt', 'ketua_rw', 'treasurer', 'secretary'];
    const out = [];
    for (const role of roles) {
      const snap = await db.collection('users').where('role', '==', role).get();
      snap.forEach((doc) => {
        const d = doc.data() || {};
        out.push({
          uid: doc.id,
          role,
          name: d.name || d.displayName || null,
          email: d.email || null,
          rw: d.rw ?? null,
          rt: d.rt ?? null,
          onboardingCompleted: d.onboardingCompleted ?? null,
        });
      });
    }
    console.log(JSON.stringify(out, null, 2));
    console.log(`\nTotal: ${out.length}`);
    return;
  }

  if (cmd === 'apply') {
    const filePath = process.argv[3];
    if (!filePath) {
      console.error('Usage: node backfill-pengurus-assignments.js apply <path-to-json>');
      process.exit(1);
    }
    const abs = path.resolve(process.cwd(), filePath);
    const raw = fs.readFileSync(abs, 'utf8');
    const items = JSON.parse(raw);
    if (!Array.isArray(items)) {
      console.error('JSON must be an array of assignment objects.');
      process.exit(1);
    }

    let created = 0;
    let skipped = 0;
    for (const item of items) {
      const userId = item.userId;
      if (!userId || typeof userId !== 'string') {
        console.warn('Skip: missing userId', item);
        skipped++;
        continue;
      }
      const level = item.level;
      const jabatan = item.jabatan;
      const rw = item.rw;
      const rt = item.rt ?? null;
      const status = item.status || 'active';

      if (level !== 'RT' && level !== 'RW') {
        console.warn('Skip invalid level for', userId, level);
        skipped++;
        continue;
      }
      if (!jabatan || !rw) {
        console.warn('Skip missing jabatan/rw for', userId);
        skipped++;
        continue;
      }
      if (level === 'RT' && !rt) {
        console.warn('Skip RT level without rt for', userId);
        skipped++;
        continue;
      }

      const existing = await db
        .collection('pengurus_assignments')
        .where('userId', '==', userId)
        .where('status', '==', 'active')
        .limit(1)
        .get();
      if (!existing.empty) {
        console.warn('Skip: user already has active assignment', userId);
        skipped++;
        continue;
      }

      await db.collection('pengurus_assignments').add({
        userId,
        level,
        jabatan,
        rw: String(rw),
        rt: level === 'RT' ? String(rt) : null,
        status,
        assignedBy: 'backfill-script',
        assignedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      console.log('Created assignment for', userId, jabatan, level);
      created++;
    }
    console.log(`\nDone. created=${created} skipped=${skipped}`);
    return;
  }

  console.log(`Usage:
  node scripts/backfill-pengurus-assignments.js list
  node scripts/backfill-pengurus-assignments.js apply <assignments.json>
`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});