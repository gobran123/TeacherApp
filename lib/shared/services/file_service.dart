import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';
import '../../config/supabase_config.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
class FileService extends GetxService {
  final ImagePicker _imagePicker = ImagePicker();
  final Uuid _uuid = const Uuid();

  // أنواع الملفات المدعومة
  static const List<String> supportedImageTypes = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'webp'
  ];

  static const List<String> supportedDocumentTypes = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'ppt',
    'pptx',
    'txt'
  ];

  static const List<String> supportedAudioTypes = [
    'mp3',
    'wav',
    'aac',
    'm4a',
    'ogg'
  ];

  static const List<String> supportedVideoTypes = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'wmv'
  ];

  // طلب الصلاحيات
  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> permissions = await [
      Permission.camera,
      Permission.photos,
      Permission.storage,
      Permission.microphone,
    ].request();

    return permissions.values.every((status) =>
        status == PermissionStatus.granted ||
        status == PermissionStatus.limited);
  }

  // اختيار صورة من الكاميرا أو المعرض
  Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      if (!await requestPermissions()) {
        Get.snackbar('خطأ', 'يجب منح صلاحيات الوصول للكاميرا والمعرض');
        return null;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
    } catch (e) {
      print('خطأ في اختيار الصورة: $e');
      Get.snackbar('خطأ', 'فشل في اختيار الصورة');
    }
    return null;
  }

  // اختيار عدة صور
  Future<List<File>> pickMultipleImages() async {
    try {
      if (!await requestPermissions()) {
        Get.snackbar('خطأ', 'يجب منح صلاحيات الوصول للمعرض');
        return [];
      }

      // التقط صورة واحدة فقط
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        return [File(image.path)]; // حولها إلى List<File>
      } else {
        return [];
      }
    } catch (e) {
      print('خطأ في اختيار الصور: $e');
      Get.snackbar('خطأ', 'فشل في اختيار الصور');
      return [];
    }
  }

  // اختيار فيديو
  Future<File?> pickVideo({ImageSource source = ImageSource.gallery}) async {
    try {
      if (!await requestPermissions()) {
        Get.snackbar('خطأ', 'يجب منح صلاحيات الوصول للكاميرا والمعرض');
        return null;
      }

      final XFile? video = await _imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null) {
        return File(video.path);
      }
    } catch (e) {
      print('خطأ في اختيار الفيديو: $e');
      Get.snackbar('خطأ', 'فشل في اختيار الفيديو');
    }
    return null;
  }

  // اختيار ملف
  Future<File?> pickFile({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
    } catch (e) {
      print('خطأ في اختيار الملف: $e');
      Get.snackbar('خطأ', 'فشل في اختيار الملف');
    }
    return null;
  }

  // اختيار عدة ملفات
  Future<List<File>> pickMultipleFiles({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: true,
      );

      if (result != null) {
        return result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();
      }
    } catch (e) {
      print('خطأ في اختيار الملفات: $e');
      Get.snackbar('خطأ', 'فشل في اختيار الملفات');
    }
    return [];
  }

  // رفع ملف إلى Supabase Storage
  Future<String?> uploadFile(File file, {String? folder}) async {
    try {
      String fileName = _generateFileName(file);
      String path = folder != null ? '$folder/$fileName' : fileName;

      Uint8List fileBytes = await file.readAsBytes();

      final response = await SupabaseConfig.supabase.storage
          .from('teacher-app-files')
          .uploadBinary(path, fileBytes);

      if (response.isNotEmpty) {
        return SupabaseConfig.supabase.storage
            .from('teacher-app-files')
            .getPublicUrl(path);
      }
    } catch (e) {
      print('خطأ في رفع الملف: $e');
      Get.snackbar('خطأ', 'فشل في رفع الملف');
    }
    return null;
  }

  // رفع عدة ملفات
  Future<List<String>> uploadMultipleFiles(
    List<File> files, {
    String? folder,
    Function(int, int)? onProgress,
  }) async {
    List<String> uploadedUrls = [];

    for (int i = 0; i < files.length; i++) {
      String? url = await uploadFile(files[i], folder: folder);
      if (url != null) {
        uploadedUrls.add(url);
      }
      onProgress?.call(i + 1, files.length);
    }

    return uploadedUrls;
  }

  // حذف ملف من Supabase Storage
  Future<bool> deleteFile(String filePath) async {
    try {
      await SupabaseConfig.supabase.storage
          .from('teacher-app-files')
          .remove([filePath]);
      return true;
    } catch (e) {
      print('خطأ في حذف الملف: $e');
      return false;
    }
  }

  // تحميل ملف
  Future<File?> downloadFile(String url, {String? fileName}) async {
    try {
      final dio = Dio();
      final dir = await getApplicationDocumentsDirectory();
      fileName ??= url.split('/').last;
      final filePath = '${dir.path}/$fileName';

      await dio.download(url, filePath);
      return File(filePath);
    } catch (e) {
      print('خطأ في تحميل الملف: $e');
      Get.snackbar('خطأ', 'فشل في تحميل الملف');
      return null;
    }
  }

  // إنشاء اسم ملف فريد
  String _generateFileName(File file) {
    String extension = file.path.split('.').last;
    return '${_uuid.v4()}.$extension';
  }

  // الحصول على معلومات الملف
  FileInfo getFileInfo(File file) {
    String fileName = file.path.split('/').last;
    String extension = fileName.split('.').last.toLowerCase();
    int fileSize = file.lengthSync();
    String mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

    FileCategory category = _getFileCategory(extension);

    return FileInfo(
      name: fileName,
      extension: extension,
      size: fileSize,
      mimeType: mimeType,
      category: category,
      path: file.path,
    );
  }

  // تحديد فئة الملف
  FileCategory _getFileCategory(String extension) {
    if (supportedImageTypes.contains(extension)) {
      return FileCategory.image;
    } else if (supportedDocumentTypes.contains(extension)) {
      return FileCategory.document;
    } else if (supportedAudioTypes.contains(extension)) {
      return FileCategory.audio;
    } else if (supportedVideoTypes.contains(extension)) {
      return FileCategory.video;
    }
    return FileCategory.other;
  }

  // تنسيق حجم الملف
  String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  // ضغط الصورة
  Future<File?> compressImage(File imageFile, {int quality = 85}) async {
    try {
      final dir = await getTemporaryDirectory();
      final compressedPath =
          '${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        compressedPath,
        quality: quality,
        minWidth: 1920,
        minHeight: 1920,
      );

      return result != null ? File(result.path) : null;
    } catch (e) {
      print('خطأ في ضغط الصورة: $e');
      return imageFile;
    }
  }
}

class FileInfo {
  final String name;
  final String extension;
  final int size;
  final String mimeType;
  final FileCategory category;
  final String path;

  FileInfo({
    required this.name,
    required this.extension,
    required this.size,
    required this.mimeType,
    required this.category,
    required this.path,
  });
}

enum FileCategory {
  image,
  document,
  audio,
  video,
  other,
}
