import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/services/firebase_service.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());

class ThemeNotifier extends Notifier<String> {
  final FirebaseService firebaseService;

  ThemeNotifier(this.firebaseService);

  @override
  String build() {
    return 'light';
  }

  Future<void> toggleTheme({required String uid}) async {
    final newTheme = state == 'light' ? 'dark' : 'light';
    state = newTheme;
    try {
      await firebaseService.updateUserTheme(uid: uid, theme: newTheme);
    } catch (e) {
      // Revert theme on error
      state = state == 'light' ? 'dark' : 'light';
      rethrow;
    }
  }

  void setTheme({required String theme}) {
    if (theme == 'light' || theme == 'dark') {
      state = theme;
    }
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, String>(() {
  final firebaseService = FirebaseService();
  return ThemeNotifier(firebaseService);
});
