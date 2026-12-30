import 'package:material_ui/material_ui.dart';

/// Warna khas chat yang tidak punya padanan di ColorScheme.
class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.header,
    required this.headerFg,
    required this.bubbleOut,
    required this.bubbleIn,
    required this.chatBg,
    required this.muted,
  });

  final Color header;
  final Color headerFg;
  final Color bubbleOut;
  final Color bubbleIn;
  final Color chatBg;
  final Color muted;

  static const light = ChatColors(
    header: Color(0xFF075E54),
    headerFg: Color(0xFFFFFFFF),
    bubbleOut: Color(0xFFDCF8C6),
    bubbleIn: Color(0xFFFFFFFF),
    chatBg: Color(0xFFEFEAE2),
    muted: Color(0xFF667781),
  );

  // Abu dark tidak ada di spek: dipilih lebih terang agar tetap terbaca.
  static const dark = ChatColors(
    header: Color(0xFF1F2C34),
    headerFg: Color(0xFFE9EDEF),
    bubbleOut: Color(0xFF005C4B),
    bubbleIn: Color(0xFF202C33),
    chatBg: Color(0xFF0B141A),
    muted: Color(0xFF8696A0),
  );

  @override
  ChatColors copyWith({
    Color? header,
    Color? headerFg,
    Color? bubbleOut,
    Color? bubbleIn,
    Color? chatBg,
    Color? muted,
  }) => ChatColors(
    header: header ?? this.header,
    headerFg: headerFg ?? this.headerFg,
    bubbleOut: bubbleOut ?? this.bubbleOut,
    bubbleIn: bubbleIn ?? this.bubbleIn,
    chatBg: chatBg ?? this.chatBg,
    muted: muted ?? this.muted,
  );

  @override
  ChatColors lerp(ChatColors? other, double t) {
    if (other == null) {
      return this;
    }
    return ChatColors(
      header: Color.lerp(header, other.header, t)!,
      headerFg: Color.lerp(headerFg, other.headerFg, t)!,
      bubbleOut: Color.lerp(bubbleOut, other.bubbleOut, t)!,
      bubbleIn: Color.lerp(bubbleIn, other.bubbleIn, t)!,
      chatBg: Color.lerp(chatBg, other.chatBg, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

extension ChatThemeX on BuildContext {
  ChatColors get chatColors => Theme.of(this).extension<ChatColors>()!;
}

abstract final class AppTheme {
  static const primary = Color(0xFF25D366);

  static final ThemeData light = _build(
    Brightness.light,
    ChatColors.light,
    const Color(0xFF111B21),
  );
  static final ThemeData dark = _build(
    Brightness.dark,
    ChatColors.dark,
    const Color(0xFFE9EDEF),
  );

  static ThemeData _build(Brightness brightness, ChatColors chat, Color text) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          // Teks gelap di atas hijau terang supaya kontrasnya cukup.
          onPrimary: const Color(0xFF111B21),
          surface: brightness == Brightness.light
              ? Colors.white
              : chat.chatBg,
          onSurface: text,
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: chat.header,
        foregroundColor: chat.headerFg,
        iconTheme: IconThemeData(color: chat.headerFg, size: 24),
        actionsIconTheme: IconThemeData(color: chat.headerFg, size: 24),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: chat.headerFg,
        unselectedLabelColor: chat.headerFg.withValues(alpha: 0.7),
        indicatorColor: chat.headerFg,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        iconSize: 26,
      ),
      extensions: [chat],
    );
  }
}
