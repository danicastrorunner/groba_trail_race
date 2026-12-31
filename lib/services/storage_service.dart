import 'dart:io';
import 'dart:typed_data';
import 'package:cloudinary/cloudinary.dart';

class StorageService {
  // ⚠️ REEMPLAZA ESTOS DATOS CON LOS DE TU CUENTA DE CLOUDINARY ⚠️
  final String _cloudName = 'g9fiwmwk';
  final String _uploadPreset = 'groba_perfil_unsigned'; // El preset Unsigned

  late final Cloudinary _cloudinary = Cloudinary.unsigned(
    cloudName: _cloudName,
  );

  // Sube la foto de perfil a Cloudinary y devuelve la URL pública
  Future<String?> subirFotoPerfil(String deportistaId, File imagen) async {
    try {
      final result = await _cloudinary.upload.unsignedUpload(
        file: CloudinaryFileSource.path(imagen.path),
        uploadPreset: _uploadPreset,
        folder: 'fotos_perfil',
      );

      return result.secureUrl;
    } catch (e) {
      print('Error al subir a Cloudinary: $e');
      return null;
    }
  }

  // ✅ NUEVO: foto de perfil desde bytes (para web)
  Future<String?> subirFotoPerfilBytes(
    String deportistaId,
    Uint8List bytes,
  ) async {
    try {
      final result = await _cloudinary.upload.unsignedUpload(
        file: CloudinaryFileSource.bytes(bytes),
        uploadPreset: _uploadPreset,
        folder: 'fotos_perfil',
      );

      return result.secureUrl;
    } catch (e) {
      print('Error al subir foto de perfil (bytes) a Cloudinary: $e');
      return null;
    }
  }

  // Sube el banner de una carrera a Cloudinary y devuelve la URL pública
  Future<String?> subirBannerCarrera(String carreraId, File imagen) async {
    try {
      final result = await _cloudinary.upload.unsignedUpload(
        file: CloudinaryFileSource.path(imagen.path),
        uploadPreset: _uploadPreset,
        folder: 'banners_carreras',
      );

      return result.secureUrl;
    } catch (e) {
      print('Error al subir banner a Cloudinary: $e');
      return null;
    }
  }

  // ✅ NUEVO: banner de carrera desde bytes (para web)
  Future<String?> subirBannerCarreraBytes(
    String carreraId,
    Uint8List bytes,
  ) async {
    try {
      final result = await _cloudinary.upload.unsignedUpload(
        file: CloudinaryFileSource.bytes(bytes),
        uploadPreset: _uploadPreset,
        folder: 'banners_carreras',
      );

      return result.secureUrl;
    } catch (e) {
      print('Error al subir banner (bytes) a Cloudinary: $e');
      return null;
    }
  }
}