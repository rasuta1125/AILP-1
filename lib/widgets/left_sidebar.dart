import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/article_provider.dart';
import '../models/article_model.dart';
import '../models/block_model.dart';

/// 左サイドバー - テンプレート・AI機能
class LeftSidebar extends StatefulWidget {
  const LeftSidebar({super.key});

  @override
  State<LeftSidebar> createState() => _LeftSidebarState();
}

class _LeftSidebarState extends State<LeftSidebar> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // タブ切り替え
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildTab('テンプレート', 0, Icons.description_outlined),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTab('AI機能', 1, Icons.auto_awesome),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // コンテンツエリア
        Expanded(
          child: _selectedTab == 0 ? _buildTemplatesTab() : _buildAITab(),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index, IconData icon) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0E7FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? const Color(0xFF667EEA) : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? const Color(0xFF667EEA) : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplatesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '業種',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 12),
        _buildIndustryButton('フォトスタジオ', Icons.camera_alt, Industry.photoStudio),
        _buildIndustryButton('美容サロン', Icons.content_cut, Industry.beautySalon),
        _buildIndustryButton('飲食店', Icons.restaurant, Industry.restaurant),
        _buildIndustryButton('不動産', Icons.home, Industry.realEstate),
        _buildIndustryButton('士業', Icons.gavel, Industry.legal),
        _buildIndustryButton('その他', Icons.more_horiz, Industry.other),
      ],
    );
  }

  Widget _buildIndustryButton(String label, IconData icon, Industry industry) {
    return Consumer<ArticleProvider>(
      builder: (context, provider, child) {
        final isSelected = provider.currentArticle.industry == industry;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => provider.updateIndustry(industry),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE0E7FF) : const Color(0xFFF7FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? const Color(0xFF667EEA) : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected ? const Color(0xFF667EEA) : const Color(0xFF718096),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected ? const Color(0xFF667EEA) : const Color(0xFF2D3748),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAITab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'AI機能',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 12),
        _buildAIButton(
          '記事構成を生成',
          Icons.list_alt,
          () => _showArticleGenerationDialog(context),
        ),
        _buildAIButton(
          '見出し生成',
          Icons.title,
          () {
            final provider = context.read<ArticleProvider>();
            provider.addBlock(HeadingBlock.create('新しい見出し', 2));
          },
        ),
        _buildAIButton(
          '本文展開',
          Icons.description,
          () {
            final provider = context.read<ArticleProvider>();
            provider.addBlock(TextBlock.create('ここに本文が入ります...'));
          },
        ),
        _buildAIButton(
          'SEO提案',
          Icons.search,
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('SEO最適化提案機能は開発中です')),
            );
          },
        ),
        _buildAIButton(
          '画像提案',
          Icons.image,
          () {
            final provider = context.read<ArticleProvider>();
            provider.addBlock(
              ImageBlock.create(
                url: 'https://via.placeholder.com/800x600',
                alt: '画像の説明',
                caption: 'キャプション',
              ),
            );
          },
        ),
        _buildAIButton(
          '校正',
          Icons.check_circle_outline,
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('校正機能は開発中です')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAIButton(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFC),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: const Color(0xFF667EEA),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF2D3748),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Color(0xFF718096),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showArticleGenerationDialog(BuildContext context) {
    final themeController = TextEditingController();
    Industry? selectedIndustry = Industry.photoStudio;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('記事構成を生成'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '何について書きますか？',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: themeController,
                  decoration: const InputDecoration(
                    hintText: '例: 100日フォトの準備ガイド',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '業種を選択',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Industry>(
                  initialValue: selectedIndustry,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: Industry.values.map((industry) {
                    return DropdownMenuItem(
                      value: industry,
                      child: Text(ArticleModel.getIndustryName(industry)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedIndustry = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (themeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('テーマを入力してください')),
                  );
                  return;
                }

                Navigator.pop(context);

                // 記事構成を生成
                final provider = context.read<ArticleProvider>();
                await provider.generateArticleStructure(
                  theme: themeController.text,
                  industry: selectedIndustry!,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('記事構成を生成しました')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
              ),
              child: const Text('生成'),
            ),
          ],
        ),
      ),
    );
  }
}
