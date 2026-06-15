import 'package:flutter/material.dart';
import '../models/publication_model.dart';

/// Một Card hiển thị thông tin tóm tắt của một bài báo khoa học.
///
/// Widget này được thiết kế để sử dụng trong một danh sách, nhận vào
/// một [PublicationModel] và một callback [onTap] để xử lý sự kiện nhấn.
class PublicationCard extends StatelessWidget {
  final PublicationModel publication;
  final VoidCallback onTap;

  const PublicationCard({
    super.key,
    required this.publication,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias, // Đảm bảo hiệu ứng ripple không bị tràn
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tiêu đề bài báo
              Text(
                publication.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16, // Theo yêu cầu
                ),
              ),
              const SizedBox(height: 8),

              // Tên tạp chí
              Text(
                publication.journalName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 13, // Theo yêu cầu
                ),
              ),
              const SizedBox(height: 12),

              // Hàng dưới cùng: Năm và số trích dẫn
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Cụm bên trái: Năm xuất bản
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Colors.grey.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        publication.publicationYear.toString(),
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),

                  // Cụm bên phải: Số citation. Bọc trong Flexible để tránh overflow.
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withAlpha(
                          128,
                        ), // 0.5 opacity
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${publication.citationCount} citations',
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
