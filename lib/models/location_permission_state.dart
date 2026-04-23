class LocationPermissionState {
  const LocationPermissionState({
    required this.locationEnabled,
    required this.permissionGranted,
    required this.isMock,
    this.message,
  });

  final bool locationEnabled;
  final bool permissionGranted;
  final bool isMock;
  final String? message;

  bool get ok => locationEnabled && permissionGranted && !isMock;
}
