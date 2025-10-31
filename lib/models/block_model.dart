/// ブロックのタイプを定義
enum BlockType {
  heading1,
  heading2,
  heading3,
  text,
  image,
  box,
  twoColumn,
  cta,
  embed,
}

/// ボックスのスタイル
enum BoxStyle {
  point,
  warning,
  hint,
  summary,
}

/// 画像の配置
enum ImageAlignment {
  left,
  center,
  right,
}

/// 画像のサイズ
enum ImageSize {
  small,
  medium,
  large,
  full,
}

/// ブロックの基本モデル
class BlockModel {
  final String id;
  final BlockType type;
  final Map<String, dynamic> content;
  final int order;

  BlockModel({
    required this.id,
    required this.type,
    required this.content,
    required this.order,
  });

  factory BlockModel.fromJson(Map<String, dynamic> json) {
    return BlockModel(
      id: json['id'] as String,
      type: BlockType.values.firstWhere(
        (e) => e.toString() == 'BlockType.${json['type']}',
        orElse: () => BlockType.text,
      ),
      content: json['content'] as Map<String, dynamic>,
      order: json['order'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'content': content,
      'order': order,
    };
  }

  BlockModel copyWith({
    String? id,
    BlockType? type,
    Map<String, dynamic>? content,
    int? order,
  }) {
    return BlockModel(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      order: order ?? this.order,
    );
  }
}

/// テキストブロックのヘルパー
class TextBlock {
  static BlockModel create(String text, {int order = 0}) {
    return BlockModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: BlockType.text,
      content: {'text': text},
      order: order,
    );
  }

  static String getText(BlockModel block) {
    return block.content['text'] as String? ?? '';
  }
}

/// 見出しブロックのヘルパー
class HeadingBlock {
  static BlockModel create(String text, int level, {int order = 0}) {
    BlockType type;
    switch (level) {
      case 1:
        type = BlockType.heading1;
        break;
      case 2:
        type = BlockType.heading2;
        break;
      case 3:
        type = BlockType.heading3;
        break;
      default:
        type = BlockType.heading2;
    }

    return BlockModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      content: {'text': text},
      order: order,
    );
  }

  static String getText(BlockModel block) {
    return block.content['text'] as String? ?? '';
  }
}

/// 画像ブロックのヘルパー
class ImageBlock {
  static BlockModel create({
    required String url,
    String? alt,
    String? caption,
    ImageAlignment alignment = ImageAlignment.center,
    ImageSize size = ImageSize.medium,
    int order = 0,
  }) {
    return BlockModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: BlockType.image,
      content: {
        'url': url,
        'alt': alt ?? '',
        'caption': caption ?? '',
        'alignment': alignment.toString().split('.').last,
        'size': size.toString().split('.').last,
      },
      order: order,
    );
  }

  static String getUrl(BlockModel block) {
    return block.content['url'] as String? ?? '';
  }

  static String getAlt(BlockModel block) {
    return block.content['alt'] as String? ?? '';
  }

  static String getCaption(BlockModel block) {
    return block.content['caption'] as String? ?? '';
  }

  static ImageAlignment getAlignment(BlockModel block) {
    final alignment = block.content['alignment'] as String?;
    return ImageAlignment.values.firstWhere(
      (e) => e.toString().split('.').last == alignment,
      orElse: () => ImageAlignment.center,
    );
  }

  static ImageSize getSize(BlockModel block) {
    final size = block.content['size'] as String?;
    return ImageSize.values.firstWhere(
      (e) => e.toString().split('.').last == size,
      orElse: () => ImageSize.medium,
    );
  }
}

/// ボックスブロックのヘルパー
class BoxBlock {
  static BlockModel create({
    required String text,
    BoxStyle style = BoxStyle.point,
    String? color,
    int order = 0,
  }) {
    return BlockModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: BlockType.box,
      content: {
        'text': text,
        'style': style.toString().split('.').last,
        'color': color ?? '#FFE4E1',
      },
      order: order,
    );
  }

  static String getText(BlockModel block) {
    return block.content['text'] as String? ?? '';
  }

  static BoxStyle getStyle(BlockModel block) {
    final style = block.content['style'] as String?;
    return BoxStyle.values.firstWhere(
      (e) => e.toString().split('.').last == style,
      orElse: () => BoxStyle.point,
    );
  }

  static String getColor(BlockModel block) {
    return block.content['color'] as String? ?? '#FFE4E1';
  }
}
