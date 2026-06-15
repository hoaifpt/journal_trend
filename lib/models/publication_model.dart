class PublicationModel {
  final String id;
  final String title;
  final int publicationYear;
  final int citationCount;
  final String journalName;
  final List<String> authors;
  final String doi;
  final String abstractText;

  PublicationModel({
    required this.id,
    required this.title,
    required this.publicationYear,
    required this.citationCount,
    required this.journalName,
    required this.authors,
    required this.doi,
    required this.abstractText,
  });

  factory PublicationModel.fromJson(Map<String, dynamic> json) {
    // 1. Xử lý danh sách tác giả (Authors)
    List<String> authorList = [];
    if (json['authorships'] != null) {
      for (var authorship in json['authorships']) {
        if (authorship['author'] != null && authorship['author']['display_name'] != null) {
          authorList.add(authorship['author']['display_name']);
        }
      }
    }

    // 2. Xử lý tên tạp chí (Journal Name)
    String journal = "Unknown Journal";
    if (json['primary_location'] != null &&
        json['primary_location']['source'] != null &&
        json['primary_location']['source']['display_name'] != null) {
      journal = json['primary_location']['source']['display_name'];
    }

    // 3. Giải mã Abstract từ cấu trúc inverted index đặc thù của OpenAlex API
    String reconstructedAbstract = "No abstract available.";
    if (json['abstract_inverted_index'] != null) {
      try {
        Map<String, dynamic> invertedIndex = Map<String, dynamic>.from(json['abstract_inverted_index']);
        Map<int, String> positionMap = {};
        
        invertedIndex.forEach((word, positions) {
          for (var pos in positions) {
            positionMap[pos as int] = word;
          }
        });
        
        var sortedPositions = positionMap.keys.toList()..sort();
        reconstructedAbstract = sortedPositions.map((pos) => positionMap[pos]).join(" ");
      } catch (e) {
        reconstructedAbstract = "Error parsing abstract data.";
      }
    }

    return PublicationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'No Title',
      publicationYear: json['publication_year'] ?? 0,
      citationCount: json['cited_by_count'] ?? 0,
      journalName: journal,
      authors: authorList,
      doi: json['doi'] ?? 'No DOI',
      abstractText: reconstructedAbstract,
    );
  }
}