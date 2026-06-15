import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/publication_model.dart';

/// Exception tùy chỉnh cho các lỗi liên quan đến API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      'ApiException: $message ${statusCode != null ? '(Status: $statusCode)' : ''}';
}

class OpenAlexApiService {
  static const String baseUrl = 'https://api.openalex.org/works';

  Future<List<PublicationModel>> fetchPublications(
    String keyword, {
    int retries = 3, // Tăng số lần thử lại từ 2 lên 3
  }) async {
    if (keyword.trim().isEmpty) return [];

    // Tìm kiếm bài viết theo từ khóa và giới hạn lấy về tối đa 40 bài để có đủ tập mẫu tính thống kê
    // Thêm tham số mailto vào cuối để vào Polite Pool của OpenAlex, tránh lỗi 503
    final url = Uri.parse(
      '$baseUrl?search=${Uri.encodeComponent(keyword)}&per_page=40&mailto=your.email@example.com',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];

        // Map danh sách JSON thô sang Object Model dữ liệu sạch
        return results
            .map((jsonItem) => PublicationModel.fromJson(jsonItem))
            .toList();
      } else if (response.statusCode == 503 && retries > 0) {
        // Nếu gặp lỗi 503 và vẫn còn lượt thử lại
        print(
          'Service unavailable (503), retrying in 3 seconds... (${retries - 1} retries left)',
        );
        await Future.delayed(
          const Duration(seconds: 3),
        ); // Tăng thời gian chờ lên 3 giây
        return fetchPublications(keyword, retries: retries - 1);
      } else {
        // Các lỗi khác hoặc hết lượt thử lại
        throw ApiException(
          'Failed to load OpenAlex data', // Chỉ truyền message, không kèm status code
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      // Nếu đã là ApiException, re-throw nó để tránh lồng lỗi
      rethrow;
    } catch (e) {
      // Bắt các lỗi khác (ví dụ: lỗi mạng, lỗi phân tích JSON)
      throw ApiException(
        'Network error or data parsing failed: ${e.toString()}',
      );
    }
  }
}
