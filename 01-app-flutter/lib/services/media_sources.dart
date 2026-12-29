import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class PickedPhoto {
  final List<int> bytes;
  final String filename;
  const PickedPhoto(this.bytes, this.filename);
}

abstract class PhotoSource {
  Future<PickedPhoto?> pick({required bool fromCamera});
}

abstract class LocationSource {
  Future<({double latitude, double longitude})?> current();
}

class ImagePickerPhotoSource implements PhotoSource {
  final ImagePicker _picker;
  ImagePickerPhotoSource([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  @override
  Future<PickedPhoto?> pick({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedPhoto(bytes, file.name);
  }
}

class GeolocatorLocationSource implements LocationSource {
  @override
  Future<({double latitude, double longitude})?> current() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }
    final pos = await Geolocator.getCurrentPosition();
    return (latitude: pos.latitude, longitude: pos.longitude);
  }
}
