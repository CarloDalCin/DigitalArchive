import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Platform-neutral permission states surfaced in Settings > Info & Diagnostics.
enum DiagnosticPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  unavailable,
}

class PermissionDiagnosticsSnapshot {
  const PermissionDiagnosticsSnapshot({
    required this.camera,
    required this.photos,
  });

  final DiagnosticPermissionState camera;
  final DiagnosticPermissionState photos;
}

abstract interface class PermissionDiagnosticsService {
  Future<PermissionDiagnosticsSnapshot> checkPermissions();
  Future<DiagnosticPermissionState> requestCameraPermission();
  Future<bool> openSystemSettings();
}

/// Device implementation backed by `permission_handler`, gracefully returning
/// [DiagnosticPermissionState.unavailable] on unsupported/headless hosts.
class DevicePermissionDiagnosticsService
    implements PermissionDiagnosticsService {
  const DevicePermissionDiagnosticsService();

  @override
  Future<PermissionDiagnosticsSnapshot> checkPermissions() async {
    final camera = await _safeStatus(Permission.camera);
    final photos = await _safeStatus(Permission.photos);
    return PermissionDiagnosticsSnapshot(camera: camera, photos: photos);
  }

  @override
  Future<DiagnosticPermissionState> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return _mapStatus(status);
    } on MissingPluginException {
      return DiagnosticPermissionState.unavailable;
    } on UnsupportedError {
      return DiagnosticPermissionState.unavailable;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      return await openAppSettings();
    } on MissingPluginException {
      return false;
    } on UnsupportedError {
      return false;
    }
  }

  Future<DiagnosticPermissionState> _safeStatus(Permission permission) async {
    try {
      return _mapStatus(await permission.status);
    } on MissingPluginException {
      return DiagnosticPermissionState.unavailable;
    } on UnsupportedError {
      return DiagnosticPermissionState.unavailable;
    }
  }

  DiagnosticPermissionState _mapStatus(PermissionStatus status) {
    if (status.isGranted) return DiagnosticPermissionState.granted;
    if (status.isLimited) return DiagnosticPermissionState.limited;
    if (status.isPermanentlyDenied) {
      return DiagnosticPermissionState.permanentlyDenied;
    }
    if (status.isRestricted) return DiagnosticPermissionState.restricted;
    if (status.isDenied) return DiagnosticPermissionState.denied;
    return DiagnosticPermissionState.unavailable;
  }
}
