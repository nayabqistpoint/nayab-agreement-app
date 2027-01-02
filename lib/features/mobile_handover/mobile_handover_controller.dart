import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'services/handover_media_service.dart';

class MobileHandoverController extends ChangeNotifier {
  final List<String> deliveryPhotoPaths;
  final List<String> signedDocPhotoPaths;
  final List<String> audioPaths;
  final List<String> videoPaths;

  bool isRecordingAudio = false;

  MobileHandoverController({
    List<String> initialDeliveryPhotos = const [],
    List<String> initialSignedDocPhotos = const [],
    List<String> initialAudioPaths = const [],
    List<String> initialVideoPaths = const [],
  })  : deliveryPhotoPaths = List<String>.from(initialDeliveryPhotos),
        signedDocPhotoPaths = List<String>.from(initialSignedDocPhotos),
        audioPaths = List<String>.from(initialAudioPaths),
        videoPaths = List<String>.from(initialVideoPaths);

  bool get canSubmit =>
      deliveryPhotoPaths.isNotEmpty &&
      signedDocPhotoPaths.isNotEmpty;

  Future<void> addDeliveryPhotos(BuildContext context, ImageSource source) async {
    final added = await HandoverMediaService.pickOrCapturePhotos(
      context: context,
      source: source,
      useDocumentScanner: false,
    );
    if (added.isNotEmpty) {
      deliveryPhotoPaths.addAll(added);
      notifyListeners();
    }
  }

  Future<void> addSignedDocPhotos(BuildContext context, ImageSource source) async {
    final added = await HandoverMediaService.pickOrCapturePhotos(
      context: context,
      source: source,
      useDocumentScanner: true,
    );
    if (added.isNotEmpty) {
      signedDocPhotoPaths.addAll(added);
      notifyListeners();
    }
  }

  Future<void> addSignedPdfs() async {
    final added = await HandoverMediaService.pickPdfFiles();
    if (added.isNotEmpty) {
      signedDocPhotoPaths.addAll(added);
      notifyListeners();
    }
  }

  Future<void> editDeliveryPhotoAt(BuildContext context, int index) async {
    final edited = await HandoverMediaService.editExistingPhoto(
      context: context,
      path: deliveryPhotoPaths[index],
      index: index,
    );
    if (edited != null && edited.isNotEmpty) {
      deliveryPhotoPaths[index] = edited;
      notifyListeners();
    }
  }

  Future<void> editSignedDocPhotoAt(BuildContext context, int index) async {
    final edited = await HandoverMediaService.editExistingPhoto(
      context: context,
      path: signedDocPhotoPaths[index],
      index: index,
    );
    if (edited != null && edited.isNotEmpty) {
      signedDocPhotoPaths[index] = edited;
      notifyListeners();
    }
  }

  void removeDeliveryPhotoAt(int index) {
    deliveryPhotoPaths.removeAt(index);
    notifyListeners();
  }

  void removeSignedDocPhotoAt(int index) {
    signedDocPhotoPaths.removeAt(index);
    notifyListeners();
  }

  Future<void> toggleAudioRecording() async {
    if (isRecordingAudio) {
      final path = await HandoverMediaService.stopAudioRecording();
      isRecordingAudio = false;
      if (path != null && path.isNotEmpty) {
        audioPaths.add(path);
      }
      notifyListeners();
    } else {
      final started = await HandoverMediaService.startAudioRecording();
      if (started != null) {
        isRecordingAudio = true;
        notifyListeners();
      }
    }
  }

  void removeAudioAt(int index) {
    audioPaths.removeAt(index);
    notifyListeners();
  }

  Future<void> addVideo(ImageSource source) async {
    final path = await HandoverMediaService.captureOrPickVideo(source);
    if (path != null && path.isNotEmpty) {
      videoPaths.add(path);
      notifyListeners();
    }
  }

  void removeVideoAt(int index) {
    videoPaths.removeAt(index);
    notifyListeners();
  }
}
