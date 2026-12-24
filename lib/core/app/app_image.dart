import 'package:mivo/feature/provider/ai_provider.dart' show MivoState;

/// Bundled pictures. Every path here exists in assets/.
class AppImage {
  AppImage._();

  static const String _mivo = 'assets/images/mivo';

  static const String mivoLoading = '$_mivo/loading.png';
  static const String mivoSad = '$_mivo/sad.png';
  static const String mivoSuccess = '$_mivo/success.png';
  static const String mivoThinking = '$_mivo/thinking.png';
  static const String mivoTyping = '$_mivo/typing.png';

  /// Mivo's picture for a state.
  static String mivo(MivoState state) => switch (state) {
    MivoState.success => mivoSuccess,
    MivoState.thinking => mivoThinking,
    MivoState.typing => mivoTyping,
    MivoState.loading => mivoLoading,
    MivoState.sad || MivoState.error => mivoSad,
  };
}
