import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wargaja/models/menu_item.dart';
import 'package:wargaja/services/user_directory.dart';
import 'package:wargaja/theme/app_colors.dart';
import 'package:wargaja/utils/role_helper.dart';
import 'package:wargaja/widgets/menu_tabs_section.dart';
import 'package:wargaja/widgets/rukunin_app_bar.dart';
import 'package:wargaja/widgets/welcome_role_card.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _totalWarga = 0;
  int _pendingCount = 0;
  int _kegiatanCount = 0;
  bool _loadingStats = true;
  String _roleLabel = 'Admin';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loadingStats = true);
    try {
      final usersSnap = await FirebaseFirestore.instance
          .collection('users')
          .get();
      int warga = 0;
      int pending = 0;
      String roleLabel = 'Admin';
      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      for (final doc in usersSnap.docs) {
        final data = doc.data();
        if (UserDirectory.isResident(data)) warga++;
        if (UserDirectory.isPendingAccount(data)) pending++;
        if (currentUid != null && doc.id == currentUid) {
          final roleName = RoleHelper.getDisplayName(UserDirectory.role(data));
          final rw = UserDirectory.text(data['rw'], '');
          final rt = UserDirectory.text(data['rt'], '');
          if (rw.isNotEmpty) {
            roleLabel = '$roleName RW $rw';
          } else if (rt.isNotEmpty) {
            roleLabel = '$roleName RT $rt';
          } else {
            roleLabel = roleName;
          }
        }
      }
      // Try to count activities if collection exists
      int kegiatan = 0;
      try {
        final actSnap = await FirebaseFirestore.instance
            .collection('activities')
            .get();
        kegiatan = actSnap.docs.length;
      } catch (_) {
        kegiatan = 0;
      }

      if (!mounted) return;
      setState(() {
        _totalWarga = warga;
        _pendingCount = pending;
        _kegiatanCount = kegiatan;
        _roleLabel = roleLabel;
        _loadingStats = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RukuninAppBar(title: 'Beranda', showNotification: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                children: [
                  WelcomeRoleCard(
                    greeting: 'Selamat datang kembali!',
                    role: _roleLabel,
                    icon: Icons.admin_panel_settings,
                  ),
                  const SizedBox(height: 20),
                  _compactStats(context),
                ],
              ),
            ),
            const SizedBox(height: 24),
            MenuTabsSection(
              tabs: _getMenuTabs(context),
              sectionTitle: 'Menu Admin',
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _recentActivity(),
            ),
          ],
        ),
      ),
    );
  }

  List<TabData> _getMenuTabs(BuildContext context) {
    return [
      TabData(
        label: 'Administrasi',
        icon: Icons.manage_accounts_rounded,
        hasNotification: true,
        items: [
          MenuItem(
            label: 'Kelola Akun',
            icon: Icons.manage_accounts_rounded,
            onTap: () => context.push('/admin/akun'),
          ),
          MenuItem(
            label: 'Role & Permissions',
            icon: Icons.verified_user_rounded,
            onTap: () => context.push('/admin/role'),
          ),
          MenuItem(
            label: 'Kelola Role Pengguna',
            icon: Icons.manage_search_rounded,
            onTap: () => context.push('/admin/role-users'),
          ),
          MenuItem(
            label: 'Pengurus RT/RW',
            icon: Icons.badge_rounded,
            onTap: () => context.push('/admin/pengurus-assignments'),
          ),
          MenuItem(
            label: 'Permintaan Akun',
            icon: Icons.person_add_rounded,
            onTap: () => context.push('/admin/account-requests'),
          ),
          MenuItem(
            label: 'Data Warga',
            icon: Icons.people_rounded,
            onTap: () => context.push('/admin/warga'),
          ),
          MenuItem(
            label: 'Verifikasi Data',
            icon: Icons.fact_check_rounded,
            onTap: () => context.push('/admin/verifikasi'),
          ),
        ],
      ),
      TabData(
        label: 'Keuangan',
        icon: Icons.account_balance_rounded,
        items: [
          MenuItem(
            label: 'Laporan RT/RW',
            icon: Icons.assessment_rounded,
            onTap: () => context.push('/admin/financial-reports'),
          ),
          MenuItem(
            label: 'Persetujuan Bendahara',
            icon: Icons.approval_rounded,
            onTap: () => context.push('/admin/treasurer-approvals'),
          ),
          MenuItem(
            label: 'Anggaran Tahunan',
            icon: Icons.calendar_view_month_rounded,
            onTap: () => context.push('/admin/annual-budget'),
          ),
          MenuItem(
            label: 'Monitor Iuran',
            icon: Icons.payments_rounded,
            onTap: () => context.push('/admin/keuangan'),
          ),
        ],
      ),
      TabData(
        label: 'Komunitas',
        icon: Icons.groups_rounded,
        hasNotification: true,
        items: [
          MenuItem(
            label: 'Persetujuan Pengumuman',
            icon: Icons.campaign_rounded,
            onTap: () => context.push('/admin/pengumuman'),
          ),
          MenuItem(
            label: 'Persetujuan Kegiatan',
            icon: Icons.event_rounded,
            onTap: () => context.push('/admin/kegiatan'),
          ),
          MenuItem(
            label: 'Kelola Laporan',
            icon: Icons.report_rounded,
            onTap: () => context.push('/admin/laporan'),
          ),
          MenuItem(
            label: 'Peraturan Desa',
            icon: Icons.gavel_rounded,
            onTap: () => context.push('/admin/village-rules'),
          ),
        ],
      ),
      TabData(
        label: 'Sistem',
        icon: Icons.settings_rounded,
        items: [
          MenuItem(
            label: 'Pengaturan Sistem',
            icon: Icons.settings_rounded,
            onTap: () => context.pushNamed('admin-system-settings'),
          ),
          MenuItem(
            label: 'Analitik',
            icon: Icons.analytics_rounded,
            onTap: () => context.push('/admin/analytics'),
          ),
          MenuItem(
            label: 'Log Aktivitas',
            icon: Icons.history_rounded,
            onTap: () => context.push('/admin/activity-logs'),
          ),
          MenuItem(
            label: 'Backup Data',
            icon: Icons.backup_rounded,
            onTap: () => context.push('/admin/backup'),
          ),
        ],
      ),
    ];
  }

  Widget _compactStats(BuildContext context) {
    final wargaText = _loadingStats ? '...' : '$_totalWarga';
    final pendingText = _loadingStats ? '...' : '$_pendingCount';
    final kegiatanText = _loadingStats ? '...' : '$_kegiatanCount';
    return Row(
      children: [
        Expanded(
          child: _compactStatCard(
            wargaText,
            'Warga',
            Icons.people_rounded,
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _compactStatCard(
            pendingText,
            'Pending',
            Icons.pending_actions_rounded,
            AppColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _compactStatCard(
            kegiatanText,
            'Kegiatan',
            Icons.event_rounded,
            AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _compactStatCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _recentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aktivitas Terkini',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/admin/activity-logs'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Lihat Semua',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Text(
            'Data aktivitas akan dimuat dari log (belum dihubungkan).',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
