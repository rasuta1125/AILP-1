import 'package:flutter/foundation.dart';
import '../models/article_model.dart';
import '../models/block_model.dart';
import '../services/firestore_service.dart';

/// 記事の編集状態を管理するProvider
class ArticleProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  ArticleModel _currentArticle = ArticleModel.empty();
  bool _isDirty = false;

  ArticleModel get currentArticle => _currentArticle;
  bool get isDirty => _isDirty;

  /// 新規記事を作成
  void createNewArticle() {
    _currentArticle = ArticleModel.empty();
    _isDirty = false;
    notifyListeners();
  }

  /// 記事を読み込み
  void loadArticle(ArticleModel article) {
    _currentArticle = article;
    _isDirty = false;
    notifyListeners();
  }

  /// タイトルを更新
  void updateTitle(String title) {
    _currentArticle = _currentArticle.copyWith(
      title: title,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// メタディスクリプションを更新
  void updateMetaDescription(String description) {
    _currentArticle = _currentArticle.copyWith(
      metaDescription: description,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// キーワードを更新
  void updateKeywords(List<String> keywords) {
    _currentArticle = _currentArticle.copyWith(
      keywords: keywords,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// 業種を更新
  void updateIndustry(Industry? industry) {
    _currentArticle = _currentArticle.copyWith(
      industry: industry,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックを追加
  void addBlock(BlockModel block) {
    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    final newBlock = block.copyWith(order: blocks.length);
    blocks.add(newBlock);

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックを挿入
  void insertBlock(int index, BlockModel block) {
    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    final newBlock = block.copyWith(order: index);
    blocks.insert(index, newBlock);

    // 後続のブロックのorderを更新
    for (int i = index + 1; i < blocks.length; i++) {
      blocks[i] = blocks[i].copyWith(order: i);
    }

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックを更新
  void updateBlock(int index, BlockModel block) {
    if (index < 0 || index >= _currentArticle.blocks.length) return;

    if (kDebugMode) {
      debugPrint('🔄 ArticleProvider: ブロック更新');
      debugPrint('   Index: $index');
      debugPrint('   Type: ${block.type}');
      if (block.type == BlockType.image) {
        debugPrint('   Image URL: ${block.content['url']}');
      }
    }

    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    blocks[index] = block.copyWith(order: index);

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
    
    if (kDebugMode) {
      debugPrint('✅ ArticleProvider: notifyListeners実行完了');
    }
  }

  /// ブロックを削除
  void deleteBlock(int index) {
    if (index < 0 || index >= _currentArticle.blocks.length) return;

    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    blocks.removeAt(index);

    // 後続のブロックのorderを更新
    for (int i = index; i < blocks.length; i++) {
      blocks[i] = blocks[i].copyWith(order: i);
    }

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックを移動
  void moveBlock(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= _currentArticle.blocks.length ||
        newIndex < 0 ||
        newIndex >= _currentArticle.blocks.length) {
      return;
    }

    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    final block = blocks.removeAt(oldIndex);
    blocks.insert(newIndex, block);

    // 全ブロックのorderを更新
    for (int i = 0; i < blocks.length; i++) {
      blocks[i] = blocks[i].copyWith(order: i);
    }

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックのコンテンツを更新
  void updateBlockContent(int index, Map<String, dynamic> content) {
    if (index < 0 || index >= _currentArticle.blocks.length) return;

    final blocks = List<BlockModel>.from(_currentArticle.blocks);
    final block = blocks[index];
    blocks[index] = block.copyWith(content: content);

    _currentArticle = _currentArticle.copyWith(
      blocks: blocks,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// 記事のステータスを更新
  void updateStatus(ArticleStatus status) {
    _currentArticle = _currentArticle.copyWith(
      status: status,
      publishedAt: status == ArticleStatus.published ? DateTime.now() : null,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// 変更を保存（Firestoreに保存）
  Future<void> save() async {
    try {
      await _firestoreService.saveArticle(_currentArticle);
      _isDirty = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('記事の保存に失敗: $e');
      }
      rethrow;
    }
  }

  /// AIで記事構成を生成
  Future<void> generateArticleStructure({
    required String theme,
    required Industry industry,
    String? targetAudience,
    String? tone,
    int? targetWordCount,
  }) async {
    // TODO: AI APIと連携して記事構成を生成
    // ここでは仮のデータを設定
    if (kDebugMode) {
      debugPrint('記事構成を生成中...');
      debugPrint('テーマ: $theme');
      debugPrint('業種: ${ArticleModel.getIndustryName(industry)}');
    }

    // 仮の記事構成を生成
    await Future.delayed(const Duration(seconds: 1));

    final blocks = <BlockModel>[
      HeadingBlock.create('$themeとは？', 2, order: 0),
      TextBlock.create(
        '$themeについての基本的な説明をここに記載します。読者が理解しやすいように、わかりやすく説明していきます。',
        order: 1,
      ),
      HeadingBlock.create('$themeの重要性', 2, order: 2),
      TextBlock.create(
        'なぜ$themeが重要なのかを説明します。具体的なメリットや効果について詳しく解説していきます。',
        order: 3,
      ),
      HeadingBlock.create('まとめ', 2, order: 4),
      TextBlock.create(
        '今回は$themeについて解説しました。ぜひ参考にしてみてください。',
        order: 5,
      ),
    ];

    _currentArticle = _currentArticle.copyWith(
      title: '$themeの完全ガイド',
      blocks: blocks,
      industry: industry,
      updatedAt: DateTime.now(),
    );
    _isDirty = true;
    notifyListeners();
  }

  /// ブロックの本文を生成
  Future<void> generateBlockContent(int index) async {
    if (index < 0 || index >= _currentArticle.blocks.length) return;

    // TODO: AI APIと連携してブロックのコンテンツを生成
    if (kDebugMode) {
      debugPrint('ブロック $index のコンテンツを生成中...');
    }

    await Future.delayed(const Duration(milliseconds: 500));

    final block = _currentArticle.blocks[index];
    if (block.type == BlockType.text) {
      final generatedText =
          '${block.content['text']}\n\nAIによって生成された追加のコンテンツがここに入ります。具体的な例や詳細な説明を加えることで、より充実した内容になります。';

      updateBlockContent(index, {'text': generatedText});
    }
  }
}
