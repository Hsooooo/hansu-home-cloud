import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/config.dart';
import '../../models/photo.dart';
import '../../providers/providers.dart';
import '../photo_detail/photo_detail_screen.dart';

/// 갤러리 화면 - 날짜별로 사진을 그룹화하여 표시
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 첫 로드
    Future.microtask(() {
      ref.read(photosProvider.notifier).fetchPhotos();
    });

    // 무한 스크롤
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(photosProvider.notifier).loadMore();
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        maxHeight: 4096,
        imageQuality: 90,
      );

      if (pickedFile == null) return;

      final file = File(pickedFile.path);
      final success = await ref.read(photosProvider.notifier).uploadPhoto(file);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '업로드 완료!' : '업로드 실패'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('오류: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 사진을 날짜별로 그룹화
  Map<String, List<Photo>> _groupPhotosByDate(List<Photo> photos) {
    final grouped = <String, List<Photo>>{};
    final dateFormat = DateFormat('yyyy년 M월 d일');

    for (final photo in photos) {
      final date = photo.takenAt ?? photo.created;
      final dateKey = dateFormat.format(date);

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(photo);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final photosState = ref.watch(photosProvider);
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          '우리 가족 앨범',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          // 새로고침
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(photosProvider.notifier).refresh(),
          ),
          // 로그아웃
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) {
              if (value == 'logout') {
                ref.read(authStateProvider.notifier).logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text(
                  authState.user?.getStringValue('name') ?? '사용자',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('로그아웃'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: photosState.isLoading && photosState.photos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : photosState.photos.isEmpty
              ? _buildEmptyState()
              : _buildPhotoGrid(photosState),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndUploadPhoto,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('사진 추가'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 100,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '아직 사진이 없어요',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '아래 버튼을 눌러 첫 사진을 추가해보세요!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(PhotosState photosState) {
    final grouped = _groupPhotosByDate(photosState.photos);
    final dateKeys = grouped.keys.toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(photosProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          for (final dateKey in dateKeys) ...[
            // 날짜 헤더
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  dateKey,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            // 해당 날짜의 사진들
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final photo = grouped[dateKey]![index];
                    return _buildPhotoTile(photo);
                  },
                  childCount: grouped[dateKey]!.length,
                ),
              ),
            ),
          ],
          // 로딩 인디케이터
          if (photosState.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoTile(Photo photo) {
    final thumbnailUrl = photo.getThumbnailUrl(AppConfig.pocketbaseUrl);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PhotoDetailScreen(photo: photo),
          ),
        );
      },
      child: Hero(
        tag: 'photo_${photo.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: CachedNetworkImage(
            imageUrl: thumbnailUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey.shade300,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey.shade300,
              child: const Icon(Icons.broken_image),
            ),
          ),
        ),
      ),
    );
  }
}
