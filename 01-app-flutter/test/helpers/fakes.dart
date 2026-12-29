import 'package:urbanreport/services/media_sources.dart';

class FakePhotoSource implements PhotoSource {
  final PickedPhoto? result;
  FakePhotoSource(this.result);

  @override
  Future<PickedPhoto?> pick({required bool fromCamera}) async => result;
}

class FakeLocationSource implements LocationSource {
  final ({double latitude, double longitude})? result;
  FakeLocationSource(this.result);

  @override
  Future<({double latitude, double longitude})?> current() async => result;
}
