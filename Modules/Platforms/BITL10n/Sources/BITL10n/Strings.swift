// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// MARK: - L10n

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  /// An unexpected error occurred that could not be resolved. Please restart the process and try again.
  public static var avbeamErrorFaceCaptureIntegrityCheckFailedContent: String {
    L10n.tr("Localizable", "avbeam_error_faceCaptureIntegrityCheckFailed_content", fallback: "An unexpected error occurred that could not be resolved. Please restart the process and try again.")
  }

  /// Something went wrong
  public static var avbeamErrorFaceCaptureIntegrityCheckFailedTitle: String {
    L10n.tr("Localizable", "avbeam_error_faceCaptureIntegrityCheckFailed_title", fallback: "Something went wrong")
  }

  /// Your face could not be detected in the video. Make sure your face is well lit, centered, and not obstructed.
  public static var avbeamErrorFaceNotRecognizedContent: String {
    L10n.tr("Localizable", "avbeam_error_faceNotRecognized_content", fallback: "Your face could not be detected in the video. Make sure your face is well lit, centered, and not obstructed.")
  }

  /// Face not detected.
  public static var avbeamErrorFaceNotRecognizedTitle: String {
    L10n.tr("Localizable", "avbeam_error_faceNotRecognized_title", fallback: "Face not detected.")
  }

  /// The information on the document could not be read. Please try scanning the page again.
  public static var avbeamErrorIdBadMrzFieldsContent: String {
    L10n.tr("Localizable", "avbeam_error_idBadMrzFields_content", fallback: "The information on the document could not be read. Please try scanning the page again.")
  }

  /// Not readable
  public static var avbeamErrorIdBadMrzFieldsTitle: String {
    L10n.tr("Localizable", "avbeam_error_idBadMrzFields_title", fallback: "Not readable")
  }

  /// This document has expired. Please use a valid document or renew it before continuing.
  public static var avbeamErrorIdExpiredContent: String {
    L10n.tr("Localizable", "avbeam_error_idExpired_content", fallback: "This document has expired. Please use a valid document or renew it before continuing.")
  }

  /// Document expired
  public static var avbeamErrorIdExpiredTitle: String {
    L10n.tr("Localizable", "avbeam_error_idExpired_title", fallback: "Document expired")
  }

  /// The document used does not meet the requirements. You can use one of the following documents:
  ///
  /// Swiss identity card
  /// Swiss passport
  /// Swiss residence permit
  public static var avbeamErrorIdMatchingFailedContent: String {
    L10n.tr("Localizable", "avbeam_error_idMatchingFailed_content", fallback: "The document used does not meet the requirements. You can use one of the following documents:\n\nSwiss identity card\nSwiss passport\nSwiss residence permit")
  }

  /// No matching document
  public static var avbeamErrorIdMatchingFailedTitle: String {
    L10n.tr("Localizable", "avbeam_error_idMatchingFailed_title", fallback: "No matching document")
  }

  /// The document could not be recognized. Please try again and use one of the following documents:
  ///
  /// Swiss identity card
  /// Swiss passport
  /// Swiss residence permit
  public static var avbeamErrorIdNoDataContent: String {
    L10n.tr("Localizable", "avbeam_error_idNoData_content", fallback: "The document could not be recognized. Please try again and use one of the following documents:\n\nSwiss identity card\nSwiss passport\nSwiss residence permit")
  }

  /// Identity document does not match
  public static var avbeamErrorIdNoDataTitle: String {
    L10n.tr("Localizable", "avbeam_error_idNoData_title", fallback: "Identity document does not match")
  }

  /// Not all corners of the document are within the frame. Please make sure the document is fully inside the frame when scanning.
  public static var avbeamErrorIdNotDetectedContent: String {
    L10n.tr("Localizable", "avbeam_error_idNotDetected_content", fallback: "Not all corners of the document are within the frame. Please make sure the document is fully inside the frame when scanning.")
  }

  /// No document detected
  public static var avbeamErrorIdNotDetectedTitle: String {
    L10n.tr("Localizable", "avbeam_error_idNotDetected_title", fallback: "No document detected")
  }

  /// The document used does not meet the requirements. You can use one of the following documents:
  ///
  /// Swiss identity card
  /// Swiss passport
  /// Swiss residence permit
  public static var avbeamErrorIdNotInListContent: String {
    L10n.tr("Localizable", "avbeam_error_idNotInList_content", fallback: "The document used does not meet the requirements. You can use one of the following documents:\n\nSwiss identity card\nSwiss passport\nSwiss residence permit")
  }

  /// Invalid document
  public static var avbeamErrorIdNotInListTitle: String {
    L10n.tr("Localizable", "avbeam_error_idNotInList_title", fallback: "Invalid document")
  }

  /// We did not receive both pages of your document.
  ///
  /// Make sure, you scan the 1st and the 2nd page of your document.
  public static var avbeamErrorIdPageMissingContent: String {
    L10n.tr("Localizable", "avbeam_error_idPageMissing_content", fallback: "We did not receive both pages of your document.\n\nMake sure, you scan the 1st and the 2nd page of your document.")
  }

  /// Missing page
  public static var avbeamErrorIdPageMissingTitle: String {
    L10n.tr("Localizable", "avbeam_error_idPageMissing_title", fallback: "Missing page")
  }

  /// The image is blurry. Clean the camera lens and make sure the image is in focus. Then try again.
  public static var avbeamErrorImageBlurredContent: String {
    L10n.tr("Localizable", "avbeam_error_imageBlurred_content", fallback: "The image is blurry. Clean the camera lens and make sure the image is in focus. Then try again.")
  }

  /// Blurry image
  public static var avbeamErrorImageBlurredTitle: String {
    L10n.tr("Localizable", "avbeam_error_imageBlurred_title", fallback: "Blurry image")
  }

  /// Make sure your scans include the page with the document’s machine-readable zone (MRZ).
  public static var avbeamErrorMrzNotDetectedContent: String {
    L10n.tr("Localizable", "avbeam_error_mrzNotDetected_content", fallback: "Make sure your scans include the page with the document’s machine-readable zone (MRZ).")
  }

  /// No MRZ detected
  public static var avbeamErrorMrzNotDetectedTitle: String {
    L10n.tr("Localizable", "avbeam_error_mrzNotDetected_title", fallback: "No MRZ detected")
  }

  /// Reflections detected on the document. Turn off the camera flash, avoid direct light, and ensure the document is evenly lit before scanning again.
  public static var avbeamErrorReflectionContent: String {
    L10n.tr("Localizable", "avbeam_error_reflection_content", fallback: "Reflections detected on the document. Turn off the camera flash, avoid direct light, and ensure the document is evenly lit before scanning again.")
  }

  /// Reflections detected
  public static var avbeamErrorReflectionTitle: String {
    L10n.tr("Localizable", "avbeam_error_reflection_title", fallback: "Reflections detected")
  }

  /// Unfortunately, your device’s camera does not meet the technical requirements for applying for an e-ID.
  public static var avbeamErrorUnsupportedCameraResolutionContent: String {
    L10n.tr("Localizable", "avbeam_error_unsupportedCameraResolution_content", fallback: "Unfortunately, your device’s camera does not meet the technical requirements for applying for an e-ID.")
  }

  /// Camera not compatible
  public static var avbeamErrorUnsupportedCameraResolutionTitle: String {
    L10n.tr("Localizable", "avbeam_error_unsupportedCameraResolution_title", fallback: "Camera not compatible")
  }

  /// Unfortunately, your device’s video camera does not meet the technical requirements for applying for an e-ID.
  public static var avbeamErrorUnsupportedVideoConfigurationContent: String {
    L10n.tr("Localizable", "avbeam_error_unsupportedVideoConfiguration_content", fallback: "Unfortunately, your device’s video camera does not meet the technical requirements for applying for an e-ID.")
  }

  /// Video camera not compatible
  public static var avbeamErrorUnsupportedVideoConfigurationTitle: String {
    L10n.tr("Localizable", "avbeam_error_unsupportedVideoConfiguration_title", fallback: "Video camera not compatible")
  }

  /// Data decrypted.
  public static var avbeamNotificationDataDecrypted: String {
    L10n.tr("Localizable", "avbeam_notification_dataDecrypted", fallback: "Data decrypted.")
  }

  /// Please wait while the data is decrypted.
  public static var avbeamNotificationDataDecryptionStarted: String {
    L10n.tr("Localizable", "avbeam_notification_dataDecryptionStarted", fallback: "Please wait while the data is decrypted.")
  }

  /// Data encryption completed.
  public static var avbeamNotificationDataDecryptionStopped: String {
    L10n.tr("Localizable", "avbeam_notification_dataDecryptionStopped", fallback: "Data encryption completed.")
  }

  /// Data encrypted.
  public static var avbeamNotificationDataEncrypted: String {
    L10n.tr("Localizable", "avbeam_notification_dataEncrypted", fallback: "Data encrypted.")
  }

  /// Please wait while the data is encrypted.
  public static var avbeamNotificationDataEncryptionStarted: String {
    L10n.tr("Localizable", "avbeam_notification_dataEncryptionStarted", fallback: "Please wait while the data is encrypted.")
  }

  /// Data encryption completed.
  public static var avbeamNotificationDataEncryptionStopped: String {
    L10n.tr("Localizable", "avbeam_notification_dataEncryptionStopped", fallback: "Data encryption completed.")
  }

  /// Device integrity check failed. Please use a secure device.
  public static var avbeamNotificationDeviceIntegrityCheckFailed: String {
    L10n.tr("Localizable", "avbeam_notification_deviceIntegrityCheckFailed", fallback: "Device integrity check failed. Please use a secure device.")
  }

  /// Device integrity check successful.
  public static var avbeamNotificationDeviceIntegrityCheckSuccess: String {
    L10n.tr("Localizable", "avbeam_notification_deviceIntegrityCheckSuccess", fallback: "Device integrity check successful.")
  }

  /// Document captured.
  public static var avbeamNotificationDocCaptured: String {
    L10n.tr("Localizable", "avbeam_notification_docCaptured", fallback: "Document captured.")
  }

  /// Position the document within the frame.
  public static var avbeamNotificationDocCapturingStarted: String {
    L10n.tr("Localizable", "avbeam_notification_docCapturingStarted", fallback: "Position the document within the frame.")
  }

  /// Document capture completed.
  public static var avbeamNotificationDocCapturingStopped: String {
    L10n.tr("Localizable", "avbeam_notification_docCapturingStopped", fallback: "Document capture completed.")
  }

  /// Document recorded.
  public static var avbeamNotificationDocRecorded: String {
    L10n.tr("Localizable", "avbeam_notification_docRecorded", fallback: "Document recorded.")
  }

  /// Document recording started.
  public static var avbeamNotificationDocRecordingStarted: String {
    L10n.tr("Localizable", "avbeam_notification_docRecordingStarted", fallback: "Document recording started.")
  }

  /// Document recording stopped.
  public static var avbeamNotificationDocRecordingStopped: String {
    L10n.tr("Localizable", "avbeam_notification_docRecordingStopped", fallback: "Document recording stopped.")
  }

  /// Please blink naturally.
  public static var avbeamNotificationFaceCaptureBlink: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureBlink", fallback: "Please blink naturally.")
  }

  /// Face captured.
  public static var avbeamNotificationFaceCaptured: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptured", fallback: "Face captured.")
  }

  /// Liveness check failed. Please try again with natural movement.
  public static var avbeamNotificationFaceCaptureLivenessFailed: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureLivenessFailed", fallback: "Liveness check failed. Please try again with natural movement.")
  }

  /// Move your head slightly to the left.
  public static var avbeamNotificationFaceCaptureMoveLeft: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureMoveLeft", fallback: "Move your head slightly to the left.")
  }

  /// Move your head slightly to the right.
  public static var avbeamNotificationFaceCaptureMoveRight: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureMoveRight", fallback: "Move your head slightly to the right.")
  }

  /// Tilt your head slightly to the left.
  public static var avbeamNotificationFaceCaptureTiltLeft: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureTiltLeft", fallback: "Tilt your head slightly to the left.")
  }

  /// Tilt your head slightly to the right.
  public static var avbeamNotificationFaceCaptureTiltRight: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureTiltRight", fallback: "Tilt your head slightly to the right.")
  }

  /// Please look directly into the camera.
  public static var avbeamNotificationFaceCaptureTiltSmile: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureTiltSmile", fallback: "Please look directly into the camera.")
  }

  /// Hold your head position and wait.
  public static var avbeamNotificationFaceCaptureTiltWait: String {
    L10n.tr("Localizable", "avbeam_notification_faceCaptureTiltWait", fallback: "Hold your head position and wait.")
  }

  /// Position your face within the oval frame.
  public static var avbeamNotificationFaceCapturingStarted: String {
    L10n.tr("Localizable", "avbeam_notification_faceCapturingStarted", fallback: "Position your face within the oval frame.")
  }

  /// Face capture completed.
  public static var avbeamNotificationFaceCapturingStopped: String {
    L10n.tr("Localizable", "avbeam_notification_faceCapturingStopped", fallback: "Face capture completed.")
  }

  /// Face verification failed. Please try again with better lighting.
  public static var avbeamNotificationFaceVerificationFailed: String {
    L10n.tr("Localizable", "avbeam_notification_faceVerificationFailed", fallback: "Face verification failed. Please try again with better lighting.")
  }

  /// Look directly at the camera for verification.
  public static var avbeamNotificationFaceVerificationStarted: String {
    L10n.tr("Localizable", "avbeam_notification_faceVerificationStarted", fallback: "Look directly at the camera for verification.")
  }

  /// Face verification completed.
  public static var avbeamNotificationFaceVerificationStopped: String {
    L10n.tr("Localizable", "avbeam_notification_faceVerificationStopped", fallback: "Face verification completed.")
  }

  /// Face verified.
  public static var avbeamNotificationFaceVerified: String {
    L10n.tr("Localizable", "avbeam_notification_faceVerified", fallback: "Face verified.")
  }

  /// Position the document correctly within the frame.
  public static var avbeamNotificationIdBadPosition: String {
    L10n.tr("Localizable", "avbeam_notification_idBadPosition", fallback: "Position the document correctly within the frame.")
  }

  /// Document data ready for upload.
  public static var avbeamNotificationIdDataForUploadSet: String {
    L10n.tr("Localizable", "avbeam_notification_idDataForUploadSet", fallback: "Document data ready for upload.")
  }

  /// Document recognition completed.
  public static var avbeamNotificationIdDetectionDone: String {
    L10n.tr("Localizable", "avbeam_notification_idDetectionDone", fallback: "Document recognition completed.")
  }

  /// Document template detected.
  public static var avbeamNotificationIdDocMatched: String {
    L10n.tr("Localizable", "avbeam_notification_idDocMatched", fallback: "Document template detected.")
  }

  /// Make sure both sides of the document match.
  public static var avbeamNotificationIdDocNotMatched: String {
    L10n.tr("Localizable", "avbeam_notification_idDocNotMatched", fallback: "Make sure both sides of the document match.")
  }

  /// Final document dataset created.
  public static var avbeamNotificationIdFinalDataSet: String {
    L10n.tr("Localizable", "avbeam_notification_idFinalDataSet", fallback: "Final document dataset created.")
  }

  /// Please hold still.
  public static var avbeamNotificationIdHoldStill: String {
    L10n.tr("Localizable", "avbeam_notification_idHoldStill", fallback: "Please hold still.")
  }

  /// Hold your device closer to the document.
  public static var avbeamNotificationIdMoveCloser: String {
    L10n.tr("Localizable", "avbeam_notification_idMoveCloser", fallback: "Hold your device closer to the document.")
  }

  /// Hold your device farther away from the document.
  public static var avbeamNotificationIdMoveFurther: String {
    L10n.tr("Localizable", "avbeam_notification_idMoveFurther", fallback: "Hold your device farther away from the document.")
  }

  /// MRZ detected.
  public static var avbeamNotificationIdMrzFound: String {
    L10n.tr("Localizable", "avbeam_notification_idMrzFound", fallback: "MRZ detected.")
  }

  /// Make sure the MRZ area is visible and clear.
  public static var avbeamNotificationIdMrzNotFound: String {
    L10n.tr("Localizable", "avbeam_notification_idMrzNotFound", fallback: "Make sure the MRZ area is visible and clear.")
  }

  /// Keep the document on the same side.
  public static var avbeamNotificationIdNeedSamePageForMatching: String {
    L10n.tr("Localizable", "avbeam_notification_idNeedSamePageForMatching", fallback: "Keep the document on the same side.")
  }

  /// Keep the document on the same side to read the MRZ.
  public static var avbeamNotificationIdNeedSamePageForMrz: String {
    L10n.tr("Localizable", "avbeam_notification_idNeedSamePageForMrz", fallback: "Keep the document on the same side to read the MRZ.")
  }

  /// Turn the document to the other side.
  public static var avbeamNotificationIdNeedSecondPageForMatching: String {
    L10n.tr("Localizable", "avbeam_notification_idNeedSecondPageForMatching", fallback: "Turn the document to the other side.")
  }

  /// Turn the document to scan the back side.
  public static var avbeamNotificationIdNeedSecondPageForMrz: String {
    L10n.tr("Localizable", "avbeam_notification_idNeedSecondPageForMrz", fallback: "Turn the document to scan the back side.")
  }

  /// Additional security check required.
  public static var avbeamNotificationIdNeedSecurityFeatures: String {
    L10n.tr("Localizable", "avbeam_notification_idNeedSecurityFeatures", fallback: "Additional security check required.")
  }

  /// Make sure the document is clearly visible and well lit.
  public static var avbeamNotificationIdNotDetected: String {
    L10n.tr("Localizable", "avbeam_notification_idNotDetected", fallback: "Make sure the document is clearly visible and well lit.")
  }

  /// Position your document within the frame.
  public static var avbeamNotificationIdRecognitionStarted: String {
    L10n.tr("Localizable", "avbeam_notification_idRecognitionStarted", fallback: "Position your document within the frame.")
  }

  /// Document recognition completed.
  public static var avbeamNotificationIdRecognitionStopped: String {
    L10n.tr("Localizable", "avbeam_notification_idRecognitionStopped", fallback: "Document recognition completed.")
  }

  /// Avoid reflections by adjusting light or angle.
  public static var avbeamNotificationIdReflectionDetected: String {
    L10n.tr("Localizable", "avbeam_notification_idReflectionDetected", fallback: "Avoid reflections by adjusting light or angle.")
  }

  /// Rotate the document by 90 degrees.
  public static var avbeamNotificationIdRotate90: String {
    L10n.tr("Localizable", "avbeam_notification_idRotate90", fallback: "Rotate the document by 90 degrees.")
  }

  /// Rotate the document slightly to align it correctly.
  public static var avbeamNotificationIdRotateLess: String {
    L10n.tr("Localizable", "avbeam_notification_idRotateLess", fallback: "Rotate the document slightly to align it correctly.")
  }

  /// Rotate your device to match the document orientation.
  public static var avbeamNotificationIdRotateScreen: String {
    L10n.tr("Localizable", "avbeam_notification_idRotateScreen", fallback: "Rotate your device to match the document orientation.")
  }

  /// Rotate both your device and the document.
  public static var avbeamNotificationIdRotateScreenAndDoc: String {
    L10n.tr("Localizable", "avbeam_notification_idRotateScreenAndDoc", fallback: "Rotate both your device and the document.")
  }

  /// System initialized.
  public static var avbeamNotificationInitialized: String {
    L10n.tr("Localizable", "avbeam_notification_initialized", fallback: "System initialized.")
  }

  /// Messages deleted.
  public static var avbeamNotificationMessageClear: String {
    L10n.tr("Localizable", "avbeam_notification_messageClear", fallback: "Messages deleted.")
  }

  /// Accessing NFC security controls.
  public static var avbeamNotificationNfcAccessControl: String {
    L10n.tr("Localizable", "avbeam_notification_nfcAccessControl", fallback: "Accessing NFC security controls.")
  }

  /// Active authentication in progress.
  public static var avbeamNotificationNfcActiveAuthentication: String {
    L10n.tr("Localizable", "avbeam_notification_nfcActiveAuthentication", fallback: "Active authentication in progress.")
  }

  /// Authentication successful.
  public static var avbeamNotificationNfcAuthenticationPassDeprecated: String {
    L10n.tr("Localizable", "avbeam_notification_nfcAuthenticationPassDeprecated", fallback: "Authentication successful.")
  }

  /// Authenticating the NFC chip.
  public static var avbeamNotificationNfcChipAuthentication: String {
    L10n.tr("Localizable", "avbeam_notification_nfcChipAuthentication", fallback: "Authenticating the NFC chip.")
  }

  /// Chip authenticity verified.
  public static var avbeamNotificationNfcChipClonedDetectionEndSuccess: String {
    L10n.tr("Localizable", "avbeam_notification_nfcChipClonedDetectionEndSuccess", fallback: "Chip authenticity verified.")
  }

  /// Verifying chip authenticity.
  public static var avbeamNotificationNfcChipClonedDetectionStart: String {
    L10n.tr("Localizable", "avbeam_notification_nfcChipClonedDetectionStart", fallback: "Verifying chip authenticity.")
  }

  /// Connecting to verification server.
  public static var avbeamNotificationNfcConnectingToServer: String {
    L10n.tr("Localizable", "avbeam_notification_nfcConnectingToServer", fallback: "Connecting to verification server.")
  }

  /// NFC read failed. Try positioning your device differently.
  public static var avbeamNotificationNfcDataReadingEndFail: String {
    L10n.tr("Localizable", "avbeam_notification_nfcDataReadingEndFail", fallback: "NFC read failed. Try positioning your device differently.")
  }

  /// Data successfully read.
  public static var avbeamNotificationNfcDataReadingEndSuccess: String {
    L10n.tr("Localizable", "avbeam_notification_nfcDataReadingEndSuccess", fallback: "Data successfully read.")
  }

  /// Hold your device close to the document's NFC chip.
  public static var avbeamNotificationNfcDataReadingStart: String {
    L10n.tr("Localizable", "avbeam_notification_nfcDataReadingStart", fallback: "Hold your device close to the document's NFC chip.")
  }

  /// Passive authentication in progress.
  public static var avbeamNotificationNfcPassiveAuthentication: String {
    L10n.tr("Localizable", "avbeam_notification_nfcPassiveAuthentication", fallback: "Passive authentication in progress.")
  }

  /// NFC photo scan completed.
  public static var avbeamNotificationNfcPhotoReadingFinishDeprecated: String {
    L10n.tr("Localizable", "avbeam_notification_nfcPhotoReadingFinishDeprecated", fallback: "NFC photo scan completed.")
  }

  /// NFC photo scan started.
  public static var avbeamNotificationNfcPhotoReadingStartDeprecated: String {
    L10n.tr("Localizable", "avbeam_notification_nfcPhotoReadingStartDeprecated", fallback: "NFC photo scan started.")
  }

  /// Reading NFC chip information.
  public static var avbeamNotificationNfcReadAtrInfo: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadAtrInfo", fallback: "Reading NFC chip information.")
  }

  /// Reading document data group 1.
  public static var avbeamNotificationNfcReadDg1: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg1", fallback: "Reading document data group 1.")
  }

  /// Reading additional personal data.
  public static var avbeamNotificationNfcReadDg11: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg11", fallback: "Reading additional personal data.")
  }

  /// Reading additional document data.
  public static var avbeamNotificationNfcReadDg12: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg12", fallback: "Reading additional document data.")
  }

  /// Reading security features.
  public static var avbeamNotificationNfcReadDg14: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg14", fallback: "Reading security features.")
  }

  /// Reading active authentication data.
  public static var avbeamNotificationNfcReadDg15: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg15", fallback: "Reading active authentication data.")
  }

  /// Reading biometric data.
  public static var avbeamNotificationNfcReadDg2: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg2", fallback: "Reading biometric data.")
  }

  /// Reading signature data.
  public static var avbeamNotificationNfcReadDg7: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadDg7", fallback: "Reading signature data.")
  }

  /// NFC reading completed.
  public static var avbeamNotificationNfcReadingStopped: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadingStopped", fallback: "NFC reading completed.")
  }

  /// Reading security object data.
  public static var avbeamNotificationNfcReadSod: String {
    L10n.tr("Localizable", "avbeam_notification_nfcReadSod", fallback: "Reading security object data.")
  }

  /// NFC is not available on this device.
  public static var avbeamNotificationNfcUnavailable: String {
    L10n.tr("Localizable", "avbeam_notification_nfcUnavailable", fallback: "NFC is not available on this device.")
  }

  /// QR code captured.
  public static var avbeamNotificationQrCodeCaptured: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeCaptured", fallback: "QR code captured.")
  }

  /// QR code extraction complete.
  public static var avbeamNotificationQrCodeExtractionDone: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeExtractionDone", fallback: "QR code extraction complete.")
  }

  /// Hold your device closer to the QR code.
  public static var avbeamNotificationQrCodeMoveCloser: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeMoveCloser", fallback: "Hold your device closer to the QR code.")
  }

  /// Hold your device farther away from the QR code.
  public static var avbeamNotificationQrCodeMoveFurther: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeMoveFurther", fallback: "Hold your device farther away from the QR code.")
  }

  /// Point your camera at the QR code.
  public static var avbeamNotificationQrCodeRecognitionStarted: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeRecognitionStarted", fallback: "Point your camera at the QR code.")
  }

  /// QR code recognition stopped.
  public static var avbeamNotificationQrCodeRecognitionStopped: String {
    L10n.tr("Localizable", "avbeam_notification_qrCodeRecognitionStopped", fallback: "QR code recognition stopped.")
  }

  /// Security features ready.
  public static var avbeamNotificationSecurityFeaturesReady: String {
    L10n.tr("Localizable", "avbeam_notification_securityFeaturesReady", fallback: "Security features ready.")
  }

  /// Security check in progress.
  public static var avbeamNotificationSecurityFeaturesStarted: String {
    L10n.tr("Localizable", "avbeam_notification_securityFeaturesStarted", fallback: "Security check in progress.")
  }

  /// Security check completed.
  public static var avbeamNotificationSecurityFeaturesStopped: String {
    L10n.tr("Localizable", "avbeam_notification_securityFeaturesStopped", fallback: "Security check completed.")
  }

  /// Keep the document steady during the security check.
  public static var avbeamNotificationSecurityFeaturesTracking: String {
    L10n.tr("Localizable", "avbeam_notification_securityFeaturesTracking", fallback: "Keep the document steady during the security check.")
  }

  /// Security tracking lost. Please realign the document.
  public static var avbeamNotificationSecurityFeaturesTrackingLost: String {
    L10n.tr("Localizable", "avbeam_notification_securityFeaturesTrackingLost", fallback: "Security tracking lost. Please realign the document.")
  }

  /// Signature accepted.
  public static var avbeamNotificationSignatureAccepted: String {
    L10n.tr("Localizable", "avbeam_notification_signatureAccepted", fallback: "Signature accepted.")
  }

  /// Please sign again.
  public static var avbeamNotificationSignatureCleared: String {
    L10n.tr("Localizable", "avbeam_notification_signatureCleared", fallback: "Please sign again.")
  }

  /// Continue signing within the designated area.
  public static var avbeamNotificationSignatureDrawingStarted: String {
    L10n.tr("Localizable", "avbeam_notification_signatureDrawingStarted", fallback: "Continue signing within the designated area.")
  }

  /// Sign in the designated area.
  public static var avbeamNotificationSignatureStarted: String {
    L10n.tr("Localizable", "avbeam_notification_signatureStarted", fallback: "Sign in the designated area.")
  }

  /// Signature capture completed.
  public static var avbeamNotificationSignatureStopped: String {
    L10n.tr("Localizable", "avbeam_notification_signatureStopped", fallback: "Signature capture completed.")
  }

  /// Camera transmission started.
  public static var avbeamNotificationStreamingStarted: String {
    L10n.tr("Localizable", "avbeam_notification_streamingStarted", fallback: "Camera transmission started.")
  }

  /// Please wait while the visual zone is processed.
  public static var avbeamNotificationWaitingForViz: String {
    L10n.tr("Localizable", "avbeam_notification_waitingForViz", fallback: "Please wait while the visual zone is processed.")
  }

  /// Face ID
  public static var biometricSetupFaceidText: String {
    L10n.tr("Localizable", "biometricSetup_faceid_text", fallback: "Face ID")
  }

  /// Activate biometrics
  public static var biometricSetupNoClass3ToSettingsButton: String {
    L10n.tr("Localizable", "biometricSetup_noClass3_toSettingsButton", fallback: "Activate biometrics")
  }

  /// You can still log in with your pin, if biometrics are not working
  public static var biometricSetupReason: String {
    L10n.tr("Localizable", "biometricSetup_reason", fallback: "You can still log in with your pin, if biometrics are not working")
  }

  /// TouchID
  public static var biometricSetupTouchidText: String {
    L10n.tr("Localizable", "biometricSetup_touchid_text", fallback: "TouchID")
  }

  /// The swiyu Wallet of the Swiss Confederation requires camera access to add your electronic identity (e-ID) and other credentials or to identify yourself.
  /// Only in this way can you take a picture of your ID and your face, and scan QR codes.
  public static var cameraAccessDeniedBody: String {
    L10n.tr("Localizable", "camera_accessDenied_body", fallback: "The swiyu Wallet of the Swiss Confederation requires camera access to add your electronic identity (e-ID) and other credentials or to identify yourself.\nOnly in this way can you take a picture of your ID and your face, and scan QR codes.")
  }

  /// Allow access to camera
  public static var cameraAccessDeniedTitle: String {
    L10n.tr("Localizable", "camera_accessDenied_title", fallback: "Allow access to camera")
  }

  /// The use of the camera is a core function for the swiyu Wallet.
  /// Without camera access, you cannot obtain or use identity documents or credentials.
  public static var cameraAccessNeededBody: String {
    L10n.tr("Localizable", "camera_accessNeeded_body", fallback: "The use of the camera is a core function for the swiyu Wallet.\nWithout camera access, you cannot obtain or use identity documents or credentials.")
  }

  /// swiyu Wallet would like to use the camera
  public static var cameraAccessNeededTitle: String {
    L10n.tr("Localizable", "camera_accessNeeded_title", fallback: "swiyu Wallet would like to use the camera")
  }

  /// Issuance
  public static var credentialIssuanceSectionTitle: String {
    L10n.tr("Localizable", "credential_issuance_sectionTitle", fallback: "Issuance")
  }

  /// Date
  public static var credentialIssuanceDateCellTitle: String {
    L10n.tr("Localizable", "credential_issuanceDate_cellTitle", fallback: "Date")
  }

  /// Issuance date
  public static var credentialIssuanceDateSectionTitle: String {
    L10n.tr("Localizable", "credential_issuanceDate_sectionTitle", fallback: "Issuance date")
  }

  /// Issued on
  public static var credentialIssuedOnCellTitle: String {
    L10n.tr("Localizable", "credential_issuedOn_cellTitle", fallback: "Issued on")
  }

  /// Last update
  public static var credentialLastUpdateSectionTitle: String {
    L10n.tr("Localizable", "credential_lastUpdate_sectionTitle", fallback: "Last update")
  }

  /// Refuse
  public static var credentialOfferRefuseButton: String {
    L10n.tr("Localizable", "credential_offer_refuseButton", fallback: "Refuse")
  }

  /// Report Issuer
  public static var credentialReportIssuerButton: String {
    L10n.tr("Localizable", "credential_reportIssuer_button", fallback: "Report Issuer")
  }

  /// This credential can’t be updated.
  ///
  /// If any information is incorrect or out of date, please contact the issuer.
  public static var credentialUpdateUnavailableBody: String {
    L10n.tr("Localizable", "credential_update_unavailable_body", fallback: "This credential can’t be updated.\n\nIf any information is incorrect or out of date, please contact the issuer.")
  }

  /// Update not possible
  public static var credentialUpdateUnavailableTitle: String {
    L10n.tr("Localizable", "credential_update_unavailable_title", fallback: "Update not possible")
  }

  /// Updated on
  public static var credentialUpdatedOnCellTitle: String {
    L10n.tr("Localizable", "credential_updatedOn_cellTitle", fallback: "Updated on")
  }

  /// Invalid transaction code
  public static var credentialOfferErrorInvalidTransactionCodeBody: String {
    L10n.tr("Localizable", "credentialOffer_error_invalidTransactionCode_body", fallback: "Invalid transaction code")
  }

  /// We are checking whether your device meets the security requirements.
  public static var eidRequestAttestationBody: String {
    L10n.tr("Localizable", "eidRequest_attestation_body", fallback: "We are checking whether your device meets the security requirements.")
  }

  /// Just a moment - Verifying compatibility
  public static var eidRequestAttestationTitle: String {
    L10n.tr("Localizable", "eidRequest_attestation_title", fallback: "Just a moment - Verifying compatibility")
  }

  /// The next step is identity verification. Please have the identity document ready that you used to start your application.
  public static var eidRequestAutoVerificationIntroBody: String {
    L10n.tr("Localizable", "eidRequest_autoVerification_intro_body", fallback: "The next step is identity verification. Please have the identity document ready that you used to start your application.")
  }

  /// Start
  public static var eidRequestAutoVerificationIntroButton: String {
    L10n.tr("Localizable", "eidRequest_autoVerification_intro_button", fallback: "Start")
  }

  /// Please take a few minutes and do not cancel the process, otherwise all the information will be lost.
  public static var eidRequestAutoVerificationIntroTipBody: String {
    L10n.tr("Localizable", "eidRequest_autoVerification_intro_tip_body", fallback: "Please take a few minutes and do not cancel the process, otherwise all the information will be lost.")
  }

  /// Tip
  public static var eidRequestAutoVerificationIntroTipTitle: String {
    L10n.tr("Localizable", "eidRequest_autoVerification_intro_tip_title", fallback: "Tip")
  }

  /// Welcome back
  public static var eidRequestAutoVerificationIntroTitle: String {
    L10n.tr("Localizable", "eidRequest_autoVerification_intro_title", fallback: "Welcome back")
  }

  /// Camera off
  public static var eidRequestCameraOffAlt: String {
    L10n.tr("Localizable", "eidRequest_camera_off_alt", fallback: "Camera off")
  }

  /// Camera running
  public static var eidRequestCameraOnAlt: String {
    L10n.tr("Localizable", "eidRequest_camera_on_alt", fallback: "Camera running")
  }

  /// We attach great importance to the protection of your data and your privacy. To create an e-ID, we require your consent to the data protection declaration.
  public static var eidRequestDataPrivacyBody: String {
    L10n.tr("Localizable", "eidRequest_dataPrivacy_body", fallback: "We attach great importance to the protection of your data and your privacy. To create an e-ID, we require your consent to the data protection declaration.")
  }

  /// Agree and continue
  public static var eidRequestDataPrivacyButton: String {
    L10n.tr("Localizable", "eidRequest_dataPrivacy_button", fallback: "Agree and continue")
  }

  /// Privacy Statement
  public static var eidRequestDataPrivacyLinkText: String {
    L10n.tr("Localizable", "eidRequest_dataPrivacy_linkText", fallback: "Privacy Statement")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement
  public static var eidRequestDataPrivacyLinkValue: String {
    L10n.tr("Localizable", "eidRequest_dataPrivacy_linkValue", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement")
  }

  /// Privacy Statement
  public static var eidRequestDataPrivacyTitle: String {
    L10n.tr("Localizable", "eidRequest_dataPrivacy_title", fallback: "Privacy Statement")
  }

  /// Continue
  public static var eidRequestDocScanButton: String {
    L10n.tr("Localizable", "eidRequest_docScan_button", fallback: "Continue")
  }

  /// Avoid direct light and reflections
  public static var eidRequestDocScanDirectLightBody: String {
    L10n.tr("Localizable", "eidRequest_docScan_directLight_body", fallback: "Avoid direct light and reflections")
  }

  /// Place the identity document on a flat surface
  public static var eidRequestDocScanFlatSurfaceBody: String {
    L10n.tr("Localizable", "eidRequest_docScan_flatSurface_body", fallback: "Place the identity document on a flat surface")
  }

  /// Scan your passport
  public static var eidRequestDocScanPassportScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_docScan_passport_screenTitle", fallback: "Scan your passport")
  }

  /// Avoid direct light or reflections
  public static var eidRequestDocScanReflectionsBody: String {
    L10n.tr("Localizable", "eidRequest_docScan_reflections_body", fallback: "Avoid direct light or reflections")
  }

  /// Press the red button
  public static var eidRequestDocScanStartButtonBody: String {
    L10n.tr("Localizable", "eidRequest_docScan_startButton_body", fallback: "Press the red button")
  }

  /// Keep the device steady
  public static var eidRequestDocScanSteadyDeviceBody: String {
    L10n.tr("Localizable", "eidRequest_docScan_steadyDevice_body", fallback: "Keep the device steady")
  }

  /// Now scan your identity document
  public static var eidRequestDocScanTitle: String {
    L10n.tr("Localizable", "eidRequest_docScan_title", fallback: "Now scan your identity document")
  }

  /// Scan again
  public static var eidRequestDocScanResultRetryButton: String {
    L10n.tr("Localizable", "eidRequest_docScanResult_retry_button", fallback: "Scan again")
  }

  /// Your scan
  public static var eidRequestDocScanResultScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_docScanResult_screenTitle", fallback: "Your scan")
  }

  /// Your scan
  public static var eidRequestDocScanResultYourScanCellTitle: String {
    L10n.tr("Localizable", "eidRequest_docScanResult_yourScan_cellTitle", fallback: "Your scan")
  }

  /// You will scan it in the next steps.
  public static var eidRequestDocumentSelectionBody: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_body", fallback: "You will scan it in the next steps.")
  }

  /// EU/EFTA residence permit
  public static var eidRequestDocumentSelectionEuEftaCellTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_euEfta_cellTitle", fallback: "EU/EFTA residence permit")
  }

  /// Can only be used online if it has a chip. The next step shows you how to check.
  public static var eidRequestDocumentSelectionIdCardCellBody: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_idCard_cellBody", fallback: "Can only be used online if it has a chip. The next step shows you how to check.")
  }

  /// Swiss identity card
  public static var eidRequestDocumentSelectionIdCardCellTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_idCard_cellTitle", fallback: "Swiss identity card")
  }

  /// Legitimation cards
  public static var eidRequestDocumentSelectionLegitimationCardCellTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_legitimationCard_cellTitle", fallback: "Legitimation cards")
  }

  /// Non-EU/EFTA residence permit
  public static var eidRequestDocumentSelectionNonEuEftaCellTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_nonEuEfta_cellTitle", fallback: "Non-EU/EFTA residence permit")
  }

  /// Also possible
  public static var eidRequestDocumentSelectionOtherSectionTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_other_sectionTitle", fallback: "Also possible")
  }

  /// Has the chip needed to order your e-ID online.
  public static var eidRequestDocumentSelectionPassportCellBody: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_passport_cellBody", fallback: "Has the chip needed to order your e-ID online.")
  }

  /// Swiss passport
  public static var eidRequestDocumentSelectionPassportCellTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_passport_cellTitle", fallback: "Swiss passport")
  }

  /// Residence permits
  public static var eidRequestDocumentSelectionPermitSectionTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_permit_sectionTitle", fallback: "Residence permits")
  }

  /// Recommended
  public static var eidRequestDocumentSelectionRecommendedBody: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_recommended_body", fallback: "Recommended")
  }

  /// Choose your ID
  public static var eidRequestDocumentSelectionResidentScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_resident_screenTitle", fallback: "Choose your ID")
  }

  /// Choose your ID
  public static var eidRequestDocumentSelectionSwitzerlandScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_switzerland_screenTitle", fallback: "Choose your ID")
  }

  /// Which document do you want to use?
  public static var eidRequestDocumentSelectionTitle: String {
    L10n.tr("Localizable", "eidRequest_documentSelection_title", fallback: "Which document do you want to use?")
  }

  /// Are you of legal age and can only someone else make legally binding decisions for you?
  public static var eidRequestGuardianshipBody: String {
    L10n.tr("Localizable", "eidRequest_guardianship_body", fallback: "Are you of legal age and can only someone else make legally binding decisions for you?")
  }

  /// No
  public static var eidRequestGuardianshipNoButton: String {
    L10n.tr("Localizable", "eidRequest_guardianship_no_button", fallback: "No")
  }

  /// Are you subject to full legal guardianship?
  public static var eidRequestGuardianshipTitle: String {
    L10n.tr("Localizable", "eidRequest_guardianship_title", fallback: "Are you subject to full legal guardianship?")
  }

  /// Yes
  public static var eidRequestGuardianshipYesButton: String {
    L10n.tr("Localizable", "eidRequest_guardianship_yes_button", fallback: "Yes")
  }

  /// In the next steps, you will photograph and scan your identity document. Afterwards, you will record a short video of your face so we can identify you.
  public static var eidRequestIntroBody: String {
    L10n.tr("Localizable", "eidRequest_intro_body", fallback: "In the next steps, you will photograph and scan your identity document. Afterwards, you will record a short video of your face so we can identify you.")
  }

  /// Later
  public static var eidRequestIntroLaterButton: String {
    L10n.tr("Localizable", "eidRequest_intro_later_button", fallback: "Later")
  }

  /// Exceptions
  /// Protecting your identity is our top priority. In rare cases, we may need to carry out an additional check to verify your identity. This can take several days more.
  ///
  public static var eidRequestIntroNote: String {
    L10n.tr("Localizable", "eidRequest_intro_note", fallback: "Exceptions\nProtecting your identity is our top priority. In rare cases, we may need to carry out an additional check to verify your identity. This can take several days more.\n")
  }

  /// Order now
  public static var eidRequestIntroStartButton: String {
    L10n.tr("Localizable", "eidRequest_intro_start_button", fallback: "Order now")
  }

  /// How to order your e-ID
  public static var eidRequestIntroTitle: String {
    L10n.tr("Localizable", "eidRequest_intro_title", fallback: "How to order your e-ID")
  }

  /// Look for this symbol on the front of your card, as shown below.
  public static var eidRequestNfcInfoBody: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_body", fallback: "Look for this symbol on the front of your card, as shown below.")
  }

  /// Example ID card showing the NFC chip symbol on the front
  public static var eidRequestNfcInfoImageAlt: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_image_alt", fallback: "Example ID card showing the NFC chip symbol on the front")
  }

  /// No
  public static var eidRequestNfcInfoNoButton: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_no_button", fallback: "No")
  }

  /// Not sure if your document has a chip? Tap 'Yes', we will check it for you when you scan your document.
  public static var eidRequestNfcInfoNote: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_note", fallback: "Not sure if your document has a chip? Tap 'Yes', we will check it for you when you scan your document.")
  }

  /// Chip symbol
  public static var eidRequestNfcInfoScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_screenTitle", fallback: "Chip symbol")
  }

  /// Does your ID card have the symbol for data chip?
  public static var eidRequestNfcInfoTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_title", fallback: "Does your ID card have the symbol for data chip?")
  }

  /// Yes
  public static var eidRequestNfcInfoYesButton: String {
    L10n.tr("Localizable", "eidRequest_nfcInfo_yes_button", fallback: "Yes")
  }

  /// Adjust the position and try again
  public static var eidRequestNfcScanAdjustPositionBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_adjustPosition_body", fallback: "Adjust the position and try again")
  }

  /// The document could not be read. Hold your document steady against the phone and try again.
  public static var eidRequestNfcScanFailedBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_failed_body", fallback: "The document could not be read. Hold your document steady against the phone and try again.")
  }

  /// Document scan not completed
  public static var eidRequestNfcScanFailedTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_failed_title", fallback: "Document scan not completed")
  }

  /// Keep still until the process finishes
  public static var eidRequestNfcScanKeepStillBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_keepStill_body", fallback: "Keep still until the process finishes")
  }

  /// Move slowly until a signal is detected
  public static var eidRequestNfcScanMoveSlowlyBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_moveSlowly_body", fallback: "Move slowly until a signal is detected")
  }

  /// Hold passport against the back of your device
  public static var eidRequestNfcScanPassportHoldBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_passport_hold_body", fallback: "Hold passport against the back of your device")
  }

  /// How your phone reads the passport
  public static var eidRequestNfcScanPassportTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_passport_title", fallback: "How your phone reads the passport")
  }

  /// Remove your phone case
  public static var eidRequestNfcScanRemoveCaseBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_removeCase_body", fallback: "Remove your phone case")
  }

  /// Hold residence permit against the back of your device
  public static var eidRequestNfcScanResidentPermitHoldBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_residentPermit_hold_body", fallback: "Hold residence permit against the back of your device")
  }

  /// How your phone reads the residence permit
  public static var eidRequestNfcScanResidentPermitTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_residentPermit_title", fallback: "How your phone reads the residence permit")
  }

  /// Hold Swiss identity card against the back of your device
  public static var eidRequestNfcScanSwissIdHoldBody: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_swissId_hold_body", fallback: "Hold Swiss identity card against the back of your device")
  }

  /// How your phone reads the Swiss identity card
  public static var eidRequestNfcScanSwissIdTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_swissId_title", fallback: "How your phone reads the Swiss identity card")
  }

  /// If it doesn’t work:
  public static var eidRequestNfcScanTroubleshootingTitle: String {
    L10n.tr("Localizable", "eidRequest_nfcScan_troubleshooting_title", fallback: "If it doesn’t work:")
  }

  /// To order your e-ID online, you need an identity document with a chip. Your residence permit does not have one, but you can order your e-ID in person at an office.
  public static var eidRequestNoChipDocumentResidentPermitBody: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_residentPermit_body", fallback: "To order your e-ID online, you need an identity document with a chip. Your residence permit does not have one, but you can order your e-ID in person at an office.")
  }

  /// Order on-site
  public static var eidRequestNoChipDocumentResidentPermitOnSiteButton: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_residentPermit_onSite_button", fallback: "Order on-site")
  }

  /// To order your e-ID online, you need an identity document with a chip. Your Swiss identity card doesn’t have one, but you can use your Swiss passport or order your e-ID in person at an office.
  public static var eidRequestNoChipDocumentSwissIdBody: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_swissId_body", fallback: "To order your e-ID online, you need an identity document with a chip. Your Swiss identity card doesn’t have one, but you can use your Swiss passport or order your e-ID in person at an office.")
  }

  /// Order on-site
  public static var eidRequestNoChipDocumentSwissIdOnSiteButton: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_swissId_onSite_button", fallback: "Order on-site")
  }

  /// Use Swiss passport
  public static var eidRequestNoChipDocumentSwissIdUsePassportButton: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_swissId_usePassport_button", fallback: "Use Swiss passport")
  }

  /// This document has no chip
  public static var eidRequestNoChipDocumentTitle: String {
    L10n.tr("Localizable", "eidRequest_noChipDocument_title", fallback: "This document has no chip")
  }

  /// Your e-ID has been added to your wallet.
  public static var eidRequestNotificationClosedBody: String {
    L10n.tr("Localizable", "eidRequest_notification_closed_body", fallback: "Your e-ID has been added to your wallet.")
  }

  /// Choose a date and time that suits you.
  public static var eidRequestOnSiteBookAppointmentCellBody: String {
    L10n.tr("Localizable", "eidRequest_onSite_bookAppointment_cellBody", fallback: "Choose a date and time that suits you.")
  }

  /// Book an appointment
  public static var eidRequestOnSiteBookAppointmentCellTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_bookAppointment_cellTitle", fallback: "Book an appointment")
  }

  /// Order on-site
  public static var eidRequestOnSiteButton: String {
    L10n.tr("Localizable", "eidRequest_onSite_button", fallback: "Order on-site")
  }

  /// Enter your details in the request form.
  public static var eidRequestOnSiteFillFormCellBody: String {
    L10n.tr("Localizable", "eidRequest_onSite_fillForm_cellBody", fallback: "Enter your details in the request form.")
  }

  /// Fill in the form
  public static var eidRequestOnSiteFillFormCellTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_fillForm_cellTitle", fallback: "Fill in the form")
  }

  /// Book an appointment online and visit the office in person. The office checks your identity there.
  public static var eidRequestOnSiteInfoCardCellBody: String {
    L10n.tr("Localizable", "eidRequest_onSite_infoCard_cellBody", fallback: "Book an appointment online and visit the office in person. The office checks your identity there.")
  }

  /// Order your e-ID at an office
  public static var eidRequestOnSiteInfoCardCellTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_infoCard_cellTitle", fallback: "Order your e-ID at an office")
  }

  /// Receive e-ID in swiyu wallet
  public static var eidRequestOnSiteReceiveEidCellTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_receiveEid_cellTitle", fallback: "Receive e-ID in swiyu wallet")
  }

  /// Open request form
  public static var eidRequestOnSiteRequestButton: String {
    L10n.tr("Localizable", "eidRequest_onSite_request_button", fallback: "Open request form")
  }

  /// https://swiyu.admin.ch/en
  public static var eidRequestOnSiteRequestLinkValue: String {
    L10n.tr("Localizable", "eidRequest_onSite_request_linkValue", fallback: "https://swiyu.admin.ch/en")
  }

  /// Order on-site
  public static var eidRequestOnSiteScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_screenTitle", fallback: "Order on-site")
  }

  /// How it works
  public static var eidRequestOnSiteSectionTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_sectionTitle", fallback: "How it works")
  }

  /// Not now
  public static var eidRequestOnSiteSkipButton: String {
    L10n.tr("Localizable", "eidRequest_onSite_skip_button", fallback: "Not now")
  }

  /// Your identity is checked and your e-ID is issued.
  public static var eidRequestOnSiteVisitOfficeCellBody: String {
    L10n.tr("Localizable", "eidRequest_onSite_visitOffice_cellBody", fallback: "Your identity is checked and your e-ID is issued.")
  }

  /// Visit the office
  public static var eidRequestOnSiteVisitOfficeCellTitle: String {
    L10n.tr("Localizable", "eidRequest_onSite_visitOffice_cellTitle", fallback: "Visit the office")
  }

  /// To order your e-ID online, you need an identity document with a chip. Your Swiss identity card doesn’t have one, but you can use your Swiss passport or order your e-ID in person at an office.
  public static var eidRequestPassportAlternativeBody: String {
    L10n.tr("Localizable", "eidRequest_passportAlternative_body", fallback: "To order your e-ID online, you need an identity document with a chip. Your Swiss identity card doesn’t have one, but you can use your Swiss passport or order your e-ID in person at an office.")
  }

  /// Use your Swiss passport instead
  public static var eidRequestPassportAlternativeTitle: String {
    L10n.tr("Localizable", "eidRequest_passportAlternative_title", fallback: "Use your Swiss passport instead")
  }

  /// Enable push notifications in your mobile phone settings so that we can notify you as soon as your request is ready
  public static var eidRequestPushNotificationPermissionBody: String {
    L10n.tr("Localizable", "eidRequest_pushNotification_permission_body", fallback: "Enable push notifications in your mobile phone settings so that we can notify you as soon as your request is ready")
  }

  /// Skip
  public static var eidRequestPushNotificationPermissionSkipButton: String {
    L10n.tr("Localizable", "eidRequest_pushNotification_permission_skip_button", fallback: "Skip")
  }

  /// Do not miss when your request is ready
  public static var eidRequestPushNotificationPermissionTitle: String {
    L10n.tr("Localizable", "eidRequest_pushNotification_permission_title", fallback: "Do not miss when your request is ready")
  }

  /// We have received your request. Unfortunately, your order can't be processed immediately due to high demand.
  ///
  /// As soon as it is your turn, you will receive a message via the app.
  public static var eidRequestQueuingBody: String {
    L10n.tr("Localizable", "eidRequest_queuing_body", fallback: "We have received your request. Unfortunately, your order can't be processed immediately due to high demand. \n\nAs soon as it is your turn, you will receive a message via the app.")
  }

  /// In Queue for Processing
  public static var eidRequestQueuingTitle: String {
    L10n.tr("Localizable", "eidRequest_queuing_title", fallback: "In Queue for Processing")
  }

  /// Choose one of the following. Your answer decides which documents you can use.
  public static var eidRequestResidenceStatusSelectionBody: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_body", fallback: "Choose one of the following. Your answer decides which documents you can use.")
  }

  /// EU/EFTA or non-EU/EFTA
  public static var eidRequestResidenceStatusSelectionResidentCellBody: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_resident_cellBody", fallback: "EU/EFTA or non-EU/EFTA")
  }

  /// I have a residence permit
  public static var eidRequestResidenceStatusSelectionResidentCellTitle: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_resident_cellTitle", fallback: "I have a residence permit")
  }

  /// Choose your ID
  public static var eidRequestResidenceStatusSelectionScreenTitle: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_screenTitle", fallback: "Choose your ID")
  }

  /// Swiss passport or identity card
  public static var eidRequestResidenceStatusSelectionSwitzerlandCellBody: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_switzerland_cellBody", fallback: "Swiss passport or identity card")
  }

  /// I am a Swiss citizen
  public static var eidRequestResidenceStatusSelectionSwitzerlandCellTitle: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_switzerland_cellTitle", fallback: "I am a Swiss citizen")
  }

  /// Which applies to you?
  public static var eidRequestResidenceStatusSelectionTitle: String {
    L10n.tr("Localizable", "eidRequest_residenceStatusSelection_title", fallback: "Which applies to you?")
  }

  /// To order your e-ID online, you need an identity document with a chip. Your identity document does not have one, but you can order your e-ID in person at an office.
  public static var eidRequestResidentOnSiteIntroBody: String {
    L10n.tr("Localizable", "eidRequest_resident_onSite_intro_body", fallback: "To order your e-ID online, you need an identity document with a chip. Your identity document does not have one, but you can order your e-ID in person at an office.")
  }

  /// Get your e-ID in person
  public static var eidRequestResidentOnSiteIntroTitle: String {
    L10n.tr("Localizable", "eidRequest_resident_onSite_intro_title", fallback: "Get your e-ID in person")
  }

  /// Use Swiss passport
  public static var eidRequestUsePassportButton: String {
    L10n.tr("Localizable", "eidRequest_usePassport_button", fallback: "Use Swiss passport")
  }

  /// Also on other devices
  public static var eidRequestWalletPairingAddMultipleDevicesButton: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_addMultipleDevices_button", fallback: "Also on other devices")
  }

  /// Only on this device
  public static var eidRequestWalletPairingAddThisDeviceOnlyButton: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_addThisDeviceOnly_button", fallback: "Only on this device")
  }

  /// Get all devices you want to add ready now.
  public static var eidRequestWalletPairingBody: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_body", fallback: "Get all devices you want to add ready now.")
  }

  /// Device 1
  public static var eidRequestWalletPairingCurrentDeviceCellTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_currentDevice_cellTitle", fallback: "Device 1")
  }

  /// Fetching device, please wait.
  public static var eidRequestWalletPairingFetchingDeviceAlt: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_fetchingDevice_alt", fallback: "Fetching device, please wait.")
  }

  /// Set up your e-ID on this device or additional devices. This setting cannot be changed later.
  public static var eidRequestWalletPairingMultipleDevicesBody: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_body", fallback: "Set up your e-ID on this device or additional devices. This setting cannot be changed later.")
  }

  /// Continue with verification
  public static var eidRequestWalletPairingMultipleDevicesButton: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_button", fallback: "Continue with verification")
  }

  /// Device is being prepared…
  public static var eidRequestWalletPairingMultipleDevicesCurrentDeviceBody: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_currentDevice_body", fallback: "Device is being prepared…")
  }

  /// Add this device
  public static var eidRequestWalletPairingMultipleDevicesCurrentDeviceButton: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_currentDevice_button", fallback: "Add this device")
  }

  /// This device
  public static var eidRequestWalletPairingMultipleDevicesCurrentDeviceSectionTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_currentDevice_sectionTitle", fallback: "This device")
  }

  /// Add another device
  public static var eidRequestWalletPairingMultipleDevicesOtherDevicesButton: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_otherDevices_button", fallback: "Add another device")
  }

  /// You have reached the maximum number of devices that can be added.
  public static var eidRequestWalletPairingMultipleDevicesOtherDevicesLimitReachedNote: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_otherDevices_limitReached_note", fallback: "You have reached the maximum number of devices that can be added.")
  }

  /// Additonal devices
  public static var eidRequestWalletPairingMultipleDevicesOtherDevicesSectionTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_otherDevices_sectionTitle", fallback: "Additonal devices")
  }

  /// Where would you like to store your e-ID?
  public static var eidRequestWalletPairingMultipleDevicesTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_title", fallback: "Where would you like to store your e-ID?")
  }

  /// Note
  /// For security reasons, you can only set this now. Afterwards, it will no longer be possible to store your e-ID on additional devices.
  public static var eidRequestWalletPairingNote: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_note", fallback: "Note\nFor security reasons, you can only set this now. Afterwards, it will no longer be possible to store your e-ID on additional devices.")
  }

  /// Please open the swiyu Wallet on the other device, scan the QR code, and wait here until this screen updates.
  public static var eidRequestWalletPairingOverviewBody: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_overview_body", fallback: "Please open the swiyu Wallet on the other device, scan the QR code, and wait here until this screen updates.")
  }

  /// Devices are being loaded…
  public static var eidRequestWalletPairingOverviewLoadingBody: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_overview_loading_body", fallback: "Devices are being loaded…")
  }

  /// QR Code, Scan this with the device you want to pair
  public static var eidRequestWalletPairingOverviewQrCodeAlt: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_overview_qrCode_alt", fallback: "QR Code, Scan this with the device you want to pair")
  }

  /// Please scan the QR code
  public static var eidRequestWalletPairingOverviewTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_overview_title", fallback: "Please scan the QR code")
  }

  /// Would you like to use your e-ID on multiple devices?
  public static var eidRequestWalletPairingTitle: String {
    L10n.tr("Localizable", "eidRequest_walletPairing_title", fallback: "Would you like to use your e-ID on multiple devices?")
  }

  /// No data found…
  public static var emptyStateEmptyTitle: String {
    L10n.tr("Localizable", "emptyState_emptyTitle", fallback: "No data found…")
  }

  /// Oops, something went wrong…
  public static var emptyStateErrorTitle: String {
    L10n.tr("Localizable", "emptyState_errorTitle", fallback: "Oops, something went wrong…")
  }

  /// Your internet connection seems off, take a moment to check what's wrong and retry
  public static var emptyStateOfflineMessage: String {
    L10n.tr("Localizable", "emptyState_offlineMessage", fallback: "Your internet connection seems off, take a moment to check what's wrong and retry")
  }

  /// Missing internet connection
  public static var emptyStateOfflineTitle: String {
    L10n.tr("Localizable", "emptyState_offlineTitle", fallback: "Missing internet connection")
  }

  /// The following link will take you to an external website where you can create beta IDs.
  ///
  /// You can then import them and use them to test the swiyu Wallet.
  public static var getBetaIdBody: String {
    L10n.tr("Localizable", "getBetaId_body", fallback: "The following link will take you to an external website where you can create beta IDs.\n\nYou can then import them and use them to test the swiyu Wallet.")
  }

  /// Create Beta-ID
  public static var getBetaIdButton: String {
    L10n.tr("Localizable", "getBetaId_button", fallback: "Create Beta-ID")
  }

  /// Create Beta-ID
  public static var getBetaIdTitle: String {
    L10n.tr("Localizable", "getBetaId_title", fallback: "Create Beta-ID")
  }

  /// Back
  public static var globalBack: String {
    L10n.tr("Localizable", "global_back", fallback: "Back")
  }

  /// Cancel
  public static var globalCancel: String {
    L10n.tr("Localizable", "global_cancel", fallback: "Cancel")
  }

  /// Continue
  public static var globalContinueBody: String {
    L10n.tr("Localizable", "global_continue_body", fallback: "Continue")
  }

  /// Password
  public static var globalPasswordBody: String {
    L10n.tr("Localizable", "global_password_body", fallback: "Password")
  }

  /// Go to settings
  public static var globalSettingsButton: String {
    L10n.tr("Localizable", "global_settings_button", fallback: "Go to settings")
  }

  /// Please wait while we verify the details.
  public static var invitationProcessingBody: String {
    L10n.tr("Localizable", "invitation_processing_body", fallback: "Please wait while we verify the details.")
  }

  /// Checking the request…
  public static var invitationProcessingTitle: String {
    L10n.tr("Localizable", "invitation_processing_title", fallback: "Checking the request…")
  }

  /// Help & Contact
  public static var menuHelpBody: String {
    L10n.tr("Localizable", "menu_help_body", fallback: "Help & Contact")
  }

  /// Create Beta-ID
  public static var menuOrderBetaIdBody: String {
    L10n.tr("Localizable", "menu_orderBetaId_body", fallback: "Create Beta-ID")
  }

  /// Order e-ID
  public static var menuOrderEidBody: String {
    L10n.tr("Localizable", "menu_orderEid_body", fallback: "Order e-ID")
  }

  /// Settings
  public static var menuSettingsBody: String {
    L10n.tr("Localizable", "menu_settings_body", fallback: "Settings")
  }

  /// Your text is within the allowed length.
  public static var nonComplianceReportFormDescriptionBelowMaximumNote: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_description_belowMaximum_note", fallback: "Your text is within the allowed length.")
  }

  /// Maximum number of characters reached.
  public static var nonComplianceReportFormDescriptionMaximumReachedNote: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_description_maximumReached_note", fallback: "Maximum number of characters reached.")
  }

  /// Minimum number of characters reached.
  public static var nonComplianceReportFormDescriptionMinimumReachedNote: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_description_minimumReached_note", fallback: "Minimum number of characters reached.")
  }

  /// Provide a URL, location, product name, or other reference related to the reported issue.
  public static var nonComplianceReportFormReferenceCellBody: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_reference_cellBody", fallback: "Provide a URL, location, product name, or other reference related to the reported issue.")
  }

  /// Reference (optional)
  public static var nonComplianceReportFormReferenceCellTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_reference_cellTitle", fallback: "Reference (optional)")
  }

  /// Send report
  public static var nonComplianceReportFormSendButton: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_send_button", fallback: "Send report")
  }

  /// The associated credential and its metadata will be attached automatically to help investigate your report. This information may contain personal or sensitive data. Visit our Privacy Statement for more information.
  public static var nonComplianceReportFormSensitiveDataWarningBody: String {
    L10n.tr("Localizable", "nonCompliance_reportForm_sensitiveDataWarning_body", fallback: "The associated credential and its metadata will be attached automatically to help investigate your report. This information may contain personal or sensitive data. Visit our Privacy Statement for more information.")
  }

  /// Help us investigate a potential compliance issue. We will only transmit the information needed to process your report, including technical data from your wallet.
  public static var nonComplianceReportIntroBody: String {
    L10n.tr("Localizable", "nonCompliance_reportIntro_body", fallback: "Help us investigate a potential compliance issue. We will only transmit the information needed to process your report, including technical data from your wallet.")
  }

  /// Privacy Statement
  public static var nonComplianceReportIntroPrivacyStatementLinkText: String {
    L10n.tr("Localizable", "nonCompliance_reportIntro_privacyStatement_linkText", fallback: "Privacy Statement")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement
  public static var nonComplianceReportIntroPrivacyStatementLinkValue: String {
    L10n.tr("Localizable", "nonCompliance_reportIntro_privacyStatement_linkValue", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement")
  }

  /// Report a compliance concern
  public static var nonComplianceReportIntroTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportIntro_title", fallback: "Report a compliance concern")
  }

  /// Report successfully transmitted
  public static var nonComplianceReportSentNotification: String {
    L10n.tr("Localizable", "nonCompliance_reportSent_notification", fallback: "Report successfully transmitted")
  }

  /// The issuer issued credentials they should not have issued.
  public static var nonComplianceReportTypeDubiousCredentialIssuanceBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_dubiousCredentialIssuance_body", fallback: "The issuer issued credentials they should not have issued.")
  }

  /// Improper credential issuance
  public static var nonComplianceReportTypeDubiousCredentialIssuanceTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_dubiousCredentialIssuance_title", fallback: "Improper credential issuance")
  }

  /// False identity
  public static var nonComplianceReportTypeFalseIdentityTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_falseIdentity_title", fallback: "False identity")
  }

  /// The issuer is not who they claim to be.
  public static var nonComplianceReportTypeFalseIdentityIssuerBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_falseIdentityIssuer_body", fallback: "The issuer is not who they claim to be.")
  }

  /// The verifier is not who they claim to be.
  public static var nonComplianceReportTypeFalseIdentityVerifierBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_falseIdentityVerifier_body", fallback: "The verifier is not who they claim to be.")
  }

  /// The credential contains illegal content or is intended for an illegal purpose.
  public static var nonComplianceReportTypeIllegalContentOrPurposeBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_illegalContentOrPurpose_body", fallback: "The credential contains illegal content or is intended for an illegal purpose.")
  }

  /// Illegal or harmful content
  public static var nonComplianceReportTypeIllegalContentOrPurposeTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_illegalContentOrPurpose_title", fallback: "Illegal or harmful content")
  }

  /// I would like to report another case.
  public static var nonComplianceReportTypeOtherBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_other_body", fallback: "I would like to report another case.")
  }

  /// Other
  public static var nonComplianceReportTypeOtherTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_other_title", fallback: "Other")
  }

  /// The credential contains sensitive information that is not marked as sensitive.
  public static var nonComplianceReportTypeSensitiveDataNotDeclaredBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_sensitiveDataNotDeclared_body", fallback: "The credential contains sensitive information that is not marked as sensitive.")
  }

  /// Sensitive data not marked
  public static var nonComplianceReportTypeSensitiveDataNotDeclaredTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_sensitiveDataNotDeclared_title", fallback: "Sensitive data not marked")
  }

  /// The verifier is not registered in the trust register.
  public static var nonComplianceReportTypeVerificationNotRegisteredBody: String {
    L10n.tr("Localizable", "nonCompliance_reportType_verificationNotRegistered_body", fallback: "The verifier is not registered in the trust register.")
  }

  /// Verification not registered
  public static var nonComplianceReportTypeVerificationNotRegisteredTitle: String {
    L10n.tr("Localizable", "nonCompliance_reportType_verificationNotRegistered_title", fallback: "Verification not registered")
  }

  /// • Include uppercase and lowercase letters, numbers, and special characters
  public static var passwordRecommendationsCharactersBody: String {
    L10n.tr("Localizable", "password_recommendations_characters_body", fallback: "• Include uppercase and lowercase letters, numbers, and special characters")
  }

  /// • Make it long
  public static var passwordRecommendationsLengthBody: String {
    L10n.tr("Localizable", "password_recommendations_length_body", fallback: "• Make it long")
  }

  /// • Use a password manager
  public static var passwordRecommendationsPasswordManagerBody: String {
    L10n.tr("Localizable", "password_recommendations_passwordManager_body", fallback: "• Use a password manager")
  }

  /// Password recommendations
  public static var passwordRecommendationsTitle: String {
    L10n.tr("Localizable", "password_recommendations_title", fallback: "Password recommendations")
  }

  /// Make sure you remember your password. It cannot be reset. If you forget it, you’ll permanently lose access to all your credentials.
  public static var passwordWarningBody: String {
    L10n.tr("Localizable", "password_warning_body", fallback: "Make sure you remember your password. It cannot be reset. If you forget it, you’ll permanently lose access to all your credentials.")
  }

  /// Empty
  public static var passwordMeterStrengthEmpty: String {
    L10n.tr("Localizable", "passwordMeter_strength_empty", fallback: "Empty")
  }

  /// Moderate
  public static var passwordMeterStrengthModerate: String {
    L10n.tr("Localizable", "passwordMeter_strength_moderate", fallback: "Moderate")
  }

  /// Strong
  public static var passwordMeterStrengthStrong: String {
    L10n.tr("Localizable", "passwordMeter_strength_strong", fallback: "Strong")
  }

  /// Weak
  public static var passwordMeterStrengthWeak: String {
    L10n.tr("Localizable", "passwordMeter_strength_weak", fallback: "Weak")
  }

  /// Report this request
  public static var presentResultDeclinedReportButton: String {
    L10n.tr("Localizable", "present_result_declined_report_button", fallback: "Report this request")
  }

  /// Decline and report
  public static var receiveDeclineOfferDeclineAndReportButton: String {
    L10n.tr("Localizable", "receive_declineOffer_declineAndReport_button", fallback: "Decline and report")
  }

  /// The code is incorrect. Please try again.
  public static var receiveTransactionCodeErrorNote: String {
    L10n.tr("Localizable", "receive_transactionCode_error_note", fallback: "The code is incorrect. Please try again.")
  }

  /// Enter the code you received from the issuer to add this credential.
  public static var receiveTransactionCodeNote: String {
    L10n.tr("Localizable", "receive_transactionCode_note", fallback: "Enter the code you received from the issuer to add this credential.")
  }

  /// Code
  public static var receiveTransactionCodePlaceholder: String {
    L10n.tr("Localizable", "receive_transactionCode_placeholder", fallback: "Code")
  }

  /// Enter code
  public static var receiveTransactionCodeTitle: String {
    L10n.tr("Localizable", "receive_transactionCode_title", fallback: "Enter code")
  }

  /// Give feedback
  public static var settingsGeneralFeedbackLinkText: String {
    L10n.tr("Localizable", "settings_general_feedback_linkText", fallback: "Give feedback")
  }

  /// https://findmind.ch/c/feedback_public_beta_en
  public static var settingsGeneralFeedbackLinkValue: String {
    L10n.tr("Localizable", "settings_general_feedback_linkValue", fallback: "https://findmind.ch/c/feedback_public_beta_en")
  }

  /// Language
  public static var settingsGeneralLanguageBody: String {
    L10n.tr("Localizable", "settings_general_language_body", fallback: "Language")
  }

  /// Wallet
  public static var settingsGeneralSectionTitle: String {
    L10n.tr("Localizable", "settings_general_sectionTitle", fallback: "Wallet")
  }

  /// Please enter your password:
  public static var settingsGeneralSecurityPrivacyBiometricsCurrentPasswordNote: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_biometrics_currentPassword_note", fallback: "Please enter your password:")
  }

  /// Security & data protection
  public static var settingsGeneralSecurityPrivacyBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_body", fallback: "Security & data protection")
  }

  /// Current password
  public static var settingsGeneralSecurityPrivacyChangePasswordCurrentPasswordNote: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_currentPassword_note", fallback: "Current password")
  }

  /// Current password
  public static var settingsGeneralSecurityPrivacyChangePasswordCurrentPasswordPlaceholder: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_currentPassword_placeholder", fallback: "Current password")
  }

  /// Enter the new password again
  public static var settingsGeneralSecurityPrivacyChangePasswordNewPasswordConfirmationNote: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_newPassword_confirmation_note", fallback: "Enter the new password again")
  }

  /// Confirm new password
  public static var settingsGeneralSecurityPrivacyChangePasswordNewPasswordConfirmationPlaceholder: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_newPassword_confirmation_placeholder", fallback: "Confirm new password")
  }

  /// Enter new password
  public static var settingsGeneralSecurityPrivacyChangePasswordNewPasswordPlaceholder: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_newPassword_placeholder", fallback: "Enter new password")
  }

  /// New password
  public static var settingsGeneralSecurityPrivacyChangePasswordNewPasswordScreenTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_newPassword_screenTitle", fallback: "New password")
  }

  /// Confirm new password
  public static var settingsGeneralSecurityPrivacyChangePasswordNewPasswordTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_newPassword_title", fallback: "Confirm new password")
  }

  /// Change password
  public static var settingsGeneralSecurityPrivacyChangePasswordScreenTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_screenTitle", fallback: "Change password")
  }

  /// Password successfully changed
  public static var settingsGeneralSecurityPrivacyChangePasswordSuccessfulBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_changePassword_successful_body", fallback: "Password successfully changed")
  }

  /// Activity history
  public static var settingsGeneralSecurityPrivacyDataProtectionActivityHistoryBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_activityHistory_body", fallback: "Activity history")
  }

  /// History Settings
  public static var settingsGeneralSecurityPrivacyDataProtectionActivityHistoryScreenTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_activityHistory_screenTitle", fallback: "History Settings")
  }

  /// Diagnostic data
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticData_body", fallback: "Diagnostic data")
  }

  /// Diagnostic data
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataScreenTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticData_screenTitle", fallback: "Diagnostic data")
  }

  /// App crashes
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoAppCrashBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticDataInfo_appCrash_body", fallback: "App crashes")
  }

  /// When sharing diagnostic data, swiyu occasionally sends anonymous, non-personal information. This helps us continuously improve the app and fix errors more quickly. It is not possible to draw any conclusions about your identity.
  ///
  /// The anonymised information includes:
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticDataInfo_body", fallback: "When sharing diagnostic data, swiyu occasionally sends anonymous, non-personal information. This helps us continuously improve the app and fix errors more quickly. It is not possible to draw any conclusions about your identity.\n\nThe anonymised information includes:")
  }

  /// Communication error
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoCommunicationErrorBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticDataInfo_communicationError_body", fallback: "Communication error")
  }

  /// General error messages
  public static var settingsGeneralSecurityPrivacyDataProtectionDiagnosticDataInfoGeneralErrorBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_diagnosticDataInfo_generalError_body", fallback: "General error messages")
  }

  /// Privacy Statement
  public static var settingsGeneralSecurityPrivacyDataProtectionPrivacyPolicyLinkText: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_privacyPolicy_linkText", fallback: "Privacy Statement")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement
  public static var settingsGeneralSecurityPrivacyDataProtectionPrivacyPolicyLinkValue: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_privacyPolicy_linkValue", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement")
  }

  /// Data protection & privacy
  public static var settingsGeneralSecurityPrivacyDataProtectionSectionTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_sectionTitle", fallback: "Data protection & privacy")
  }

  /// Share diagnostic data
  public static var settingsGeneralSecurityPrivacyDataProtectionShareDataBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_shareData_body", fallback: "Share diagnostic data")
  }

  /// To create an e-ID, we require your consent to the privacy policy.
  public static var settingsGeneralSecurityPrivacyDataProtectionShareDataNote: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_dataProtection_shareData_note", fallback: "To create an e-ID, we require your consent to the privacy policy.")
  }

  /// Security & data protection
  public static var settingsGeneralSecurityPrivacyScreenTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_screenTitle", fallback: "Security & data protection")
  }

  /// Change password
  public static var settingsGeneralSecurityPrivacySecurityChangePasswordBody: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_security_changePassword_body", fallback: "Change password")
  }

  /// Security
  public static var settingsGeneralSecurityPrivacySecuritySectionTitle: String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_security_sectionTitle", fallback: "Security")
  }

  /// Help & Contact
  public static var settingsHelpContactLinkText: String {
    L10n.tr("Localizable", "settings_help_contact_linkText", fallback: "Help & Contact")
  }

  /// https://swiyu.admin.ch/en/help
  public static var settingsHelpContactLinkValue: String {
    L10n.tr("Localizable", "settings_help_contact_linkValue", fallback: "https://swiyu.admin.ch/en/help")
  }

  /// Feedback & support
  public static var settingsHelpSectionTitle: String {
    L10n.tr("Localizable", "settings_help_sectionTitle", fallback: "Feedback & support")
  }

  /// Accessibility
  public static var settingsLegalAccessibilityBody: String {
    L10n.tr("Localizable", "settings_legal_accessibility_body", fallback: "Accessibility")
  }

  /// Legal notice
  public static var settingsLegalLegalNoticeBody: String {
    L10n.tr("Localizable", "settings_legal_legalNotice_body", fallback: "Legal notice")
  }

  /// Licences
  public static var settingsLegalLicencesBody: String {
    L10n.tr("Localizable", "settings_legal_licences_body", fallback: "Licences")
  }

  /// General
  public static var settingsLegalSectionTitle: String {
    L10n.tr("Localizable", "settings_legal_sectionTitle", fallback: "General")
  }

  /// www.bj.admin.ch
  public static var settingsLegalNoticePublisherLinkText: String {
    L10n.tr("Localizable", "settings_legalNotice_publisher_linkText", fallback: "www.bj.admin.ch")
  }

  /// https://www.bj.admin.ch/en
  public static var settingsLegalNoticePublisherLinkValue: String {
    L10n.tr("Localizable", "settings_legalNotice_publisher_linkValue", fallback: "https://www.bj.admin.ch/en")
  }

  /// Settings
  public static var settingsScreenTitle: String {
    L10n.tr("Localizable", "settings_screenTitle", fallback: "Settings")
  }

  /// Activity list
  public static var settingsTechnicalInfoActivityListTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_activityList_title", fallback: "Activity list")
  }

  /// App
  public static var settingsTechnicalInfoAppSectionTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_appSection_title", fallback: "App")
  }

  /// Version
  public static var settingsTechnicalInfoAppVersionTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_appVersion_title", fallback: "Version")
  }

  /// Available
  public static var settingsTechnicalInfoAvailable: String {
    L10n.tr("Localizable", "settings_technicalInfo_available", fallback: "Available")
  }

  /// Deactivated in device settings
  public static var settingsTechnicalInfoBiometricsDeactivated: String {
    L10n.tr("Localizable", "settings_technicalInfo_biometrics_deactivated", fallback: "Deactivated in device settings")
  }

  /// Not enrolled on device
  public static var settingsTechnicalInfoBiometricsNotEnrolled: String {
    L10n.tr("Localizable", "settings_technicalInfo_biometrics_notEnrolled", fallback: "Not enrolled on device")
  }

  /// Not set up in app
  public static var settingsTechnicalInfoBiometricsNotSetUpInApp: String {
    L10n.tr("Localizable", "settings_technicalInfo_biometrics_notSetUpInApp", fallback: "Not set up in app")
  }

  /// Biometrics
  public static var settingsTechnicalInfoBiometricsTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_biometrics_title", fallback: "Biometrics")
  }

  /// Device
  public static var settingsTechnicalInfoDeviceSectionTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_deviceSection_title", fallback: "Device")
  }

  /// Diagnostic data
  public static var settingsTechnicalInfoDiagnosticDataTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_diagnosticData_title", fallback: "Diagnostic data")
  }

  /// Disabled
  public static var settingsTechnicalInfoDisabled: String {
    L10n.tr("Localizable", "settings_technicalInfo_disabled", fallback: "Disabled")
  }

  /// Enabled
  public static var settingsTechnicalInfoEnabled: String {
    L10n.tr("Localizable", "settings_technicalInfo_enabled", fallback: "Enabled")
  }

  /// Secure Enclave
  public static var settingsTechnicalInfoKeyStorageSecureEnclave: String {
    L10n.tr("Localizable", "settings_technicalInfo_keyStorage_secureEnclave", fallback: "Secure Enclave")
  }

  /// Hardware key storage
  public static var settingsTechnicalInfoKeyStorageTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_keyStorage_title", fallback: "Hardware key storage")
  }

  /// Model
  public static var settingsTechnicalInfoModelTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_model_title", fallback: "Model")
  }

  /// NFC
  public static var settingsTechnicalInfoNfcTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_nfc_title", fallback: "NFC")
  }

  /// Not available
  public static var settingsTechnicalInfoNotAvailable: String {
    L10n.tr("Localizable", "settings_technicalInfo_notAvailable", fallback: "Not available")
  }

  /// iOS
  public static var settingsTechnicalInfoOsTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_os_title", fallback: "iOS")
  }

  /// Settings
  public static var settingsTechnicalInfoSettingsSectionTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_settingsSection_title", fallback: "Settings")
  }

  /// Share
  public static var settingsTechnicalInfoShareButton: String {
    L10n.tr("Localizable", "settings_technicalInfo_share_button", fallback: "Share")
  }

  /// Technical details
  public static var settingsTechnicalInfoTitle: String {
    L10n.tr("Localizable", "settings_technicalInfo_title", fallback: "Technical details")
  }

  /// Your settings will be applied, which can take up to 30 seconds.
  public static var storageSetupText: String {
    L10n.tr("Localizable", "storageSetup_text", fallback: "Your settings will be applied, which can take up to 30 seconds.")
  }

  /// Applying settings
  public static var storageSetupTitle: String {
    L10n.tr("Localizable", "storageSetup_title", fallback: "Applying settings")
  }

  /// Information about
  public static var tkAccessibilityInformationAbout: String {
    L10n.tr("Localizable", "tk_accessibility_information_about", fallback: "Information about")
  }

  /// The state of the credential reflects the time when the activity occurred and might have changed since then.
  public static var tkActivityActivityDetailCredentialFooter: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_credential_footer", fallback: "The state of the credential reflects the time when the activity occurred and might have changed since then.")
  }

  /// Shared Data
  public static var tkActivityActivityDetailCredentialInfoTitleVerification: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_credential_info_title_verification", fallback: "Shared Data")
  }

  /// Credential
  public static var tkActivityActivityDetailCredentialTitle: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_credential_title", fallback: "Credential")
  }

  /// You won’t be able to restore or report this activity anymore.
  public static var tkActivityActivityDetailDeleteConfirmationBody: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_deleteConfirmation_body", fallback: "You won’t be able to restore or report this activity anymore.")
  }

  /// Delete entry?
  public static var tkActivityActivityDetailDeleteConfirmationTitle: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_deleteConfirmation_title", fallback: "Delete entry?")
  }

  /// Delete entry
  public static var tkActivityActivityDetailDeleteEntryButton: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_deleteEntry_button", fallback: "Delete entry")
  }

  /// Issuer
  public static var tkActivityActivityDetailIssuerTitle: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_issuer_title", fallback: "Issuer")
  }

  /// Report Issuer
  public static var tkActivityActivityDetailReportIssuerButton: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_reportIssuer_button", fallback: "Report Issuer")
  }

  /// Report Verifier
  public static var tkActivityActivityDetailReportVerifierButton: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_reportVerifier_button", fallback: "Report Verifier")
  }

  /// Activity Detail
  public static var tkActivityActivityDetailTitle: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_title", fallback: "Activity Detail")
  }

  /// The trust status of the issuer reflects the time when the activity occurred and might have changed since then.
  public static var tkActivityActivityDetailTrustInfoFooterIssuer: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_trust_info_footer_issuer", fallback: "The trust status of the issuer reflects the time when the activity occurred and might have changed since then.")
  }

  /// The trust status of the verifier reflects the time when the activity occurred and might have changed since then.
  public static var tkActivityActivityDetailTrustInfoFooterVerifier: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_trust_info_footer_verifier", fallback: "The trust status of the verifier reflects the time when the activity occurred and might have changed since then.")
  }

  /// Verifier
  public static var tkActivityActivityDetailVerifierTitle: String {
    L10n.tr("Localizable", "tk_activity_activityDetail_verifier_title", fallback: "Verifier")
  }

  /// Activity deleted
  public static var tkActivityActivityListEntryDeletedTitle: String {
    L10n.tr("Localizable", "tk_activity_activityList_entryDeleted_title", fallback: "Activity deleted")
  }

  /// History
  public static var tkActivityActivityListTitle: String {
    L10n.tr("Localizable", "tk_activity_activityList_title", fallback: "History")
  }

  /// Credential Issued
  public static var tkActivityCredentialAcceptedTitle: String {
    L10n.tr("Localizable", "tk_activity_credentialAccepted_title", fallback: "Credential Issued")
  }

  /// The history of your activities is turned off. To keep track of your activities edit it in the main settings.
  public static var tkActivityLatestActivitiesDisabledHistoryBody: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_disabledHistory_body", fallback: "The history of your activities is turned off. To keep track of your activities edit it in the main settings.")
  }

  /// Entire Credential History
  public static var tkActivityLatestActivitiesEntireHistory: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_entireHistory", fallback: "Entire Credential History")
  }

  /// Edit history settings
  public static var tkActivityLatestActivitiesGoToSettings: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_goToSettings", fallback: "Edit history settings")
  }

  /// You’ll see your history here once credentials activities have been made.
  public static var tkActivityLatestActivitiesNoHistoryBody: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_noHistory_body", fallback: "You’ll see your history here once credentials activities have been made.")
  }

  /// No History available
  public static var tkActivityLatestActivitiesNoHistoryTitle: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_noHistory_title", fallback: "No History available")
  }

  /// Latest Activities
  public static var tkActivityLatestActivitiesTitle: String {
    L10n.tr("Localizable", "tk_activity_latestActivities_title", fallback: "Latest Activities")
  }

  /// Information Shared
  public static var tkActivityPresentationAcceptedTitle: String {
    L10n.tr("Localizable", "tk_activity_presentationAccepted_title", fallback: "Information Shared")
  }

  /// Declined
  public static var tkActivityPresentationDeclinedTitle: String {
    L10n.tr("Localizable", "tk_activity_presentationDeclined_title", fallback: "Declined")
  }

  /// Warning
  public static var tkActorNonCompliant: String {
    L10n.tr("Localizable", "tk_actor_nonCompliant", fallback: "Warning")
  }

  /// This actor has been reported
  public static var tkActorNonCompliantButton: String {
    L10n.tr("Localizable", "tk_actor_nonCompliant_button", fallback: "This actor has been reported")
  }

  /// With this step you confirm your recovery key.
  public static var tkBackupConfirmRecoveryKeyBody: String {
    L10n.tr("Localizable", "tk_backup_confirmRecoveryKey_body", fallback: "With this step you confirm your recovery key.")
  }

  /// Enter recovery key
  public static var tkBackupConfirmRecoveryKeyLabel: String {
    L10n.tr("Localizable", "tk_backup_confirmRecoveryKey_label", fallback: "Enter recovery key")
  }

  /// Confirm your recovery key
  public static var tkBackupConfirmRecoveryKeyTitle: String {
    L10n.tr("Localizable", "tk_backup_confirmRecoveryKey_title", fallback: "Confirm your recovery key")
  }

  /// Creating backup file...
  public static var tkBackupCreationBody: String {
    L10n.tr("Localizable", "tk_backup_creation_body", fallback: "Creating backup file...")
  }

  /// Creating backup
  public static var tkBackupCreationTitle: String {
    L10n.tr("Localizable", "tk_backup_creation_title", fallback: "Creating backup")
  }

  /// Confirm recovery key
  public static var tkBackupRecoveryKeyConfirm: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_confirm", fallback: "Confirm recovery key")
  }

  /// Copied.
  public static var tkBackupRecoveryKeyCopied: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_copied", fallback: "Copied.")
  }

  /// Copy
  public static var tkBackupRecoveryKeyCopy: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_copy", fallback: "Copy")
  }

  /// A new key only works for new backups. Keep your current key to restore earlier backups.
  public static var tkBackupRecoveryKeyFooter: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_footer", fallback: "A new key only works for new backups. Keep your current key to restore earlier backups.")
  }

  /// Show more
  public static var tkBackupRecoveryKeyMoreInformationLinkText: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_moreInformation_link_text", fallback: "Show more")
  }

  /// https://swiyu.admin.ch/en
  public static var tkBackupRecoveryKeyMoreInformationLinkValue: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_moreInformation_link_value", fallback: "https://swiyu.admin.ch/en")
  }

  /// Your recovery key
  public static var tkBackupRecoveryKeyPrimary: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_primary", fallback: "Your recovery key")
  }

  /// Renew recovery key
  public static var tkBackupRecoveryKeyRenewKey: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_renewKey", fallback: "Renew recovery key")
  }

  /// Save to password manager
  public static var tkBackupRecoveryKeySaveToPasswordManager: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_saveToPasswordManager", fallback: "Save to password manager")
  }

  /// You need this recovery key to restore your backup. Keep it somewhere safe, such as a password manager, and don't share it with anyone.
  ///
  /// Without this key you won’t be able to restore your backup.
  public static var tkBackupRecoveryKeySecondary: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_secondary", fallback: "You need this recovery key to restore your backup. Keep it somewhere safe, such as a password manager, and don't share it with anyone.\n\nWithout this key you won’t be able to restore your backup.")
  }

  /// Your recovery key
  public static var tkBackupRecoveryKeyTitle: String {
    L10n.tr("Localizable", "tk_backup_recoveryKey_title", fallback: "Your recovery key")
  }

  /// Done
  public static var tkBackupSaveButtonDone: String {
    L10n.tr("Localizable", "tk_backup_save_button_done", fallback: "Done")
  }

  /// Save backup
  public static var tkBackupSaveButtonSave: String {
    L10n.tr("Localizable", "tk_backup_save_button_save", fallback: "Save backup")
  }

  /// Backup
  public static var tkBackupSaveFileSectionTitle: String {
    L10n.tr("Localizable", "tk_backup_save_fileSectionTitle", fallback: "Backup")
  }

  /// Show more
  public static var tkBackupSaveMoreInformationLinkText: String {
    L10n.tr("Localizable", "tk_backup_save_moreInformation_link_text", fallback: "Show more")
  }

  /// https://www.swiyu.admin.ch/en
  public static var tkBackupSaveMoreInformationLinkValue: String {
    L10n.tr("Localizable", "tk_backup_save_moreInformation_link_value", fallback: "https://www.swiyu.admin.ch/en")
  }

  /// Backup ready
  public static var tkBackupSavePrimary: String {
    L10n.tr("Localizable", "tk_backup_save_primary", fallback: "Backup ready")
  }

  /// Download it and store it in a safe place – so you can always recover your wallet, even if your phone is lost.
  ///
  /// Some credentials like the Digital Identity (e-ID) are especially secure and need to be reordered after importing your backup.
  public static var tkBackupSaveSecondary: String {
    L10n.tr("Localizable", "tk_backup_save_secondary", fallback: "Download it and store it in a safe place – so you can always recover your wallet, even if your phone is lost.\n\nSome credentials like the Digital Identity (e-ID) are especially secure and need to be reordered after importing your backup.")
  }

  /// Save backup
  public static var tkBackupSaveTitle: String {
    L10n.tr("Localizable", "tk_backup_save_title", fallback: "Save backup")
  }

  /// Please enter your swiyu password to view your recovery key.
  public static var tkBackupShowRecoveryKeySwiyuPasswordPassphraseBody: String {
    L10n.tr("Localizable", "tk_backup_showRecoveryKey_swiyuPassword_passphrase_body", fallback: "Please enter your swiyu password to view your recovery key.")
  }

  /// Please enter your swiyu password to start creating your backup.
  public static var tkBackupSwiyuPasswordPassphraseBody: String {
    L10n.tr("Localizable", "tk_backup_swiyuPassword_passphrase_body", fallback: "Please enter your swiyu password to start creating your backup.")
  }

  /// Confirm swiyu password
  public static var tkBackupSwiyuPasswordPassphraseTitle: String {
    L10n.tr("Localizable", "tk_backup_swiyuPassword_passphrase_title", fallback: "Confirm swiyu password")
  }

  /// Further information
  public static var tkBadgeInformationFurtherInformationLinkText: String {
    L10n.tr("Localizable", "tk_badgeInformation_furtherInformation_link_text", fallback: "Further information")
  }

  /// https://swiyu.admin.ch/en/20250902-swiyu-informs-signals-and-alerts
  public static var tkBadgeInformationFurtherInformationLinkValue: String {
    L10n.tr("Localizable", "tk_badgeInformation_furtherInformation_link_value", fallback: "https://swiyu.admin.ch/en/20250902-swiyu-informs-signals-and-alerts")
  }

  /// Only share your data if you trust this actor.
  ///
  /// If you believe that this actor is requesting too much data, you may file a report.
  ///
  /// The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.
  public static var tkBadgeInformationNonCompliantHint: String {
    L10n.tr("Localizable", "tk_badgeInformation_nonCompliant_hint", fallback: "Only share your data if you trust this actor. \n\nIf you believe that this actor is requesting too much data, you may file a report.\n\nThe Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.")
  }

  /// Reasoning:
  public static var tkBadgeInformationNonCompliantSecondary: String {
    L10n.tr("Localizable", "tk_badgeInformation_nonCompliant_secondary", fallback: "Reasoning: ")
  }

  /// Data requested
  public static var tkBadgeInformationNonSensitiveClaimInfoPrimary: String {
    L10n.tr("Localizable", "tk_badgeInformation_nonSensitiveClaimInfo_primary", fallback: "Data requested")
  }

  /// Data has been requested from you. Decline the transaction if you do not wish to share this information.
  public static var tkBadgeInformationNonSensitiveClaimInfoSecondary: String {
    L10n.tr("Localizable", "tk_badgeInformation_nonSensitiveClaimInfo_secondary", fallback: "Data has been requested from you. Decline the transaction if you do not wish to share this information.")
  }

  /// The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.
  public static var tkBadgeInformationNotTrustedCheckAppHint: String {
    L10n.tr("Localizable", "tk_badgeInformation_notTrustedCheckApp_hint", fallback: "The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.")
  }

  /// This verifier is using an untrusted proximity verifier app.
  public static var tkBadgeInformationNotTrustedCheckAppPrimary: String {
    L10n.tr("Localizable", "tk_badgeInformation_notTrustedCheckApp_primary", fallback: "This verifier is using an untrusted proximity verifier app.")
  }

  /// Only share your data if you trust this verifier. If you believe too much data is being requested, you may file a report.
  public static var tkBadgeInformationNotTrustedCheckAppSecondary: String {
    L10n.tr("Localizable", "tk_badgeInformation_notTrustedCheckApp_secondary", fallback: "Only share your data if you trust this verifier. If you believe too much data is being requested, you may file a report.")
  }

  /// Sensitive data requested
  public static var tkBadgeInformationSensitiveClaimInfoPrimary: String {
    L10n.tr("Localizable", "tk_badgeInformation_sensitiveClaimInfo_primary", fallback: "Sensitive data requested")
  }

  /// Sensitive data has been requested from you. Reject the transaction if you do not want to share this information.
  public static var tkBadgeInformationSensitiveClaimInfoSecondary: String {
    L10n.tr("Localizable", "tk_badgeInformation_sensitiveClaimInfo_secondary", fallback: "Sensitive data has been requested from you. Reject the transaction if you do not want to share this information.")
  }

  /// The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.
  public static var tkBadgeInformationTrustedCheckAppHint: String {
    L10n.tr("Localizable", "tk_badgeInformation_trustedCheckApp_hint", fallback: "The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.")
  }

  /// This verifier is using the official swiyu Check app to verify your identity.
  public static var tkBadgeInformationTrustedCheckAppPrimary: String {
    L10n.tr("Localizable", "tk_badgeInformation_trustedCheckApp_primary", fallback: "This verifier is using the official swiyu Check app to verify your identity.")
  }

  /// Only share your data if you trust this verifier. If you believe too much data is being requested, you may file a report.
  public static var tkBadgeInformationTrustedCheckAppSecondary: String {
    L10n.tr("Localizable", "tk_badgeInformation_trustedCheckApp_secondary", fallback: "Only share your data if you trust this verifier. If you believe too much data is being requested, you may file a report.")
  }

  /// Credential
  public static var tkCredentialFallbackTitle: String {
    L10n.tr("Localizable", "tk_credential_fallback_title", fallback: "Credential")
  }

  /// Available usage(s)
  public static var tkCredentialIssuanceTypeAvailableCredentialsKey: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_availableCredentials_key", fallback: "Available usage(s)")
  }

  /// Batch
  public static var tkCredentialIssuanceTypeBatch: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_batch", fallback: "Batch")
  }

  /// This credential was issued as part of a batch.
  ///
  /// Each time it is presented, a new individual credential from the batch is used.
  ///
  /// This technical separation of individual uses provides additional privacy.
  public static var tkCredentialIssuanceTypeBatchBody: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_batch_body", fallback: "This credential was issued as part of a batch.\n\nEach time it is presented, a new individual credential from the batch is used.\n\nThis technical separation of individual uses provides additional privacy.")
  }

  /// Batch issuance
  public static var tkCredentialIssuanceTypeBatchTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_batch_title", fallback: "Batch issuance")
  }

  /// Learn more
  public static var tkCredentialIssuanceTypeMoreInformation: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_moreInformation", fallback: "Learn more")
  }

  /// https://swiyu.admin.ch/en/20250618-how-to-make-the-e-id-unlinkable
  public static var tkCredentialIssuanceTypeMoreInformationLinkValue: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_moreInformation_link_value", fallback: "https://swiyu.admin.ch/en/20250618-how-to-make-the-e-id-unlinkable")
  }

  /// When only a few credentials are left, new ones are generated automatically.
  public static var tkCredentialIssuanceTypeRefreshHint: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_refreshHint", fallback: "When only a few credentials are left, new ones are generated automatically.")
  }

  /// Renew usages
  public static var tkCredentialIssuanceTypeRenewUsagesButton: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_renewUsages_button", fallback: "Renew usages")
  }

  /// Renewal failed. Please try again.
  public static var tkCredentialIssuanceTypeRenewUsagesFailureToastTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_renewUsages_failureToast_title", fallback: "Renewal failed. Please try again.")
  }

  /// All usages have been used. Your activity may be linkable to this credential. Renew it to restore stronger privacy protection.
  public static var tkCredentialIssuanceTypeRenewUsagesHint: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_renewUsages_hint", fallback: "All usages have been used. Your activity may be linkable to this credential. Renew it to restore stronger privacy protection.")
  }

  /// Usages successfully renewed.
  public static var tkCredentialIssuanceTypeRenewUsagesSuccessToastTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_renewUsages_successToast_title", fallback: "Usages successfully renewed.")
  }

  /// Standard
  public static var tkCredentialIssuanceTypeSingle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_single", fallback: "Standard")
  }

  /// This credential was issued as a single credential.
  /// Each time it is presented, the same credential is used and optimized for its intended purpose.
  /// Usage complies with applicable data protection requirements.
  public static var tkCredentialIssuanceTypeSingleBody: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_single_body", fallback: "This credential was issued as a single credential.\nEach time it is presented, the same credential is used and optimized for its intended purpose.\nUsage complies with applicable data protection requirements.")
  }

  /// Standard issuance
  public static var tkCredentialIssuanceTypeSingleTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_single_title", fallback: "Standard issuance")
  }

  /// Issuance type
  public static var tkCredentialIssuanceTypeTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_title", fallback: "Issuance type")
  }

  /// Usage details
  public static var tkCredentialIssuanceTypeUsageDetailsTitle: String {
    L10n.tr("Localizable", "tk_credential_issuanceType_usageDetails_title", fallback: "Usage details")
  }

  /// Ready to add
  public static var tkCredentialProgressionStateUnaccepted: String {
    L10n.tr("Localizable", "tk_credential_progressionState_unaccepted", fallback: "Ready to add")
  }

  /// Expired
  public static var tkCredentialStatusInvalid: String {
    L10n.tr("Localizable", "tk_credential_status_invalid", fallback: "Expired")
  }

  /// Credential expired
  public static var tkCredentialStatusInvalidAlt: String {
    L10n.tr("Localizable", "tk_credential_status_invalid_alt", fallback: "Credential expired")
  }

  /// Revoked
  public static var tkCredentialStatusRevoked: String {
    L10n.tr("Localizable", "tk_credential_status_revoked", fallback: "Revoked")
  }

  /// Credential revoked
  public static var tkCredentialStatusRevokedAlt: String {
    L10n.tr("Localizable", "tk_credential_status_revoked_alt", fallback: "Credential revoked")
  }

  /// Currently blocked
  public static var tkCredentialStatusSuspended: String {
    L10n.tr("Localizable", "tk_credential_status_suspended", fallback: "Currently blocked")
  }

  /// Credential temporarily locked.
  public static var tkCredentialStatusSuspendedAlt: String {
    L10n.tr("Localizable", "tk_credential_status_suspended_alt", fallback: "Credential temporarily locked.")
  }

  /// Unknown
  public static var tkCredentialStatusUnknown: String {
    L10n.tr("Localizable", "tk_credential_status_unknown", fallback: "Unknown")
  }

  /// Validity status unknown
  public static var tkCredentialStatusUnknownAlt: String {
    L10n.tr("Localizable", "tk_credential_status_unknown_alt", fallback: "Validity status unknown")
  }

  /// Valid
  public static var tkCredentialStatusValid: String {
    L10n.tr("Localizable", "tk_credential_status_valid", fallback: "Valid")
  }

  /// Credential valid
  public static var tkCredentialStatusValidAlt: String {
    L10n.tr("Localizable", "tk_credential_status_valid_alt", fallback: "Credential valid")
  }

  /// Credential request rejected
  public static var tkCredentialOfferErrorCredentialRequestDeniedDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_credentialRequestDenied_description", fallback: "Credential request rejected")
  }

  /// Insufficient scope
  public static var tkCredentialOfferErrorInsufficientScopeDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_insufficientScope_description", fallback: "Insufficient scope")
  }

  /// Invalid client
  public static var tkCredentialOfferErrorInvalidClientDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidClient_description", fallback: "Invalid client")
  }

  /// Invalid credential request
  public static var tkCredentialOfferErrorInvalidCredentialRequestDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidCredentialRequest_description", fallback: "Invalid credential request")
  }

  /// Invalid encryption parameter
  public static var tkCredentialOfferErrorInvalidEncryptionParametersDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidEncryptionParameters_description", fallback: "Invalid encryption parameter")
  }

  /// Invalid grant
  public static var tkCredentialOfferErrorInvalidGrantDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidGrant_description", fallback: "Invalid grant")
  }

  /// Invalid nonce
  public static var tkCredentialOfferErrorInvalidNonceDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidNonce_description", fallback: "Invalid nonce")
  }

  /// Invalid proof
  public static var tkCredentialOfferErrorInvalidProofDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidProof_description", fallback: "Invalid proof")
  }

  /// Invalid request
  public static var tkCredentialOfferErrorInvalidRequestDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidRequest_description", fallback: "Invalid request")
  }

  /// Invalid scope
  public static var tkCredentialOfferErrorInvalidScopeDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidScope_description", fallback: "Invalid scope")
  }

  /// Invalid token
  public static var tkCredentialOfferErrorInvalidTokenDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidToken_description", fallback: "Invalid token")
  }

  /// Invalid transaction ID
  public static var tkCredentialOfferErrorInvalidTransactionIdDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_invalidTransactionId_description", fallback: "Invalid transaction ID")
  }

  /// Something went wrong
  public static var tkCredentialOfferErrorPrimary: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_primary", fallback: "Something went wrong")
  }

  /// We are currently unable to complete your request. This may be due to a temporary connection or system issue.
  public static var tkCredentialOfferErrorSecondary: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_secondary", fallback: "We are currently unable to complete your request. This may be due to a temporary connection or system issue.")
  }

  /// Unauthorized client
  public static var tkCredentialOfferErrorUnauthorizedClientDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unauthorizedClient_description", fallback: "Unauthorized client")
  }

  /// issuer is not legit to issue the vc with this vct (protected vct) - missing/invalid piaTS
  public static var tkCredentialOfferErrorUnauthorizedIssuanceDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unauthorizedIssuance_description", fallback: "issuer is not legit to issue the vc with this vct (protected vct) - missing/invalid piaTS")
  }

  /// Unknown credential configuration
  public static var tkCredentialOfferErrorUnknownCredentialConfigurationDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unknownCredentialConfiguration_description", fallback: "Unknown credential configuration")
  }

  /// Unknown credential identifier
  public static var tkCredentialOfferErrorUnknownCredentialIdentifierDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unknownCredentialIdentifier_description", fallback: "Unknown credential identifier")
  }

  /// Unsupported grant type
  public static var tkCredentialOfferErrorUnsupportedGrantTypeDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unsupportedGrantType_description", fallback: "Unsupported grant type")
  }

  /// Invalid/missing identity trust statement, issuer could not be verified
  public static var tkCredentialOfferErrorUnverifiedIssuerDescription: String {
    L10n.tr("Localizable", "tk_credentialOffer_error_unverifiedIssuer_description", fallback: "Invalid/missing identity trust statement, issuer could not be verified")
  }

  /// In progress
  public static var tkDeferredCredentialStatusInProgress: String {
    L10n.tr("Localizable", "tk_deferredCredential_status_inProgress", fallback: "In progress")
  }

  /// Rejected
  public static var tkDeferredCredentialStatusInvalid: String {
    L10n.tr("Localizable", "tk_deferredCredential_status_invalid", fallback: "Rejected")
  }

  /// Issuance failed
  public static var tkDeferredCredentialStatusIssuanceFailed: String {
    L10n.tr("Localizable", "tk_deferredCredential_status_issuanceFailed", fallback: "Issuance failed")
  }

  /// This credential is still being processed. Once it is ready, you can activate and use it.
  public static var tkDeferredCredentialDetailsInProgressContentBody: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_inProgress_contentBody", fallback: "This credential is still being processed. Once it is ready, you can activate and use it.")
  }

  /// What do you need to do?
  public static var tkDeferredCredentialDetailsInProgressContentTitle: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_inProgress_contentTitle", fallback: "What do you need to do?")
  }

  /// Delete credential
  public static var tkDeferredCredentialDetailsInvalidButton: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_invalid_button", fallback: "Delete credential")
  }

  /// An error occurred during the issuance of the credential. Please contact the issuer. This credential will remain until you delete it.
  public static var tkDeferredCredentialDetailsInvalidContentBody: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_invalid_contentBody", fallback: "An error occurred during the issuance of the credential. Please contact the issuer. This credential will remain until you delete it.")
  }

  /// The existing credential remains visible until you delete it.
  public static var tkDeferredCredentialDetailsInvalidContentBody2: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_invalid_contentBody2", fallback: "The existing credential remains visible until you delete it.")
  }

  /// Why is the credential invalid?
  public static var tkDeferredCredentialDetailsInvalidContentTitle: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_invalid_contentTitle", fallback: "Why is the credential invalid?")
  }

  /// What happens to this credential?
  public static var tkDeferredCredentialDetailsInvalidContentTitle2: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_invalid_contentTitle2", fallback: "What happens to this credential?")
  }

  /// There was an error with the issuing of the credential. Please contact the issuer. This credential will remain in place until you delete it.
  public static var tkDeferredCredentialDetailsIssuanceFailedContentBody: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_issuanceFailed_contentBody", fallback: "There was an error with the issuing of the credential. Please contact the issuer. This credential will remain in place until you delete it.")
  }

  /// What do you need to do?
  public static var tkDeferredCredentialDetailsIssuanceFailedContentTitle: String {
    L10n.tr("Localizable", "tk_deferredCredentialDetails_issuanceFailed_contentTitle", fallback: "What do you need to do?")
  }

  /// Your activities could be linked to this credential. Update it to better protect your privacy.
  public static var tkDisplaybatchPrivacyWarningBody: String {
    L10n.tr("Localizable", "tk_displaybatchPrivacyWarning_body", fallback: "Your activities could be linked to this credential. Update it to better protect your privacy.")
  }

  /// Update credential
  public static var tkDisplaybatchPrivacyWarningButton: String {
    L10n.tr("Localizable", "tk_displaybatchPrivacyWarning_button", fallback: "Update credential")
  }

  /// Your privacy protection is limited.
  public static var tkDisplaybatchPrivacyWarningTitle: String {
    L10n.tr("Localizable", "tk_displaybatchPrivacyWarning_title", fallback: "Your privacy protection is limited.")
  }

  /// This credential, along with all associated data, will be completely deleted from this device.
  public static var tkDisplaydeleteCredentialdeleteBody: String {
    L10n.tr("Localizable", "tk_displaydelete_credentialdelete_body", fallback: "This credential, along with all associated data, will be completely deleted from this device.")
  }

  /// Delete credential?
  public static var tkDisplaydeleteCredentialdeleteTitle: String {
    L10n.tr("Localizable", "tk_displaydelete_credentialdelete_title", fallback: "Delete credential?")
  }

  /// Delete credential
  public static var tkDisplaydeleteCredentialmenuPrimarybutton: String {
    L10n.tr("Localizable", "tk_displaydelete_credentialmenu_primarybutton", fallback: "Delete credential")
  }

  /// Once issued, a credential cannot be changed.
  ///
  /// If you notice an error in your data, please contact the issuer.
  /// They can issue a new, corrected credential.
  public static var tkDisplaydeleteWrongdataBody: String {
    L10n.tr("Localizable", "tk_displaydelete_wrongdata_body", fallback: "Once issued, a credential cannot be changed.\n\nIf you notice an error in your data, please contact the issuer.\nThey can issue a new, corrected credential.")
  }

  /// Found any incorrect data?
  public static var tkDisplaydeleteWrongdataNavigationTitle: String {
    L10n.tr("Localizable", "tk_displaydelete_wrongdata_navigation_title", fallback: "Found any incorrect data?")
  }

  /// Report incorrect details
  public static var tkDisplaydeleteWrongdataTitle: String {
    L10n.tr("Localizable", "tk_displaydelete_wrongdata_title", fallback: "Report incorrect details")
  }

  /// Keep your credential up to date by updating it whenever the information it contains changes.
  ///
  /// Changes and new information from the issuer are applied automatically. You don’t need to request a new credential – your existing credential is updated directly.
  ///
  /// Still seeing incorrect information? Please contact the issuer.
  public static var tkDisplayrefreshBody: String {
    L10n.tr("Localizable", "tk_displayrefresh_body", fallback: "Keep your credential up to date by updating it whenever the information it contains changes.\n\nChanges and new information from the issuer are applied automatically. You don’t need to request a new credential – your existing credential is updated directly.\n\nStill seeing incorrect information? Please contact the issuer.")
  }

  /// This credential is revoked and cannot be updated.
  public static var tkDisplayrefreshButtonFooter: String {
    L10n.tr("Localizable", "tk_displayrefresh_button_footer", fallback: "This credential is revoked and cannot be updated.")
  }

  /// Update now
  public static var tkDisplayrefreshButtonPrimarybutton: String {
    L10n.tr("Localizable", "tk_displayrefresh_button_primarybutton", fallback: "Update now")
  }

  /// Updating credential
  public static var tkDisplayrefreshLoadingTitle: String {
    L10n.tr("Localizable", "tk_displayrefresh_loading_title", fallback: "Updating credential")
  }

  /// Update credential
  public static var tkDisplayrefreshMenuPrimarybutton: String {
    L10n.tr("Localizable", "tk_displayrefresh_menu_primarybutton", fallback: "Update credential")
  }

  /// Credential successfully updated.
  public static var tkDisplayrefreshNotificationSuccess: String {
    L10n.tr("Localizable", "tk_displayrefresh_notification_success", fallback: "Credential successfully updated.")
  }

  /// Update credential
  public static var tkDisplayrefreshTitle: String {
    L10n.tr("Localizable", "tk_displayrefresh_title", fallback: "Update credential")
  }

  /// Your identity is now being verified
  public static var tkEidRequestAgentReviewPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_agentReview_primary", fallback: "Your identity is now being verified")
  }

  /// The identity verification may take several business days. You will be notified once it is completed.
  public static var tkEidRequestAgentReviewSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_agentReview_secondary", fallback: "The identity verification may take several business days. You will be notified once it is completed.")
  }

  /// Something went wrong.
  public static var tkEidRequestAttestationUnknownErrorPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_attestationUnknownError_primary", fallback: "Something went wrong.")
  }

  /// Try again
  public static var tkEidRequestAttestationUnknownErrorPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_attestationUnknownError_primary_button", fallback: "Try again")
  }

  /// Please try again.
  public static var tkEidRequestAttestationUnknownErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_attestationUnknownError_secondary", fallback: "Please try again.")
  }

  /// Cancel
  public static var tkEidRequestAttestationUnknownErrorSecondaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_attestationUnknownError_secondary_button", fallback: "Cancel")
  }

  /// Start
  public static var tkEidRequestAutoVerificationIdentityCheckButton: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIdentityCheck_button", fallback: "Start")
  }

  /// Identity verification
  public static var tkEidRequestAutoVerificationIdentityCheckPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIdentityCheck_primary", fallback: "Identity verification")
  }

  /// Please have the same identity document ready as used for your e-ID application.
  /// Your identity will be verified using a face capture.
  public static var tkEidRequestAutoVerificationIdentityCheckSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIdentityCheck_secondary", fallback: "Please have the same identity document ready as used for your e-ID application.\nYour identity will be verified using a face capture.")
  }

  /// Please do not cancel the process, otherwise all the information will be lost.
  public static var tkEidRequestAutoVerificationIdentityCheckTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIdentityCheck_tertiary", fallback: "Please do not cancel the process, otherwise all the information will be lost.")
  }

  /// Tip
  public static var tkEidRequestAutoVerificationIdentityCheckTertiaryTip: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIdentityCheck_tertiary_tip", fallback: "Tip")
  }

  /// Stand in front of a neutral background
  public static var tkEidRequestAutoVerificationIntroSelfieVideoBackgroundBody: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIntroSelfieVideo_background_body", fallback: "Stand in front of a neutral background")
  }

  /// Ensure good lighting and a clearly visible face
  public static var tkEidRequestAutoVerificationIntroSelfieVideoLightingBody: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIntroSelfieVideo_lighting_body", fallback: "Ensure good lighting and a clearly visible face")
  }

  /// Move your head slightly
  public static var tkEidRequestAutoVerificationIntroSelfieVideoMoveHeadBody: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIntroSelfieVideo_moveHead_body", fallback: "Move your head slightly")
  }

  /// Video recording to confirm your identity
  public static var tkEidRequestAutoVerificationIntroSelfieVideoPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIntroSelfieVideo_primary", fallback: "Video recording to confirm your identity")
  }

  /// Tap “Record” and look into the camera
  public static var tkEidRequestAutoVerificationIntroSelfieVideoRecordBody: String {
    L10n.tr("Localizable", "tk_eidRequest_autoVerificationIntroSelfieVideo_record_body", fallback: "Tap “Record” and look into the camera")
  }

  /// Apple attestation service error
  public static var tkEidRequestClientAttestationDeviceCheckErrorBody: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_deviceCheck_error_body", fallback: "Apple attestation service error")
  }

  /// Something went wrong with Apple attestations service
  public static var tkEidRequestClientAttestationDeviceCheckErrorTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_deviceCheck_error_title", fallback: "Something went wrong with Apple attestations service")
  }

  /// Timeout from apple service. try again later.
  public static var tkEidRequestClientAttestationDeviceCheckTimeoutBody: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_deviceCheck_timeout_body", fallback: "Timeout from apple service. try again later.")
  }

  /// the Apple attestations service can't be reached
  public static var tkEidRequestClientAttestationDeviceCheckTimeoutTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_deviceCheck_timeout_title", fallback: "the Apple attestations service can't be reached")
  }

  /// Storage level error
  public static var tkEidRequestClientAttestationInsufficientKeyStorageBody: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_insufficientKeyStorage_body", fallback: "Storage level error")
  }

  /// Storage level not sufficient
  public static var tkEidRequestClientAttestationInsufficientKeyStorageTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_insufficientKeyStorage_title", fallback: "Storage level not sufficient")
  }

  /// The security check could not be completed. Please try again later.
  public static var tkEidRequestClientAttestationSecurityCheckErrorBody: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_securityCheck_error_body", fallback: "The security check could not be completed. Please try again later.")
  }

  /// Your device security could not be verified.
  public static var tkEidRequestClientAttestationSecurityCheckErrorTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_securityCheck_error_title", fallback: "Your device security could not be verified.")
  }

  /// e-ID request preparation error
  public static var tkEidRequestClientAttestationServiceErrorBody: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_service_error_body", fallback: "e-ID request preparation error")
  }

  /// Something went wrong in the preparation of the e-ID request
  public static var tkEidRequestClientAttestationServiceErrorTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestation_service_error_title", fallback: "Something went wrong in the preparation of the e-ID request")
  }

  /// https://swiyu.admin.ch/en
  public static var tkEidRequestClientAttestationErrorHelpLink: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_help_link", fallback: "https://swiyu.admin.ch/en")
  }

  /// This wallet app is not supported.
  public static var tkEidRequestClientAttestationErrorPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_primary", fallback: "This wallet app is not supported.")
  }

  /// Download the swiyu Wallet
  public static var tkEidRequestClientAttestationErrorPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_primary_button", fallback: "Download the swiyu Wallet")
  }

  /// Please use the official swiyu Wallet or another compatible wallet app.
  public static var tkEidRequestClientAttestationErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_secondary", fallback: "Please use the official swiyu Wallet or another compatible wallet app.")
  }

  /// Close
  public static var tkEidRequestClientAttestationErrorSecondaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_secondary_button", fallback: "Close")
  }

  /// Hilfe & FAQ
  public static var tkEidRequestClientAttestationErrorTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_clientAttestationError_tertiary", fallback: "Hilfe & FAQ")
  }

  /// Thank you for your application
  public static var tkEidRequestConsentOkAvQueuePrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_consentOk_avQueue_primary", fallback: "Thank you for your application")
  }

  /// Thank you for your application. It has been successfully submitted. Due to high demand, processing may take longer than usual. You will receive a notification once your application has been processed.
  public static var tkEidRequestConsentOkAvQueueSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_consentOk_avQueue_secondary", fallback: "Thank you for your application. It has been successfully submitted. Due to high demand, processing may take longer than usual. You will receive a notification once your application has been processed.")
  }

  /// Turn your device to landscape mode.
  public static var tkEidRequestDocumentScanRotateCameraHint: String {
    L10n.tr("Localizable", "tk_eidRequest_documentScan_rotateCamera_hint", fallback: "Turn your device to landscape mode.")
  }

  /// Try again
  public static var tkEidRequestDocumentScanWrongDocumentButton: String {
    L10n.tr("Localizable", "tk_eidRequest_documentScan_wrongDocument_button", fallback: "Try again")
  }

  /// Identity document does not match
  public static var tkEidRequestDocumentScanWrongDocumentPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_documentScan_wrongDocument_primary", fallback: "Identity document does not match")
  }

  /// Please make sure you scan the same identity document you used to start your application again.
  public static var tkEidRequestDocumentScanWrongDocumentSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_documentScan_wrongDocument_secondary", fallback: "Please make sure you scan the same identity document you used to start your application again.")
  }

  /// Finish
  public static var tkEidRequestGuardianConsentButtonFinish: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_button_finish", fallback: "Finish")
  }

  /// Share QR-Code
  public static var tkEidRequestGuardianConsentButtonShare: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_button_share", fallback: "Share QR-Code")
  }

  /// Scan QR Code
  public static var tkEidRequestGuardianConsentPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_primary", fallback: "Scan QR Code")
  }

  /// QR Code. Have a parent or guardian scan or share this code.
  public static var tkEidRequestGuardianConsentQrAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_qr_alt", fallback: "QR Code. Have a parent or guardian scan or share this code.")
  }

  /// Try again
  public static var tkEidRequestGuardianConsentQrButtonRetry: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_qr_button_retry", fallback: "Try again")
  }

  /// An error occurred while generating the QR code.
  public static var tkEidRequestGuardianConsentQrError: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_qr_error", fallback: "An error occurred while generating the QR code.")
  }

  /// A legal guardian must scan the QR code using their own swiyu Wallet to give consent.
  public static var tkEidRequestGuardianConsentSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianConsent_secondary", fallback: "A legal guardian must scan the QR code using their own swiyu Wallet to give consent.")
  }

  /// Continue as a parent/guardian
  public static var tkEidRequestGuardianSelectionButtonContinueAsGuardian: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianSelection_button_continueAsGuardian", fallback: "Continue as a parent/guardian")
  }

  /// Obtain consent
  public static var tkEidRequestGuardianSelectionButtonObtainConsent: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianSelection_button_obtainConsent", fallback: "Obtain consent")
  }

  /// To create this e-ID, consent from a parent or your legal guardian is required.
  public static var tkEidRequestGuardianSelectionPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianSelection_primary", fallback: "To create this e-ID, consent from a parent or your legal guardian is required.")
  }

  /// How would you like to proceed?
  public static var tkEidRequestGuardianSelectionSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianSelection_secondary", fallback: "How would you like to proceed?")
  }

  /// Start identity verification
  public static var tkEidRequestGuardianVerificationButtonStart: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianVerification_button_start", fallback: "Start identity verification")
  }

  /// Verify your identity to receive your e-ID.
  public static var tkEidRequestGuardianVerificationPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianVerification_primary", fallback: "Verify your identity to receive your e-ID.")
  }

  /// Verify your identity to obtain the e-ID for your child or a person under your care
  public static var tkEidRequestGuardianVerificationSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianVerification_secondary", fallback: "Verify your identity to obtain the e-ID for your child or a person under your care")
  }

  /// For the next steps, your child or the person you are assisting must be present for biometric verification.
  public static var tkEidRequestGuardianVerificationTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_guardianVerification_tertiary", fallback: "For the next steps, your child or the person you are assisting must be present for biometric verification.")
  }

  /// Unfortunately, this device is not supported.
  public static var tkEidRequestKeyAttestationErrorPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_keyAttestationError_primary", fallback: "Unfortunately, this device is not supported.")
  }

  /// Close
  public static var tkEidRequestKeyAttestationErrorPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_keyAttestationError_primary_button", fallback: "Close")
  }

  /// For security reasons, certain technical requirements must be met. Unfortunately, this is not possible with this device.
  public static var tkEidRequestKeyAttestationErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_keyAttestationError_secondary", fallback: "For security reasons, certain technical requirements must be met. Unfortunately, this is not possible with this device.")
  }

  /// Help & FAQ
  public static var tkEidRequestKeyAttestationErrorTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_keyAttestationError_tertiary", fallback: "Help & FAQ")
  }

  /// Consent has been provided, you can start now with the verification process.
  public static var tkEidRequestLegalRepresentantGivenConsentReadyForAVPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantGivenConsent_readyForAV_primary", fallback: "Consent has been provided, you can start now with the verification process.")
  }

  /// Please have a valid ID ready.
  public static var tkEidRequestLegalRepresentantGivenConsentReadyForAVSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantGivenConsent_readyForAV_secondary", fallback: "Please have a valid ID ready.")
  }

  /// Order has expired.
  public static var tkEidRequestLegalRepresentantPendingConsentExpiredPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_expired_primary", fallback: "Order has expired.")
  }

  /// Unfortunately, your ordering deadline has expired.
  ///
  /// Reason: Your legal representative did not approve the order.
  ///
  /// You can place a new order at any time.
  public static var tkEidRequestLegalRepresentantPendingConsentExpiredSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_expired_secondary", fallback: "Unfortunately, your ordering deadline has expired.\n\nReason: Your legal representative did not approve the order.\n\nYou can place a new order at any time.")
  }

  /// Consent is missing, your e-ID is in the queue.
  public static var tkEidRequestLegalRepresentantPendingConsentInQueuePrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_inQueue_primary", fallback: "Consent is missing, your e-ID is in the queue.")
  }

  /// Your electronic identity is currently in the queue.
  ///
  /// As soon as it’s your turn, you will receive a notification via the app.
  ///
  /// Your parents’ or legal guardian’s consent is still missing.
  public static var tkEidRequestLegalRepresentantPendingConsentInQueueSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_inQueue_secondary", fallback: "Your electronic identity is currently in the queue.\n\nAs soon as it’s your turn, you will receive a notification via the app.\n\nYour parents’ or legal guardian’s consent is still missing.")
  }

  /// Consent is pending.
  public static var tkEidRequestLegalRepresentantPendingConsentReadyForAVPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_readyForAV_primary", fallback: "Consent is pending.")
  }

  /// Please verify your identity by
  public static var tkEidRequestLegalRepresentantPendingConsentReadyForAVSecondaryPrefix: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_readyForAV_secondary_prefix", fallback: "Please verify your identity by ")
  }

  /// , otherwise your order will be canceled.
  ///
  /// Your parents’ or legal guardian’s consent is still missing. You need to obtain the consent first in order to proceed.
  public static var tkEidRequestLegalRepresentantPendingConsentReadyForAVSecondarySuffix: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_readyForAV_secondary_suffix", fallback: ", otherwise your order will be canceled.\n\nYour parents’ or legal guardian’s consent is still missing. You need to obtain the consent first in order to proceed.")
  }

  /// Start
  public static var tkEidRequestLegalRepresentantPendingConsentStartButton: String {
    L10n.tr("Localizable", "tk_eidRequest_legalRepresentantPendingConsent_start_button", fallback: "Start")
  }

  /// Scan the front side of your document
  public static var tkEidRequestMrzScannerNotificationRectoPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_notification_recto_primary", fallback: "Scan the front side of your document")
  }

  /// Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.
  public static var tkEidRequestMrzScannerNotificationRectoSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_notification_recto_secondary", fallback: "Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.")
  }

  /// Scan the back side of your document
  public static var tkEidRequestMrzScannerNotificationVersoPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_notification_verso_primary", fallback: "Scan the back side of your document")
  }

  /// Place your document on a flat surface and position the back side in the frame. Make sure you have enough light.
  public static var tkEidRequestMrzScannerNotificationVersoSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_notification_verso_secondary", fallback: "Place your document on a flat surface and position the back side in the frame. Make sure you have enough light.")
  }

  /// Scan the first page
  public static var tkEidRequestMrzScannerRecto: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_recto", fallback: "Scan the first page")
  }

  /// Scan the second page
  public static var tkEidRequestMrzScannerVerso: String {
    L10n.tr("Localizable", "tk_eidRequest_mrzScanner_verso", fallback: "Scan the second page")
  }

  /// Try again
  public static var tkEidRequestNfcScanErrorButtonRetry: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_error_button_retry", fallback: "Try again")
  }

  /// Identity document not fully read
  public static var tkEidRequestNfcScanErrorPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_error_primary", fallback: "Identity document not fully read")
  }

  /// We could not read the identity document. Please hold the document steady against the device and try again.
  public static var tkEidRequestNfcScanErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_error_secondary", fallback: "We could not read the identity document. Please hold the document steady against the device and try again.")
  }

  /// How to hold the passport
  public static var tkEidRequestNfcScanHelpPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_help_primary", fallback: "How to hold the passport")
  }

  /// Place the passport flat against the back of your phone.
  /// Keep it steady until reading is complete.
  public static var tkEidRequestNfcScanHelpSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_help_secondary", fallback: "Place the passport flat against the back of your phone.\nKeep it steady until reading is complete.")
  }

  /// Tips
  public static var tkEidRequestNfcScanHelpTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_help_title", fallback: "Tips")
  }

  /// Trouble with the reading?
  public static var tkEidRequestNfcScanHelpFailurePrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_helpFailure_primary", fallback: "Trouble with the reading?")
  }

  /// Move the passport slightly up or down.
  /// Remove the phone case if you use one.
  public static var tkEidRequestNfcScanHelpFailureSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_helpFailure_secondary", fallback: "Move the passport slightly up or down.\nRemove the phone case if you use one.")
  }

  /// Tips
  public static var tkEidRequestNfcScanHelpFailureTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_helpFailure_title", fallback: "Tips")
  }

  /// Start reading
  public static var tkEidRequestNfcScanPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_primaryButton", fallback: "Start reading")
  }

  /// Identity document successfully read
  public static var tkEidRequestNfcScanScannerDoneHint: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_scanner_done_hint", fallback: "Identity document successfully read")
  }

  /// Reading passport…
  public static var tkEidRequestNfcScanScannerReadingHint: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_scanner_reading_hint", fallback: "Reading passport…")
  }

  /// Hold the passport against the back of your device and keep it steady
  public static var tkEidRequestNfcScanScannerSearchingHint: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_scanner_searching_hint", fallback: "Hold the passport against the back of your device and keep it steady")
  }

  /// See tips
  public static var tkEidRequestNfcScanTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScan_tertiary", fallback: "See tips")
  }

  /// Expiration date
  public static var tkEidRequestNfcScanResultExpirationDateKey: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_expirationDate_key", fallback: "Expiration date")
  }

  /// Given name(s)
  public static var tkEidRequestNfcScanResultGivenNamesKey: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_givenNames_key", fallback: "Given name(s)")
  }

  /// Passport number
  public static var tkEidRequestNfcScanResultPassportNumberKey: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_passportNumber_key", fallback: "Passport number")
  }

  /// Your photo
  public static var tkEidRequestNfcScanResultPhotoAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_photo_alt", fallback: "Your photo")
  }

  /// Photo
  public static var tkEidRequestNfcScanResultPhotoKey: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_photo_key", fallback: "Photo")
  }

  /// Surname
  public static var tkEidRequestNfcScanResultSurnameKey: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_surname_key", fallback: "Surname")
  }

  /// Your document details
  public static var tkEidRequestNfcScanResultTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_nfcScanResult_title", fallback: "Your document details")
  }

  /// Your identity is being carefully verified. This may take several business days. Once we are done, you will receive a notification.
  public static var tkEidRequestNotificationAgentReviewSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_agentReview_secondary", fallback: "Your identity is being carefully verified. This may take several business days. Once we are done, you will receive a notification.")
  }

  /// Your files have been sent. Please wait a moment.
  public static var tkEidRequestNotificationAutoVerificationFilesSubmittedSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_autoVerification_filesSubmitted_secondary", fallback: "Your files have been sent. Please wait a moment.")
  }

  /// Your e-ID application was cancelled
  public static var tkEidRequestNotificationCancelledPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_cancelled_primary", fallback: "Your e-ID application was cancelled")
  }

  /// You did not complete the application process. Please submit a new e-ID application.
  public static var tkEidRequestNotificationCancelledSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_cancelled_secondary", fallback: "You did not complete the application process. Please submit a new e-ID application.")
  }

  /// Close button
  public static var tkEidRequestNotificationCloseButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_close_button", fallback: "Close button")
  }

  /// Do you want to close this notification?
  public static var tkEidRequestNotificationCloseAlertMessage: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_closeAlert_message", fallback: "Do you want to close this notification?")
  }

  /// Close notification
  public static var tkEidRequestNotificationCloseAlertTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_closeAlert_title", fallback: "Close notification")
  }

  /// https://swiyu.admin.ch/en
  public static var tkEidRequestNotificationDeclinedFaqLink: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_declined_faqLink", fallback: "https://swiyu.admin.ch/en")
  }

  /// Go to FAQ
  public static var tkEidRequestNotificationDeclinedPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_declined_primaryButton", fallback: "Go to FAQ")
  }

  /// In the FAQ you will find common errors and helpful tips. Afterwards, you can apply for an e-ID again.
  public static var tkEidRequestNotificationDeclinedSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_declined_secondary", fallback: "In the FAQ you will find common errors and helpful tips. Afterwards, you can apply for an e-ID again.")
  }

  /// You did not fully complete the ordering process. Please restart it to receive your e-ID.
  public static var tkEidRequestNotificationEidExpiredSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidExpired_secondary", fallback: "You did not fully complete the ordering process. Please restart it to receive your e-ID.")
  }

  /// Start identification
  public static var tkEidRequestNotificationEidReadyGreenButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidReady_greenButton", fallback: "Start identification")
  }

  /// Press to refresh
  public static var tkEidRequestNotificationEidUnknownStateButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidUnknownState_button", fallback: "Press to refresh")
  }

  /// Unable to retrieve the status status of your e-ID order.
  public static var tkEidRequestNotificationEidUnknownStateSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidUnknownState_secondary", fallback: "Unable to retrieve the status status of your e-ID order.")
  }

  /// Your e-ID is now available. Select the credential from the list to activate it.
  public static var tkEidRequestNotificationIssuingSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_issuing_secondary", fallback: "Your e-ID is now available. Select the credential from the list to activate it.")
  }

  /// Obtain consent
  public static var tkEidRequestNotificationLegalRepresentantPendingConsentInQueueButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_inQueue_button", fallback: "Obtain consent")
  }

  /// Obtain consent
  public static var tkEidRequestNotificationLegalRepresentantPendingConsentInQueuePrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_inQueue_primary", fallback: "Obtain consent")
  }

  /// Your electronic identity is currently in the queue. Your parents’ or legal guardian’s consent is still missing.
  public static var tkEidRequestNotificationLegalRepresentantPendingConsentInQueueSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_inQueue_secondary", fallback: "Your electronic identity is currently in the queue. Your parents’ or legal guardian’s consent is still missing.")
  }

  /// Obtain consent
  public static var tkEidRequestNotificationLegalRepresentantPendingConsentReadyForAVButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_readyForAV_button", fallback: "Obtain consent")
  }

  /// Obtain consent
  public static var tkEidRequestNotificationLegalRepresentantPendingConsentReadyForAVPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_readyForAV_primary", fallback: "Obtain consent")
  }

  /// Your identity is being carefully verified. This may take several business days. You will be notified once the process is complete.
  public static var tkEidRequestNotificationReadyForFinalEntitlementCheckSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_readyForFinalEntitlementCheck_secondary", fallback: "Your identity is being carefully verified. This may take several business days. You will be notified once the process is complete.")
  }

  /// Continue
  public static var tkEidRequestNotificationWalletPairingButton: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_walletPairing_button", fallback: "Continue")
  }

  /// Final steps for your e-ID
  public static var tkEidRequestNotificationWalletPairingPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_walletPairing_primary", fallback: "Final steps for your e-ID")
  }

  /// Please select your devices and verify your identity to complete your e-ID order.
  public static var tkEidRequestNotificationWalletPairingSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_notification_walletPairing_secondary", fallback: "Please select your devices and verify your identity to complete your e-ID order.")
  }

  /// Didn’t receive it? Check if your entered email address is correct.
  public static var tkEidRequestOtpCodeBodyHelp: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_body_help", fallback: "Didn’t receive it? Check if your entered email address is correct.")
  }

  /// The code is valid for 1 hour. Please enter the code to continue.
  public static var tkEidRequestOtpCodeBodyValidity: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_body_validity", fallback: "The code is valid for 1 hour. Please enter the code to continue.")
  }

  /// The code is incorrect. Please try again.
  public static var tkEidRequestOtpCodeErrorInvalid: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_error_invalid", fallback: "The code is incorrect. Please try again.")
  }

  /// Enter your 6 digit code
  public static var tkEidRequestOtpCodeFieldPlaceholder: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_field_placeholder", fallback: "Enter your 6 digit code")
  }

  /// Code
  public static var tkEidRequestOtpCodeFieldTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_field_title", fallback: "Code")
  }

  /// Enter code
  public static var tkEidRequestOtpCodeTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_title", fallback: "Enter code")
  }

  /// Your code has expired. Please request a new code.
  public static var tkEidRequestOtpCodeToastExpired: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_toast_expired", fallback: "Your code has expired. Please request a new code.")
  }

  /// Too many attempts. Request a new code.
  public static var tkEidRequestOtpCodeToastTooManyRequests: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_toast_tooManyRequests", fallback: "Too many attempts. Request a new code.")
  }

  /// Please enter your official email address with the domain @federaloffice.admin.ch. Your email address will be used to verify access to the test phase.
  public static var tkEidRequestOtpEmailBodyPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_body_primary", fallback: "Please enter your official email address with the domain @federaloffice.admin.ch. Your email address will be used to verify access to the test phase.")
  }

  /// A one-time code will be sent to this email address to complete your registration.
  public static var tkEidRequestOtpEmailBodySecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_body_secondary", fallback: "A one-time code will be sent to this email address to complete your registration.")
  }

  /// The "order e-ID" function is currently being tested and is available to only federal government employees with an email address ending in @federaloffice.admin.ch.
  public static var tkEidRequestOtpEmailErrorForbidden: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_error_forbidden", fallback: "The \"order e-ID\" function is currently being tested and is available to only federal government employees with an email address ending in @federaloffice.admin.ch.")
  }

  /// Something went wrong. Please try again.
  public static var tkEidRequestOtpEmailErrorGeneric: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_error_generic", fallback: "Something went wrong. Please try again.")
  }

  /// Wrong format.
  public static var tkEidRequestOtpEmailErrorInvalidFormat: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_error_invalid_format", fallback: "Wrong format.")
  }

  /// firstname.lastname@federaloffice.admin.ch
  public static var tkEidRequestOtpEmailFieldPlaceholder: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_field_placeholder", fallback: "firstname.lastname@federaloffice.admin.ch")
  }

  /// Email
  public static var tkEidRequestOtpEmailFieldTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_field_title", fallback: "Email")
  }

  /// Skip
  public static var tkEidRequestOtpEmailSkipButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_skip_button", fallback: "Skip")
  }

  /// Enter email address
  public static var tkEidRequestOtpEmailTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_email_title", fallback: "Enter email address")
  }

  /// The "order e-ID" function is currently being tested and is available to only federal government employees with an email address ending in @federaloffice.admin.ch.
  public static var tkEidRequestOtpIntroBody: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_intro_body", fallback: "The \"order e-ID\" function is currently being tested and is available to only federal government employees with an email address ending in @federaloffice.admin.ch.")
  }

  /// Continue
  public static var tkEidRequestOtpIntroPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_intro_primaryButton", fallback: "Continue")
  }

  /// Cancel
  public static var tkEidRequestOtpIntroSecondaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_intro_secondaryButton", fallback: "Cancel")
  }

  /// Registration for federal test phase
  public static var tkEidRequestOtpIntroTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_intro_title", fallback: "Registration for federal test phase")
  }

  /// To take part in the test phase, please confirm your eligibility and agree to the terms of use.
  public static var tkEidRequestOtpLegalBody: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_body", fallback: "To take part in the test phase, please confirm your eligibility and agree to the terms of use.")
  }

  /// Agree and continue
  public static var tkEidRequestOtpLegalPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_primaryButton", fallback: "Agree and continue")
  }

  /// Privacy Policy
  public static var tkEidRequestOtpLegalPrivacyLinkText: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_privacy_linkText", fallback: "Privacy Policy")
  }

  /// https://www.eid.admin.ch/en/testphase-privacy-e
  public static var tkEidRequestOtpLegalPrivacyLinkValue: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_privacy_linkValue", fallback: "https://www.eid.admin.ch/en/testphase-privacy-e")
  }

  /// I do not agree
  public static var tkEidRequestOtpLegalSecondaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_secondaryButton", fallback: "I do not agree")
  }

  /// Terms of Participation
  public static var tkEidRequestOtpLegalTermsLinkText: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_terms_linkText", fallback: "Terms of Participation")
  }

  /// https://www.eid.admin.ch/en/testphase-terms-e
  public static var tkEidRequestOtpLegalTermsLinkValue: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_terms_linkValue", fallback: "https://www.eid.admin.ch/en/testphase-terms-e")
  }

  /// Terms of use
  public static var tkEidRequestOtpLegalTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_legal_title", fallback: "Terms of use")
  }

  /// The code could not be verified after multiple attempts.
  public static var tkEidRequestOtpTooManyAttemptsBodyPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_tooManyAttempts_body_primary", fallback: "The code could not be verified after multiple attempts.")
  }

  /// Please restart the registration to receive a new one-time code.
  public static var tkEidRequestOtpTooManyAttemptsBodySecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_tooManyAttempts_body_secondary", fallback: "Please restart the registration to receive a new one-time code.")
  }

  /// Too many attempts
  public static var tkEidRequestOtpTooManyAttemptsTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_tooManyAttempts_title", fallback: "Too many attempts")
  }

  /// Registration for the test phase is temporarily not available. We kindly ask you to try again later.
  public static var tkEidRequestOtpUnavailableBody: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_unavailable_body", fallback: "Registration for the test phase is temporarily not available. We kindly ask you to try again later.")
  }

  /// Visit status page
  public static var tkEidRequestOtpUnavailableLinkText: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_unavailable_link_text", fallback: "Visit status page")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-terms-of-use
  public static var tkEidRequestOtpUnavailableLinkValue: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_unavailable_link_value", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-terms-of-use")
  }

  /// Back to wallet
  public static var tkEidRequestOtpUnavailablePrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_unavailable_primaryButton", fallback: "Back to wallet")
  }

  /// Registration temporarily unavailable
  public static var tkEidRequestOtpUnavailableTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_otp_unavailable_title", fallback: "Registration temporarily unavailable")
  }

  /// Estimated time:
  public static var tkEidRequestQueuingBody2Ios: String {
    L10n.tr("Localizable", "tk_eidRequest_queuing_body2_ios", fallback: "Estimated time:")
  }

  /// Tap to stop recording.
  public static var tkEidRequestRecordDocumentButtonRecordingStateAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_buttonRecordingState_alt", fallback: "Tap to stop recording.")
  }

  /// Align it within the frame
  public static var tkEidRequestRecordDocumentInformationAlignFrameBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_alignFrame_body", fallback: "Align it within the frame")
  }

  /// Proceed
  public static var tkEidRequestRecordDocumentInformationButtonPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_button_primary", fallback: "Proceed")
  }

  /// Avoid direct light and reflections
  public static var tkEidRequestRecordDocumentInformationDirectLightBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_directLight_body", fallback: "Avoid direct light and reflections")
  }

  /// Keep the identity document ready
  public static var tkEidRequestRecordDocumentInformationDocumentReadyBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_documentReady_body", fallback: "Keep the identity document ready")
  }

  /// Slightly move and tilt the document
  public static var tkEidRequestRecordDocumentInformationMoveTiltBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_moveTilt_body", fallback: "Slightly move and tilt the document")
  }

  /// Record identity document
  public static var tkEidRequestRecordDocumentInformationPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_primary", fallback: "Record identity document")
  }

  /// Press the red button
  public static var tkEidRequestRecordDocumentInformationRedButtonBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_redButton_body", fallback: "Press the red button")
  }

  /// Repeat for page 2
  public static var tkEidRequestRecordDocumentInformationSecondPageBody: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_information_secondPage_body", fallback: "Repeat for page 2")
  }

  /// Scan the front side of your document
  public static var tkEidRequestRecordDocumentNotificationRectoPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_notification_recto_primary", fallback: "Scan the front side of your document")
  }

  /// Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.
  public static var tkEidRequestRecordDocumentNotificationRectoSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_notification_recto_secondary", fallback: "Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.")
  }

  /// Scan the back side of your document.
  public static var tkEidRequestRecordDocumentNotificationVersoPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_notification_verso_primary", fallback: "Scan the back side of your document.")
  }

  /// Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.
  public static var tkEidRequestRecordDocumentNotificationVersoSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_notification_verso_secondary", fallback: "Place your document on a flat surface and position the front side in the frame. Make sure you have enough light.")
  }

  /// Camera running, please position back of the document
  public static var tkEidRequestRecordDocumentOverlayBackAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_overlay_back_alt", fallback: "Camera running, please position back of the document")
  }

  /// Camera running, please position front of the document
  public static var tkEidRequestRecordDocumentOverlayFrontAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_overlay_front_alt", fallback: "Camera running, please position front of the document")
  }

  /// Processing finished
  public static var tkEidRequestRecordDocumentProcessingFinishedAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_processingFinished_alt", fallback: "Processing finished")
  }

  /// Recording finished, processing
  public static var tkEidRequestRecordDocumentProcessingStartAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_processingStart_alt", fallback: "Recording finished, processing")
  }

  /// Capture first page
  public static var tkEidRequestRecordDocumentRecto: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_recto", fallback: "Capture first page")
  }

  /// Capture second page
  public static var tkEidRequestRecordDocumentVerso: String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_verso", fallback: "Capture second page")
  }

  /// Press to stop recording
  public static var tkEidRequestRecordSelfieButtonRecordingStateAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_buttonRecordingState_alt", fallback: "Press to stop recording")
  }

  /// Start face recording
  public static var tkEidRequestRecordSelfieNotificationPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_notification_primary", fallback: "Start face recording")
  }

  /// Position your face within the frame. Stand in front of a neutral background where there is sufficient light.
  public static var tkEidRequestRecordSelfieNotificationSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_notification_secondary", fallback: "Position your face within the frame. Stand in front of a neutral background where there is sufficient light.")
  }

  /// Position your face within the frame. If needed, ask someone for help.
  public static var tkEidRequestRecordSelfiePictureFrameAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_pictureFrame_alt", fallback: "Position your face within the frame. If needed, ask someone for help.")
  }

  /// Processing finished
  public static var tkEidRequestRecordSelfieProcessingFinishedAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_processingFinished_alt", fallback: "Processing finished")
  }

  /// Recording finished, processing
  public static var tkEidRequestRecordSelfieProcessingStartAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_processingStart_alt", fallback: "Recording finished, processing")
  }

  /// Record Selfie
  public static var tkEidRequestRecordSelfieTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_title", fallback: "Record Selfie")
  }

  /// Tap to start scanning.
  public static var tkEidRequestScanDocumentButtonInitialStateAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_buttonInitialState_alt", fallback: "Tap to start scanning.")
  }

  /// Tap to stop scanning.
  public static var tkEidRequestScanDocumentButtonRecordStateAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_buttonRecordState_alt", fallback: "Tap to stop scanning.")
  }

  /// Your MRZ data is being prepared and sent for validation.
  public static var tkEidRequestScanDocumentInitializationSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_initialization_secondary", fallback: "Your MRZ data is being prepared and sent for validation.")
  }

  /// Camera running, please position back of the document
  public static var tkEidRequestScanDocumentOverlayBackAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_overlay_back_alt", fallback: "Camera running, please position back of the document")
  }

  /// Camera active. Please position the document in front of the camera.
  public static var tkEidRequestScanDocumentOverlayFrontAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_overlay_front_alt", fallback: "Camera active. Please position the document in front of the camera.")
  }

  /// Scan the back side of your identity document.
  public static var tkEidRequestScanDocumentSecondPageIdCardPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_secondPage_idCard_primary", fallback: "Scan the back side of your identity document.")
  }

  /// Turn the identity document over and scan the second page.
  public static var tkEidRequestScanDocumentSecondPageIdCardSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocument_secondPage_idCard_secondary", fallback: "Turn the identity document over and scan the second page.")
  }

  /// Close
  public static var tkEidRequestScanDocumentOverviewCloseButtonTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentOverview_closeButtonTitle", fallback: "Close")
  }

  /// Expanded image of your scan
  public static var tkEidRequestScanDocumentSubmitExpandedImageAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_expandedImageAlt", fallback: "Expanded image of your scan")
  }

  /// Image of first scan
  public static var tkEidRequestScanDocumentSubmitFirstScanImageAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_firstScanImageAlt", fallback: "Image of first scan")
  }

  /// First scan
  public static var tkEidRequestScanDocumentSubmitFirstScanImageTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_firstScanImageTitle", fallback: "First scan")
  }

  /// Expand
  public static var tkEidRequestScanDocumentSubmitScanImageExpandButtonAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_scanImage_expandButton_alt", fallback: "Expand")
  }

  /// Image of second scan
  public static var tkEidRequestScanDocumentSubmitSecondScanImageAlt: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_secondScanImageAlt", fallback: "Image of second scan")
  }

  /// Second scan
  public static var tkEidRequestScanDocumentSubmitSecondScanImageTitle: String {
    L10n.tr("Localizable", "tk_eidRequest_scanDocumentSubmit_secondScanImageTitle", fallback: "Second scan")
  }

  /// Data is being transmitted…
  public static var tkEidRequestSubmitDocumentsPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_submitDocuments_primary", fallback: "Data is being transmitted…")
  }

  /// Your data is being processed and will be validated shortly.
  public static var tkEidRequestSubmitDocumentsSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_submitDocuments_secondary", fallback: "Your data is being processed and will be validated shortly.")
  }

  /// Something went wrong.
  public static var tkEidRequestSubmitErrorPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_submitError_primary", fallback: "Something went wrong.")
  }

  /// Retry
  public static var tkEidRequestSubmitErrorPrimaryButton: String {
    L10n.tr("Localizable", "tk_eidRequest_submitError_primaryButton", fallback: "Retry")
  }

  /// No valid document detected. Keep the device steady and make sure the document is fully visible and free of reflections.
  public static var tkEidRequestSubmitErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_submitError_secondary", fallback: "No valid document detected. Keep the device steady and make sure the document is fully visible and free of reflections.")
  }

  /// Help & FAQ
  public static var tkEidRequestSubmitErrorTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_submitError_tertiary", fallback: "Help & FAQ")
  }

  /// https://swiyu.admin.ch/en
  public static var tkEidRequestSubmitErrorTertiaryLink: String {
    L10n.tr("Localizable", "tk_eidRequest_submitError_tertiaryLink", fallback: "https://swiyu.admin.ch/en")
  }

  /// Restart
  public static var tkEidRequestTimeoutButtonRestart: String {
    L10n.tr("Localizable", "tk_eidRequest_timeout_button_restart", fallback: "Restart")
  }

  /// Session expired
  public static var tkEidRequestTimeoutPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_timeout_primary", fallback: "Session expired")
  }

  /// To protect your informations, we had to end your session.
  /// You can restart it and continue your e-ID verification process.
  public static var tkEidRequestTimeoutSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_timeout_secondary", fallback: "To protect your informations, we had to end your session.\nYou can restart it and continue your e-ID verification process.")
  }

  /// You cannot start the online auto verification due to errors on your list of paired devices.
  public static var tkEidRequestWalletPairingInvalidPairingCountErrorSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_invalidPairingCount_error_secondary", fallback: "You cannot start the online auto verification due to errors on your list of paired devices.")
  }

  /// Wallet paired successfully
  public static var tkEidRequestWalletPairingNotificationSuccess: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_notification_success", fallback: "Wallet paired successfully")
  }

  /// Riprova
  public static var tkEidRequestWalletPairingOfferRejectedButtonPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_offer_rejected_button_primary", fallback: "Riprova")
  }

  /// Something went wrong
  public static var tkEidRequestWalletPairingOfferRejectedPrimary: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_offer_rejected_primary", fallback: "Something went wrong")
  }

  /// The device could not be paired due to an unexpected error. Please try again or contact support.
  public static var tkEidRequestWalletPairingOfferRejectedSecondary: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_offer_rejected_secondary", fallback: "The device could not be paired due to an unexpected error. Please try again or contact support.")
  }

  /// Help & FAQ
  public static var tkEidRequestWalletPairingOfferRejectedTertiary: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_offer_rejected_tertiary", fallback: "Help & FAQ")
  }

  /// https://swiyu.admin.ch/en/help
  public static var tkEidRequestWalletPairingOfferRejectedTertiaryLink: String {
    L10n.tr("Localizable", "tk_eidRequest_walletPairing_offer_rejected_tertiary_link", fallback: "https://swiyu.admin.ch/en/help")
  }

  /// Backup could not be created
  public static var tkErrorBackupCreationPrimary: String {
    L10n.tr("Localizable", "tk_error_backupCreation_primary", fallback: "Backup could not be created")
  }

  /// Something went wrong while creating your backup. Please try again.
  public static var tkErrorBackupCreationSecondary: String {
    L10n.tr("Localizable", "tk_error_backupCreation_secondary", fallback: "Something went wrong while creating your backup. Please try again.")
  }

  /// Please check your internet connection or try again later
  public static var tkErrorConnectionproblemBody: String {
    L10n.tr("Localizable", "tk_error_connectionproblem_body", fallback: "Please check your internet connection or try again later")
  }

  /// Connection problems
  public static var tkErrorConnectionproblemTitle: String {
    L10n.tr("Localizable", "tk_error_connectionproblem_title", fallback: "Connection problems")
  }

  /// Try again
  public static var tkErrorGenericButtonPrimary: String {
    L10n.tr("Localizable", "tk_error_generic_button_primary", fallback: "Try again")
  }

  /// Help & FAQ
  public static var tkErrorGenericHelpLinkLabel: String {
    L10n.tr("Localizable", "tk_error_generic_helpLink_label", fallback: "Help & FAQ")
  }

  /// https://swiyu.admin.ch/en/help
  public static var tkErrorGenericHelpLinkValue: String {
    L10n.tr("Localizable", "tk_error_generic_helpLink_value", fallback: "https://swiyu.admin.ch/en/help")
  }

  /// Something went wrong
  public static var tkErrorGenericPrimary: String {
    L10n.tr("Localizable", "tk_error_generic_primary", fallback: "Something went wrong")
  }

  /// We’re unable to complete your request right now. This might be due to a temporary connection or system issue.
  public static var tkErrorGenericSecondary: String {
    L10n.tr("Localizable", "tk_error_generic_secondary", fallback: "We’re unable to complete your request right now. This might be due to a temporary connection or system issue.")
  }

  /// Request blocked
  public static var tkErrorGovernanceErrorPrimary: String {
    L10n.tr("Localizable", "tk_error_governance_error_primary", fallback: "Request blocked")
  }

  /// For your safety, this request has been blocked. It doesn’t meet our platform guidelines.
  public static var tkErrorGovernanceErrorSecondary: String {
    L10n.tr("Localizable", "tk_error_governance_error_secondary", fallback: "For your safety, this request has been blocked. It doesn’t meet our platform guidelines.")
  }

  /// This check cannot be perfomed.
  public static var tkErrorInvalidrequestBody: String {
    L10n.tr("Localizable", "tk_error_invalidrequest_body", fallback: "This check cannot be perfomed.")
  }

  /// Invalid check
  public static var tkErrorInvalidrequestTitle: String {
    L10n.tr("Localizable", "tk_error_invalidrequest_title", fallback: "Invalid check")
  }

  /// This credential cannot be added to the swiyu Wallet.
  public static var tkErrorInvitationcredentialBody: String {
    L10n.tr("Localizable", "tk_error_invitationcredential_body", fallback: "This credential cannot be added to the swiyu Wallet.")
  }

  /// Invalid credential
  public static var tkErrorInvitationcredentialTitle: String {
    L10n.tr("Localizable", "tk_error_invitationcredential_title", fallback: "Invalid credential")
  }

  /// There is no matching credential in your swiyu Wallet.
  public static var tkErrorNosuchcredentialBody: String {
    L10n.tr("Localizable", "tk_error_nosuchcredential_body", fallback: "There is no matching credential in your swiyu Wallet.")
  }

  /// No matching credential available
  public static var tkErrorNosuchcredentialTitle: String {
    L10n.tr("Localizable", "tk_error_nosuchcredential_title", fallback: "No matching credential available")
  }

  /// This issuer is not registered.
  public static var tkErrorNotregisteredBody: String {
    L10n.tr("Localizable", "tk_error_notregistered_body", fallback: "This issuer is not registered.")
  }

  /// Unknown issuer
  public static var tkErrorNotregisteredTitle: String {
    L10n.tr("Localizable", "tk_error_notregistered_title", fallback: "Unknown issuer")
  }

  /// This QR code is no longer valid, please create a new one.
  public static var tkErrorNotusableBody: String {
    L10n.tr("Localizable", "tk_error_notusable_body", fallback: "This QR code is no longer valid, please create a new one.")
  }

  /// QR code no longer valid
  public static var tkErrorNotusableTitle: String {
    L10n.tr("Localizable", "tk_error_notusable_title", fallback: "QR code no longer valid")
  }

  /// Invalid Redirect
  public static var tkErrorRedirectUriInvalidPrimary: String {
    L10n.tr("Localizable", "tk_error_redirectUri_invalid_primary", fallback: "Invalid Redirect")
  }

  /// The redirect URL provided by the verifier is not valid
  public static var tkErrorRedirectUriInvalidSecondary: String {
    L10n.tr("Localizable", "tk_error_redirectUri_invalid_secondary", fallback: "The redirect URL provided by the verifier is not valid")
  }

  /// Try again
  public static var tkErrorViewDefaultPrimaryButton: String {
    L10n.tr("Localizable", "tk_errorView_default_primaryButton", fallback: "Try again")
  }

  /// Add credentials
  public static var tkGetBetaIdFirstUseBody: String {
    L10n.tr("Localizable", "tk_getBetaId_firstUse_body", fallback: "Add credentials")
  }

  /// Empty wallet
  public static var tkGetBetaIdFirstUseTitle: String {
    L10n.tr("Localizable", "tk_getBetaId_firstUse_title", fallback: "Empty wallet")
  }

  /// Back
  public static var tkGlobalBack: String {
    L10n.tr("Localizable", "tk_global_back", fallback: "Back")
  }

  /// https://www.bcs.admin.ch/bcs-web/?lang=EN
  public static var tkGlobalBetaidUrl: String {
    L10n.tr("Localizable", "tk_global_betaid_url", fallback: "https://www.bcs.admin.ch/bcs-web/?lang=EN")
  }

  /// Cancel
  public static var tkGlobalCancel: String {
    L10n.tr("Localizable", "tk_global_cancel", fallback: "Cancel")
  }

  /// Close
  public static var tkGlobalClose: String {
    L10n.tr("Localizable", "tk_global_close", fallback: "Close")
  }

  /// Close details
  public static var tkGlobalClosedetailsAlt: String {
    L10n.tr("Localizable", "tk_global_closedetails_alt", fallback: "Close details")
  }

  /// Next
  public static var tkGlobalContinue: String {
    L10n.tr("Localizable", "tk_global_continue", fallback: "Next")
  }

  /// Delete
  public static var tkGlobalDelete: String {
    L10n.tr("Localizable", "tk_global_delete", fallback: "Delete")
  }

  /// Empty
  public static var tkGlobalEmpty: String {
    L10n.tr("Localizable", "tk_global_empty", fallback: "Empty")
  }

  /// Link leaves the app
  public static var tkGlobalExternalLinkHint: String {
    L10n.tr("Localizable", "tk_global_externalLink_hint", fallback: "Link leaves the app")
  }

  /// Finish
  public static var tkGlobalFinish: String {
    L10n.tr("Localizable", "tk_global_finish", fallback: "Finish")
  }

  /// Password is hidden. Show password.
  public static var tkGlobalInvisibleAlt: String {
    L10n.tr("Localizable", "tk_global_invisible_alt", fallback: "Password is hidden. Show password.")
  }

  /// Login
  public static var tkGlobalLoginPrimarybutton: String {
    L10n.tr("Localizable", "tk_global_login_primarybutton", fallback: "Login")
  }

  /// More options
  public static var tkGlobalMoreoptionsAlt: String {
    L10n.tr("Localizable", "tk_global_moreoptions_alt", fallback: "More options")
  }

  /// No thanks
  public static var tkGlobalNo: String {
    L10n.tr("Localizable", "tk_global_no", fallback: "No thanks")
  }

  /// Please wait
  public static var tkGlobalPleasewait: String {
    L10n.tr("Localizable", "tk_global_pleasewait", fallback: "Please wait")
  }

  /// Scan
  public static var tkGlobalScanPrimarybutton: String {
    L10n.tr("Localizable", "tk_global_scan_primarybutton", fallback: "Scan")
  }

  /// Scan QR Code
  public static var tkGlobalScanPrimarybuttonAlt: String {
    L10n.tr("Localizable", "tk_global_scan_primarybutton_alt", fallback: "Scan QR Code")
  }

  /// Sensitive
  public static var tkGlobalSensitiveData: String {
    L10n.tr("Localizable", "tk_global_sensitiveData", fallback: "Sensitive")
  }

  /// Sensitive information
  public static var tkGlobalSensitiveDataAlt: String {
    L10n.tr("Localizable", "tk_global_sensitiveData_alt", fallback: "Sensitive information")
  }

  /// Sensitive information
  public static var tkGlobalSensitiveDataHint: String {
    L10n.tr("Localizable", "tk_global_sensitiveData_hint", fallback: "Sensitive information")
  }

  /// Still loading
  public static var tkGlobalStillworking: String {
    L10n.tr("Localizable", "tk_global_stillworking", fallback: "Still loading")
  }

  /// https://apps.apple.com/ch/app/swiyu/id6737259614
  public static var tkGlobalStoreLink: String {
    L10n.tr("Localizable", "tk_global_store_link", fallback: "https://apps.apple.com/ch/app/swiyu/id6737259614")
  }

  /// Password is visible. Hide password.
  public static var tkGlobalVisibleAlt: String {
    L10n.tr("Localizable", "tk_global_visible_alt", fallback: "Password is visible. Hide password.")
  }

  /// Welcome back
  public static var tkGlobalWelcomeback: String {
    L10n.tr("Localizable", "tk_global_welcomeback", fallback: "Welcome back")
  }

  /// DID, StatusList or Trust Statements are not in PROD environment
  public static var tkGovErrorInvalidEnvironmentDescription: String {
    L10n.tr("Localizable", "tk_gov_error_invalidEnvironment_description", fallback: "DID, StatusList or Trust Statements are not in PROD environment")
  }

  /// DID or StatusList is not hosted on a swiyu registry
  public static var tkGovErrorUnknownRegistryDescription: String {
    L10n.tr("Localizable", "tk_gov_error_unknownRegistry_description", fallback: "DID or StatusList is not hosted on a swiyu registry")
  }

  /// Close
  public static var tkHomeAnnouncementCloseButton: String {
    L10n.tr("Localizable", "tk_home_announcement_close_button", fallback: "Close")
  }

  /// Get more information
  public static var tkHomeAnnouncementMoreInfoButton: String {
    L10n.tr("Localizable", "tk_home_announcement_moreInfo_button", fallback: "Get more information")
  }

  /// All test credentials, including Beta-IDs, have been removed from swiyu Wallet. Testing is no longer available in this app.
  public static var tkHomeAnnouncementTestCredentialsRemovedBody: String {
    L10n.tr("Localizable", "tk_home_announcement_testCredentialsRemoved_body", fallback: "All test credentials, including Beta-IDs, have been removed from swiyu Wallet. Testing is no longer available in this app.")
  }

  /// All test credentials, including Beta-IDs, have been removed from swiyu Wallet. Testing is no longer available in this app.
  ///
  /// For testing purposes, use the dedicated swiyu Sandbox Wallet app.
  public static var tkHomeAnnouncementTestCredentialsRemovedDetailBody: String {
    L10n.tr("Localizable", "tk_home_announcement_testCredentialsRemoved_detailBody", fallback: "All test credentials, including Beta-IDs, have been removed from swiyu Wallet. Testing is no longer available in this app.\n\nFor testing purposes, use the dedicated swiyu Sandbox Wallet app.")
  }

  /// Test credentials removed
  public static var tkHomeAnnouncementTestCredentialsRemovedDetailTitle: String {
    L10n.tr("Localizable", "tk_home_announcement_testCredentialsRemoved_detailTitle", fallback: "Test credentials removed")
  }

  /// Test credentials removed
  public static var tkHomeAnnouncementTestCredentialsRemovedTitle: String {
    L10n.tr("Localizable", "tk_home_announcement_testCredentialsRemoved_title", fallback: "Test credentials removed")
  }

  /// swiyu Wallet home screen
  public static var tkHomeHomescreenAlt: String {
    L10n.tr("Localizable", "tk_home_homescreen_alt", fallback: "swiyu Wallet home screen")
  }

  /// Refresh
  public static var tkHomeHomescreenEmptyStateButton: String {
    L10n.tr("Localizable", "tk_home_homescreen_emptyState_button", fallback: "Refresh")
  }

  /// Credential has been added.
  public static var tkHomeNotificationCredentialAccepted: String {
    L10n.tr("Localizable", "tk_home_notification_credential_accepted", fallback: "Credential has been added.")
  }

  /// Credential has been declined.
  public static var tkHomeNotificationCredentialDeclined: String {
    L10n.tr("Localizable", "tk_home_notification_credential_declined", fallback: "Credential has been declined.")
  }

  /// Credential has been deleted.
  public static var tkHomeNotificationCredentialDeleted: String {
    L10n.tr("Localizable", "tk_home_notification_credential_deleted", fallback: "Credential has been deleted.")
  }

  /// Wallet
  public static var tkHomeTitle: String {
    L10n.tr("Localizable", "tk_home_title", fallback: "Wallet")
  }

  /// Authorised issuance
  public static var tkIssuerLegitimate: String {
    L10n.tr("Localizable", "tk_issuer_legitimate", fallback: "Authorised issuance")
  }

  /// Unknown
  public static var tkIssuerNotInSystem: String {
    L10n.tr("Localizable", "tk_issuer_notInSystem", fallback: "Unknown")
  }

  /// Not authorised issuance
  public static var tkIssuerNotLegitimate: String {
    L10n.tr("Localizable", "tk_issuer_notLegitimate", fallback: "Not authorised issuance")
  }

  /// Not verified
  public static var tkIssuerNotTrusted: String {
    L10n.tr("Localizable", "tk_issuer_notTrusted", fallback: "Not verified")
  }

  /// Verified
  public static var tkIssuerTrusted: String {
    L10n.tr("Localizable", "tk_issuer_trusted", fallback: "Verified")
  }

  /// Preparing your camera...
  public static var tkLoaderInitializationPrimary: String {
    L10n.tr("Localizable", "tk_loader_initialization_primary", fallback: "Preparing your camera...")
  }

  /// Please wait while we set everything up.
  public static var tkLoaderInitializationSecondary: String {
    L10n.tr("Localizable", "tk_loader_initialization_secondary", fallback: "Please wait while we set everything up.")
  }

  /// Enter password
  public static var tkLoginFacenotrecognised2Body: String {
    L10n.tr("Localizable", "tk_login_facenotrecognised2_body", fallback: "Enter password")
  }

  /// Forgotten your password?
  public static var tkLoginLockedSecondarybuttonText: String {
    L10n.tr("Localizable", "tk_login_locked_secondarybutton_text", fallback: "Forgotten your password?")
  }

  /// https://swiyu.admin.ch/en/help
  public static var tkLoginLockedSecondarybuttonValue: String {
    L10n.tr("Localizable", "tk_login_locked_secondarybutton_value", fallback: "https://swiyu.admin.ch/en/help")
  }

  /// The swiyu Wallet is currently not available. Please try again later.
  public static var tkLoginLockedTitle: String {
    L10n.tr("Localizable", "tk_login_locked_title", fallback: "The swiyu Wallet is currently not available. Please try again later.")
  }

  /// Enter swiyu app password
  public static var tkLoginPasswordAlt: String {
    L10n.tr("Localizable", "tk_login_password_alt", fallback: "Enter swiyu app password")
  }

  /// The swiyu Wallet is locked
  public static var tkLoginVariantBody: String {
    L10n.tr("Localizable", "tk_login_variant_body", fallback: "The swiyu Wallet is locked")
  }

  /// During a data request, more information about me was requested than necessary.
  public static var tkNonComplianceListExcessiveDataBody: String {
    L10n.tr("Localizable", "tk_nonCompliance_list_excessiveData_body", fallback: "During a data request, more information about me was requested than necessary.")
  }

  /// Excessive data request
  public static var tkNonComplianceListExcessiveDataTitle: String {
    L10n.tr("Localizable", "tk_nonCompliance_list_excessiveData_title", fallback: "Excessive data request")
  }

  /// Attention: Until the official launch of swiyu, reports will not be reviewed, and verifiers will therefore not be sanctioned for misconduct.
  /// The categories are not final yet.
  public static var tkNonComplianceListFooter: String {
    L10n.tr("Localizable", "tk_nonCompliance_list_footer", fallback: "Attention: Until the official launch of swiyu, reports will not be reviewed, and verifiers will therefore not be sanctioned for misconduct.\nThe categories are not final yet.")
  }

  /// What would you like to report?
  public static var tkNonComplianceListTitle: String {
    L10n.tr("Localizable", "tk_nonCompliance_list_title", fallback: "What would you like to report?")
  }

  /// Reported
  public static var tkNonComplianceReasonFallback: String {
    L10n.tr("Localizable", "tk_nonCompliance_reason_fallback", fallback: "Reported")
  }

  /// You are reporting this organization
  public static var tkNonComplianceReportFormActorFooter: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_actor_footer", fallback: "You are reporting this organization")
  }

  /// Providing your email address is optional and it will only be used to communicate about the case.
  public static var tkNonComplianceReportFormContactFooter: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_contact_footer", fallback: "Providing your email address is optional and it will only be used to communicate about the case.")
  }

  /// name@example.ch
  public static var tkNonComplianceReportFormContactPlaceholder: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_contact_placeholder", fallback: "name@example.ch")
  }

  /// Email contact (optional)
  public static var tkNonComplianceReportFormContactTitle: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_contact_title", fallback: "Email contact (optional)")
  }

  /// Please enter a valid email address
  public static var tkNonComplianceReportFormContactValidation: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_contact_validation", fallback: "Please enter a valid email address")
  }

  /// Please write at least 20 characters.
  public static var tkNonComplianceReportFormDescriptionFooter: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_footer", fallback: "Please write at least 20 characters.")
  }

  /// Please write a maximum of 500 characters.
  public static var tkNonComplianceReportFormDescriptionMaxCharacterFooter: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_maxCharacter_footer", fallback: "Please write a maximum of 500 characters.")
  }

  /// Please describe the incident as precisely as possible…
  public static var tkNonComplianceReportFormDescriptionPlaceholder: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_placeholder", fallback: "Please describe the incident as precisely as possible…")
  }

  /// Save
  public static var tkNonComplianceReportFormDescriptionSaveButton: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_save_button", fallback: "Save")
  }

  /// Description*
  public static var tkNonComplianceReportFormDescriptionTitle: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_title", fallback: "Description*")
  }

  /// Description mandatory
  public static var tkNonComplianceReportFormDescriptionTitleAlt: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_title_alt", fallback: "Description mandatory")
  }

  /// Report
  public static var tkNonComplianceReportFormReportSectionTitle: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_reportSection_title", fallback: "Report")
  }

  /// Show more tips
  public static var tkNonComplianceReportInfoMoreInformationLinkText: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_info_moreInformation_link_text", fallback: "Show more tips")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement
  public static var tkNonComplianceReportInfoMoreInformationLinkValue: String {
    L10n.tr("Localizable", "tk_nonCompliance_report_info_moreInformation_link_value", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement")
  }

  /// Allow
  public static var tkOnboardingAnalyticsButtonPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_button_primary", fallback: "Allow")
  }

  /// Do not allow
  public static var tkOnboardingAnalyticsButtonSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_button_secondary", fallback: "Do not allow")
  }

  /// Contribute anonymously to improving the app
  public static var tkOnboardingAnalyticsPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_primary", fallback: "Contribute anonymously to improving the app")
  }

  /// Take advantage of an app tailored to your needs. Do you want to share your anonymous user data with the development team in return?
  public static var tkOnboardingAnalyticsSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_secondary", fallback: "Take advantage of an app tailored to your needs. Do you want to share your anonymous user data with the development team in return?")
  }

  /// Data protection and security
  public static var tkOnboardingAnalyticsTertiaryLinkText: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_tertiary_link_text", fallback: "Data protection and security")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement
  public static var tkOnboardingAnalyticsTertiaryLinkValue: String {
    L10n.tr("Localizable", "tk_onboarding_analytics_tertiary_link_value", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-privacy-statement")
  }

  /// You can still use your password if biometric authentication does not work.
  public static var tkOnboardingBiometricsPermissionReason: String {
    L10n.tr("Localizable", "tk_onboarding_biometricsPermission_reason", fallback: "You can still use your password if biometric authentication does not work.")
  }

  /// All set up
  public static var tkOnboardingDonePrimary: String {
    L10n.tr("Localizable", "tk_onboarding_done_primary", fallback: "All set up")
  }

  /// Your swiyu Wallet is now optimally protected against unauthorized access.
  public static var tkOnboardingDoneSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_done_secondary", fallback: "Your swiyu Wallet is now optimally protected against unauthorized access.")
  }

  /// Try again
  public static var tkOnboardingDoneErrorButtonPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_doneError_button_primary", fallback: "Try again")
  }

  /// Something went wrong
  public static var tkOnboardingDoneErrorPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_doneError_primary", fallback: "Something went wrong")
  }

  /// We are currently unable to provide the app. Please try again later.
  public static var tkOnboardingDoneErrorSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_doneError_secondary", fallback: "We are currently unable to provide the app. Please try again later.")
  }

  /// Overview of your activities
  public static var tkOnboardingIntroductionStepActivitiesPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_activities_primary", fallback: "Overview of your activities")
  }

  /// Keep track of all credentials you have received and the data you have shared. This data is stored only locally on your phone, and you can disable this feature at any time in the settings
  public static var tkOnboardingIntroductionStepActivitiesSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_activities_secondary", fallback: "Keep track of all credentials you have received and the data you have shared. This data is stored only locally on your phone, and you can disable this feature at any time in the settings")
  }

  /// Never forget your ID card again.
  public static var tkOnboardingIntroductionStepNeverForgetPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_neverForget_primary", fallback: "Never forget your ID card again.")
  }

  /// Thanks to the swiyu Wallet, you always carry your identity documents with you on your mobile phone.
  public static var tkOnboardingIntroductionStepNeverForgetSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_neverForget_secondary", fallback: "Thanks to the swiyu Wallet, you always carry your identity documents with you on your mobile phone.")
  }

  /// Start
  public static var tkOnboardingIntroductionStepSecurityButtonPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_security_button_primary", fallback: "Start")
  }

  /// Securely store digital credentials
  public static var tkOnboardingIntroductionStepSecurityPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_security_primary", fallback: "Securely store digital credentials")
  }

  /// Welcome to the onboarding of the swiyu Wallet
  public static var tkOnboardingIntroductionStepSecurityScreenAlt: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_security_screen_alt", fallback: "Welcome to the onboarding of the swiyu Wallet")
  }

  /// Your identity data is encrypted and stored locally in the swiyu Wallet on your mobile phone.
  public static var tkOnboardingIntroductionStepSecuritySecondary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_security_secondary", fallback: "Your identity data is encrypted and stored locally in the swiyu Wallet on your mobile phone.")
  }

  /// Your data belongs to you
  public static var tkOnboardingIntroductionStepYourDataPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_yourData_primary", fallback: "Your data belongs to you")
  }

  /// You control who can verify your data and when.
  /// Without consent, there is no access.
  public static var tkOnboardingIntroductionStepYourDataSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_yourData_secondary", fallback: "You control who can verify your data and when.\nWithout consent, there is no access.")
  }

  /// More about decentralized data storage
  public static var tkOnboardingIntroductionStepYourDataTertiaryLinkText: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_yourData_tertiary_link_text", fallback: "More about decentralized data storage")
  }

  /// https://swiyu.admin.ch/en/security-and-data-protection
  public static var tkOnboardingIntroductionStepYourDataTertiaryLinkValue: String {
    L10n.tr("Localizable", "tk_onboarding_introductionStep_yourData_tertiary_link_value", fallback: "https://swiyu.admin.ch/en/security-and-data-protection")
  }

  /// Enter swiyu app password
  public static var tkOnboardingPasswordInputAlt: String {
    L10n.tr("Localizable", "tk_onboarding_password_input_alt", fallback: "Enter swiyu app password")
  }

  /// Password
  public static var tkOnboardingPasswordInputPlaceholder: String {
    L10n.tr("Localizable", "tk_onboarding_password_input_placeholder", fallback: "Password")
  }

  /// Password must be at least 6 characters
  public static var tkOnboardingPasswordInputSubtitle: String {
    L10n.tr("Localizable", "tk_onboarding_password_input_subtitle", fallback: "Password must be at least 6 characters")
  }

  /// Enter password
  public static var tkOnboardingPasswordTitle: String {
    L10n.tr("Localizable", "tk_onboarding_password_title", fallback: "Enter password")
  }

  /// Enter swiyu app password
  public static var tkOnboardingPasswordConfirmationInputAlt: String {
    L10n.tr("Localizable", "tk_onboarding_passwordConfirmation_input_alt", fallback: "Enter swiyu app password")
  }

  /// Confirm the password you just set
  public static var tkOnboardingPasswordConfirmationInputNote: String {
    L10n.tr("Localizable", "tk_onboarding_passwordConfirmation_input_note", fallback: "Confirm the password you just set")
  }

  /// Confirm password
  public static var tkOnboardingPasswordConfirmationInputPlaceholder: String {
    L10n.tr("Localizable", "tk_onboarding_passwordConfirmation_input_placeholder", fallback: "Confirm password")
  }

  /// Confirm password
  public static var tkOnboardingPasswordConfirmationTitle: String {
    L10n.tr("Localizable", "tk_onboarding_passwordConfirmation_title", fallback: "Confirm password")
  }

  /// Create password
  public static var tkOnboardingPasswordIntroductionButtonPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_passwordIntroduction_button_primary", fallback: "Create password")
  }

  /// Secure app with a password
  public static var tkOnboardingPasswordIntroductionPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_passwordIntroduction_primary", fallback: "Secure app with a password")
  }

  /// Protect your app from unauthorised access.
  public static var tkOnboardingPasswordIntroductionSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_passwordIntroduction_secondary", fallback: "Protect your app from unauthorised access.")
  }

  /// Please wait…
  public static var tkOnboardingSetupPrimary: String {
    L10n.tr("Localizable", "tk_onboarding_setup_primary", fallback: "Please wait…")
  }

  /// Your settings are being applied. This may take up to 30 seconds.
  public static var tkOnboardingSetupSecondary: String {
    L10n.tr("Localizable", "tk_onboarding_setup_secondary", fallback: "Your settings are being applied. This may take up to 30 seconds.")
  }

  /// Select credential
  public static var tkPresentCompatibleCredentialsPrimary: String {
    L10n.tr("Localizable", "tk_present_compatibleCredentials_primary", fallback: "Select credential")
  }

  /// There is no credential in your swiyu Wallet yet
  public static var tkPresentCredentialNotFoundBody: String {
    L10n.tr("Localizable", "tk_present_credentialNotFound_body", fallback: "There is no credential in your swiyu Wallet yet")
  }

  /// No matching credential available
  public static var tkPresentCredentialNotFoundTitle: String {
    L10n.tr("Localizable", "tk_present_credentialNotFound_title", fallback: "No matching credential available")
  }

  /// Transaction_data is not supported
  public static var tkPresentErrorInvalidTransactionDataSecondary: String {
    L10n.tr("Localizable", "tk_present_error_invalidTransactionData_secondary", fallback: "Transaction_data is not supported")
  }

  /// Error
  public static var tkPresentErrorPrimary: String {
    L10n.tr("Localizable", "tk_present_error_primary", fallback: "Error")
  }

  /// The swiyu Wallet did not accept the authorization request
  public static var tkPresentErrorSecondary: String {
    L10n.tr("Localizable", "tk_present_error_secondary", fallback: "The swiyu Wallet did not accept the authorization request")
  }

  /// verifier is not legit to request a VC with a protected claim (aka AHV) - missing/invalid pvaTS
  public static var tkPresentErrorUnauthorizedVerificationSecondary: String {
    L10n.tr("Localizable", "tk_present_error_unauthorizedVerification_secondary", fallback: "verifier is not legit to request a VC with a protected claim (aka AHV) - missing/invalid pvaTS")
  }

  /// Invalid/missing identity trust statement, verifier could not be verified
  public static var tkPresentErrorUnverifiedVerifierSecondary: String {
    L10n.tr("Localizable", "tk_present_error_unverifiedVerifier_secondary", fallback: "Invalid/missing identity trust statement, verifier could not be verified")
  }

  /// Verification aborted
  public static var tkPresentResultCanceledVerificationPrimary: String {
    L10n.tr("Localizable", "tk_present_result_canceledVerification_primary", fallback: "Verification aborted")
  }

  /// No data was transmitted.
  public static var tkPresentResultCanceledVerificationSecondary: String {
    L10n.tr("Localizable", "tk_present_result_canceledVerification_secondary", fallback: "No data was transmitted.")
  }

  /// Confirmation
  public static var tkPresentResultConfirmAlt: String {
    L10n.tr("Localizable", "tk_present_result_confirm_alt", fallback: "Confirmation")
  }

  /// Your credential has been successfully submitted and is being verified
  public static var tkPresentResultDataTransmittedBody: String {
    L10n.tr("Localizable", "tk_present_result_data_transmitted_body", fallback: "Your credential has been successfully submitted and is being verified")
  }

  /// Your data has been submitted.
  public static var tkPresentResultDataTransmittedTitle: String {
    L10n.tr("Localizable", "tk_present_result_data_transmitted_title", fallback: "Your data has been submitted.")
  }

  /// Data not submitted
  public static var tkPresentResultDeclinedPrimary: String {
    L10n.tr("Localizable", "tk_present_result_declined_primary", fallback: "Data not submitted")
  }

  /// Try again
  public static var tkPresentResultErrorButtonRetry: String {
    L10n.tr("Localizable", "tk_present_result_error_button_retry", fallback: "Try again")
  }

  /// Oops, something went wrong!
  public static var tkPresentResultErrorPrimary: String {
    L10n.tr("Localizable", "tk_present_result_error_primary", fallback: "Oops, something went wrong!")
  }

  /// Please try again
  public static var tkPresentResultErrorSecondary: String {
    L10n.tr("Localizable", "tk_present_result_error_secondary", fallback: "Please try again")
  }

  /// The verification of the transferred data was not successful.
  public static var tkPresentResultInvalidCredentialPrimary: String {
    L10n.tr("Localizable", "tk_present_result_invalidCredential_primary", fallback: "The verification of the transferred data was not successful.")
  }

  /// Please check the validity of your credential.
  public static var tkPresentResultInvalidCredentialSecondary: String {
    L10n.tr("Localizable", "tk_present_result_invalidCredential_secondary", fallback: "Please check the validity of your credential.")
  }

  /// Your data has been successfully submitted.
  public static var tkPresentResultSuccessPrimary: String {
    L10n.tr("Localizable", "tk_present_result_success_primary", fallback: "Your data has been successfully submitted.")
  }

  /// Warning
  public static var tkPresentResultWarningAlt: String {
    L10n.tr("Localizable", "tk_present_result_warning_alt", fallback: "Warning")
  }

  /// Your credential is expired.
  public static var tkPresentReviewBusinessExpiryWarningPrimary: String {
    L10n.tr("Localizable", "tk_present_review_businessExpiryWarning_primary", fallback: "Your credential is expired.")
  }

  /// Your credential is expired. Would you like to share the information anyway?
  public static var tkPresentReviewBusinessExpiryWarningSecondary: String {
    L10n.tr("Localizable", "tk_present_review_businessExpiryWarning_secondary", fallback: "Your credential is expired. Would you like to share the information anyway?")
  }

  /// Share data
  public static var tkPresentReviewConfirmPresentationButtonPrimary: String {
    L10n.tr("Localizable", "tk_present_review_confirmPresentation_button_primary", fallback: "Share data")
  }

  /// Decline data sharing
  public static var tkPresentReviewConfirmPresentationButtonSecondary: String {
    L10n.tr("Localizable", "tk_present_review_confirmPresentation_button_secondary", fallback: "Decline data sharing")
  }

  /// Requested data
  public static var tkPresentReviewCredentialDataSectionPrimary: String {
    L10n.tr("Localizable", "tk_present_review_credential_dataSection_primary", fallback: "Requested data")
  }

  /// Please wait
  public static var tkPresentReviewLoading: String {
    L10n.tr("Localizable", "tk_present_review_loading", fallback: "Please wait")
  }

  /// Please wait. Your information is being sent.
  public static var tkPresentReviewLoadingAlt: String {
    L10n.tr("Localizable", "tk_present_review_loading_alt", fallback: "Please wait. Your information is being sent.")
  }

  /// This profile has been reported
  public static var tkPresentReviewNonCompliantActorWarningPrimary: String {
    L10n.tr("Localizable", "tk_present_review_nonCompliantActorWarning_primary", fallback: "This profile has been reported")
  }

  /// Would you like to share the information anyway?
  public static var tkPresentReviewNonCompliantActorWarningSecondary: String {
    L10n.tr("Localizable", "tk_present_review_nonCompliantActorWarning_secondary", fallback: "Would you like to share the information anyway?")
  }

  /// Allow
  public static var tkPresentReviewPrimaryButton: String {
    L10n.tr("Localizable", "tk_present_review_primaryButton", fallback: "Allow")
  }

  /// Submit data
  public static var tkPresentReviewPrimaryButtonAlt: String {
    L10n.tr("Localizable", "tk_present_review_primaryButton_alt", fallback: "Submit data")
  }

  /// Decline
  public static var tkPresentReviewSecondaryButton: String {
    L10n.tr("Localizable", "tk_present_review_secondaryButton", fallback: "Decline")
  }

  /// Decline Request
  public static var tkPresentReviewSecondaryButtonAlt: String {
    L10n.tr("Localizable", "tk_present_review_secondaryButton_alt", fallback: "Decline Request")
  }

  /// Please log in with your password
  public static var tkPresentReviewSessionTimeoutBody: String {
    L10n.tr("Localizable", "tk_present_review_sessionTimeout_body", fallback: "Please log in with your password")
  }

  /// Login
  public static var tkPresentReviewSessionTimeoutPrimaryButton: String {
    L10n.tr("Localizable", "tk_present_review_sessionTimeout_primaryButton", fallback: "Login")
  }

  /// Session timeout
  public static var tkPresentReviewSessionTimeoutTitle: String {
    L10n.tr("Localizable", "tk_present_review_sessionTimeout_title", fallback: "Session timeout")
  }

  /// Your credential is suspended.
  public static var tkPresentReviewSuspendedWarningPrimary: String {
    L10n.tr("Localizable", "tk_present_review_suspendedWarning_primary", fallback: "Your credential is suspended.")
  }

  /// Your credential is suspended. Would you like to share the information anyway?
  public static var tkPresentReviewSuspendedWarningSecondary: String {
    L10n.tr("Localizable", "tk_present_review_suspendedWarning_secondary", fallback: "Your credential is suspended. Would you like to share the information anyway?")
  }

  /// Unregistered Request
  public static var tkPresentReviewUnregisteredRequestWarningPrimary: String {
    L10n.tr("Localizable", "tk_present_review_unregisteredRequestWarning_primary", fallback: "Unregistered Request")
  }

  /// This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.
  public static var tkPresentReviewUnregisteredRequestWarningSecondary: String {
    L10n.tr("Localizable", "tk_present_review_unregisteredRequestWarning_secondary", fallback: "This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.")
  }

  /// This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.
  public static var tkPresentUnregisteredRequestBody: String {
    L10n.tr("Localizable", "tk_present_unregisteredRequest_body", fallback: "This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.")
  }

  /// Proceed
  public static var tkPresentUnregisteredRequestPrimaryButton: String {
    L10n.tr("Localizable", "tk_present_unregisteredRequest_primaryButton", fallback: "Proceed")
  }

  /// Unregistered Request
  public static var tkPresentUnregisteredRequestTitle: String {
    L10n.tr("Localizable", "tk_present_unregisteredRequest_title", fallback: "Unregistered Request")
  }

  /// This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.
  public static var tkPresentUnregisteredRequestWarning: String {
    L10n.tr("Localizable", "tk_present_unregisteredRequest_warning", fallback: "This request is not registered in the Confederation’s system. Accepting may pose a risk to your data.")
  }

  /// Unknown verificator
  public static var tkPresentVerifierNameUnknown: String {
    L10n.tr("Localizable", "tk_present_verifier_name_unknown", fallback: "Unknown verificator")
  }

  /// Close QR code
  public static var tkProximityEngagementCloseAlt: String {
    L10n.tr("Localizable", "tk_proximity_engagement_close_alt", fallback: "Close QR code")
  }

  /// Your personal information is shared only with your consent. Only show your swiyu code to trusted parties and take a moment to check the next steps.
  public static var tkProximityEngagementPrimary: String {
    L10n.tr("Localizable", "tk_proximity_engagement_primary", fallback: "Your personal information is shared only with your consent. Only show your swiyu code to trusted parties and take a moment to check the next steps.")
  }

  /// Your swiyu QR Code
  public static var tkProximityEngagementQrCodeAltText: String {
    L10n.tr("Localizable", "tk_proximity_engagement_qrCode_altText", fallback: "Your swiyu QR Code")
  }

  /// QR code
  public static var tkProximityEngagementTab: String {
    L10n.tr("Localizable", "tk_proximity_engagement_tab", fallback: "QR code")
  }

  /// Show QR Code
  public static var tkProximityEngagementTitle: String {
    L10n.tr("Localizable", "tk_proximity_engagement_title", fallback: "Show QR Code")
  }

  /// Show QR Code
  public static var tkProximityEngagementTitleAlt: String {
    L10n.tr("Localizable", "tk_proximity_engagement_title_alt", fallback: "Show QR Code")
  }

  /// Enable push notifications in your mobile phone settings so we can notify you as soon as your request is ready.
  public static var tkPushNotificationPermissionDeniedBody: String {
    L10n.tr("Localizable", "tk_pushNotificationPermission_denied_body", fallback: "Enable push notifications in your mobile phone settings so we can notify you as soon as your request is ready.")
  }

  /// Enable push notifications in your mobile phone settings so we can notify you as soon as your request is ready.
  public static var tkPushNotificationPermissionDeniedTitle: String {
    L10n.tr("Localizable", "tk_pushNotificationPermission_denied_title", fallback: "Enable push notifications in your mobile phone settings so we can notify you as soon as your request is ready.")
  }

  /// Push notifications could not be enabled.
  /// Try again or skip this step.
  public static var tkPushNotificationPermissionErrorBody: String {
    L10n.tr("Localizable", "tk_pushNotificationPermission_error_body", fallback: "Push notifications could not be enabled.\nTry again or skip this step.")
  }

  /// Notifications could not be enabled
  public static var tkPushNotificationPermissionErrorTitle: String {
    L10n.tr("Localizable", "tk_pushNotificationPermission_error_title", fallback: "Notifications could not be enabled")
  }

  /// Close QR code scanner
  public static var tkQrscannerButtonCloseAlt: String {
    L10n.tr("Localizable", "tk_qrscanner_button_close_alt", fallback: "Close QR code scanner")
  }

  /// Camera is running. QR code is being searched via camera.
  public static var tkQrscannerCameraFeedAlt: String {
    L10n.tr("Localizable", "tk_qrscanner_camera_feed_alt", fallback: "Camera is running. QR code is being searched via camera.")
  }

  /// Camera off
  public static var tkQrscannerCameraOffAlt: String {
    L10n.tr("Localizable", "tk_qrscanner_camera_off_alt", fallback: "Camera off")
  }

  /// Flashlight off. Turn on.
  public static var tkQrscannerLightoffLabel: String {
    L10n.tr("Localizable", "tk_qrscanner_lightoff_label", fallback: "Flashlight off. Turn on.")
  }

  /// Flashlight on. Turn off.
  public static var tkQrscannerLightonLabel: String {
    L10n.tr("Localizable", "tk_qrscanner_lighton_label", fallback: "Flashlight on. Turn off.")
  }

  /// Flashlight is on
  public static var tkQrscannerLightonTitle: String {
    L10n.tr("Localizable", "tk_qrscanner_lighton_title", fallback: "Flashlight is on")
  }

  /// Close note
  public static var tkQrscannerNotificationCloseButtonAlt: String {
    L10n.tr("Localizable", "tk_qrscanner_notification_closeButton_alt", fallback: "Close note")
  }

  /// QR code scanned
  public static var tkQrscannerProcessingAlt: String {
    L10n.tr("Localizable", "tk_qrscanner_processing_alt", fallback: "QR code scanned")
  }

  /// Scan the QR code to confirm your identity or receive a document or credential.
  public static var tkQrscannerScanningBody: String {
    L10n.tr("Localizable", "tk_qrscanner_scanning_body", fallback: "Scan the QR code to confirm your identity or receive a document or credential.")
  }

  /// Scan the QR code to confirm your identity or receive a document or credential.
  ///
  /// No data is shared without consent.
  public static var tkQrscannerScanningOverlayBody: String {
    L10n.tr("Localizable", "tk_qrscanner_scanning_overlay_body", fallback: "Scan the QR code to confirm your identity or receive a document or credential.\n\nNo data is shared without consent.")
  }

  /// Scan QR code
  public static var tkQrscannerScanningTitle: String {
    L10n.tr("Localizable", "tk_qrscanner_scanning_title", fallback: "Scan QR code")
  }

  /// For security reasons, please sign in with the swiyu password.
  public static var tkQrscannerSessionTimeoutBody: String {
    L10n.tr("Localizable", "tk_qrscanner_sessionTimeout_body", fallback: "For security reasons, please sign in with the swiyu password.")
  }

  /// Login
  public static var tkQrscannerSessionTimeoutPrimaryButton: String {
    L10n.tr("Localizable", "tk_qrscanner_sessionTimeout_primaryButton", fallback: "Login")
  }

  /// Session timeout
  public static var tkQrscannerSessionTimeoutTitle: String {
    L10n.tr("Localizable", "tk_qrscanner_sessionTimeout_title", fallback: "Session timeout")
  }

  /// Securely connected – with Bluetooth
  public static var tkReceiveBluetoothPermissionPrimary: String {
    L10n.tr("Localizable", "tk_receive_bluetooth_permission_primary", fallback: "Securely connected – with Bluetooth")
  }

  /// swiyu Wallet uses Bluetooth to securely transfer encrypted data.
  public static var tkReceiveBluetoothPermissionSecondary: String {
    L10n.tr("Localizable", "tk_receive_bluetooth_permission_secondary", fallback: "swiyu Wallet uses Bluetooth to securely transfer encrypted data.")
  }

  /// Add
  public static var tkReceiveCredentialOfferButtonAccept: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_button_accept", fallback: "Add")
  }

  /// Decline
  public static var tkReceiveCredentialOfferButtonDecline: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_button_decline", fallback: "Decline")
  }

  /// Accept credential
  public static var tkReceiveCredentialOfferConfirmIssuanceButtonPrimary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_confirmIssuance_button_primary", fallback: "Accept credential")
  }

  /// Decline credential
  public static var tkReceiveCredentialOfferConfirmIssuanceButtonSecondary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_confirmIssuance_button_secondary", fallback: "Decline credential")
  }

  /// Would like to issue the following credential:
  public static var tkReceiveCredentialOfferHeaderSectionSecondary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_headerSection_secondary", fallback: "Would like to issue the following credential:")
  }

  /// This profile has been reported
  public static var tkReceiveCredentialOfferNonCompliantActorWarningPrimary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_nonCompliantActorWarning_primary", fallback: "This profile has been reported")
  }

  /// Do you want to add the credential to your wallet anyway?
  public static var tkReceiveCredentialOfferNonCompliantActorWarningSecondary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_nonCompliantActorWarning_secondary", fallback: "Do you want to add the credential to your wallet anyway?")
  }

  /// Found any incorrect data?
  public static var tkReceiveCredentialOfferWrongDataPrimary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_wrongData_primary", fallback: "Found any incorrect data?")
  }

  /// Once issued, a credential cannot be changed.
  ///
  /// If you notice an error in your data, please contact the issuer.
  /// They can issue a new, corrected credential.
  public static var tkReceiveCredentialOfferWrongDataSecondary: String {
    L10n.tr("Localizable", "tk_receive_credentialOffer_wrongData_secondary", fallback: "Once issued, a credential cannot be changed.\n\nIf you notice an error in your data, please contact the issuer.\nThey can issue a new, corrected credential.")
  }

  /// Decline credential?
  public static var tkReceiveDeclineOfferPrimary: String {
    L10n.tr("Localizable", "tk_receive_declineOffer_primary", fallback: "Decline credential?")
  }

  /// Decline credential
  public static var tkReceiveDeclineOfferPrimaryButton: String {
    L10n.tr("Localizable", "tk_receive_declineOffer_primaryButton", fallback: "Decline credential")
  }

  /// A rejected credential cannot be added to the swiyu Wallet.
  /// If you decline it, you must request a new one from the issuer.
  public static var tkReceiveDeclineOfferSecondary: String {
    L10n.tr("Localizable", "tk_receive_declineOffer_secondary", fallback: "A rejected credential cannot be added to the swiyu Wallet.\nIf you decline it, you must request a new one from the issuer.")
  }

  /// Accessibility Declaration
  public static var tkSettingsAccessibilityDeclarationLinkText: String {
    L10n.tr("Localizable", "tk_settings_accessibility_declaration_link_text", fallback: "Accessibility Declaration")
  }

  /// https://swiyu.admin.ch/en/accessibility-in-the-federal-administration
  public static var tkSettingsAccessibilityDeclarationLinkValue: String {
    L10n.tr("Localizable", "tk_settings_accessibility_declaration_link_value", fallback: "https://swiyu.admin.ch/en/accessibility-in-the-federal-administration")
  }

  /// Report Accessibility Issue
  public static var tkSettingsAccessibilityReportIssueLinkText: String {
    L10n.tr("Localizable", "tk_settings_accessibility_reportIssue_link_text", fallback: "Report Accessibility Issue")
  }

  /// https://forms.eid.admin.ch/
  public static var tkSettingsAccessibilityReportIssueLinkValue: String {
    L10n.tr("Localizable", "tk_settings_accessibility_reportIssue_link_value", fallback: "https://forms.eid.admin.ch/")
  }

  /// Delete entire history?
  public static var tkSettingsActivityHistoryDeletionConfirmationPrimary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_deletion_confirmationPrimary", fallback: "Delete entire history?")
  }

  /// You won’t be able to restore or report these activities anymore.
  public static var tkSettingsActivityHistoryDeletionConfirmationSecondary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_deletion_confirmationSecondary", fallback: "You won’t be able to restore or report these activities anymore.")
  }

  /// Delete entire activity history
  public static var tkSettingsActivityHistoryDeletionPrimary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_deletion_primary", fallback: "Delete entire activity history")
  }

  /// Activity history deleted
  public static var tkSettingsActivityHistoryDeletionSuccessMessage: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_deletion_successMessage", fallback: "Activity history deleted")
  }

  /// Confirm
  public static var tkSettingsActivityHistoryToggleHistoryConfirmationButtonPrimary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_toggleHistory_confirmationButtonPrimary", fallback: "Confirm")
  }

  /// Turn off history?
  public static var tkSettingsActivityHistoryToggleHistoryConfirmationPrimary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_toggleHistory_confirmationPrimary", fallback: "Turn off history?")
  }

  /// If you disable the history, future activities of all credentials will no longer be stored. These activities can then no longer be reviewed or reported.
  public static var tkSettingsActivityHistoryToggleHistoryConfirmationSecondary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_toggleHistory_confirmationSecondary", fallback: "If you disable the history, future activities of all credentials will no longer be stored. These activities can then no longer be reviewed or reported.")
  }

  /// Save all activities
  public static var tkSettingsActivityHistoryToggleHistoryPrimary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_toggleHistory_primary", fallback: "Save all activities")
  }

  /// Existing history will be kept unless you delete them.
  public static var tkSettingsActivityHistoryToggleHistorySecondary: String {
    L10n.tr("Localizable", "tk_settings_activityHistory_toggleHistory_secondary", fallback: "Existing history will be kept unless you delete them.")
  }

  /// Create backup file
  public static var tkSettingsBackupCreateBackup: String {
    L10n.tr("Localizable", "tk_settings_backup_createBackup", fallback: "Create backup file")
  }

  /// The wallet is empty, add credentials to perform a backup
  public static var tkSettingsBackupCreateBackupEmptyWallet: String {
    L10n.tr("Localizable", "tk_settings_backup_createBackup_emptyWallet", fallback: "The wallet is empty, add credentials to perform a backup")
  }

  /// Backup
  public static var tkSettingsBackupCreateBackupSectionTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_createBackup_sectionTitle", fallback: "Backup")
  }

  /// Import backup file
  public static var tkSettingsBackupImportBackup: String {
    L10n.tr("Localizable", "tk_settings_backup_importBackup", fallback: "Import backup file")
  }

  /// Last backup
  public static var tkSettingsBackupLastBackupTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_lastBackup_title", fallback: "Last backup")
  }

  /// Restore
  public static var tkSettingsBackupRestoreBackupSectionTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_restoreBackup_sectionTitle", fallback: "Restore")
  }

  /// Show recovery key
  public static var tkSettingsBackupShowRecoveryKeyTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_showRecoveryKey_title", fallback: "Show recovery key")
  }

  /// Secure your credentials with encryption. Don’t lose your credentials, when you get a new phone or reinstall swiyu.
  public static var tkSettingsBackupSwiyuBackupBody: String {
    L10n.tr("Localizable", "tk_settings_backup_swiyuBackup_body", fallback: "Secure your credentials with encryption. Don’t lose your credentials, when you get a new phone or reinstall swiyu.")
  }

  /// Show more
  public static var tkSettingsBackupSwiyuBackupMoreInformationLinkText: String {
    L10n.tr("Localizable", "tk_settings_backup_swiyuBackup_moreInformation_link_text", fallback: "Show more")
  }

  /// https://swiyu.admin.ch/en
  public static var tkSettingsBackupSwiyuBackupMoreInformationLinkValue: String {
    L10n.tr("Localizable", "tk_settings_backup_swiyuBackup_moreInformation_link_value", fallback: "https://swiyu.admin.ch/en")
  }

  /// swiyu backup
  public static var tkSettingsBackupSwiyuBackupTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_swiyuBackup_title", fallback: "swiyu backup")
  }

  /// Backup & Restore
  public static var tkSettingsBackupTitle: String {
    L10n.tr("Localizable", "tk_settings_backup_title", fallback: "Backup & Restore")
  }

  /// Backup & Restore
  public static var tkSettingsGeneralBackupBody: String {
    L10n.tr("Localizable", "tk_settings_general_backup_body", fallback: "Backup & Restore")
  }

  /// App Version
  public static var tkSettingsImprintAppInformationAppVersion: String {
    L10n.tr("Localizable", "tk_settings_imprint_appInformation_appVersion", fallback: "App Version")
  }

  /// The swiyu Wallet is open source. You can find the source code on GitHub
  public static var tkSettingsImprintAppInformationBody: String {
    L10n.tr("Localizable", "tk_settings_imprint_appInformation_body", fallback: "The swiyu Wallet is open source. You can find the source code on GitHub")
  }

  /// Build Number
  public static var tkSettingsImprintAppInformationBuildNumber: String {
    L10n.tr("Localizable", "tk_settings_imprint_appInformation_buildNumber", fallback: "Build Number")
  }

  /// https://github.com/swiyu-admin-ch
  public static var tkSettingsImprintAppInformationGithubLinkText: String {
    L10n.tr("Localizable", "tk_settings_imprint_appInformation_github_link_text", fallback: "https://github.com/swiyu-admin-ch")
  }

  /// https://github.com/swiyu-admin-ch
  public static var tkSettingsImprintAppInformationGithubLinkValue: String {
    L10n.tr("Localizable", "tk_settings_imprint_appInformation_github_link_value", fallback: "https://github.com/swiyu-admin-ch")
  }

  /// Disclaimer
  public static var tkSettingsImprintLegalDisclaimerPrimary: String {
    L10n.tr("Localizable", "tk_settings_imprint_legal_disclaimer_primary", fallback: "Disclaimer")
  }

  /// The authors assume no responsibility for the reliability or completeness of the information. We accept no responsibility for references and links to third-party websites.
  public static var tkSettingsImprintLegalDisclaimerSecondary: String {
    L10n.tr("Localizable", "tk_settings_imprint_legal_disclaimer_secondary", fallback: "The authors assume no responsibility for the reliability or completeness of the information. We accept no responsibility for references and links to third-party websites.")
  }

  /// Legal information
  public static var tkSettingsImprintLegalSectionTitle: String {
    L10n.tr("Localizable", "tk_settings_imprint_legal_sectionTitle", fallback: "Legal information")
  }

  /// Terms of use
  public static var tkSettingsImprintLegalTermsOfUseLinkText: String {
    L10n.tr("Localizable", "tk_settings_imprint_legal_termsOfUse_link_text", fallback: "Terms of use")
  }

  /// https://swiyu.admin.ch/en/swiyu-wallet-terms-of-use
  public static var tkSettingsImprintLegalTermsOfUseLinkValue: String {
    L10n.tr("Localizable", "tk_settings_imprint_legal_termsOfUse_link_value", fallback: "https://swiyu.admin.ch/en/swiyu-wallet-terms-of-use")
  }

  /// Federal Department of Justice and Police FDJP
  /// Federal Office of Justice FOJ
  public static var tkSettingsImprintPublisherName: String {
    L10n.tr("Localizable", "tk_settings_imprint_publisher_name", fallback: "Federal Department of Justice and Police FDJP\nFederal Office of Justice FOJ")
  }

  /// Issuance, development and operation
  public static var tkSettingsImprintPublisherSectionTitle: String {
    L10n.tr("Localizable", "tk_settings_imprint_publisher_sectionTitle", fallback: "Issuance, development and operation")
  }

  /// Legal notice
  public static var tkSettingsImprintTitle: String {
    L10n.tr("Localizable", "tk_settings_imprint_title", fallback: "Legal notice")
  }

  /// This section provides an overview of the software licenses used in the Swiyu Wallet. The licenses comply with the data protection guidelines of the BIT and the latest security standards. With this list, we aim to ensure transparency for all users of the app.
  /// The licences comply with the FOITT privacy guidelines and the latest security standards. We would like to create transparency for our users with this list.
  public static var tkSettingsLicencesBody: String {
    L10n.tr("Localizable", "tk_settings_licences_body", fallback: "This section provides an overview of the software licenses used in the Swiyu Wallet. The licenses comply with the data protection guidelines of the BIT and the latest security standards. With this list, we aim to ensure transparency for all users of the app.\nThe licences comply with the FOITT privacy guidelines and the latest security standards. We would like to create transparency for our users with this list.")
  }

  /// The app currently does not use any external libraries
  public static var tkSettingsLicencesEmptyState: String {
    L10n.tr("Localizable", "tk_settings_licences_emptyState", fallback: "The app currently does not use any external libraries")
  }

  /// More information
  public static var tkSettingsLicencesLinkText: String {
    L10n.tr("Localizable", "tk_settings_licences_link_text", fallback: "More information")
  }

  /// https://swiyu.admin.ch/en/help
  public static var tkSettingsLicencesLinkValue: String {
    L10n.tr("Localizable", "tk_settings_licences_link_value", fallback: "https://swiyu.admin.ch/en/help")
  }

  /// -
  public static var tkSettingsLicencesNoVersion: String {
    L10n.tr("Localizable", "tk_settings_licences_noVersion", fallback: "-")
  }

  /// Licences
  public static var tkSettingsLicencesTitle: String {
    L10n.tr("Localizable", "tk_settings_licences_title", fallback: "Licences")
  }

  /// Biometric authentication is currently disabled for swiyu. Allow Face ID or Touch ID to unlock the app.
  public static var tkSettingsSecurityPrivacySecurityBiometricPermissionDisableDetail: String {
    L10n.tr("Localizable", "tk_settings_securityPrivacy_security_biometricPermission_disable_detail", fallback: "Biometric authentication is currently disabled for swiyu. Allow Face ID or Touch ID to unlock the app.")
  }

  /// To settings
  public static var tkUnsecuredDeviceButtonSettings: String {
    L10n.tr("Localizable", "tk_unsecuredDevice_button_settings", fallback: "To settings")
  }

  /// Security Notice
  public static var tkUnsecuredDevicePrimary: String {
    L10n.tr("Localizable", "tk_unsecuredDevice_primary", fallback: "Security Notice")
  }

  /// To use this app, your device must be secured with a password. Please enable a screen lock (e.g. PIN, password, or Face/Touch ID) in your mobile device settings.
  /// Please enable a screen lock (e.g., PIN, password, or Face/Touch ID) in your iPhone settings.
  public static var tkUnsecuredDeviceSecondary: String {
    L10n.tr("Localizable", "tk_unsecuredDevice_secondary", fallback: "To use this app, your device must be secured with a password. Please enable a screen lock (e.g. PIN, password, or Face/Touch ID) in your mobile device settings.\nPlease enable a screen lock (e.g., PIN, password, or Face/Touch ID) in your iPhone settings.")
  }

  /// The app can only be used after device security has been enabled.
  public static var tkUnsecuredDeviceTertiary: String {
    L10n.tr("Localizable", "tk_unsecuredDevice_tertiary", fallback: "The app can only be used after device security has been enabled.")
  }

  /// Authorised verifier
  public static var tkVerifierLegitimate: String {
    L10n.tr("Localizable", "tk_verifier_legitimate", fallback: "Authorised verifier")
  }

  /// Not authorised verifier
  public static var tkVerifierNotLegitimate: String {
    L10n.tr("Localizable", "tk_verifier_notLegitimate", fallback: "Not authorised verifier")
  }

  /// Please Request support
  public static var tkVersionEnforcementBlacklistedButton: String {
    L10n.tr("Localizable", "tk_versionEnforcement_blacklisted_button", fallback: "Please Request support ")
  }

  /// This device is not allowed. Get more information on our support website.
  public static var tkVersionEnforcementBlacklistedContent: String {
    L10n.tr("Localizable", "tk_versionEnforcement_blacklisted_content", fallback: "This device is not allowed. Get more information on our support website.")
  }

  /// Unsupported device
  public static var tkVersionEnforcementBlacklistedTitle: String {
    L10n.tr("Localizable", "tk_versionEnforcement_blacklisted_title", fallback: "Unsupported device")
  }

  /// Update app
  public static var tkVersionEnforcementButton: String {
    L10n.tr("Localizable", "tk_versionEnforcement_button", fallback: "Update app")
  }

  /// The current swiyu Wallet version is out of date.
  public static var tkVersionEnforcementForcedBody: String {
    L10n.tr("Localizable", "tk_versionEnforcement_forced_body", fallback: "The current swiyu Wallet version is out of date.")
  }

  /// Compulsory update
  public static var tkVersionEnforcementForcedTitle: String {
    L10n.tr("Localizable", "tk_versionEnforcement_forced_title", fallback: "Compulsory update")
  }

  /// Please update later
  public static var tkVersionEnforcementLaterButton: String {
    L10n.tr("Localizable", "tk_versionEnforcement_later_button", fallback: "Please update later")
  }

  /// A new version of swiyu is available for download.
  public static var tkVersionEnforcementOptionalBody: String {
    L10n.tr("Localizable", "tk_versionEnforcement_optional_body", fallback: "A new version of swiyu is available for download.")
  }

  /// Update recommended
  public static var tkVersionEnforcementOptionalTitle: String {
    L10n.tr("Localizable", "tk_versionEnforcement_optional_title", fallback: "Update recommended")
  }

  /// Update in settings
  public static var tkVersionEnforcementSystemUpdateButton: String {
    L10n.tr("Localizable", "tk_versionEnforcement_systemUpdate_button", fallback: "Update in settings")
  }

  /// The current device system version is not supported. Please update your system in the settings.
  public static var tkVersionEnforcementSystemUpdateContent: String {
    L10n.tr("Localizable", "tk_versionEnforcement_systemUpdate_content", fallback: "The current device system version is not supported. Please update your system in the settings.")
  }

  /// System update required
  public static var tkVersionEnforcementSystemUpdateTitle: String {
    L10n.tr("Localizable", "tk_versionEnforcement_systemUpdate_title", fallback: "System update required")
  }

  /// The QR code could not be loaded
  public static var tkWalletPairingDevicePairingQRCodeFetchErrorBody: String {
    L10n.tr("Localizable", "tk_walletPairing_devicePairingQRCode_fetchError_body", fallback: "The QR code could not be loaded")
  }

  /// Please try again
  public static var tkWalletPairingDevicePairingQRCodeFetchErrorButton: String {
    L10n.tr("Localizable", "tk_walletPairing_devicePairingQRCode_fetchError_button", fallback: "Please try again")
  }

  /// Would you like to activate %@ to unlock the app?
  public static func biometricSetupContent(_ p1: Any) -> String {
    L10n.tr("Localizable", "biometricSetup_content", String(describing: p1), fallback: "Would you like to activate %@ to unlock the app?")
  }

  /// Use %@
  public static func biometricSetupTitle(_ p1: Any) -> String {
    L10n.tr("Localizable", "biometricSetup_title", String(describing: p1), fallback: "Use %@")
  }

  /// e-ID request for %@ is completed
  public static func eidRequestNotificationClosedTitle(_ p1: Any) -> String {
    L10n.tr("Localizable", "eidRequest_notification_closed_title", String(describing: p1), fallback: "e-ID request for %@ is completed")
  }

  /// %1$@, %2$@, added on %3$@
  public static func eidRequestWalletPairingCurrentDeviceAlt(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
    L10n.tr("Localizable", "eidRequest_walletPairing_currentDevice_alt", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@, %2$@, added on %3$@")
  }

  /// %@ devices added
  public static func eidRequestWalletPairingMultipleDevicesOtherDevicesCounterBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "eidRequest_walletPairing_multipleDevices_otherDevices_counter_body", String(describing: p1), fallback: "%@ devices added")
  }

  /// Deactivate %@
  public static func settingsGeneralSecurityPrivacyBiometricsDisableScreenTitle(_ p1: Any) -> String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_biometrics_disable_screenTitle", String(describing: p1), fallback: "Deactivate %@")
  }

  /// %@ successfully disabled
  public static func settingsGeneralSecurityPrivacyBiometricsDisableSuccessfulBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_biometrics_disable_successful_body", String(describing: p1), fallback: "%@ successfully disabled")
  }

  /// %@ successfully activated
  public static func settingsGeneralSecurityPrivacyBiometricsEnableSuccessfulBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_biometrics_enable_successful_body", String(describing: p1), fallback: "%@ successfully activated")
  }

  /// Unlock with %@
  public static func settingsGeneralSecurityPrivacySecurityUnlockBiometricBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "settings_general_securityPrivacy_security_unlockBiometric_body", String(describing: p1), fallback: "Unlock with %@")
  }

  /// This recovery key is incorrect. Please try again. (%@)
  public static func tkBackupConfirmRecoveryKeyInputError(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_backup_confirmRecoveryKey_inputError", String(describing: p1), fallback: "This recovery key is incorrect. Please try again. (%@)")
  }

  /// The temporary backup file could not be deleted. Please try again. (%@)
  public static func tkBackupSaveError(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_backup_save_error", String(describing: p1), fallback: "The temporary backup file could not be deleted. Please try again. (%@)")
  }

  /// %@ is solely registered in the base registry
  public static func tkBadgeInformationInBaseRegistryPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_inBaseRegistry_primary", String(describing: p1), fallback: "%@ is solely registered in the base registry")
  }

  /// Based on this information the Confederation does not know who they are. Improper use of the Infrastructure can be examined.
  ///
  /// Hint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.
  public static func tkBadgeInformationInBaseRegistrySecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_inBaseRegistry_secondary", String(describing: p1), fallback: "Based on this information the Confederation does not know who they are. Improper use of the Infrastructure can be examined.\n\nHint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.")
  }

  /// %@ is registered in the base and trust registry.
  public static func tkBadgeInformationInTrustRegistryPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_inTrustRegistry_primary", String(describing: p1), fallback: "%@ is registered in the base and trust registry.")
  }

  /// The Confederation has verified their entries.
  ///
  /// Hint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.
  public static func tkBadgeInformationInTrustRegistrySecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_inTrustRegistry_secondary", String(describing: p1), fallback: "The Confederation has verified their entries.\n\nHint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures.")
  }

  /// %@ is a legitimate issuer of this credential.
  public static func tkBadgeInformationLegitimateIssuerPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_legitimateIssuer_primary", String(describing: p1), fallback: "%@ is a legitimate issuer of this credential.")
  }

  /// %@ is a legitimate verifier of this credential.
  public static func tkBadgeInformationLegitimateVerifierPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_legitimateVerifier_primary", String(describing: p1), fallback: "%@ is a legitimate verifier of this credential.")
  }

  /// %@ has been reported as non-compliant
  public static func tkBadgeInformationNonCompliantPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_nonCompliant_primary", String(describing: p1), fallback: "%@ has been reported as non-compliant")
  }

  /// %@ is registered neither in the base nor the trust registry.
  public static func tkBadgeInformationNotInSystemPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_notInSystem_primary", String(describing: p1), fallback: "%@ is registered neither in the base nor the trust registry.")
  }

  /// The Confederation possesses no information about their trustworthiness.
  ///
  /// Hint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures. An exclusion from the registries is not possible.
  public static func tkBadgeInformationNotInSystemSecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_notInSystem_secondary", String(describing: p1), fallback: "The Confederation possesses no information about their trustworthiness.\n\nHint: Only share your data if you trust %1$@. For example, if you believe that %1$@ is requesting too much data, you may file a report. The Federal Office of Justice will then initiate a review procedure and, if necessary, take further measures. An exclusion from the registries is not possible.")
  }

  /// %@ is not a legitimate issuer of this credential.
  public static func tkBadgeInformationNotLegitimateIssuerPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_notLegitimateIssuer_primary", String(describing: p1), fallback: "%@ is not a legitimate issuer of this credential.")
  }

  /// %@ is not a legitimate verifier of this credential.
  public static func tkBadgeInformationNotLegitimateVerifierPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_badgeInformation_notLegitimateVerifier_primary", String(describing: p1), fallback: "%@ is not a legitimate verifier of this credential.")
  }

  /// Valid on %@
  public static func tkCredentialStatusNotYetValid(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_credential_status_notYetValid", String(describing: p1), fallback: "Valid on %@")
  }

  /// Credential valid on %@
  public static func tkCredentialStatusNotYetValidAlt(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_credential_status_notYetValid_alt", String(describing: p1), fallback: "Credential valid on %@")
  }

  /// Valid at %@
  public static func tkCredentialStatusValidAt(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_credential_status_validAt", String(describing: p1), fallback: "Valid at %@")
  }

  /// Credential valid at %@
  public static func tkCredentialStatusValidAtAlt(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_credential_status_validAt_alt", String(describing: p1), fallback: "Credential valid at %@")
  }

  /// Verification of %@'s identity in progress
  public static func tkEidRequestNotificationAgentReviewPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_agentReview_primary", String(describing: p1), fallback: "Verification of %@'s identity in progress")
  }

  /// AV files for %@ sent
  public static func tkEidRequestNotificationAutoVerificationFilesSubmittedPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_autoVerification_filesSubmitted_primary", String(describing: p1), fallback: "AV files for %@ sent")
  }

  /// The identity verification of %@ was not successful.
  public static func tkEidRequestNotificationDeclinedPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_declined_primary", String(describing: p1), fallback: "The identity verification of %@ was not successful.")
  }

  /// e-ID Order for %@ expired
  public static func tkEidRequestNotificationEidExpiredPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidExpired_primary", String(describing: p1), fallback: "e-ID Order for %@ expired")
  }

  /// The e-ID application for %@ is in the queue
  public static func tkEidRequestNotificationEidProgressPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidProgress_primary", String(describing: p1), fallback: "The e-ID application for %@ is in the queue")
  }

  /// Your application has been successfully submitted. You can continue the application process from %@. You will receive a notification once your application has been processed.
  public static func tkEidRequestNotificationEidProgressSecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidProgress_secondary", String(describing: p1), fallback: "Your application has been successfully submitted. You can continue the application process from %@. You will receive a notification once your application has been processed.")
  }

  /// The e-ID application for %@ can be continued
  public static func tkEidRequestNotificationEidReadyPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidReady_primary", String(describing: p1), fallback: "The e-ID application for %@ can be continued")
  }

  /// Please complete the application by %@. After that, the application will be cancelled and you will need to submit a new one.
  public static func tkEidRequestNotificationEidReadySecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidReady_secondary", String(describing: p1), fallback: "Please complete the application by %@. After that, the application will be cancelled and you will need to submit a new one.")
  }

  /// e-ID status for %@ unknown
  public static func tkEidRequestNotificationEidUnknownStatePrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_eidUnknownState_primary", String(describing: p1), fallback: "e-ID status for %@ unknown")
  }

  /// Your e-ID for %@ is now available.
  public static func tkEidRequestNotificationIssuingPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_issuing_primary", String(describing: p1), fallback: "Your e-ID for %@ is now available.")
  }

  /// Please verify your identity by %@, otherwise your order will be canceled.
  ///
  /// Your parents’ or legal guardian’s consent is still missing.
  public static func tkEidRequestNotificationLegalRepresentantPendingConsentReadyForAVSecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_legalRepresentantPendingConsent_readyForAV_secondary", String(describing: p1), fallback: "Please verify your identity by %@, otherwise your order will be canceled.\n\nYour parents’ or legal guardian’s consent is still missing.")
  }

  /// Identity verification for %@ is in progress.
  public static func tkEidRequestNotificationReadyForFinalEntitlementCheckPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_notification_readyForFinalEntitlementCheck_primary", String(describing: p1), fallback: "Identity verification for %@ is in progress.")
  }

  /// Code sent to **%@**
  public static func tkEidRequestOtpCodeBodySent(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_eidRequest_otp_code_body_sent", String(describing: p1), fallback: "Code sent to **%@**")
  }

  /// Press to start a %d seconds video recording
  public static func tkEidRequestRecordDocumentButtonInitialStateAlt(_ p1: Int) -> String {
    L10n.tr("Localizable", "tk_eidRequest_recordDocument_buttonInitialState_alt", p1, fallback: "Press to start a %d seconds video recording")
  }

  /// Press to start a %d seconds video recording
  public static func tkEidRequestRecordSelfieButtonInitialStateAlt(_ p1: Int) -> String {
    L10n.tr("Localizable", "tk_eidRequest_recordSelfie_buttonInitialState_alt", p1, fallback: "Press to start a %d seconds video recording")
  }

  /// Something went wrong (%@)
  public static func tkErrorGenericPrimaryWithCode(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_error_generic_primaryWithCode", String(describing: p1), fallback: "Something went wrong (%@)")
  }

  /// Unlock with %@
  public static func tkGlobalLoginfaceidPrimarybutton(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_global_loginfaceid_primarybutton", String(describing: p1), fallback: "Unlock with %@")
  }

  /// The password is incorrect. You have %@ attempts remaining.%@
  public static func tkGlobalPasswordInputErrorIncorrect(_ p1: Any, _ p2: Any) -> String {
    L10n.tr("Localizable", "tk_global_password_input_error_incorrect", String(describing: p1), String(describing: p2), fallback: "The password is incorrect. You have %@ attempts remaining.%@")
  }

  /// Password must not exceed %@ characters
  public static func tkGlobalPasswordInputErrorTooLong(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_global_password_input_error_tooLong", String(describing: p1), fallback: "Password must not exceed %@ characters")
  }

  /// Incorrect password entered too many times. Please set a new password.%@
  public static func tkGlobalPasswordInputErrorTooManyAttempts(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_global_password_input_error_tooManyAttempts", String(describing: p1), fallback: "Incorrect password entered too many times. Please set a new password.%@")
  }

  /// Please try again in %@ minutes.
  public static func tkLoginLockedBodyIos(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_login_locked_body_ios", String(describing: p1), fallback: "Please try again in %@ minutes.")
  }

  /// Please try again in %@ second.
  public static func tkLoginLockedBodySecondsIos(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_login_locked_body_seconds_ios", String(describing: p1), fallback: "Please try again in %@ second.")
  }

  /// Character count %@ of %@ characters entered
  public static func tkNonComplianceReportFormDescriptionCharacterCountAlt(_ p1: Any, _ p2: Any) -> String {
    L10n.tr("Localizable", "tk_nonCompliance_report_form_description_characterCount_alt", String(describing: p1), String(describing: p2), fallback: "Character count %@ of %@ characters entered")
  }

  /// Use %@
  public static func tkOnboardingBiometricsPermissionPrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_onboarding_biometricsPermission_primary", String(describing: p1), fallback: "Use %@")
  }

  /// Would you like to use %@ to unlock the app?
  public static func tkOnboardingBiometricsPermissionSecondary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_onboarding_biometricsPermission_secondary", String(describing: p1), fallback: "Would you like to use %@ to unlock the app?")
  }

  /// If %@ does not work, you can still use your password.
  public static func tkOnboardingBiometricsPermissionTertiary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_onboarding_biometricsPermission_tertiary", String(describing: p1), fallback: "If %@ does not work, you can still use your password.")
  }

  /// Return to %@ to continue.
  public static func tkPresentRedirectInformationBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_present_redirect_information_body", String(describing: p1), fallback: "Return to %@ to continue.")
  }

  /// Continue to %@
  public static func tkPresentRedirectInformationButton(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_present_redirect_information_button", String(describing: p1), fallback: "Continue to %@")
  }

  /// Your data has been sent to the verifier and is being checked.
  ///
  /// Continue to return to %@
  public static func tkPresentResultDataTransmittedRedirectBody(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_present_result_data_transmitted_redirect_body", String(describing: p1), fallback: "Your data has been sent to the verifier and is being checked.\n\nContinue to return to %@")
  }

  /// Unlock with %@
  public static func tkSettingsSecurityPrivacyBiometricsEnablePrimary(_ p1: Any) -> String {
    L10n.tr("Localizable", "tk_settings_securityPrivacy_biometrics_enable_primary", String(describing: p1), fallback: "Unlock with %@")
  }

  /// %@ authentication is currently disabled in your system settings for this app. Allow %@ to unlock the app.
  public static func tkSettingsSecurityPrivacySecurityDisableBiometricDetail(_ p1: Any, _ p2: Any) -> String {
    L10n.tr("Localizable", "tk_settings_securityPrivacy_security_disableBiometric_detail", String(describing: p1), String(describing: p2), fallback: "%@ authentication is currently disabled in your system settings for this app. Allow %@ to unlock the app.")
  }

  /// %@ is not enabled on your device.
  ///
  /// Please go to your device settings to enable %@ to unlock the app.
  public static func tkSettingsSecurityPrivacySecurityNotEnrollBiometricDetail(_ p1: Any, _ p2: Any) -> String {
    L10n.tr("Localizable", "tk_settings_securityPrivacy_security_notEnrollBiometric_detail", String(describing: p1), String(describing: p2), fallback: "%@ is not enabled on your device.\n\nPlease go to your device settings to enable %@ to unlock the app.")
  }

}

// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  public static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = TranslationHelper.localizeString(key, table, value)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}
