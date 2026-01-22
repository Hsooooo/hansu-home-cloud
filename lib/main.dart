import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/providers.dart';
import 'features/auth/login_screen.dart';
import 'features/gallery/gallery_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: HansuHomeCloudApp(),
    ),
  );
}

class HansuHomeCloudApp extends ConsumerWidget {
  const HansuHomeCloudApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: '우리 가족 클라우드',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Pretendard', // 한글 폰트 (나중에 추가 가능)
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: authState.isAuthenticated
          ? const GalleryScreen()
          : const LoginScreen(),
    );
  }
}
