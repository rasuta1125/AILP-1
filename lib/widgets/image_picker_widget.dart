import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/storage_service.dart';

/// 画像選択・アップロードウィジェット
class ImagePickerWidget extends StatefulWidget {
  final Function(String imageUrl) onImageUploaded;
  final String? initialImageUrl;

  const ImagePickerWidget({
    super.key,
    required this.onImageUploaded,
    this.initialImageUrl,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final StorageService _storageService = StorageService();
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _currentImageUrl = widget.initialImageUrl;
  }

  @override
  void didUpdateWidget(ImagePickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部から画像URLが更新された場合、内部状態も更新
    if (widget.initialImageUrl != oldWidget.initialImageUrl) {
      setState(() {
        _currentImageUrl = widget.initialImageUrl;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 200),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: _isUploading
          ? _buildUploadingState()
          : _currentImageUrl != null
              ? _buildImagePreview()
              : _buildPickerButton(),
    );
  }

  Widget _buildPickerButton() {
    return InkWell(
      onTap: _pickAndUploadImage,
      borderRadius: BorderRadius.circular(8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              '画像を選択',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'クリックしてファイルを選択',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              value: _uploadProgress > 0 ? _uploadProgress : null,
              strokeWidth: 4,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'アップロード中...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          if (_uploadProgress > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${(_uploadProgress * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            _currentImageUrl!,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.broken_image,
                      size: 48,
                      color: Color(0xFFCBD5E0),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '画像の読み込みに失敗',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            children: [
              // 画像変更ボタン
              IconButton(
                onPressed: _pickAndUploadImage,
                icon: const Icon(Icons.edit),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF667EEA),
                ),
                tooltip: '画像を変更',
              ),
              const SizedBox(width: 8),
              // 画像削除ボタン
              IconButton(
                onPressed: _removeImage,
                icon: const Icon(Icons.delete),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red,
                ),
                tooltip: '画像を削除',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickAndUploadImage() async {
    try {
      // ファイルを選択
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final bytes = file.bytes;

      if (bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('画像の読み込みに失敗しました')),
          );
        }
        return;
      }

      // アップロード開始
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      // Firebase Storageにアップロード（30秒タイムアウト）
      final imageUrl = await _storageService.uploadImageWithProgress(
        imageData: bytes,
        fileName: file.name,
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _uploadProgress = progress;
            });
          }
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('アップロードがタイムアウトしました（30秒）。Firebase Storageの設定を確認してください。');
        },
      );

      // アップロード完了
      if (kDebugMode) {
        debugPrint('✅ 画像アップロード成功');
        debugPrint('   URL: $imageUrl');
        debugPrint('   URL長: ${imageUrl.length} 文字');
        debugPrint('   URLが空: ${imageUrl.isEmpty}');
      }

      setState(() {
        _isUploading = false;
        _currentImageUrl = imageUrl;
      });

      if (kDebugMode) {
        debugPrint('   内部状態更新完了');
        debugPrint('   _currentImageUrl: $_currentImageUrl');
        debugPrint('   コールバック実行...');
      }

      // コールバック実行
      widget.onImageUploaded(imageUrl);

      if (kDebugMode) {
        debugPrint('   コールバック実行完了');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('画像をアップロードしました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });

      if (kDebugMode) {
        debugPrint('❌ ImagePickerWidget: アップロードエラー');
        debugPrint('   エラー: $e');
      }

      if (mounted) {
        // エラーメッセージを分かりやすく変換
        String errorMessage = 'アップロードに失敗しました';
        final errorString = e.toString().toLowerCase();
        
        if (errorString.contains('unauthorized') || errorString.contains('permission')) {
          errorMessage = 'Firebase Storageのセキュリティルールを設定してください';
        } else if (errorString.contains('cors')) {
          errorMessage = 'CORS設定の問題が発生しました';
        } else if (errorString.contains('network') || errorString.contains('timeout')) {
          errorMessage = 'ネットワーク接続を確認してください';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(errorMessage),
                const SizedBox(height: 4),
                Text(
                  '詳細: ${e.toString().substring(0, e.toString().length > 100 ? 100 : e.toString().length)}',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: '閉じる',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _currentImageUrl = null;
    });
    widget.onImageUploaded('');
  }
}
