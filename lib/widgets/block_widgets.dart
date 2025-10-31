import 'package:flutter/material.dart';
import '../models/block_model.dart';
import 'image_picker_widget.dart';

/// ブロックウィジェット（エディタ用）
class BlockWidget extends StatelessWidget {
  final BlockModel block;
  final Function(BlockModel) onChanged;

  const BlockWidget({
    super.key,
    required this.block,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case BlockType.heading1:
      case BlockType.heading2:
      case BlockType.heading3:
        return _buildHeadingBlock();
      case BlockType.text:
        return _buildTextBlock();
      case BlockType.image:
        return _buildImageBlock();
      case BlockType.box:
        return _buildBoxBlock();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildHeadingBlock() {
    int level = 2;
    if (block.type == BlockType.heading1) level = 1;
    if (block.type == BlockType.heading3) level = 3;

    double fontSize = 24;
    if (level == 1) fontSize = 32;
    if (level == 3) fontSize = 20;

    return TextField(
      controller: TextEditingController(text: HeadingBlock.getText(block)),
      onChanged: (value) {
        onChanged(block.copyWith(
          content: {'text': value},
        ));
      },
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF2D3748),
      ),
      decoration: InputDecoration(
        hintText: '見出し$levelを入力...',
        border: InputBorder.none,
        hintStyle: const TextStyle(
          color: Color(0xFFCBD5E0),
        ),
      ),
      maxLines: null,
    );
  }

  Widget _buildTextBlock() {
    return TextField(
      controller: TextEditingController(text: TextBlock.getText(block)),
      onChanged: (value) {
        onChanged(block.copyWith(
          content: {'text': value},
        ));
      },
      style: const TextStyle(
        fontSize: 16,
        height: 1.6,
        color: Color(0xFF2D3748),
      ),
      decoration: const InputDecoration(
        hintText: '本文を入力...',
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: Color(0xFFCBD5E0),
        ),
      ),
      maxLines: null,
      minLines: 3,
    );
  }

  Widget _buildImageBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImagePickerWidget(
          initialImageUrl: ImageBlock.getUrl(block),
          onImageUploaded: (imageUrl) {
            onChanged(block.copyWith(
              content: {
                ...block.content,
                'url': imageUrl,
              },
            ));
          },
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: ImageBlock.getAlt(block)),
          onChanged: (value) {
            onChanged(block.copyWith(
              content: {
                ...block.content,
                'alt': value,
              },
            ));
          },
          style: const TextStyle(fontSize: 12),
          decoration: const InputDecoration(
            labelText: 'alt属性（SEO用）',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: ImageBlock.getCaption(block)),
          onChanged: (value) {
            onChanged(block.copyWith(
              content: {
                ...block.content,
                'caption': value,
              },
            ));
          },
          style: const TextStyle(fontSize: 12),
          decoration: const InputDecoration(
            labelText: 'キャプション',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildBoxBlock() {
    final style = BoxBlock.getStyle(block);
    Color bgColor = const Color(0xFFE0E7FF);
    IconData icon = Icons.lightbulb_outline;
    String label = 'ポイント';

    switch (style) {
      case BoxStyle.point:
        bgColor = const Color(0xFFE0E7FF);
        icon = Icons.lightbulb_outline;
        label = 'ポイント';
        break;
      case BoxStyle.warning:
        bgColor = const Color(0xFFFEF5E7);
        icon = Icons.warning_amber_outlined;
        label = '注意';
        break;
      case BoxStyle.hint:
        bgColor = const Color(0xFFE8F5E9);
        icon = Icons.tips_and_updates_outlined;
        label = 'ヒント';
        break;
      case BoxStyle.summary:
        bgColor = const Color(0xFFF3E5F5);
        icon = Icons.summarize_outlined;
        label = 'まとめ';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: BoxBlock.getText(block)),
            onChanged: (value) {
              onChanged(block.copyWith(
                content: {
                  ...block.content,
                  'text': value,
                },
              ));
            },
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              hintText: '内容を入力...',
              border: InputBorder.none,
            ),
            maxLines: null,
          ),
        ],
      ),
    );
  }
}
