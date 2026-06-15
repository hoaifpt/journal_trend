import 'package:flutter/material.dart';
import '../models/publication_model.dart';

class DetailScreen extends StatelessWidget {
  final PublicationModel publication;

  const DetailScreen({super.key, required this.publication});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publication Details'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              publication.title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              context,
              Icons.person,
              'Authors',
              publication.authors.join(', '),
            ),
            _buildDetailRow(
              context,
              Icons.calendar_today,
              'Year',
              publication.publicationYear.toString(),
            ),
            _buildDetailRow(
              context,
              Icons.library_books,
              'Journal',
              publication.journalName,
            ),
            _buildDetailRow(
              context,
              Icons.format_quote,
              'Citations',
              publication.citationCount.toString(),
              isChip: true,
            ),
            _buildDetailRow(context, Icons.link, 'DOI', publication.doi),
            const SizedBox(height: 24),
            Text('Abstract', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              publication.abstractText,
              textAlign: TextAlign.justify,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isChip = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                if (isChip)
                  Chip(
                    label: Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer,
                  )
                else
                  Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
