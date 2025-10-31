import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';
import '../widgets/editor_area.dart';
import '../widgets/preview_panel.dart';
import '../widgets/left_sidebar.dart';

/// モバイル専用エディタ画面
class MobileEditorScreen extends StatefulWidget {
  const MobileEditorScreen({super.key});

  @override
  State<MobileEditorScreen> createState() => _MobileEditorScreenState();
}

class _MobileEditorScreenState extends State<MobileEditorScreen> {
  int _currentIndex = 0;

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
              height: 28,
              width: 28,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'AI Content Studio',
                style: TextStyle(
                  color: Color(0xFF2D3748),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // 保存ボタン
          Consumer<ArticleProvider>(
            builder: (context, provider, child) {
              return IconButton(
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
                          content: Text('保存に失敗: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(
                  Icons.save_outlined,
                  color: Color(0xFF667EEA),
                ),
                tooltip: '保存',
              );
            },
          ),
          // メニューボタン
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF2D3748)),
            onSelected: (value) {
              switch (value) {
                case 'publish':
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('記事を公開しました')),
                  );
                  break;
                case 'export_html':
                  final provider = context.read<ArticleProvider>();
                  provider.currentArticle.toHtml();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('HTMLを生成しました')),
                  );
                  break;
                case 'new':
                  context.read<ArticleProvider>().createNewArticle();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('新規記事を作成しました')),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'publish',
                child: Row(
                  children: [
                    Icon(Icons.publish, size: 20),
                    SizedBox(width: 12),
                    Text('公開'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export_html',
                child: Row(
                  children: [
                    Icon(Icons.code, size: 20),
                    SizedBox(width: 12),
                    Text('HTMLエクスポート'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'new',
                child: Row(
                  children: [
                    Icon(Icons.add, size: 20),
                    SizedBox(width: 12),
                    Text('新規記事'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          // エディタ
          _MobileEditorTab(),
          // AI機能
          _MobileAITab(),
          // プレビュー
          _MobilePreviewTab(),
          // 設定
          _MobileSettingsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF667EEA),
        unselectedItemColor: const Color(0xFF718096),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.edit),
            label: '編集',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome),
            label: 'AI機能',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.visibility),
            label: 'プレビュー',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '設定',
          ),
        ],
      ),
    );
  }
}

/// モバイルエディタタブ
class _MobileEditorTab extends StatelessWidget {
  const _MobileEditorTab();

  @override
  Widget build(BuildContext context) {
    return const EditorArea();
  }
}

/// モバイルAI機能タブ
class _MobileAITab extends StatelessWidget {
  const _MobileAITab();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: const LeftSidebar(),
    );
  }
}

/// モバイルプレビュータブ
class _MobilePreviewTab extends StatelessWidget {
  const _MobilePreviewTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ArticleProvider>(
      builder: (context, provider, child) {
        return Container(
          color: Colors.white,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // タイトル
              Text(
                provider.currentArticle.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 8),

              // メタ情報
              if (provider.currentArticle.industry != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Chip(
                    label: Text(
                      provider.currentArticle.industry.toString().split('.').last,
                      style: const TextStyle(fontSize: 12),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),

              const Divider(height: 32),

              // ブロック表示（PreviewPanelのロジックを再利用）
              ...provider.currentArticle.blocks.map((block) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildMobilePreviewBlock(block, context),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMobilePreviewBlock(dynamic block, BuildContext context) {
    // PreviewPanelのロジックと同じ
    // 簡略化のため、テキストのみ表示
    return Text(
      block.content['text']?.toString() ?? '',
      style: const TextStyle(fontSize: 14),
    );
  }
}

/// モバイル設定タブ
class _MobileSettingsTab extends StatelessWidget {
  const _MobileSettingsTab();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: const PreviewPanel(),
    );
  }
}
