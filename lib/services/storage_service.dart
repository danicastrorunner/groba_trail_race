import 'dart:io';
import 'package:cloudinary/cloudinary.dart';

class StorageService {
  // ⚠️ REEMPLAZA ESTOS DATOS CON LOS DE TU CUENTA DE CLOUDINARY ⚠️
  final String _cloudName = 'g9fiwmwk';
  final String _uploadPreset = 'groba_perfil_unsigned'; // El preset Unsigned

  // Usamos 'late final' para poder inicializar con _cloudName sin error
  late final Cloudinary _cloudinary = Cloudinary.unsigned(
    cloudName: _cloudName,
  );

  // Sube la foto de perfil a Cloudinary y devuelve la URL pública
  Future<String?> subirFotoPerfil(String usuarioId, File imagen) async {
    try {
      // En la v2.0.0, el método es upload.unsignedUpload
      final result = await _cloudinary.upload.unsignedUpload(
        // El archivo se pasa como CloudinaryFileSource
        file: CloudinaryFileSource.path(imagen.path),
        uploadPreset: _uploadPreset,
        folder: 'fotos_perfil', // Carpeta en Cloudinary
      );

      // La respuesta ya es el objeto con la URL directamente
      return result.secureUrl;
    } catch (e) {
      // La v2.0.0 lanza excepciones en caso de error
      print('Error al subir a Cloudinary: $e');
      return null;
    }
  }

  // Sube el banner de una carrera a Cloudinary y devuelve la URL pública
  Future<String?> subirBannerCarrera(String carreraId, File imagen) async {
    try {
      final result = await _cloudinary.upload.unsignedUpload(
        file: CloudinaryFileSource.path(imagen.path),
        uploadPreset: _uploadPreset,
        folder: 'banners_carreras', // Carpeta en Cloudinary
      );

      return result.secureUrl;
    } catch (e) {
      print('Error al subir banner a Cloudinary: $e');
      return null;
    }
  }
}