import 'package:flutter/material.dart';
import 'report_detail_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Rapoarte', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildReportCard(
              context,
              icon: Icons.account_balance,
              title: 'Sold total bancă',
              subtitle: 'Suma tuturor conturilor interne',
              endpoint: 'total-balance',
            ),
            _buildReportCard(
              context,
              icon: Icons.people,
              title: 'Top 5 clienți',
              subtitle: 'Clienții cu cel mai mare sold',
              endpoint: 'top-clients',
            ),
            _buildReportCard(
              context,
              icon: Icons.swap_horiz,
              title: 'Tranzacții pe tip',
              subtitle: 'Numărul de tranzacții pe fiecare tip',
              endpoint: 'transactions-by-type',
            ),
            _buildReportCard(
              context,
              icon: Icons.receipt_long,
              title: 'Tranzacții cont intern',
              subtitle: 'Ultimele 20 de tranzacții ale unui cont intern',
              endpoint: 'internal-transactions',
            ),
            _buildReportCard(
              context,
              icon: Icons.warning,
              title: 'Reconciliere',
              subtitle: 'Conturi cu diferențe între cache și ledger',
              endpoint: 'reconciliation',
            ),
            _buildReportCard(
              context,
              icon: Icons.person_add,
              title: 'Clienți noi pe lună',
              subtitle: 'Numărul de clienți noi în ultimele 6 luni',
              endpoint: 'new-clients',
            ),
            _buildReportCard(
              context,
              icon: Icons.attach_money,
              title: 'Media soldului pe tip',
              subtitle: 'Soldul mediu pentru fiecare tip de cont',
              endpoint: 'avg-balance-by-type',
            ),
            _buildReportCard(
              context,
              icon: Icons.euro,
              title: 'Clienți cu cont EUR',
              subtitle: 'Clienții care dețin cel puțin un cont în EUR',
              endpoint: 'clients-with-eur',
            ),
            _buildReportCard(
              context,
              icon: Icons.trending_up,
              title: 'Tranzacții peste medie',
              subtitle: 'Tranzacțiile cu sumă mai mare decât media',
              endpoint: 'transactions-above-average',
            ),
            _buildReportCard(
              context,
              icon: Icons.access_time,
              title: 'Ultima tranzacție per cont',
              subtitle: 'Cea mai recentă mișcare pentru fiecare cont',
              endpoint: 'last-transaction-per-account',
            ),
            _buildReportCard(
              context,
              icon: Icons.money,
              title: 'Clienți cu cont RON',
              subtitle: 'Clienții care au cel puțin un cont în lei',
              endpoint: 'clients-with-ron',
            ),
            _buildReportCard(
              context,
              icon: Icons.timeline,
              title: 'Transferuri în ultimele 3 luni',
              subtitle: 'Numărul de transferuri pe fiecare lună',
              endpoint: 'transfers-last-3-months',
            ),
            _buildReportCard(
              context,
              icon: Icons.bar_chart,
              title: 'Volum transferuri (3 luni)',
              subtitle: 'Suma totală transferată pe lună',
              endpoint: 'transfer-volume-last-3-months',
            ),
            _buildReportCard(
              context,
              icon: Icons.star,
              title: 'Top 5 conturi active',
              subtitle: 'Conturile cu cele mai multe tranzacții',
              endpoint: 'top-active-accounts',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String endpoint,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.purple.shade700, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReportDetailScreen(endpoint: endpoint),
            ),
          );
        },
      ),
    );
  }
}