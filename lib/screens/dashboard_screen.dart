import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:journal_trend_analyzer/state_management/journal_provider.dart';
import '../widgets/analytic_card.dart'; // 1. Import widget mới

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sử dụng Consumer để widget tự động cập nhật khi dữ liệu trong provider thay đổi.
    return Consumer<JournalProvider>(
      builder: (context, provider, child) {
        // Nếu chưa có dữ liệu, hiển thị thông báo hướng dẫn.
        if (provider.publications.isEmpty) {
          return const Center(
            child: Text('Please perform a search to see statistics.'),
          );
        }
        // Loại bỏ Scaffold và AppBar thừa.
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsGrid(context, provider),
              const SizedBox(height: 24),
              _buildRankedList(
                context,
                title: 'Top Contributing Journals',
                icon: Icons.library_books,
                data: provider.topJournals,
              ),
              const SizedBox(height: 24),
              _buildRankedList(
                context,
                title: 'Top Contributing Authors',
                icon: Icons.person,
                data: provider.topAuthors,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid(BuildContext context, JournalProvider provider) {
    return GridView.count(
      crossAxisCount: 2, // 2 cột
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16, // Điều chỉnh tỉ lệ card
      children: [
        // 2. Thay thế _buildStatCard bằng AnalyticCard
        AnalyticCard(
          title: 'Total Publications',
          value: provider.totalPublications.toString(),
          icon: Icons.article,
          color: Colors.blue,
        ),
        AnalyticCard(
          title: 'Avg. Citations',
          value: provider.averageCitationCount.toStringAsFixed(1),
          icon: Icons.format_quote,
          color: Colors.green,
        ),
        AnalyticCard(
          title: 'Most Active Year',
          value: provider.mostActiveYear?.toString() ?? 'N/A',
          icon: Icons.calendar_today,
          color: Colors.orange,
        ),
        AnalyticCard(
          title: 'Top Journal',
          value: provider.topJournals.keys.firstOrNull ?? 'N/A',
          icon: Icons.star,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildRankedList(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Map<String, int> data,
  }) {
    final entries = data.entries.take(10).toList(); // Lấy top 10

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('No data available.'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(entry.key),
                trailing: Chip(
                  label: Text(entry.value.toString()),
                  avatar: Icon(
                    Icons.article_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
