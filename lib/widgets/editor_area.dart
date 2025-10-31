import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';
import '../models/block_model.dart';
import '../utils/responsive_helper.dart';
import 'block_widgets.dart';

/// 中央エディタエリア
class EditorArea extends StatelessWidget {
  const EditorArea({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    
    return Consumer<ArticleProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: isMobile ? BorderRadius.zero : BorderRadius.circular(12),
            boxShadow: isMobile ? null : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // タイトル入力エリア
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: TextField(
                  controller: TextEditingController(
                    text: provider.currentArticle.title,
                  ),
                  onChanged: provider.updateTitle,
                  style: TextStyle(
                    fontSize: isMobile ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                  decoration: const InputDecoration(
                    hintText: 'タイトルを入力...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      color: Color(0xFFCBD5E0),
                    ),
                  ),
                  maxLines: null,
                ),
              ),

              // ブロックリスト
              Expanded(
                child: provider.currentArticle.blocks.isEmpty
                    ? _buildEmptyState(context, provider)
                    : ListView.builder(
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        itemCount: provider.currentArticle.blocks.length + 1,
                        itemBuilder: (context, index) {
                          if (index == provider.currentArticle.blocks.length) {
                            return _buildAddBlockButton(context, provider);
                          }

                          final block = provider.currentArticle.blocks[index];
                          return _buildBlockItem(
                            context,
                            provider,
                            block,
                            index,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, ArticleProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'ブロックを追加して記事を作成しましょう',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddBlockMenu(context, provider, 0),
            icon: const Icon(Icons.add),
            label: const Text('ブロックを追加'),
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
      ),
    );
  }

  Widget _buildBlockItem(
    BuildContext context,
    ArticleProvider provider,
    BlockModel block,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ドラッグハンドル
          Container(
            width: 32,
            padding: const EdgeInsets.only(top: 8),
            child: Icon(
              Icons.drag_indicator,
              size: 20,
              color: Colors.grey.shade400,
            ),
          ),

          // ブロックコンテンツ
          Expanded(
            child: Column(
              children: [
                BlockWidget(
                  block: block,
                  onChanged: (newBlock) {
                    provider.updateBlock(index, newBlock);
                  },
                ),
                const SizedBox(height: 8),
                _buildBlockActions(context, provider, index),
              ],
            ),
          ),

          // 削除ボタン
          IconButton(
            icon: Icon(
              Icons.close,
              size: 20,
              color: Colors.grey.shade400,
            ),
            onPressed: () => provider.deleteBlock(index),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockActions(
    BuildContext context,
    ArticleProvider provider,
    int index,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          onPressed: () => _showAddBlockMenu(context, provider, index + 1),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('ブロック追加'),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF667EEA),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }

  Widget _buildAddBlockButton(BuildContext context, ArticleProvider provider) {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () =>
            _showAddBlockMenu(context, provider, provider.currentArticle.blocks.length),
        icon: const Icon(Icons.add),
        label: const Text('ブロックを追加'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF667EEA),
          side: const BorderSide(color: Color(0xFF667EEA)),
        ),
      ),
    );
  }

  void _showAddBlockMenu(
    BuildContext context,
    ArticleProvider provider,
    int insertIndex,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ブロックを追加',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildBlockTypeChip(
                  context,
                  'テキスト',
                  Icons.text_fields,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      TextBlock.create(''),
                    );
                    Navigator.pop(context);
                  },
                ),
                _buildBlockTypeChip(
                  context,
                  '見出し1',
                  Icons.title,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      HeadingBlock.create('見出し', 1),
                    );
                    Navigator.pop(context);
                  },
                ),
                _buildBlockTypeChip(
                  context,
                  '見出し2',
                  Icons.title,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      HeadingBlock.create('見出し', 2),
                    );
                    Navigator.pop(context);
                  },
                ),
                _buildBlockTypeChip(
                  context,
                  '見出し3',
                  Icons.title,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      HeadingBlock.create('見出し', 3),
                    );
                    Navigator.pop(context);
                  },
                ),
                _buildBlockTypeChip(
                  context,
                  '画像',
                  Icons.image,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      ImageBlock.create(
                        url: '',  // 空のURLから開始（ユーザーがアップロード）
                        alt: '画像の説明',
                      ),
                    );
                    Navigator.pop(context);
                  },
                ),
                _buildBlockTypeChip(
                  context,
                  'ボックス',
                  Icons.check_box_outlined,
                  () {
                    provider.insertBlock(
                      insertIndex,
                      BoxBlock.create(text: 'ポイント'),
                    );
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockTypeChip(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF667EEA)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
