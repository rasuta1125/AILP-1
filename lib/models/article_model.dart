import 'block_model.dart';

/// 記事のステータス
enum ArticleStatus {
  draft,
  published,
}

/// 業種
enum Industry {
  photoStudio,
  beautySalon,
  restaurant,
  realEstate,
  legal,
  other,
}

/// 記事モデル
class ArticleModel {
  final String id;
  final String title;
  final String? slug;
  final List<BlockModel> blocks;
  final String? metaDescription;
  final List<String> keywords;
  final ArticleStatus status;
  final Industry? industry;
  final String? templateId;
  final int viewCount;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ArticleModel({
    required this.id,
    required this.title,
    this.slug,
    required this.blocks,
    this.metaDescription,
    this.keywords = const [],
    this.status = ArticleStatus.draft,
    this.industry,
    this.templateId,
    this.viewCount = 0,
    this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ArticleModel.empty() {
    final now = DateTime.now();
    return ArticleModel(
      id: now.millisecondsSinceEpoch.toString(),
      title: '無題の記事',
      blocks: [],
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] as String,
      title: json['title'] as String,
      slug: json['slug'] as String?,
      blocks: (json['blocks'] as List<dynamic>?)
              ?.map((e) => BlockModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      metaDescription: json['meta_description'] as String?,
      keywords: (json['keywords'] as List<dynamic>?)?.cast<String>() ?? [],
      status: ArticleStatus.values.firstWhere(
        (e) => e.toString() == 'ArticleStatus.${json['status']}',
        orElse: () => ArticleStatus.draft,
      ),
      industry: json['industry'] != null
          ? Industry.values.firstWhere(
              (e) => e.toString() == 'Industry.${json['industry']}',
              orElse: () => Industry.other,
            )
          : null,
      templateId: json['template_id'] as String?,
      viewCount: json['view_count'] as int? ?? 0,
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'blocks': blocks.map((e) => e.toJson()).toList(),
      'meta_description': metaDescription,
      'keywords': keywords,
      'status': status.toString().split('.').last,
      'industry': industry?.toString().split('.').last,
      'template_id': templateId,
      'view_count': viewCount,
      'published_at': publishedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ArticleModel copyWith({
    String? id,
    String? title,
    String? slug,
    List<BlockModel>? blocks,
    String? metaDescription,
    List<String>? keywords,
    ArticleStatus? status,
    Industry? industry,
    String? templateId,
    int? viewCount,
    DateTime? publishedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      blocks: blocks ?? this.blocks,
      metaDescription: metaDescription ?? this.metaDescription,
      keywords: keywords ?? this.keywords,
      status: status ?? this.status,
      industry: industry ?? this.industry,
      templateId: templateId ?? this.templateId,
      viewCount: viewCount ?? this.viewCount,
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// HTMLに変換
  String toHtml() {
    final buffer = StringBuffer();
    buffer.writeln('<!DOCTYPE html>');
    buffer.writeln('<html lang="ja">');
    buffer.writeln('<head>');
    buffer.writeln('  <meta charset="UTF-8">');
    buffer.writeln('  <meta name="viewport" content="width=device-width, initial-scale=1.0">');
    buffer.writeln('  <title>$title</title>');
    if (metaDescription != null) {
      buffer.writeln('  <meta name="description" content="$metaDescription">');
    }
    if (keywords.isNotEmpty) {
      buffer.writeln('  <meta name="keywords" content="${keywords.join(', ')}">');
    }
    buffer.writeln('  <style>');
    buffer.writeln('    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; line-height: 1.6; max-width: 800px; margin: 0 auto; padding: 20px; }');
    buffer.writeln('    h1 { font-size: 2rem; margin-bottom: 1rem; }');
    buffer.writeln('    h2 { font-size: 1.5rem; margin-top: 2rem; margin-bottom: 1rem; }');
    buffer.writeln('    h3 { font-size: 1.25rem; margin-top: 1.5rem; margin-bottom: 0.75rem; }');
    buffer.writeln('    p { margin-bottom: 1rem; }');
    buffer.writeln('    img { max-width: 100%; height: auto; }');
    buffer.writeln('    .box { padding: 1rem; margin: 1rem 0; border-radius: 8px; }');
    buffer.writeln('  </style>');
    buffer.writeln('</head>');
    buffer.writeln('<body>');
    buffer.writeln('  <article>');
    buffer.writeln('    <h1>$title</h1>');

    for (final block in blocks) {
      buffer.writeln(_blockToHtml(block));
    }

    buffer.writeln('  </article>');
    buffer.writeln('</body>');
    buffer.writeln('</html>');

    return buffer.toString();
  }

  String _blockToHtml(BlockModel block) {
    switch (block.type) {
      case BlockType.heading1:
        return '    <h1>${block.content['text']}</h1>';
      case BlockType.heading2:
        return '    <h2>${block.content['text']}</h2>';
      case BlockType.heading3:
        return '    <h3>${block.content['text']}</h3>';
      case BlockType.text:
        return '    <p>${block.content['text']}</p>';
      case BlockType.image:
        final url = block.content['url'];
        final alt = block.content['alt'] ?? '';
        final caption = block.content['caption'] ?? '';
        return '''
    <figure>
      <img src="$url" alt="$alt">
      ${caption.isNotEmpty ? '<figcaption>$caption</figcaption>' : ''}
    </figure>''';
      case BlockType.box:
        final text = block.content['text'];
        final color = block.content['color'] ?? '#FFE4E1';
        return '    <div class="box" style="background-color: $color;">$text</div>';
      default:
        return '';
    }
  }

  /// 業種の日本語名を取得
  static String getIndustryName(Industry industry) {
    switch (industry) {
      case Industry.photoStudio:
        return 'フォトスタジオ';
      case Industry.beautySalon:
        return '美容サロン';
      case Industry.restaurant:
        return '飲食店';
      case Industry.realEstate:
        return '不動産';
      case Industry.legal:
        return '士業';
      case Industry.other:
        return 'その他';
    }
  }
}
