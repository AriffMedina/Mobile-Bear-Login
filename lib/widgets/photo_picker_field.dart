import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:login_rive_animation/services/photo_storage.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

/// Shows the reptile's photo and lets the owner pick a new one from the gallery.
/// The picked image is uploaded right away; [onChanged] receives its public URL,
/// or null when the photo is removed. [onBusyChanged] lets the form block saving
/// mid-upload, so a save never drops a photo that is still on its way.
class PhotoPickerField extends StatefulWidget {
  const PhotoPickerField({
    super.key,
    required this.imageUrl,
    required this.onChanged,
    required this.onBusyChanged,
  });

  final String? imageUrl;
  final ValueChanged<String?> onChanged;
  final ValueChanged<bool> onBusyChanged;

  @override
  State<PhotoPickerField> createState() => _PhotoPickerFieldState();
}

class _PhotoPickerFieldState extends State<PhotoPickerField> {
  bool _uploading = false;

  void _setUploading(bool value) {
    setState(() => _uploading = value);
    widget.onBusyChanged(value);
  }

  Future<void> _pick() async {
    final messenger = ScaffoldMessenger.of(context);
    // Downscale on the device: phone photos easily exceed the 5 MB bucket limit.
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    _setUploading(true);
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > photoMaxBytes) throw const PhotoUploadException(413);
      final url = await PhotoStorage.uploadReptilePhoto(
        bytes,
        mimeType: photoMimeType(file.name, file.mimeType),
      );
      widget.onChanged(url);
    } catch (e) {
      debugPrint('Photo upload failed: $e');
      messenger.showSnackBar(const SnackBar(
        content: Text('No se pudo subir la foto. Usa JPG, PNG o WebP de hasta 5 MB.'),
      ));
    } finally {
      if (mounted) _setUploading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl;
    final placeholder = InkWell(
      onTap: _uploading ? null : _pick,
      child: Container(
        color: AppColors.sage,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_rounded, size: 34, color: AppColors.moss),
            SizedBox(height: 8),
            Text('Agrega una foto', style: TextStyle(color: AppColors.moss, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url == null)
              placeholder
            else
              Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
            if (_uploading)
              const ColoredBox(
                color: Colors.black38,
                child: Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            if (url != null)
              Positioned(
                right: 10,
                bottom: 10,
                child: Row(
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _uploading ? null : _pick,
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('Cambiar'),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Quitar foto',
                      onPressed: _uploading ? null : () => widget.onChanged(null),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
