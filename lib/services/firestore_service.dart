import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article_model.dart';

/// Firestoreサービスクラス
/// 記事の保存・読み込み・削除を管理
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 記事コレクションへの参照
  CollectionReference<Map<String, dynamic>> get _articlesCollection =>
      _firestore.collection('articles');

  /// 記事を保存（新規作成または更新）
  Future<void> saveArticle(ArticleModel article) async {
    try {
      await _articlesCollection.doc(article.id).set(article.toJson());
    } catch (e) {
      throw Exception('記事の保存に失敗しました: $e');
    }
  }

  /// 記事を取得（ID指定）
  Future<ArticleModel?> getArticle(String articleId) async {
    try {
      final doc = await _articlesCollection.doc(articleId).get();
      if (!doc.exists) return null;

      final data = doc.data();
      if (data == null) return null;

      return ArticleModel.fromJson(data);
    } catch (e) {
      throw Exception('記事の取得に失敗しました: $e');
    }
  }

  /// 全記事を取得（更新日時の降順）
  Future<List<ArticleModel>> getAllArticles() async {
    try {
      final querySnapshot = await _articlesCollection
          .orderBy('updated_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ArticleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('記事一覧の取得に失敗しました: $e');
    }
  }

  /// ステータスで記事を取得
  Future<List<ArticleModel>> getArticlesByStatus(ArticleStatus status) async {
    try {
      final querySnapshot = await _articlesCollection
          .where('status', isEqualTo: status.toString().split('.').last)
          .orderBy('updated_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ArticleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('記事の取得に失敗しました: $e');
    }
  }

  /// 業種で記事を取得
  Future<List<ArticleModel>> getArticlesByIndustry(Industry industry) async {
    try {
      final querySnapshot = await _articlesCollection
          .where('industry', isEqualTo: industry.toString().split('.').last)
          .orderBy('updated_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ArticleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('記事の取得に失敗しました: $e');
    }
  }

  /// 記事を削除
  Future<void> deleteArticle(String articleId) async {
    try {
      await _articlesCollection.doc(articleId).delete();
    } catch (e) {
      throw Exception('記事の削除に失敗しました: $e');
    }
  }

  /// 記事をリアルタイムで監視（StreamBuilder用）
  Stream<List<ArticleModel>> watchArticles() {
    return _articlesCollection
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ArticleModel.fromJson(doc.data()))
          .toList();
    });
  }

  /// 記事の検索（タイトルまたはキーワード）
  Future<List<ArticleModel>> searchArticles(String query) async {
    try {
      // Firestoreの制限により、タイトルの前方一致検索のみ可能
      final querySnapshot = await _articlesCollection
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return querySnapshot.docs
          .map((doc) => ArticleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('記事の検索に失敗しました: $e');
    }
  }
}
