import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Firebase Storageサービスクラス
/// 画像のアップロード・削除を管理
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// 画像をアップロード
  /// 
  /// [imageData] - 画像のバイトデータ
  /// [fileName] - ファイル名（省略時は自動生成）
  /// 
  /// Returns: アップロードされた画像のURL
  Future<String> uploadImage({
    required Uint8List imageData,
    String? fileName,
  }) async {
    try {
      // ファイル名を生成（省略時はタイムスタンプ）
      final String name = fileName ?? 
          'image_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Storageパスを作成
      final String path = 'articles/images/$name';

      // 参照を作成
      final Reference ref = _storage.ref().child(path);

      // メタデータを設定
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'uploaded_at': DateTime.now().toIso8601String(),
        },
      );

      // アップロード実行
      final TaskSnapshot snapshot = await ref.putData(imageData, metadata);

      // ダウンロードURLを取得
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      if (kDebugMode) {
        debugPrint('画像アップロード成功: $downloadUrl');
      }

      return downloadUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('画像アップロードエラー: $e');
      }
      throw Exception('画像のアップロードに失敗しました: $e');
    }
  }

  /// 複数画像を一括アップロード
  /// 
  /// [imagesData] - 画像データのリスト
  /// 
  /// Returns: アップロードされた画像URLのリスト
  Future<List<String>> uploadMultipleImages({
    required List<Uint8List> imagesData,
  }) async {
    final List<String> urls = [];

    for (int i = 0; i < imagesData.length; i++) {
      try {
        final url = await uploadImage(
          imageData: imagesData[i],
          fileName: 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
        );
        urls.add(url);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('画像 $i のアップロードに失敗: $e');
        }
      }
    }

    return urls;
  }

  /// 画像を削除
  /// 
  /// [imageUrl] - 削除する画像のURL
  Future<void> deleteImage(String imageUrl) async {
    try {
      // URLから参照を取得
      final Reference ref = _storage.refFromURL(imageUrl);

      // 削除実行
      await ref.delete();

      if (kDebugMode) {
        debugPrint('画像削除成功: $imageUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('画像削除エラー: $e');
      }
      throw Exception('画像の削除に失敗しました: $e');
    }
  }

  /// 複数画像を一括削除
  /// 
  /// [imageUrls] - 削除する画像URLのリスト
  Future<void> deleteMultipleImages(List<String> imageUrls) async {
    for (final url in imageUrls) {
      try {
        await deleteImage(url);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('画像削除エラー ($url): $e');
        }
      }
    }
  }

  /// アップロード進捗を監視
  /// 
  /// [imageData] - 画像データ
  /// [fileName] - ファイル名
  /// [onProgress] - 進捗コールバック（0.0〜1.0）
  /// 
  /// Returns: アップロードされた画像のURL
  Future<String> uploadImageWithProgress({
    required Uint8List imageData,
    String? fileName,
    void Function(double progress)? onProgress,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('🚀 Firebase Storage アップロード開始');
        debugPrint('   ファイルサイズ: ${imageData.length} bytes');
      }

      final String name = fileName ?? 
          'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String path = 'articles/images/$name';
      
      if (kDebugMode) {
        debugPrint('   保存先パス: $path');
        debugPrint('   Storage Bucket: ${_storage.bucket}');
      }

      final Reference ref = _storage.ref().child(path);

      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
      );

      if (kDebugMode) {
        debugPrint('📤 アップロードタスク開始...');
      }

      // アップロードタスクを作成
      final UploadTask task = ref.putData(imageData, metadata);

      // 進捗を監視
      task.snapshotEvents.listen((TaskSnapshot snapshot) {
        final double progress = 
            snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress?.call(progress);

        if (kDebugMode) {
          debugPrint('📊 アップロード進捗: ${(progress * 100).toStringAsFixed(1)}%');
          debugPrint('   転送済み: ${snapshot.bytesTransferred} / ${snapshot.totalBytes} bytes');
          debugPrint('   状態: ${snapshot.state}');
        }
      });

      // 完了を待機
      if (kDebugMode) {
        debugPrint('⏳ アップロード完了を待機中...');
      }

      final TaskSnapshot snapshot = await task;

      if (kDebugMode) {
        debugPrint('✅ アップロード完了！');
        debugPrint('   最終状態: ${snapshot.state}');
        debugPrint('📥 ダウンロードURL取得中...');
      }

      final String downloadUrl = await snapshot.ref.getDownloadURL();

      if (kDebugMode) {
        debugPrint('🎉 画像アップロード成功！');
        debugPrint('   URL: $downloadUrl');
      }

      return downloadUrl;
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('❌ 画像アップロードエラー: $e');
        debugPrint('📋 スタックトレース: $stackTrace');
        
        // エラータイプを判定
        final errorString = e.toString().toLowerCase();
        if (errorString.contains('unauthorized') || errorString.contains('permission')) {
          debugPrint('');
          debugPrint('⚠️  【原因】セキュリティルールが設定されていない可能性があります');
          debugPrint('💡 【対処】Firebase Console → Storage → ルール で以下を設定:');
          debugPrint('   allow read, write: if true;');
        } else if (errorString.contains('cors')) {
          debugPrint('');
          debugPrint('⚠️  【原因】CORS設定の問題');
          debugPrint('💡 【対処】Google Cloud Console でCORS設定を確認');
        } else if (errorString.contains('network') || errorString.contains('timeout')) {
          debugPrint('');
          debugPrint('⚠️  【原因】ネットワーク接続の問題');
          debugPrint('💡 【対処】インターネット接続を確認してください');
        }
      }
      throw Exception('画像のアップロードに失敗しました: $e');
    }
  }

  /// 画像のメタデータを取得
  /// 
  /// [imageUrl] - 画像のURL
  /// 
  /// Returns: メタデータ
  Future<FullMetadata> getImageMetadata(String imageUrl) async {
    try {
      final Reference ref = _storage.refFromURL(imageUrl);
      return await ref.getMetadata();
    } catch (e) {
      throw Exception('メタデータの取得に失敗しました: $e');
    }
  }
}
