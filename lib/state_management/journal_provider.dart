import 'package:flutter/foundation.dart';
import '../models/publication_model.dart';
import '../services/openalex_api_service.dart';

class JournalProvider with ChangeNotifier {
  final OpenAlexApiService _apiService = OpenAlexApiService();

  List<PublicationModel> _publications = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters để UI truy cập vào trạng thái
  List<PublicationModel> get publications => _publications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Phương thức tìm kiếm và nạp dữ liệu bài báo từ OpenAlex API.
  Future<void> searchPublications(String keyword) async {
    _isLoading = true;
    _errorMessage = null;
    // Xóa kết quả tìm kiếm cũ ngay khi bắt đầu tìm kiếm mới để UI hiển thị loading
    _publications = [];
    notifyListeners(); // Thông báo cho UI biết quá trình tải bắt đầu

    try {
      _publications = await _apiService.fetchPublications(keyword);
    } on ApiException catch (e) {
      // Xử lý lỗi API một cách thân thiện hơn dựa trên status code hoặc thông báo
      if (e.statusCode == 503) {
        _errorMessage =
            'The OpenAlex service is temporarily unavailable. Please try again later.';
      } else if (e.message.contains('Network error')) {
        _errorMessage =
            'Could not connect to the internet. Please check your connection.';
      } else {
        _errorMessage = 'An error occurred: ${e.message}';
      }
      // Ghi lại lỗi chi tiết để debug
      debugPrint(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners(); // Thông báo cho UI biết quá trình tải đã kết thúc (thành công hoặc thất bại)
    }
  }

  // --- CÁC GETTER TÍNH TOÁN THỐNG KÊ ---

  /// 1. Tổng số bài báo tìm được.
  int get totalPublications => _publications.length;

  /// 2. Điểm citation trung bình.
  double get averageCitationCount {
    if (_publications.isEmpty) return 0.0;
    final totalCitations = _publications.fold<int>(
      0,
      (sum, item) => sum + item.citationCount,
    );
    return totalCitations / _publications.length;
  }

  /// 3. Năm có nhiều bài báo được xuất bản nhất.
  int? get mostActiveYear {
    if (_publications.isEmpty) return null;

    final Map<int, int> yearCounts = {};
    for (var pub in _publications) {
      // Bỏ qua các bài báo không có dữ liệu năm
      if (pub.publicationYear != 0) {
        yearCounts[pub.publicationYear] =
            (yearCounts[pub.publicationYear] ?? 0) + 1;
      }
    }

    if (yearCounts.isEmpty) return null;

    // Sắp xếp các năm theo số lượng bài báo giảm dần và lấy năm đầu tiên
    final sortedYears = yearCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedYears.isEmpty) return null; // Add this check
    return sortedYears.first.key;
  }

  /// 4. Top 10 bài báo có ảnh hưởng nhất (nhiều citation nhất).
  List<PublicationModel> get topTenInfluentialPublications {
    final sortedPubs = List<PublicationModel>.from(_publications);
    sortedPubs.sort((a, b) => b.citationCount.compareTo(a.citationCount));
    return sortedPubs.take(10).toList();
  }

  /// 5. Top các Tạp chí đóng góp nhiều bài nhất.
  Map<String, int> get topJournals {
    if (_publications.isEmpty) return {};

    final Map<String, int> journalCounts = {};
    for (var pub in _publications) {
      if (pub.journalName != "Unknown Journal") {
        journalCounts[pub.journalName] =
            (journalCounts[pub.journalName] ?? 0) + 1;
      }
    }

    // Sắp xếp map theo số lượng bài báo giảm dần
    return Map.fromEntries(
      journalCounts.entries.toList()
        ..sort((e1, e2) => e2.value.compareTo(e1.value)),
    );
  }

  /// 6. Top các Tác giả đóng góp nhiều bài nhất.
  Map<String, int> get topAuthors {
    if (_publications.isEmpty) return {};

    final Map<String, int> authorCounts = {};
    for (var pub in _publications) {
      for (var author in pub.authors) {
        authorCounts[author] = (authorCounts[author] ?? 0) + 1;
      }
    }

    // Sắp xếp map theo số lượng bài báo giảm dần
    return Map.fromEntries(
      authorCounts.entries.toList()
        ..sort((e1, e2) => e2.value.compareTo(e1.value)),
    );
  }

  /// 7. Dữ liệu xu hướng tăng trưởng theo năm cho biểu đồ (fl_chart).
  Map<int, int> get publicationTrend {
    if (_publications.isEmpty) return {};

    final Map<int, int> yearCounts = {};
    for (var pub in _publications) {
      if (pub.publicationYear != 0) {
        yearCounts[pub.publicationYear] =
            (yearCounts[pub.publicationYear] ?? 0) + 1;
      }
    }

    // Sắp xếp map theo năm tăng dần để biểu đồ hiển thị đúng thứ tự thời gian
    return Map.fromEntries(
      yearCounts.entries.toList()..sort((e1, e2) => e1.key.compareTo(e2.key)),
    );
  }
}
