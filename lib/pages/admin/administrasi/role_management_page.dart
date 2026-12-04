import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wargaja/services/user_directory.dart';
import 'package:wargaja/theme/app_colors.dart';
import 'package:wargaja/widgets/rukunin_app_bar.dart';

class RoleManagementPage extends StatefulWidget {
  const RoleManagementPage({super.key});

  @override
  State<RoleManagementPage> createState() => _RoleManagementPageState();
}

class _RoleManagementPageState extends State<RoleManagementPage> {
  bool _loading = true;
  Map<String, int> _roleCounts = {};

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    setState(() => _loading = true);
    try {
      final snap = await FirebaseFirestore.instance
          .collection(UserDirectory.collection)
          .get();
      final counts = <String, int>{
        'admin': 0,
        'ketua_rt': 0,
        'ketua_rw': 0,
        'secretary': 0,
        'treasurer': 0,
        'resident': 0,
        'security': 0,
      };
      for (final doc in snap.docs) {
        final role = (doc.data()['role'] ?? 'resident').toString();
        if (counts.containsKey(role)) {
          counts[role] = (counts[role] ?? 0) + 1;
        } else {
          counts[role] = (counts[role] ?? 0) + 1;
        }
      }
      if (!mounted) return;
      setState(() {
        _roleCounts = counts;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data role: $e')));
    }
  }

  List<Map<String, dynamic>> _buildRoleCards() {
    return [
      {
        'name': 'Admin Sistem',
        'icon': Icons.admin_panel_settings,
        'color': Colors.red,
        'description': 'Akses penuh ke seluruh sistem',
        'count': _roleCounts['admin'] ?? 0,
        'permissions': [
          'Kelola Pengguna',
          'Kelola Role',
          'Kelola Data',
          'Kelola Keuangan',
          'Kelola Laporan',
        ],
      },
      {
        'name': 'Ketua RT',
        'icon': Icons.supervised_user_circle,
        'color': Colors.blue,
        'description': 'Mengelola data RT',
        'count': _roleCounts['ketua_rt'] ?? 0,
        'permissions': [
          'Kelola Warga RT',
          'Kelola Kegiatan',
          'Lihat Laporan',
          'Verifikasi Data',
        ],
      },
      {
        'name': 'Ketua RW',
        'icon': Icons.account_balance,
        'color': Colors.purple,
        'description': 'Mengelola data RW',
        'count': _roleCounts['ketua_rw'] ?? 0,
        'permissions': [
          'Kelola Warga RW',
          'Kelola Kegiatan',
          'Lihat Laporan',
          'Verifikasi Data',
        ],
      },
      {
        'name': 'Bendahara',
        'icon': Icons.account_balance_wallet,
        'color': Colors.green,
        'description': 'Mengelola keuangan dan iuran',
        'count': _roleCounts['treasurer'] ?? 0,
        'permissions': [
          'Kelola Iuran',
          'Kelola Kas',
          'Lihat Laporan Keuangan',
          'Verifikasi Pembayaran',
        ],
      },
      {
        'name': 'Sekretaris (legacy/global)',
        'icon': Icons.description,
        'color': Colors.orange,
        'description': 'Mengelola administrasi dan arsip (role global)',
        'count': _roleCounts['secretary'] ?? 0,
        'permissions': [
          'Kelola Pengumuman',
          'Kelola Surat',
          'Kelola Arsip',
          'Lihat Laporan',
        ],
      },
      {
        'name': 'Security',
        'icon': Icons.security_outlined,
        'color': Colors.teal,
        'description': 'Akses role Security (global)',
        'count': _roleCounts['security'] ?? 0,
        'permissions': [
          'Scan QR Patroli',
          'Lihat Jadwal Ronda',
          'Lapor Kejadian',
        ],
      },
      {
        'name': 'Warga',
        'icon': Icons.person,
        'color': Colors.grey,
        'description': 'Akses terbatas untuk warga',
        'count': _roleCounts['resident'] ?? 0,
        'permissions': [
          'Lihat Pengumuman',
          'Lihat Kegiatan',
          'Bayar Iuran',
          'Buat Laporan',
        ],
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final roles = _buildRoleCards();
    final totalRoles = roles.length;
    final totalUsers = _roleCounts.values.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const RukuninAppBar(title: 'Manajemen Role'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCounts,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.security,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Manajemen Role & Hak Akses',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Data jumlah pengguna diambil dari Firestore (users.role)',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.groups,
                              label: 'Total Tipe Role',
                              value: '$totalRoles',
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.people,
                              label: 'Total Pengguna',
                              value: '$totalUsers',
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => context.push('/admin/akun'),
                              icon: const Icon(Icons.manage_accounts, size: 20),
                              label: const Text('Kelola Akun'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  context.push('/admin/role-users'),
                              icon: const Icon(Icons.edit, size: 20),
                              label: const Text('Ubah Role User'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Daftar Role Sistem',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: roles.length,
                        itemBuilder: (context, index) {
                          final role = roles[index];
                          return _buildRoleCard(context, role);
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, Map<String, dynamic> role) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (role['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              role['icon'] as IconData,
              color: role['color'] as Color,
              size: 24,
            ),
          ),
          title: Text(
            role['name'] as String,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                role['description'] as String,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (role['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${role['count']} pengguna',
                  style: TextStyle(
                    fontSize: 11,
                    color: role['color'] as Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Izin Akses:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (role['permissions'] as List<String>).map((perm) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: role['color'] as Color,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              perm,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
