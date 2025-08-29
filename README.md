# Secure Enclave iOS Demo

A comprehensive iOS application demonstrating various security features using the Secure Enclave and other iOS security APIs.

## Overview

This project provides practical examples of:
- Secure Enclave key generation and management
- Biometric authentication (Face ID/Touch ID)
- Data encryption and decryption
- Digital signatures
- Secure storage with Keychain
- Password management
- Cryptographic operations
- Key exchange protocols

## Requirements

- iOS 14.0+
- Xcode 13.0+
- Physical iOS device (Secure Enclave not available on simulator)
- Device with Touch ID or Face ID enrolled

## Features

### 1. Secure Enclave Management
- Hardware-based key storage
- Key generation with/without biometric protection
- Public key export
- Key deletion

### 2. Biometric Authentication
- Face ID/Touch ID integration
- Passcode fallback
- Device owner authentication
- Error handling for various scenarios

### 3. Encryption/Decryption
- Secure Enclave-based encryption
- AES-GCM symmetric encryption
- Biometric-protected decryption
- Data integrity verification

### 4. Digital Signatures
- Document signing with Secure Enclave
- Signature verification
- Non-repudiation demonstration
- Tamper detection

### 5. Secure Storage
- Keychain integration
- Biometric-protected storage
- Password management
- Secure notes with encryption

### 6. Cryptographic Examples
- SHA-256/384/512 hashing
- HMAC generation and verification
- Secure random number generation
- Password derivation (PBKDF2)
- Elliptic Curve Diffie-Hellman key exchange

## Architecture

The project follows MVVM architecture:
- **Models**: Security managers (SecureEnclaveManager, BiometricAuthManager, etc.)
- **Views**: SwiftUI views for each feature
- **ViewModels**: Business logic and state management

## Key Components

### SecureEnclaveManager
Handles all Secure Enclave operations including key generation, encryption, decryption, and digital signatures.

### BiometricAuthManager
Manages biometric authentication with comprehensive error handling and fallback options.

### SecureStorageManager
Provides secure storage using Keychain Services with optional biometric protection.

### CryptographyExamples
Demonstrates various cryptographic operations using CryptoKit and Security framework.

## Security Best Practices Demonstrated

1. **Hardware Security**: Utilizes Secure Enclave for key storage
2. **Authentication**: Implements multiple authentication methods
3. **Data Protection**: Shows proper encryption/decryption patterns
4. **Key Management**: Demonstrates secure key lifecycle
5. **Error Handling**: Comprehensive error handling for security operations

## Usage Examples

### Generate a Secure Enclave Key
```swift
let manager = SecureEnclaveManager()
try manager.generateKey(requiresBiometry: true)
```

### Encrypt Data
```swift
let encrypted = try manager.encryptData(plainData)
```

### Create Digital Signature
```swift
let signature = try manager.signData(documentData, 
    authenticationReason: "Sign document")
```

### Store Password Securely
```swift
let storage = SecureStorageManager()
try storage.savePassword(password, 
    for: account, 
    service: service, 
    requiresBiometry: true)
```

## Educational Value

This project is ideal for:
- Understanding iOS security architecture
- Learning about hardware-based security
- Implementing secure authentication flows
- Practicing cryptographic operations
- Building secure iOS applications

## Testing

1. Run on a physical iOS device
2. Ensure biometrics are enrolled in Settings
3. Test each feature thoroughly
4. Verify error scenarios

## Security Considerations

- Never store sensitive data in UserDefaults
- Always use hardware-backed keys when available
- Implement proper authentication before sensitive operations
- Handle errors gracefully without exposing sensitive information
- Regular security audits recommended

## License

This project is for educational purposes. Please review and comply with Apple's security guidelines when implementing in production applications.