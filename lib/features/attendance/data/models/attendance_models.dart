class CheckInRequest {
  final String facePhotoBase64;
  final String fingerprintData;

  CheckInRequest({
    required this.facePhotoBase64,
    required this.fingerprintData,
  });

  Map<String, dynamic> toJson() => {
    'face_photo': facePhotoBase64,
    'fingerprint_data': fingerprintData,
  };
}

class CheckOutRequest {
  final String facePhotoBase64;
  final String fingerprintData;

  CheckOutRequest({
    required this.facePhotoBase64,
    required this.fingerprintData,
  });

  Map<String, dynamic> toJson() => {
    'face_photo': facePhotoBase64,
    'fingerprint_data': fingerprintData,
  };
}

class RandomVerificationRequest {
  final String? facePhotoBase64;
  final String? fingerprintData;

  RandomVerificationRequest({
    this.facePhotoBase64,
    this.fingerprintData,
  });

  Map<String, dynamic> toJson() => {
    if (facePhotoBase64 != null) 'face_photo': facePhotoBase64,
    if (fingerprintData != null) 'fingerprint_data': fingerprintData,
  };
}