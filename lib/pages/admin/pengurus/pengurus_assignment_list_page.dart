import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:wargaja/services/user_directory.dart';
import 'package:wargaja/theme/app_colors.dart';
import 'package:wargaja/utils/role_helper.dart';
import 'package:wargaja/widgets/rukunin_app_bar.dart';

class PengurusAssignmentListPage extends StatefulWidget {
  const PengurusAssignmentListPage({super.key});

  @override
  State<PengurusAssignmentListPage> createState() =>
      _PengurusAssignmentListPageState();
}

class _PengurusAssignmentListPageState
    extends State<PengurusAssignmentListPage> {
  final _firestore = FirebaseFirestore.instance;

  Future<void> _showAssignmentDialog({DocumentSnapshot? doc}) async {
    final isEdit = doc != null;
    final data = doc?.data() as Map<String, dynamic>?;

    final userIdCtrl = TextEditingController(text: data?['userId'] ?? '');
    final rwCtrl = TextEditingController(text: data?['rw'] ?? '');
    final rtCtrl = TextEditingController(text: data?['rt'] ?? '');

    String level = (data?['level'] ?? 'RW') as String;
    String jabatan = (data?['jabatan'] ?? 'ketua_rw') as String;
    String status = (data?['status'] ?? 'active') as String;

    final jabatanOptionsRw = const [
      'ketua_rw',
      'admin_rw',
      'bendahara_rw',
      'sekretaris_rw',
    ];
    final jabatanOptionsRt = const [
      'ketua_rt',
      'admin_rt',
      'bendahara_rt',
      'sekretaris_rt',
    ];

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            final jabatanOptions = level == 'RT'
                ? jabatanOptionsRt
                : jabatanOptionsRw;
            // Ensure current jabatan is valid for level
            if (!jabatanOptions.contains(jabatan)) {
              jabatan = jabatanOptions.first;
            }

            return AlertDialog(
              title: Text(isEdit ? 'Edit Pengurus' : 'Tambah Pengurus'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: userIdCtrl,
                      decoration: const InputDecoration(
                        labelText: 'User ID (UID)',
                        hintText: 'Masukkan UID pengguna',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: level,
                      decoration: const InputDecoration(labelText: 'Level'),
                      items: const [
                        DropdownMenuItem(value: 'RW', child: Text('RW')),
                        DropdownMenuItem(value: 'RT', child: Text('RT')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setLocal(() {
                          level = v;
                          // reset jabatan to first of new list
                          jabatan =
                              (level == 'RT'
                                      ? jabatanOptionsRt
                                      : jabatanOptionsRw)
                                  .first;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: jabatan,
                      decoration: const InputDecoration(labelText: 'Jabatan'),
                      items: jabatanOptions
                          .map(
                            (j) => DropdownMenuItem(value: j, child: Text(j)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setLocal(() => jabatan = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: rwCtrl,
                      decoration: const InputDecoration(
                        labelText: 'RW',
                        hintText: 'Contoh: 05',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: rtCtrl,
                      decoration: const InputDecoration(
                        labelText: 'RT (opsional jika RW)',
                        hintText: 'Contoh: 03 (wajib untuk level RT)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(
                          value: 'active',
                          child: Text('active'),
                        ),
                        DropdownMenuItem(
                          value: 'inactive',
                          child: Text('inactive'),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('pending'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setLocal(() => status = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Catatan: isi userId (UID) manual untuk MVP.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final userId = userIdCtrl.text.trim();
                    final rw = rwCtrl.text.trim();
                    final rt = rtCtrl.text.trim();

                    if (userId.isEmpty || rw.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('User ID dan RW wajib diisi.'),
                        ),
                      );
                      return;
                    }
                    if (level == 'RT' && rt.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('RT wajib diisi untuk level RT.'),
                        ),
                      );
                      return;
                    }

                    final payload = <String, dynamic>{
                      'userId': userId,
                      'level': level,
                      'jabatan': jabatan,
                      'rw': rw,
                      'rt': rt.isEmpty ? null : rt,
                      'status': status,
                      'updatedAt': FieldValue.serverTimestamp(),
                    };

                    try {
                      final existing = doc;
                      if (existing != null) {
                        await _firestore
                            .collection('pengurus_assignments')
                            .doc(existing.id)
                            .update(payload);
                      } else {
                        payload['assignedAt'] = FieldValue.serverTimestamp();
                        payload['assignedBy'] =
                            FirebaseAuth.instance.currentUser?.uid;
                        await _firestore
                            .collection('pengurus_assignments')
                            .add(payload);
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEdit
                                  ? 'Pengurus diperbarui.'
                                  : 'Pengurus ditambahkan.',
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Gagal menyimpan: $e')),
                        );
                      }
                    }
                  },
                  child: Text(isEdit ? 'Simpan' : 'Tambah'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _toggleStatus(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>?;
    final current = (data?['status'] ?? 'inactive') as String;
    final next = current == 'active' ? 'inactive' : 'active';
    try {
      await _firestore.collection('pengurus_assignments').doc(doc.id).update({
        'status': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Status diubah menjadi $next.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const RukuninAppBar(title: 'Pengurus (RT/RW)'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssignmentDialog(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestore.collection(UserDirectory.collection).snapshots(),
        builder: (context, usersSnapshot) {
          final names = <String, String>{};
          for (final userDoc in usersSnapshot.data?.docs ?? const []) {
            names[userDoc.id] = UserDirectory.displayName(
              userDoc.data(),
              userDoc.id,
            );
          }
          return StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('pengurus_assignments')
                .orderBy('assignedAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Error: ${snapshot.error}'),
                  ),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Center(child: Text('Belum ada data pengurus.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final d = doc.data() as Map<String, dynamic>;
                  final userId = (d['userId'] ?? '-') as String;
                  final level = (d['level'] ?? '-') as String;
                  final jabatan = RoleHelper.getDisplayName(
                    (d['jabatan'] ?? '') as String,
                  );
                  final rw = (d['rw'] ?? '-') as String;
                  final rt = (d['rt'] ?? '') as String;
                  final status = (d['status'] ?? '-') as String;
                  final personName = names[userId] ?? 'Pengguna tidak dikenal';

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(
                          UserDirectory.initials(personName),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Text(
                        personName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '$jabatan ($level)\nRW: $rw${rt.isNotEmpty ? " / RT: $rt" : ""} • Status: $status',
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') {
                            _showAssignmentDialog(doc: doc);
                          } else if (v == 'toggle') {
                            _toggleStatus(doc);
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          PopupMenuItem(
                            value: 'toggle',
                            child: Text(
                              status == 'active'
                                  ? 'Set inactive'
                                  : 'Set active',
                            ),
                          ),
                        ],
                      ),
                      onTap: () => _showAssignmentDialog(doc: doc),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
