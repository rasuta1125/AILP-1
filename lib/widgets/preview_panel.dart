import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';
import '../models/block_model.dart';

/// 右プレビューパネル
class PreviewPanel extends StatefulWidget {
  const PreviewPanel({super.key});

  @override
  State<PreviewPanel> createState() => _PreviewPanelState();
}

class _PreviewPanelState extends State<PreviewPanel> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // タブ切り替え
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              _buildTab('プレビュー', 0),
              const SizedBox(width: 8),
              _buildTab('設定', 1),
            ],
          ),
        ),

        // コンテンツエリア
        Expanded(
          child: _selectedTab == 0 ? _buildPreviewTab() : _buildSettingsTab(),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF667EEA) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isSelected ? Colors.white : const Color(0xFF718096),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewTab() {
    return Consumer<ArticleProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // タイトル
            Text(
              provider.currentArticle.title,
              style: const TextStyle(
                fontSize: 28,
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

            // ブロック表示
            ...provider.currentArticle.blocks.map((block) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildPreviewBlock(block),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildPreviewBlock(BlockModel block) {
    switch (block.type) {
      case BlockType.heading1:
        return Text(
          HeadingBlock.getText(block),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        );
      case BlockType.heading2:
        return Text(
          HeadingBlock.getText(block),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        );
      case BlockType.heading3:
        return Text(
          HeadingBlock.getText(block),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        );
      case BlockType.text:
        return Text(
          TextBlock.getText(block),
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Color(0xFF2D3748),
          ),
        );
      case BlockType.image:
        final imageUrl = ImageBlock.getUrl(block);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 画像URLが存在する場合のみ表示
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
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
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              // 画像URLが空の場合
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '画像が未設定です',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (ImageBlock.getCaption(block).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  ImageBlock.getCaption(block),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        );
      case BlockType.box:
        final style = BoxBlock.getStyle(block);
        Color bgColor = const Color(0xFFE0E7FF);
        IconData icon = Icons.lightbulb_outline;

        switch (style) {
          case BoxStyle.point:
            bgColor = const Color(0xFFE0E7FF);
            icon = Icons.lightbulb_outline;
            break;
          case BoxStyle.warning:
            bgColor = const Color(0xFFFEF5E7);
            icon = Icons.warning_amber_outlined;
            break;
          case BoxStyle.hint:
            bgColor = const Color(0xFFE8F5E9);
            icon = Icons.tips_and_updates_outlined;
            break;
          case BoxStyle.summary:
            bgColor = const Color(0xFFF3E5F5);
            icon = Icons.summarize_outlined;
            break;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  BoxBlock.getText(block),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSettingsTab() {
    return Consumer<ArticleProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'SEO設定',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 16),

            // メタディスクリプション
            TextField(
              controller: TextEditingController(
                text: provider.currentArticle.metaDescription ?? '',
              ),
              onChanged: provider.updateMetaDescription,
              maxLength: 160,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'メタディスクリプション',
                hintText: '120文字以内推奨',
                border: OutlineInputBorder(),
                helperText: '検索結果に表示される説明文',
              ),
            ),
            const SizedBox(height: 16),

            // キーワード
            TextField(
              controller: TextEditingController(
                text: provider.currentArticle.keywords.join(', '),
              ),
              onChanged: (value) {
                final keywords = value
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                provider.updateKeywords(keywords);
              },
              decoration: const InputDecoration(
                labelText: 'キーワード',
                hintText: 'カンマ区切りで入力',
                border: OutlineInputBorder(),
                helperText: 'SEO用のキーワード（3〜5個推奨）',
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'エクスポート',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 16),

            // HTML出力
            OutlinedButton.icon(
              onPressed: () {
                // HTML生成
                provider.currentArticle.toHtml();
                // TODO: HTMLをクリップボードにコピーまたはダウンロード
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('HTMLを生成しました'),
                  ),
                );
              },
              icon: const Icon(Icons.code),
              label: const Text('HTMLをエクスポート'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF667EEA),
                side: const BorderSide(color: Color(0xFF667EEA)),
              ),
            ),
            const SizedBox(height: 8),

            // PDF出力
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PDF出力機能は開発中です'),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('PDFをエクスポート'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF667EEA),
                side: const BorderSide(color: Color(0xFF667EEA)),
              ),
            ),
          ],
        );
      },
    );
  }
}
