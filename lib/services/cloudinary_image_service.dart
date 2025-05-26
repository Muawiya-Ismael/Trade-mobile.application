import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../repositories/image_repository.dart';

class CloudinaryImageService implements ImageRepository {
  final CloudinaryPublic _cloudinary;
  final String folder = 'trades';

  CloudinaryImageService(String cloudName, String uploadPreset)
      : _cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

  @override
  Future<String> uploadImage(File imageFile) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl;
    } catch (e) {
      throw Exception('Failed to upload image to Cloudinary: $e');
    }
  }
}