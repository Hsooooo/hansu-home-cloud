import 'package:image_picker/image_picker.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../models/photo.dart';
import '../services/pocketbase_service.dart';

/// Provider for PocketBase service (singleton)
final pocketBaseServiceProvider = Provider<PocketBaseService>((ref) {
  return PocketBaseService();
});

/// Provider for authentication state
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  final pbService = ref.watch(pocketBaseServiceProvider);
  return AuthStateNotifier(pbService);
});

/// Authentication state
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final RecordModel? user;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    RecordModel? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      user: user ?? this.user,
    );
  }
}

/// Auth state notifier
class AuthStateNotifier extends StateNotifier<AuthState> {
  final PocketBaseService _pbService;

  AuthStateNotifier(this._pbService) : super(const AuthState()) {
    // Check if already authenticated on startup
    if (_pbService.isAuthenticated) {
      state = AuthState(
        isAuthenticated: true,
        user: _pbService.currentUser,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _pbService.login(email, password);
      state = AuthState(
        isAuthenticated: true,
        user: result.record,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '로그인 실패: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _pbService.register(email: email, password: password, name: name);
      // Auto login after registration
      return await login(email, password);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '회원가입 실패: ${e.toString()}',
      );
      return false;
    }
  }

  void logout() {
    _pbService.logout();
    state = const AuthState();
  }
}

/// Provider for photos list
final photosProvider = StateNotifierProvider<PhotosNotifier, PhotosState>((ref) {
  final pbService = ref.watch(pocketBaseServiceProvider);
  return PhotosNotifier(pbService);
});

/// Photos state
class PhotosState {
  final List<Photo> photos;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  const PhotosState({
    this.photos = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 1,
  });

  PhotosState copyWith({
    List<Photo>? photos,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return PhotosState(
      photos: photos ?? this.photos,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

/// Photos state notifier
class PhotosNotifier extends StateNotifier<PhotosState> {
  final PocketBaseService _pbService;

  PhotosNotifier(this._pbService) : super(const PhotosState());

  /// Fetch initial photos
  Future<void> fetchPhotos() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final photos = await _pbService.fetchPhotos(page: 1);
      state = PhotosState(
        photos: photos,
        hasMore: photos.length >= 50,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '사진 로딩 실패: ${e.toString()}',
      );
    }
  }

  /// Load more photos (pagination)
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    try {
      final nextPage = state.currentPage + 1;
      final photos = await _pbService.fetchPhotos(page: nextPage);

      state = state.copyWith(
        photos: [...state.photos, ...photos],
        hasMore: photos.length >= 50,
        currentPage: nextPage,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '더 불러오기 실패: ${e.toString()}',
      );
    }
  }

  /// Upload a new photo
  Future<bool> uploadPhoto(XFile file) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final bytes = await file.readAsBytes();
      final photo = await _pbService.uploadPhoto(bytes, file.name);
      state = state.copyWith(
        photos: [photo, ...state.photos],
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '업로드 실패: ${e.toString()}',
      );
      return false;
    }
  }

  /// Delete a photo
  Future<bool> deletePhoto(String id) async {
    try {
      await _pbService.deletePhoto(id);
      state = state.copyWith(
        photos: state.photos.where((p) => p.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: '삭제 실패: ${e.toString()}');
      return false;
    }
  }

  /// Refresh photos
  Future<void> refresh() async {
    state = const PhotosState();
    await fetchPhotos();
  }
}
