import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state_management/journal_provider.dart';
import 'dashboard_screen.dart';
import 'detail_screen.dart';
import '../widgets/publication_card.dart';
import 'trend_screen.dart';

/// Màn hình chính của ứng dụng, sử dụng Material 3 NavigationBar.
/// Quản lý việc chuyển đổi giữa các trang: Search, Dashboard, và Trends.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<SearchScreen> {
  int _selectedIndex = 0;

  // Danh sách các màn hình tương ứng với NavigationBar
  static const List<Widget> _widgetOptions = <Widget>[
    _SearchPageContent(), // Trang tìm kiếm được tách ra
    DashboardScreen(),
    TrendScreen(),
  ];

  // Danh sách các tiêu đề tương ứng
  static const List<String> _appBarTitles = [
    'Journal Trend Analyzer',
    'Statistics Dashboard',
    'Publication Trends',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_selectedIndex]),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            selectedIcon: Icon(Icons.search),
            icon: Icon(Icons.search_outlined),
            label: 'Search',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.dashboard),
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.trending_up),
            icon: Icon(Icons.trending_up_outlined),
            label: 'Trends',
          ),
        ],
      ),
    );
  }
}

/// Nội dung của trang tìm kiếm, bao gồm SearchAnchor và các gợi ý.
class _SearchPageContent extends StatelessWidget {
  const _SearchPageContent();

  void _performSearch(BuildContext context, String query) {
    if (query.trim().isNotEmpty) {
      Provider.of<JournalProvider>(
        context,
        listen: false,
      ).searchPublications(query.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final popularTopics = [
      'Artificial Intelligence',
      'Data Science',
      'Blockchain',
      'Cybersecurity',
      'Internet of Things',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SearchAnchor(
        builder: (BuildContext context, SearchController controller) {
          return SearchBar(
            controller: controller,
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(horizontal: 16.0),
            ),
            onTap: () => controller.openView(),
            onChanged: (_) => controller.openView(),
            onSubmitted: (value) => _performSearch(context, value),
            leading: const Icon(Icons.search),
            hintText: 'Enter keyword (e.g., "machine learning")',
          );
        },
        suggestionsBuilder: (BuildContext context, SearchController controller) {
          // Hiển thị kết quả tìm kiếm hoặc các gợi ý
          // suggestionsBuilder yêu cầu một Iterable<Widget>.
          // Chúng ta sử dụng Consumer để lắng nghe provider, và bên trong builder,
          // chúng ta trả về một danh sách các widget (thường là chỉ có một phần tử).
          return [
            Consumer<JournalProvider>(
              builder: (context, provider, child) {
                // Logic hiển thị được sắp xếp lại để xử lý đúng các trạng thái

                // Ưu tiên 1: Luôn hiển thị loading khi đang tải
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Ưu tiên 2: Luôn hiển thị lỗi khi có lỗi
                if (provider.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('${provider.errorMessage}'),
                    ),
                  );
                }

                // Ưu tiên 3: Nếu ô tìm kiếm trống, hiển thị các chủ đề gợi ý.
                // Điều này đảm bảo kết quả cũ sẽ bị xóa khi người dùng xóa từ khóa.
                if (controller.text.isEmpty) {
                  return _buildPopularTopics(
                    context,
                    controller,
                    popularTopics,
                  );
                }

                // Từ đây, chúng ta biết rằng không có lỗi, không đang tải, và ô tìm kiếm có chữ.

                // Ưu tiên 4: Nếu không có kết quả nào được tìm thấy
                if (provider.publications.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No publications found for this query.'),
                    ),
                  );
                }

                // Ưu tiên 5: Hiển thị danh sách kết quả
                return Column(
                  children: provider.publications.map((pub) {
                    return PublicationCard(
                      publication: pub,
                      onTap: () {
                        controller.closeView(null);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailScreen(publication: pub),
                          ),
                        );
                      },
                    );
                  }).toList(),
                );
              },
            ),
          ];
        },
      ),
    );
  }

  Widget _buildPopularTopics(
    BuildContext context,
    SearchController controller,
    List<String> topics,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Popular Topics",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: topics.map((topic) {
              return ActionChip(
                label: Text(topic),
                onPressed: () {
                  controller.text = topic;
                  _performSearch(context, topic);
                  controller.openView(); // Giữ view mở để hiển thị kết quả
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
