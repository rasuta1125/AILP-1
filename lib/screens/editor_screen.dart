import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';
import '../widgets/left_sidebar.dart';
import '../widgets/editor_area.dart';
import '../widgets/preview_panel.dart';

/// メイン編集画面（3カラムレイアウト）
class EditorScreen extends StatelessWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/icons/app_icon.png',
              height: 32,
              width: 32,
            ),
            const SizedBox(width: 12),
            const Text(
              'AI Content Studio',
              style: TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<ArticleProvider>(
            builder: (context, provider, child) {
              return TextButton.icon(
                onPressed: () async {
                  try {
                    await provider.save();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('記事を保存しました'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('保存に失敗しました: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('保存'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF667EEA),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          Consumer<ArticleProvider>(
            builder: (context, provider, child) {
              return ElevatedButton.icon(
                onPressed: () {
                  // TODO: 公開処理
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('記事を公開しました'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.publish),
                label: const Text('公開'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          // 左サイドバー（テンプレート・AI機能）
          Container(
            width: 280,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: const LeftSidebar(),
          ),

          // 中央エディタエリア
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: const EditorArea(),
            ),
          ),

          // 右プレビューパネル
          Container(
            width: 380,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                left: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: const PreviewPanel(),
          ),
        ],
      ),
    );
  }
}
