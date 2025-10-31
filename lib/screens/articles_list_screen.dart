import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../services/firestore_service.dart';
import '../utils/responsive_helper.dart';
import 'responsive_editor_screen.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';

/// 記事一覧画面
class ArticlesListScreen extends StatefulWidget {
  const ArticlesListScreen({super.key});

  @override
  State<ArticlesListScreen> createState() => _ArticlesListScreenState();
}

class _ArticlesListScreenState extends State<ArticlesListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  List<ArticleModel> _articles = [];
  List<ArticleModel> _filteredArticles = [];
  bool _isLoading = true;
  String? _error;
  ArticleStatus? _filterStatus;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadArticles();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _filterArticles(_searchController.text);
  }

  void _filterArticles(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredArticles = _articles;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _filteredArticles = _articles.where((article) {
        final titleMatch = article.title.toLowerCase().contains(query.toLowerCase());
        final keywordMatch = article.keywords.any(
          (keyword) => keyword.toLowerCase().contains(query.toLowerCase()),
        );
        return titleMatch || keywordMatch;
      }).toList();
    });
  }

  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final articles = _filterStatus == null
          ? await _firestoreService.getAllArticles()
          : await _firestoreService.getArticlesByStatus(_filterStatus!);

      setState(() {
        _articles = articles;
        _filteredArticles = articles;
        _isLoading = false;
      });

      // 検索テキストがあれば再フィルター
      if (_searchController.text.isNotEmpty) {
        _filterArticles(_searchController.text);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            if (!isMobile) ...[
              Image.asset(
                'assets/icons/app_icon.png',
                height: 32,
                width: 32,
              ),
              const SizedBox(width: 12),
              const Text(
                'マイ記事',
                style: TextStyle(
                  color: Color(0xFF2D3748),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 24),
            ],
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'タイトルやキーワードで検索...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              size: 20,
                              color: Colors.grey.shade600,
                            ),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // フィルターボタン
          PopupMenuButton<ArticleStatus?>(
            icon: const Icon(Icons.filter_list, color: Color(0xFF667EEA)),
            onSelected: (status) {
              setState(() => _filterStatus = status);
              _loadArticles();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('全て'),
              ),
              const PopupMenuItem(
                value: ArticleStatus.draft,
                child: Text('下書き'),
              ),
              const PopupMenuItem(
                value: ArticleStatus.published,
                child: Text('公開済み'),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewArticle(context),
        backgroundColor: const Color(0xFF667EEA),
        icon: const Icon(Icons.add),
        label: Text(isMobile ? '新規作成' : '新規記事作成'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadArticles,
              child: const Text('再読み込み'),
            ),
          ],
        ),
      );
    }

    if (_filteredArticles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isSearching ? Icons.search_off : Icons.description_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              _isSearching
                  ? '検索結果が見つかりませんでした'
                  : _filterStatus == null
                      ? '記事がまだありません'
                      : '該当する記事がありません',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            if (_isSearching) ...[
              const SizedBox(height: 8),
              Text(
                '「${_searchController.text}」に一致する記事はありません',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
            if (!_isSearching) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _createNewArticle(context),
                icon: const Icon(Icons.add),
                label: const Text('新規記事作成'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        if (_isSearching)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFFE0E7FF),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.blue.shade800,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_filteredArticles.length}件の記事が見つかりました',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadArticles,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredArticles.length,
              itemBuilder: (context, index) {
                return _ArticleCard(
                  article: _filteredArticles[index],
                  onTap: () => _openArticle(context, _filteredArticles[index]),
                  onDelete: () => _deleteArticle(_filteredArticles[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _createNewArticle(BuildContext context) {
    final provider = context.read<ArticleProvider>();
    provider.createNewArticle();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ResponsiveEditorScreen(),
      ),
    );
  }

  void _openArticle(BuildContext context, ArticleModel article) {
    final provider = context.read<ArticleProvider>();
    provider.loadArticle(article);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ResponsiveEditorScreen(),
      ),
    );
  }

  Future<void> _deleteArticle(ArticleModel article) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記事を削除'),
        content: Text('「${article.title}」を削除してもよろしいですか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestoreService.deleteArticle(article.id);
        _loadArticles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('記事を削除しました')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除に失敗しました: $e')),
          );
        }
      }
    }
  }
}

/// 記事カード
class _ArticleCard extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ArticleCard({
    required this.article,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      article.title,
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _StatusChip(status: article.status),
                  const SizedBox(width: 8),
                  if (article.industry != null)
                    Chip(
                      label: Text(
                        ArticleModel.getIndustryName(article.industry!),
                        style: const TextStyle(fontSize: 12),
                      ),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.update,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(article.updatedAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.article_outlined,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${article.blocks.length}ブロック',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}分前';
      }
      return '${diff.inHours}時間前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}日前';
    } else {
      return '${date.year}/${date.month}/${date.day}';
    }
  }
}

/// ステータスチップ
class _StatusChip extends StatelessWidget {
  final ArticleStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDraft = status == ArticleStatus.draft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDraft ? Colors.orange.shade100 : Colors.green.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isDraft ? '下書き' : '公開済み',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDraft ? Colors.orange.shade800 : Colors.green.shade800,
        ),
      ),
    );
  }
}
