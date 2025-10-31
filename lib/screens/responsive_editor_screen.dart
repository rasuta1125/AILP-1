import 'package:flutter/material.dart';
import '../utils/responsive_helper.dart';
import 'editor_screen.dart';
import 'mobile_editor_screen.dart';

/// レスポンシブ対応のエディタ画面
/// デバイスサイズに応じて自動的に最適なUIを表示
class ResponsiveEditorScreen extends StatelessWidget {
  const ResponsiveEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // モバイル判定
        if (ResponsiveHelper.isMobile(context)) {
          return const MobileEditorScreen();
        }

        // タブレット・デスクトップは3カラムレイアウト
        return const EditorScreen();
      },
    );
  }
}
