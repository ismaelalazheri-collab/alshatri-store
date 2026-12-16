import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_gallery/photo_gallery.dart';

import '../theme/app_colors.dart';
import '../theme/theme.dart';
import '../utils/image/select_image_cubit/select_image_cubit.dart';
import 'box_decoration.dart';

class RetrieveImagesWidget extends StatefulWidget {
  const RetrieveImagesWidget({super.key});

  @override
  State<RetrieveImagesWidget> createState() => _RetrieveImagesWidgetState();
}

class _RetrieveImagesWidgetState extends State<RetrieveImagesWidget> {
  List<Album>? _albums;
  bool _loading = false;
  List<Medium>? _media;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    setState(() => _loading = true);

    if (await _checkPermissions()) {
      _albums = await PhotoGallery.listAlbums(
        mediumType: MediumType.image,
         newest: true, // Fetch the newest albums first
      );
      if (_albums != null && _albums!.isNotEmpty) {
        await _loadMedia(_albums!.first);
      }
    }

    setState(() => _loading = false);
  }

  Future<bool> _checkPermissions() async {
    if (Platform.isIOS) {
      return await Permission.photos.request().isGranted ||
          await Permission.photosAddOnly.request().isGranted;
    } else if (Platform.isAndroid) {
      return await Permission.storage.request().isGranted ||
          await Permission.photos.request().isGranted;
    }
    return false;
  }

  Future<void> _loadMedia(Album album) async {
    MediaPage mediaPage = await album.listMedia(take: 10);
    setState(() => _media = mediaPage.items);
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? _loadingIndicator()
        : _albums == null || _albums!.isEmpty
            ? Center(child: Text('No albums found.', style: context.textTheme.titleSmall))
            : _buildMediaGrid();
  }

  Widget _buildMediaGrid() {
    return _media == null
        ? _loadingIndicator()
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 15.w,
              children: _media!.map((medium) {
                return GestureDetector(
                  onTap: () async {
                    context.read<SelectImageCubit>()
                      ..file = await medium.getFile()
                      ..setState();
                  },
                  child: Container(
                    margin: EdgeInsets.only(bottom: 10.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(defaultBorderRadius.r),
                      border: AppBorder.border(context),
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: ThumbnailProvider(
                          mediumId: medium.id,
                          mediumType: medium.mediumType,
                          highQuality: true,
                        ),
                      ),
                    ),
                    height: 67.w,
                    width: 67.w,
                  ),
                );
              }).toList(),
            ),
          );
  }

  Center _loadingIndicator() {
    return Center(
      child: CupertinoActivityIndicator(
        animating: true,
        color: context.isDark ? AppColors.white : AppColors.kPrimaryColor.withValues(alpha: 0.5),
      ),
    );
  }
}
