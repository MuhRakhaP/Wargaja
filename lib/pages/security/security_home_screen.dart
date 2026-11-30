import 'package:flutter/material.dart';
import 'package:wargaja/pages/security/security_patrol_history_tab.dart';
import 'package:wargaja/pages/security/security_scan_qr_tab.dart';
import 'package:wargaja/widgets/rukunin_app_bar.dart';

class SecurityHomeScreen extends StatelessWidget {
  const SecurityHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const RukuninAppBar(title: 'Patroli Security'),
        body: const Column(
          children: [
            Material(
              color: Colors.white,
              child: TabBar(
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.black,
                tabs: [
                  Tab(text: 'Riwayat Patroli'),
                  Tab(text: 'Scan QR'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  SecurityPatrolHistoryTab(),
                  SecurityScanQrTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
