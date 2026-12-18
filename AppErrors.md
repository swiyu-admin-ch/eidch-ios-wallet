# Support Error Catalog

Generated automatically from source code.

## Error Catalog

| Code | Description | Type |
|------|-------------|------|
| AA400 | The device is not supported by the Apple attestation service | AppAttestationProviderError |
| AC000 | Credential was not found in database | ActivityRepositoryError |
| AC001 | Credential activity was not found in database | ActivityRepositoryError |
| AC002 | Activity service implementation was not registered by the app | UnregisteredActivityServiceError |
| AC003 | Batch of the issuance activity was not found in database | ActivityRepositoryError |
| AC004 | Stored request object of the presentation activity could not be decoded | CheckAppRequestDetectorError |
| AC005 | Request object of the presentation activity was not found in database | GetActivityDetailError |
| AC006 | Credential item of the activity was not found in database | GetActivityDetailError |
| AI000 | App identifier not found in CFBundle | AppIdentifierRepositoryError |
| AL000 | User defaults suite name is invalid | AppLanguageServiceError |
| AR300 | Authorization request is missing client data for encryption | AuthorizationResponseEncryptionGeneratorError |
| AR400 | Authorization request has no suitable encryption key for response | AuthorizationResponseEncryptionGeneratorError |
| AR401 | Authorization request defines unsupported encryption algorithm | AuthorizationResponseEncryptionGeneratorError |
| AS200 | Request timeout on the attestation service backend | AttestationServiceRepositoryError |
| AS400 | Key attestation is invalid. Either none is found or key counts are not matching. | AttestationServiceRepositoryError |
| AS401 | The client attestation was rejected from the attestation service backend | AttestationServiceRepositoryError |
| AS500 | Attestation service is unavailable or deactivated | AttestationServiceRepositoryError |
| AT300 | Access token could not be decoded, invalid token type | AccessTokenError |
| AU000 | Biometric policy could not be evaluated | AuthError |
| AU001 | Biometrics are currently unavailable | AuthError |
| AU400 | Pin code is too short | PinCodeError |
| AU401 | Pin code is empty | PinCodeError |
| AU402 | The two new pin code do not match | PinCodeError |
| AU403 | Entered wrong pin code | PinCodeError |
| AU404 | Pin code is too long | PinCodeError |
| AU500 | Couldn't load LAContext, reason: <reason> | AuthError |
| AU501 | Unique passphrase is missing | AuthError |
| AU502 | Pepper initial vector data is missing | PinCodeRepositoryError |
| AU503 | Pin salt data is missing | PinCodeRepositoryError |
| AV000 | Version not found in CFBundle | AppVersionError |
| AV001 | Build number not found in CFBundle | AppVersionError |
| AV400 | Client attestation header has missing or invalid fields | ClientAttestationValidatorError |
| AV401 | Client attestation payload has missing or invalid fields | ClientAttestationValidatorError |
| AX001 | An unknown error occurred | AVBeamError |
| AX002 | No images were provided | AVBeamError |
| AX003 | The scan was stopped unexpectedly | AVBeamError |
| AX004 | The requested function is not included in this build | AVBeamError |
| AX005 | The requested function is not implemented | AVBeamError |
| AX100 | The third-party library license has expired | AVBeamError |
| AX101 | The module was not initialized | AVBeamError |
| AX102 | The wrapper was not set | AVBeamError |
| AX103 | The camera resolution is not supported | AVBeamError |
| AX104 | The video configuration is not supported | AVBeamError |
| AX105 | NFC is not supported on this device | AVBeamError |
| AX106 | A camera failure occurred | AVBeamError |
| AX107 | Camera access was denied | AVBeamError |
| AX108 | Failed to start document scanning | AVBeamError |
| AX109 | Failed to start face capture | AVBeamError |
| AX110 | Failed to start NFC scan | AVBeamError |
| AX111 | Failed to start document recording | AVBeamError |
| AX112 | Failed to start the camera | AVBeamError |
| AX113 | Failed to start the front camera | AVBeamError |
| AX114 | Failed to stop the camera | AVBeamError |
| AX115 | Device integrity is compromised | AVBeamError |
| AX200 | No internet connection is available | AVBeamError |
| AX201 | The NFC tag connection was lost | AVBeamError |
| AX202 | NFC is not connected | AVBeamError |
| AX203 | The NFC operation timed out | AVBeamError |
| AX204 | The NFC session was invalidated | AVBeamError |
| AX205 | The user invalidated the NFC session | AVBeamError |
| AX206 | More than one NFC tag was found | AVBeamError |
| AX207 | The wrong NFC tag was detected | AVBeamError |
| AX208 | The NFC library connection was lost | AVBeamError |
| AX209 | The NFC library failed to connect | AVBeamError |
| AX210 | The QR code scan timed out | AVBeamError |
| AX211 | The ID scan timed out | AVBeamError |
| AX212 | The document scan timed out | AVBeamError |
| AX213 | Tracking timed out | AVBeamError |
| AX300 | The NFC backend failed to parse the SOD data group | AVBeamError |
| AX301 | The NFC backend failed to parse data group 1 | AVBeamError |
| AX302 | The NFC backend failed to parse data group 2 | AVBeamError |
| AX303 | The NFC backend failed to parse data group 7 | AVBeamError |
| AX304 | The NFC backend failed to parse data group 11 | AVBeamError |
| AX305 | The NFC backend failed to parse data group 12 | AVBeamError |
| AX306 | The NFC data group hashes use an unsupported algorithm | AVBeamError |
| AX307 | The NFC backend failed to encode the face photo as JPEG | AVBeamError |
| AX308 | The NFC backend failed to encode the signature photo as JPEG | AVBeamError |
| AX309 | The QR code contains invalid data | AVBeamError |
| AX310 | The PDF document is damaged or has an invalid format | AVBeamError |
| AX311 | The PDF document is not valid | AVBeamError |
| AX312 | The image type is not supported | AVBeamError |
| AX313 | Failed to build the final ID package data for upload | AVBeamError |
| AX400 | The input provided is incorrect | AVBeamError |
| AX401 | Failed to capture the QR code | AVBeamError |
| AX402 | No ID data was found | AVBeamError |
| AX403 | The ID type is not in the supported list | AVBeamError |
| AX404 | The ID document has expired | AVBeamError |
| AX405 | Failed to capture the face image from the ID | AVBeamError |
| AX406 | The ID type is not valid | AVBeamError |
| AX407 | The second page of the ID is missing | AVBeamError |
| AX408 | ID matching failed | AVBeamError |
| AX409 | The MRZ fields on the ID are invalid | AVBeamError |
| AX410 | The MRZ birth date field is invalid | AVBeamError |
| AX411 | The MRZ composite check digit is invalid | AVBeamError |
| AX412 | The MRZ expiry date field is invalid | AVBeamError |
| AX413 | The MRZ document number field is invalid | AVBeamError |
| AX414 | The MRZ gender field is invalid | AVBeamError |
| AX415 | The MRZ first name field is invalid | AVBeamError |
| AX416 | The MRZ last name field is invalid | AVBeamError |
| AX417 | The MRZ country field is invalid | AVBeamError |
| AX418 | The MRZ nationality field is invalid | AVBeamError |
| AX419 | The ID data is incomplete | AVBeamError |
| AX420 | The document is upside down | AVBeamError |
| AX421 | ID matching against the MRZ failed | AVBeamError |
| AX422 | Failed to capture the signature | AVBeamError |
| AX423 | A required page of the ID is missing | AVBeamError |
| AX424 | The second page of the ID is needed to read the MRZ | AVBeamError |
| AX425 | The second page of the ID is needed for matching | AVBeamError |
| AX426 | The ID data does not match | AVBeamError |
| AX427 | No ID was detected | AVBeamError |
| AX428 | An optional page of the ID is missing | AVBeamError |
| AX429 | An optional page of the ID was not detected | AVBeamError |
| AX430 | The MRZ was not detected | AVBeamError |
| AX431 | The document image is too rotated | AVBeamError |
| AX432 | The document is too far from the camera | AVBeamError |
| AX433 | The document is too close to the camera | AVBeamError |
| AX434 | The image is blurred | AVBeamError |
| AX435 | The image resolution is not supported | AVBeamError |
| AX436 | A reflection was detected on the document | AVBeamError |
| AX437 | The image appears to be captured from a screen | AVBeamError |
| AX438 | The image is greyscale | AVBeamError |
| AX439 | Image injection was detected | AVBeamError |
| AX440 | The MRZ layout validation failed | AVBeamError |
| AX441 | The document was detected as a specimen | AVBeamError |
| AX442 | The face layout validation failed | AVBeamError |
| AX443 | An anomaly was detected in the image | AVBeamError |
| AX444 | Document liveness verification failed | AVBeamError |
| AX445 | The PDF document requires a password | AVBeamError |
| AX446 | Access to the PDF document was denied or the file path is invalid | AVBeamError |
| AX447 | The PDF document was not found | AVBeamError |
| AX448 | The face capture is incomplete | AVBeamError |
| AX449 | The face was not recognized | AVBeamError |
| AX450 | The face could not be verified | AVBeamError |
| AX451 | The face appears to be static | AVBeamError |
| AX452 | Face liveness verification failed | AVBeamError |
| AX453 | The face capture integrity check failed | AVBeamError |
| AX454 | The face frame similarity check failed | AVBeamError |
| AX455 | The decrypted face data does not match | AVBeamError |
| AX456 | Hologram detection failed | AVBeamError |
| AX457 | Lenticular detection failed | AVBeamError |
| AX458 | The document appears to be manipulated | AVBeamError |
| AX459 | NFC mutual authentication was not satisfied | AVBeamError |
| AX460 | NFC certificate validation failed | AVBeamError |
| AX461 | The NFC chip appears to be cloned | AVBeamError |
| AX462 | The NFC data appears to be tampered with | AVBeamError |
| AX463 | Inconsistency found between the NFC SOD and COM data | AVBeamError |
| AX464 | Invalid NFC data group hashes | AVBeamError |
| AX465 | NFC PACE or BAC authentication failed | AVBeamError |
| AX466 | NFC backend signature verification failed | AVBeamError |
| AX500 | A third-party library failure occurred | AVBeamError |
| AX501 | An unexpected NFC exception occurred | AVBeamError |
| AX502 | An NFC technical error occurred | AVBeamError |
| AX503 | Failed to read the NFC chip | AVBeamError |
| AX504 | NFC mutual authentication failed for an unknown reason | AVBeamError |
| AX505 | A data encryption error occurred | AVBeamError |
| AX506 | A data decryption error occurred | AVBeamError |
| AX507 | A document recording error occurred | AVBeamError |
| AX508 | A QR code error occurred | AVBeamError |
| AX509 | An ID processing error occurred | AVBeamError |
| AX510 | A document signing error occurred | AVBeamError |
| AX511 | A document processing error occurred | AVBeamError |
| AX512 | A face capture error occurred | AVBeamError |
| AX513 | A security features check error occurred | AVBeamError |
| AX514 | An unknown PDF document error occurred | AVBeamError |
| AX515 | The PDF document encryption is unknown | AVBeamError |
| AY000 | Batch of the activity was not found locally | ActivityRenderingError |
| AY001 | Batch item of the activity was not found locally | ActivityRenderingError |
| BU400 | Recovery key confirmation does not match the recovery key | BackupError |
| BU401 | Credential has no bundle items to back up | BackupError |
| BU403 | Key cannot be exported for backup | BackupError |
| BU404 | Credential issuer metadata is missing from the backup data | BackupError |
| BU500 | Creating the encrypted backup file failed, reason: <error.localizedDescription> | BackupError |
| BU501 | Saving the last backup creation date failed, reason: <error.localizedDescription> | BackupError |
| CA000 | No client attestation found locally | ClientAttestationRepositoryError |
| CA400 | Binding key for client attestation challenge is invalid | ClientAttestationRepositoryError |
| CA401 | Client attestation did not pass validation | ClientAttestationRepositoryError |
| CB400 | User cancelled biometric dialog | ChangeBiometricStatusError |
| CC000 | Cannot output hex color | ColorError |
| CE300 | Credential issuer metadata has no supported algorithm for encryption (reqest and/or response) | CredentialEncryptionContextGeneratorError |
| CE301 | Credential issuer metadata has no key for payload encryption | CredentialEncryptionContextGeneratorError |
| CE400 | Credential issuer metadata has no suitable key for payload encryption | CredentialEncryptionContextGeneratorError |
| CF000 | Credential format is currently not supported | CredentialFormatError |
| CG000 | There is no bound credential available for generating credential | MetadataCredentialGeneratorError |
| CG001 | No bundle item got generated | MetadataCredentialGeneratorError |
| CH000 | OCA bundle uses unsupported digest algorithm | CESRHashValidatorError |
| CH300 | Could not parse JSON, reason: <reason> | CESRHashValidatorError |
| CH400 | OCA bundle has invalid digest | CESRHashValidatorError |
| CH401 | OCA bundle has empty digest | CESRHashValidatorError |
| CI300 | Client identifier in authorization request has invalid format | ClientIdentifierError |
| CJ000 | The credential claims cannot be saved as JSON | CredentialJsonError |
| CJ001 | The stored credential JSON is not a JSON object | CredentialJsonError |
| CK000 | Credential uses an unsupported algorithm | CredentialKeyRepositoryError |
| CM000 | AVCaptureDevice is not available | CameraManagerError |
| CM001 | Cannot add video input to AVCaptureSession | CameraManagerError |
| CM002 | Cannot add metadata output to AVCaptureSession | CameraManagerError |
| CO300 | Credential offer parameter cannot be decoded | CreateCredentialOfferUseCaseError |
| CO400 | Credential offer URL is missing the credential_offer parameter | CreateCredentialOfferUseCaseError |
| CR000 | Credential was not found locally | CredentialRepositoryError |
| CR001 | Credential type is not verifiable or deferred | CredentialRepositoryError |
| CR002 | Bundle item was not found in the stored credential | CredentialRepositoryError |
| CR003 | e-ID request case to link the credential to was not found locally | CredentialRepositoryError |
| CR400 | Invalid input for PBKDF2 key derivation | PKCS5.PBKDF2.Error |
| CR401 | Derived PBKDF2 key is too long | PKCS5.PBKDF2.Error |
| CS000 | Credential has no bundle item to check the status of | CredentialStatusValidatorError |
| CU400 | Credential offer URL is missing query parameters | CredentialOfferInvitationUrlValidationError |
| CU401 | Credential offer URL scheme is not supported | CredentialOfferInvitationUrlValidationError |
| CU402 | Credential offer URL is missing the credential_offer parameter | CredentialOfferInvitationUrlValidationError |
| CW300 | No credential configuration found on credential offer | CredentialIssuerMetadataWrapperError |
| DB000 | Could not warm up realm database, reason: <error.localizedDescription> | RealmDataStoreError |
| DB001 | Could not get entity from realm database, reason: <error.localizedDescription> | RealmDataStoreError |
| DB002 | Could not save entity to realm database, reason: <error.localizedDescription> | RealmDataStoreError |
| DB003 | Could not delete entity from realm database, reason: <error.localizedDescription> | RealmDataStoreError |
| DB004 | Could not write to realm database, reason: <error.localizedDescription> | RealmDataStoreError |
| DC000 | Saved deferred credential entity is missing some information | DeferredCredentialError |
| DC300 | Decompression limit was reached, seems like a ZIP bomb attempt | DecompressionError |
| DD300 | Deeplink URL is invalid | DeeplinkError |
| DD400 | Deeplink URL does not route to a screen | DeeplinkError |
| DE000 | Type mismatch in JSON decoding: <typ>, context: <context> | DecodingError |
| DE001 | Value not found during JSON decoding: <typ>, context: <context> | DecodingError |
| DE002 | Key not found during JSON decoding: <key>, context: <context> | DecodingError |
| DE003 | Data corrupted found during JSON decoding: <context> | DecodingError |
| DI300 | DID resolves to an invalid URL | DidResolverRepositoryError |
| DJ000 | Detached JWS could not be initialized, reason: <error.localizedDescription> | DetachedJWSError |
| DP400 | Target URI for DPoP is invalid | DPoPGeneratorError |
| DR000 | Received key identifier (kid) is null | DidResolverHelperError |
| DR300 | Could not decode JWK from DID document | DidResolverHelperError |
| DR301 | DID resolves to an invalid URL | DidResolverHelperError |
| DR400 | DID document is deactivated | DidResolverHelperError |
| EA000 | Unknown encryption algorithm used | JSONWebContentEncryptionAlgorithmError |
| EC000 | Public key could not be derived from private key | EncrypterError |
| EC001 | Derivation of symmetric key failed, reason: <reason> | EncrypterError |
| EC002 | Cannot seal data | EncrypterError |
| EI000 | Case id is missing for e-ID request | EIDRequestError |
| EI001 | Authentication token is missing for e-ID request | EIDRequestError |
| EI002 | NFC scan failed the maximum number of times | EIDRequestError |
| EI003 | SDK initialization timed out for e-ID request | EIDRequestError |
| EN000 | Authorization request from proximity is invalid | StartProximityEngagementUseCaseError |
| EN001 | Transaction data is currently not supported in proximity authorization request | StartProximityEngagementUseCaseError |
| EN200 | No internet connection when fetching proximity authorization request | StartProximityEngagementUseCaseError |
| EN400 | Proximity authorization request signed by a DID from an unknown registry | StartProximityEngagementUseCaseError |
| EN401 | Proximity authorization request is expired | StartProximityEngagementUseCaseError |
| EN402 | Proximity authorization request was not found by verifier | StartProximityEngagementUseCaseError |
| FA300 | Credential issuer metadata has an invalid credential endpoint | FetchAnyVerifiableCredentialError |
| FA400 | Issuer is unknown to the trust registries | FetchAnyVerifiableCredentialError |
| FA401 | Credential offer has expired | FetchAnyVerifiableCredentialError |
| FA402 | Credential did not pass validation | FetchAnyVerifiableCredentialError |
| FA403 | Credential did not pass JSON schema validation | FetchAnyVerifiableCredentialError |
| FC000 | Credential could not be mapped to key binding | FetchCredentialUseCaseError |
| FC300 | Credential issuer metadata is missing 'batch_size' | FetchCredentialUseCaseError |
| FD300 | Credential issuer metadata is missing 'deferred_credential_endpoint' | FetchDeferredCredentialServiceError |
| FD400 | Refresh token is missing for fetching deferred credential | FetchDeferredCredentialServiceError |
| FP000 | Package dependencies could not be fetched from resource files | FetchPackagesError |
| FP001 | Package dependencies file has wrong format | FetchPackagesError |
| FR000 | Authorization request is invalid | FetchAuthorizationRequestUseCaseError |
| FR001 | Transaction data is currently not supported in authorization request | FetchAuthorizationRequestUseCaseError |
| FR200 | No internet connection when fetching authorization request | FetchAuthorizationRequestUseCaseError |
| FR400 | URL of authorization request is invalid | FetchAuthorizationRequestUseCaseError |
| FR401 | Authorization request received from unverified actor | FetchAuthorizationRequestUseCaseError |
| FR402 | Authorization request signed by a DID from an unknown registry | FetchAuthorizationRequestUseCaseError |
| FR403 | Authorization request is expired | FetchAuthorizationRequestUseCaseError |
| FR404 | Authorization request was not found by verifier | FetchAuthorizationRequestUseCaseError |
| FW000 | Failed to generate QR code for wallet pairing | FetchWalletPairingOfferUseCaseError |
| GO400 | Actor is not in trust registry | GovernanceError |
| GO401 | Actor DID registered in an unknown registry | GovernanceError |
| GO402 | Issuance of this credential type is unauthorized for this issuer | GovernanceError |
| GO403 | Trust environment is invalid | GovernanceError |
| GO404 | Verification of this credential is unauthorized for this verifier | GovernanceError |
| HB300 | Credential issuer metadata has an unsupported algorithm in the proof type | HolderBindingsGeneratorError |
| HB301 | Credential issuer metadata has an unsupported key storage level | HolderBindingsGeneratorError |
| IC000 | Credential has no bundle item to read the issuer from | CheckIdentityTrustAndActorComplianceUseCaseError |
| IT001 | Credential was returned unchanged by the refresh, so it was not refreshed | IssuanceTypeViewModelError |
| IV000 | Image format is currently not supported | ImageValidatorError |
| IV400 | Image format does not match the declared format in credential issuer metadata or OCA | ImageValidatorError |
| IV401 | Image data is not base64 encoded | ImageValidatorError |
| JC000 | JSON canonicalizer encountered an unsupported type | JsonCanonicalizerError |
| JC400 | JSON canonicalizer received ivalid JSON: <error.localizedDescription> | JsonCanonicalizerError |
| JC401 | JSON canonicalizer encountered an infinite number | JsonCanonicalizerError |
| JD000 | Could not create data from private SecKey | JWEDecrypterError |
| JD001 | Public key for JWE is invalid | JWEDecrypterError |
| JD002 | JWE key agreement failed in secure enclave | JWEDecrypterError |
| JD003 | Unsupported algorithm found in JWE header | JWEDecrypterError |
| JD004 | JWE decryption failed, reason: <error.localizedDescription> | JWEDecrypterError |
| JD400 | Maximum compressed cipher text length exceeded in JWE | JWEDecrypterError |
| JD401 | Maximum decompressed size exceeded in JWE | JWEDecrypterError |
| JE000 | JWK could not be converted to public key during JWE encryption | JWEEncrypterError |
| JE001 | JWE encryption failed, reason: <error.localizedDescription> | JWEEncrypterError |
| JH000 | JWS uses an unsupported algorithm in header | JWSHeaderError |
| JK000 | SecKey could not be converted to JWK | JWKError |
| JW000 | DID cannot be resolved, reason: <error.localizedDescription> | JWSSignatureValidatorError |
| JW400 | JWS signature did not pass validation | JWSSignatureValidatorError |
| JW401 | JWS could not be parsed | JWSSignatureValidatorError |
| KA400 | Binding key for key attestation is invalid | KeyAttestationRequestBodyError |
| KB000 | Key binding algorithm cannot be stored | KeyBindingEntityError |
| KV400 | Key attestation header has missing or invalid fields | KeyAttestationValidatorError |
| KV401 | Key attestation payload has missing or invalid fields | KeyAttestationValidatorError |
| KV402 | Key attestation has invalid public key | KeyAttestationValidatorError |
| LR000 | Failed to generate QR code for legal representant verification | LegalRepresentantVerificationServiceError |
| MC000 | Credential format is not supported | MapCredentialsToKeyBindingsUseCaseError |
| MC400 | No matching credential key binding found on credential response | MapCredentialsToKeyBindingsUseCaseError |
| MC401 | Credential key binding algorithm is not supported | MapCredentialsToKeyBindingsUseCaseError |
| MC402 | Credential response does not contain one credential per holder binding key | MapCredentialsToKeyBindingsUseCaseError |
| MD300 | Credential issuer metadata has invalid batch size | CredentialIssuerMetadataError |
| ME100 | Media not found in database | MediaRepositoryError |
| ME400 | Media of <byteCount> bytes exceeds the database size limit | MediaRepositoryError |
| ME401 | Media Type mismatch: stored <storedType>, new <newType> | MediaRepositoryError |
| MR400 | MRZ is malformed, reason: <reason> | MRZError |
| MR401 | MRZ has an invalid line count: <count> | MRZError |
| NF400 | Extracted NFC data is missing some information | AVBeamNFCServiceError |
| NF401 | Cannot read picture from NFC | AVBeamNFCServiceError |
| NF402 | Cannot find NFC scan result file | AVBeamNFCServiceError |
| NS200 | Invalid request | NetworkErrorStatus |
| NS201 | Hostname not found | NetworkErrorStatus |
| NS202 | No internet connection | NetworkErrorStatus |
| NS203 | Certificate pinning did fail | NetworkErrorStatus |
| NS400 | HTTP error code 'bad request' | NetworkErrorStatus |
| NS401 | HTTP error code 'unauthorized' | NetworkErrorStatus |
| NS402 | HTTP error code 'payment required' | NetworkErrorStatus |
| NS403 | HTTP error code 'forbidden' | NetworkErrorStatus |
| NS404 | HTTP error code 'not found' | NetworkErrorStatus |
| NS405 | HTTP error code 'not allowed' | NetworkErrorStatus |
| NS406 | HTTP error code 'not acceptable' | NetworkErrorStatus |
| NS408 | HTTP error code 'timeout' | NetworkErrorStatus |
| NS409 | HTTP error code 'conflict' | NetworkErrorStatus |
| NS410 | HTTP error code 'gone' | NetworkErrorStatus |
| NS411 | HTTP error code 'length required' | NetworkErrorStatus |
| NS413 | HTTP error code 'payload too large' | NetworkErrorStatus |
| NS414 | HTTP error code 'uri too long' | NetworkErrorStatus |
| NS415 | HTTP error code 'unsupported media type' | NetworkErrorStatus |
| NS418 | HTTP error code 'service deactivated' | NetworkErrorStatus |
| NS422 | HTTP error code 'unprocessable entity' | NetworkErrorStatus |
| NS426 | OAuth grant is invalid | NetworkErrorStatus |
| NS500 | HTTP error code 'internal server error' | NetworkErrorStatus |
| NS501 | HTTP error code 'not implemented' | NetworkErrorStatus |
| NS502 | HTTP error code 'bad gateway' | NetworkErrorStatus |
| NS503 | HTTP error code 'service unavailable' | NetworkErrorStatus |
| NS504 | HTTP error code 'gateway timeout' | NetworkErrorStatus |
| NS507 | HTTP error code 'insufficient storage' | NetworkErrorStatus |
| NS511 | HTTP error code 'network authentication required' | NetworkErrorStatus |
| NS512 | Unknown network error, reason: <error ?? "unknown"> | NetworkErrorStatus |
| OC000 | There is no bound credential available for generating credential | OcaCredentialGeneratorError |
| OC001 | No bundle item got generated | OcaCredentialGeneratorError |
| OC400 | OCA URL in VC type metadata rendering is invalid | OCABundleServiceError |
| OC401 | OCA bundle does not pass SRI validation | OCABundleServiceError |
| OI000 | Credential configuration is unknown by issuer | OpenID4VCIRepositoryError |
| OI001 | Credential identifier is unknown by issuer | OpenID4VCIRepositoryError |
| OI002 | Credential request was denied by issuer | OpenID4VCIRepositoryError |
| OI003 | Credential response status code is unsupported (should be 200 or 202) | OpenID4VCIRepositoryError |
| OI004 | Issued credential is invalid | OpenID4VCIRepositoryError |
| OI300 | No credential found in credential response | OpenID4VCIRepositoryError |
| OI400 | Token request was invalid | OpenID4VCIRepositoryError |
| OI401 | OAuth client is unauthorized | OpenID4VCIRepositoryError |
| OI402 | OAuth request has invalid scope | OpenID4VCIRepositoryError |
| OI403 | OAuth client is invalid | OpenID4VCIRepositoryError |
| OI404 | OAuth grant is invalid | OpenID4VCIRepositoryError |
| OI405 | OAuth grant type is unsupported | OpenID4VCIRepositoryError |
| OI406 | DPoP proof was deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI407 | Issuer requires a DPoP nonce | OpenID4VCIRepositoryError |
| OI408 | OAuth access token is invalid/expired | OpenID4VCIRepositoryError |
| OI409 | OAuth scope on request is insufficient | OpenID4VCIRepositoryError |
| OI410 | OAuth access token is expired | OpenID4VCIRepositoryError |
| OI411 | Credential request was deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI412 | Credential request proof was deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI413 | Credential request nonce was deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI414 | Credential request encryption parameters were deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI415 | Credential request transaction id was deemed invalid by issuer | OpenID4VCIRepositoryError |
| OI416 | Deferred credential endpoint is missing for locally saved deferred credential | OpenID4VCIRepositoryError |
| OI417 | Credential issuer metadata JWT did not pass validation | OpenID4VCIRepositoryError |
| OI418 | OpenID configuration JWT did not pass validation | OpenID4VCIRepositoryError |
| OI419 | Credential response is unencrypted but encryption is enforced | OpenID4VCIRepositoryError |
| OI420 | Invalid transaction code | OpenID4VCIRepositoryError |
| OO400 | OCA bundle is not valid JSON | OcaError |
| OO401 | OCA bundle contains invalid CESR hashes | OcaError |
| OO402 | OCA bundle has an invalid root capture base | OcaError |
| OO403 | OCA bundle has an invalid reference attribute | OcaError |
| OO404 | OCA bundle contains capture base cycle | OcaError |
| OO405 | OCA bundle contains overlay with invalid capture base digest | OcaError |
| OO406 | OCA bundle contains an invalid language code in overlay | OcaError |
| OO407 | OCA bundle contains an invalid data URI | OcaError |
| OO408 | OCA bundle contains an invalid entry overlay | OcaError |
| OT400 | OTP or email has invalid format | OTPError |
| OT401 | Email for receiving OTP is forbidden | OTPError |
| OT402 | Could not generate client attestation or OTP service returned invalid | OTPError |
| OT403 | OTP is expired | OTPError |
| OT418 | OTP service is deactivated | OTPError |
| OT500 | OTP service received too many requests | OTPError |
| OT501 | OTP service returned an unknown error | OTPError |
| OV000 | Transaction data is currently not supported in presentation authorization request | AuthorizationRequestValidationError |
| OV001 | Verifier attestation is not supported for remote presentation authorization requests | AuthorizationRequestValidationError |
| OV002 | DIDs are not supported for proximity presentation authorization requests | AuthorizationRequestValidationError |
| OV300 | Presentation authorization request JWT has invalid algorithm | AuthorizationRequestValidationError |
| OV400 | Presentation authorization request client identifier is not matching DID in JWT kid header parameter | AuthorizationRequestValidationError |
| OV401 | Presentation authorization request has an invalid audience | AuthorizationRequestValidationError |
| OV402 | Presentation authorization request has invalid response type | AuthorizationRequestValidationError |
| OV403 | Presentation authorization request has invalid nonce | AuthorizationRequestValidationError |
| OV404 | Actor DID in presentation authorization request is from unknown registry | AuthorizationRequestValidationError |
| OV405 | Verifier attestation of presentation authorization request did not pass validation | AuthorizationRequestValidationError |
| OV406 | Presentation authorization request has an invalid 'state' parameter | AuthorizationRequestValidationError |
| OV407 | DID of verifier attestation is not trusted | AuthorizationRequestValidationError |
| PD000 | Presentation was not found locally | PresentationRepositoryError |
| PD001 | Presented batch item was not found locally | PresentationRepositoryError |
| PE200 | No internet connection when fetching authorization request | OpenID4VPRepositoryError |
| PE400 | Presentation authorization request is expired | OpenID4VPRepositoryError |
| PE401 | Presentation authorization request was not found by verifier | OpenID4VPRepositoryError |
| PI000 | Invitation returned neither a verifiable nor a deferred credential | ProcessInvitationUseCaseError |
| PI400 | Invitation URL scheme is not supported | ProcessInvitationUseCaseError |
| PP300 | Presentation authorization response has an invalid redirect uri | PresentationResponseValidationError |
| PP400 | Proximity engagement ended without an authorization request | ProcessProximityEngagementUseCaseError |
| PQ000 | Presented batch item was not found locally | PresentedClaimsResolverError |
| PQ001 | Presented credential does not match the stored request | PresentedClaimsResolverError |
| PR000 | Presentation authorization request is invalid | AuthorizationRequestError |
| PR001 | Transaction data in presentation authorization request is not supported for the moment | AuthorizationRequestError |
| PR200 | No internet connection when fetching presentation authorization request | AuthorizationRequestError |
| PR400 | Presentation authorization request url is invalid | AuthorizationRequestError |
| PR401 | Presentation authorization request is expired | AuthorizationRequestError |
| PR402 | Presentation authorization request was not found by verifier | AuthorizationRequestError |
| PR403 | Actor DID registered in an unknown registry | AuthorizationRequestError |
| PS000 | Proximity connection got disconnected | ProximitySubmissionError |
| PS001 | Proximity connection failed, reason: <reason ?? "unknown"> | ProximitySubmissionError |
| PS002 | Proximity connection terminated unexpectedly | ProximitySubmissionError |
| PV300 | Protected verification authorization trust statement (pvaTS) has no authorized_fields | ProtectedVerificationAuthorizationTrustStatementJWTError |
| PW000 | Other credential type than deferred received during pairing of wallet | PairWalletUseCaseError |
| RB000 | Compatible credential does not have a DCQL query ID for creating authorization response | AuthorizationResponseBodyGeneratorError |
| RB001 | Compatible credential has no presented bundle item | AuthorizationResponseBodyGeneratorError |
| RC000 | The state of this e-ID request case is invalid | RequestCaseViewStateError |
| RD000 | Credential could not be mapped to key binding | RefreshDeferredCredentialUseCaseError |
| RD001 | Credential does not have any configuration id saved | RefreshDeferredCredentialUseCaseError |
| RE400 | Regex could not be evaluated within the timeout | RegexEvaluationError |
| RF300 | Cannot parse e-ID request case file entity | EIDRequestCaseFileError |
| RO000 | DCQL query does not match any compatible credential | AuthorizationRequestDecodingError |
| RO300 | Payload of presentation authorization request is invalid | AuthorizationRequestDecodingError |
| RO301 | No DCQL query found on presentation authorization request | AuthorizationRequestDecodingError |
| RO302 | Presentation authorization request is missing the VerificationQueryPublicStatement (vqPS) | AuthorizationRequestDecodingError |
| RO303 | Presentation authorization request has verified and non-verified DCQL query | AuthorizationRequestDecodingError |
| RO304 | Presentation authorization request has no DCQL query on VerificationQueryPublicStatement (vqPS) | AuthorizationRequestDecodingError |
| RQ400 | Client identifier of presentation URL and authorization request do not match | AuthorizationRequestServiceError |
| RR000 | e-ID request case was not found locally | EIDRequestCaseRepositoryError |
| RR001 | e-ID request case file was not found locally | EIDRequestCaseRepositoryError |
| RS000 | e-ID request entity has invalid state | EIDRequestStateError |
| RV000 | Credential could not be mapped to key binding | RefreshVerifiableCredentialUseCaseError |
| RV001 | Credential does not have any configuration id saved | RefreshVerifiableCredentialUseCaseError |
| RV002 | Received deferred credential during refresh | RefreshVerifiableCredentialUseCaseError |
| RV400 | Swiss profile status of new credential is invalid | RefreshVerifiableCredentialUseCaseError |
| SD000 | JWS could not be decoded, reason: <error.localizedDescription> | JWSDecoderError |
| SD400 | JWS header declares an invalid type | JWSDecoderError |
| SDM000 | The document used for scanned is not the same as the previous one | ScanDocumentSubmitViewModelError |
| SE000 | JWS uses an unsupported algorithm in header | JWSEncoderError |
| SE001 | JWS could not be encoded, reason: <error.localizedDescription> | JWSEncoderError |
| SE300 | JWS encoding payload is invalid | JWSEncoderError |
| SI000 | Encountered an unknown error when fetching from SID | SIDRepositoryError |
| SI001 | SID returned error 'AntragInWrongStateException' | SIDRepositoryError |
| SI400 | SID did not accept client attestation | SIDRepositoryError |
| SI401 | SID did not accept key attestation | SIDRepositoryError |
| SI402 | SID did not accept key storage resistance | SIDRepositoryError |
| SI403 | SID does not require legal representant | SIDRepositoryError |
| SI404 | Client attestation does not match the requested caseId | SIDRepositoryError |
| SI405 | Document has no NFC chip | SIDRepositoryError |
| SJ000 | SD-JWT has an unsupported digest algorithm | SdJWSDecoderError |
| SJ400 | SD-JWT has invalid format | SdJWSDecoderError |
| SJ401 | SD-JWT has not valid JSON as JWT payload | SdJWSDecoderError |
| SJ402 | SD-JWT has invalid digests | SdJWSDecoderError |
| SJ403 | SD-JWT has a disclosure without a referenced digest | SdJWSDecoderError |
| SJ404 | SD-JWT has a disclosure with invalid format | SdJWSDecoderError |
| SJ405 | SD-JWT has a duplicate claim in different disclosures | SdJWSDecoderError |
| SJ406 | SD-JWT has a forbidden claim in disclosures: <claim> | SdJWSDecoderError |
| SJ407 | SD-JWT claim uses a reserved claim name ('...' or '_sd_alg') | SdJWSDecoderError |
| SJ408 | SD-JWT has a duplicated digest | SdJWSDecoderError |
| SJ409 | SD-JWT resolved claims exceed the maximum nesting depth | SdJWSDecoderError |
| SJ410 | SD-JWT has too many disclosures | SdJWSDecoderError |
| SL300 | Token status list is not valid base64 encoded data | DecoderError |
| SM000 | No pin code found during setup of app | SetupViewModelError |
| SP000 | No selected credential found during presentation submission | SubmitPresentationUseCaseError |
| SP001 | Selected credential has no presented bundle item during presentation submission | SubmitPresentationUseCaseError |
| SP300 | Presentation authorization request has no response URI | SubmitPresentationUseCaseError |
| SR000 | SRI integrity uses an unsupported algorithm | SRIError |
| SR300 | SRI integrity hash is malformed (should be e.g. sha256-xxx) | SRIError |
| SV400 | JWS is not yet activated | JWSValidatorError |
| SV401 | JWS has an 'issued at' in the future | JWSValidatorError |
| SV402 | JWS has expired | JWSValidatorError |
| TG000 | Credential used for creating the VP token has invalid format | AnyVpTokenGeneratorError |
| TG300 | Presentation authorization request has dc_api/dc_api.jwt response mode but no origin | AnyVpTokenGeneratorError |
| TI000 | Device OS version could not be read | TechnicalInfoError |
| TL000 | Token status list index is out of bounds | DecoderError |
| TL001 | Token status list bit size is not 1, 2, 4 or 8 | DecoderError |
| TM400 | Vct of credential does not match vct on type metadata | TypeMetadataServiceError |
| TM401 | Type metadata integrity did not pass validation | TypeMetadataServiceError |
| TO000 | Torch is not available on this device. | TorchError |
| TO001 | Failed to configure the torch, reason: <error.localizedDescription> | TorchError |
| TR300 | Actor DID does not map to a trust registry | TrustRegistryUrlMapperError |
| TS400 | Trust statement validation failed | TrustStatementValidatorError |
| UE000 | Unknown encryption algorithm used | EncryptionAlgorithmError |
| UI000 | Cannot find update input file for AV Beam | UpdateInputFileUseCaseError |
| UN400 | Unique passphrase data is missing, probably entered wrong pin | UniquePassphraseRepositoryError |
| UP300 | Presentation authorization request URL is invalid | AuthorizationRequestUrlParserError |
| US000 | User is currently not logged in and tries to use LAContext | UserSessionError |
| VA000 | Key could not be generated in vault, reason: <reason> | VaultError |
| VA001 | Key could not be retrieved from vault, reason: <reason> | VaultError |
| VA002 | Key could not be deleted from vault, reason: <reason> | VaultError |
| VA003 | Public key could not be derived from private key | VaultError |
| VA004 | Could not encrypt data, reason: <reason> | VaultError |
| VA005 | Could not decrypt data, reason: <reason> | VaultError |
| VA006 | Key could not be converted to data, reason: <reason> | VaultError |
| VA007 | Secret data could not be saved, reason: <reason> | VaultError |
| VA008 | Secret data could not be deleted, reason: <reason> | VaultError |
| VA009 | Secret data could not be retrieved, reason: <reason> | VaultError |
| VA400 | Algorithm is not supported by hardware | VaultError |
| VC000 | Saved verifiable credential entity is missing some information | VerifiableCredentialError |
| VD200 | Network error during key attestation validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VD201 | Network timeout during key attestation validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VD400 | Client attestation was rejected during device security validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VD401 | Key attestation was rejected during device security validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VD402 | Key storage resistance is insufficient for device security validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VD418 | Attestation service deactivated during key attestation validation | ValidateDeviceSecurityRequirementsUseCaseError |
| VE000 | Detached JWS header algorithm is not supported | VersionEnforcementSignatureValidatorError |
| VE400 | Detached JWS was not signed by a trusted did | VersionEnforcementSignatureValidatorError |
| VJ400 | SD-JWT VC contains an unregistered non-selectively disclosable claim | VcSdJWSDecoderError |
| VM300 | Credential has vct#integrity but vct is not an URL | VcMetadataForVcSdJwtError |
| VR400 | Detached JWS not found in header of version enforcement | VersionEnforcementRepositoryError |
| VS400 | Vc schema integrity did not pass validation | VcSchemaServiceError |
| VV400 | Presentation authorization request asks for protected claims without ProtectedVerificationAuthorizationTrustStatement (pvaTS) | ValidateVerificationAuthorizationTrustStatementUseCaseError |
| WK000 | Signature/Encryption algorithm not supported for JOSE operations | JSONWebKeyError |
| WK001 | Key type is not supported for JOSE operations | JSONWebKeyError |
| WK002 | Decrypting cipher-text using given key is not possible for JOSE operation | JSONWebKeyError |
| WK003 | Failed to find given key for JOSE operation | JSONWebKeyError |
| WK004 | JOSE operation not allowed | JSONWebKeyError |
| WK005 | Invalid key format for JOSE operation | JSONWebKeyError |
| WP000 | Local pairing id count does not match remote | CompareWalletPairingUseCaseError |
| WP001 | No device with a paired wallet found | CompareWalletPairingUseCaseError |
| WV000 | JWT has expired | JSONWebValidationError |
| WV001 | JWT is not yet valid | JSONWebValidationError |
| WV002 | Audience '<audience>' is not intended for the JWT | JSONWebValidationError |
| WV003 | Required field '<key>' is missing on JWT | JSONWebValidationError |
| WV004 | Duplicate disclosure digest found in SD-JWT | JSONWebValidationError |
| WV005 | Disclosure has no matching digest reference in SD-JWT payload | JSONWebValidationError |
| WV006 | Key binding JWT is required but not present | JSONWebValidationError |
| WV007 | Key binding JWT validation failed | JSONWebValidationError |
| ZZ000 | Unexpected error: <underlyingError.localizedDescription> | CommonAppError |


## Screen Prefix Catalog

| Prefix | ViewModel |
|--------|-----------|
| AD | ActivityDetailViewModel |
| AHS | ActivityHistorySettingsViewModel |
| AL | ActivityListViewModel |
| AVIC | AVIdentityCheckViewModel |
| B | BiometricsViewModel |
| BA | BackupCreationViewModel |
| BC | BiometricChangeViewModel |
| BRK | BackupRecoveryKeyViewModel |
| BRKC | BackupRecoveryKeyConfirmationViewModel |
| BU | BackupViewModel |
| C | CameraViewModel |
| CC | CompatibleCredentialViewModel |
| CD | CredentialDetailViewModel |
| CDU | CredentialDetailUpdateViewModel |
| CNPC | ConfirmNewPinCodeViewModel |
| CO | CredentialOfferViewModel |
| CUP | CurrentPinCodeViewModel |
| H | HomeViewModel |
| I | ImprintViewModel |
| IP | InvitationProcessingViewModel |
| IT | IssuanceTypeViewModel |
| L | LoginViewModel |
| LL | LicencesListViewModel |
| LRV | LegalRepresentantVerificationViewModel |
| NCC | NoCompatibleCredentialViewModel |
| NCF | NonComplianceFormViewModel |
| NCRTS | NonComplianceReportTypeSelectionViewModel |
| NCTE | NonComplianceTextEntryViewModel |
| NDPC | NoDevicePinCodeViewModel |
| NFCS | NFCScanViewModel |
| NPC | NewPinCodeViewModel |
| OTPC | OTPCodeViewModel |
| OTPE | OTPEmailViewModel |
| PC | PinCodeViewModel |
| PCC | PinCodeConfirmationViewModel |
| PCI | PinCodeInformationViewModel |
| PE | ProximityEngagementViewModel |
| PP | PrivacyPermissionViewModel |
| PR | PresentationResultViewModel |
| PRE | PresentationErrorViewModel |
| PRR | PresentationRequestReviewViewModel |
| PUP | PushPermissionViewModel |
| RD | RecordDocumentViewModel |
| RS | RecordSelfieViewModel |
| S | SettingsViewModel |
| SD | ScanDocumentViewModel |
| SDS | ScanDocumentSubmitViewModel |
| SE | SetupViewModel |
| SEIDRF | SubmitEIDRequestFilesViewModel |
| SS | SecuritySettingsViewModel |
| STP | SetupViewModel |
| TI | TechnicalInfoViewModel |
| UR | UnregisteredRequestViewModel |
| VE | VersionEnforcementViewModel |
| WP | WalletPairingViewModel |
| WPL | WalletPairingListViewModel |
