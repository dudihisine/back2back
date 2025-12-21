//
//  AuthenticationManager.swift
//  Back2Back
//
//  Created by Developer on [Date]
//

import Foundation
import Security
import Combine

@MainActor
class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let keychainService = "com.back2back.credentials"
    private let usernameKey = "username"
    private let tokenKey = "auth_token"
    
    private var loginTask: Task<Void, Never>?
    
    init() {
        checkExistingAuthentication()
    }
    
    deinit {
        loginTask?.cancel()
    }
    
    func login(username: String, password: String) {
        // Cancel any existing login task
        loginTask?.cancel()
        
        // Validate input parameters
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !password.isEmpty else {
            errorMessage = "Username and password cannot be empty"
            return
        }
        
        loginTask = Task {
            await performLogin(username: username, password: password)
        }
    }
    
    private func performLogin(username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Simulate network request with timeout
            let result = try await withTimeout(seconds: 30) {
                try await authenticateUser(username: username, password: password)
            }
            
            if let token = result.token {
                // Store credentials securely
                try saveCredentialsToKeychain(username: username, token: token)
                isAuthenticated = true
            } else {
                errorMessage = "Authentication failed: Invalid credentials"
            }
        } catch {
            handleLoginError(error)
        }
        
        isLoading = false
    }
    
    private func authenticateUser(username: String, password: String) async throws -> AuthResult {
        // Simulate API call - replace with actual implementation
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
        
        // Mock authentication logic
        if username.lowercased() == "test" && password == "password" {
            return AuthResult(token: "mock_token_\(UUID().uuidString)", success: true)
        } else {
            throw AuthError.invalidCredentials
        }
    }
    
    private func handleLoginError(_ error: Error) {
        switch error {
        case AuthError.invalidCredentials:
            errorMessage = "Invalid username or password"
        case AuthError.networkError:
            errorMessage = "Network connection failed. Please check your internet connection."
        case AuthError.timeout:
            errorMessage = "Login request timed out. Please try again."
        case is CancellationError:
            // Task was cancelled, don't show error
            break
        default:
            errorMessage = "An unexpected error occurred. Please try again."
        }
    }
    
    func logout() {
        loginTask?.cancel()
        
        do {
            try clearCredentialsFromKeychain()
        } catch {
            print("Warning: Failed to clear keychain: \(error.localizedDescription)")
        }
        
        isAuthenticated = false
        errorMessage = nil
    }
    
    private func checkExistingAuthentication() {
        do {
            let token = try getTokenFromKeychain()
            if !token.isEmpty {
                isAuthenticated = true
            }
        } catch {
            // No existing credentials or keychain error - start fresh
            isAuthenticated = false
        }
    }
    
    // MARK: - Keychain Operations
    
    private func saveCredentialsToKeychain(username: String, token: String) throws {
        // Save username
        try saveToKeychain(key: usernameKey, value: username)
        // Save token
        try saveToKeychain(key: tokenKey, value: token)
    }
    
    private func saveToKeychain(key: String, value: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw AuthError.keychainError("Failed to encode data")
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw AuthError.keychainError("Failed to save to keychain: \(status)")
        }
    }
    
    private func getTokenFromKeychain() throws -> String {
        return try getFromKeychain(key: tokenKey)
    }
    
    private func getFromKeychain(key: String) throws -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            throw AuthError.keychainError("Failed to retrieve from keychain: \(status)")
        }
        
        guard let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            throw AuthError.keychainError("Failed to decode keychain data")
        }
        
        return value
    }
    
    private func clearCredentialsFromKeychain() throws {
        try deleteFromKeychain(key: usernameKey)
        try deleteFromKeychain(key: tokenKey)
    }
    
    private func deleteFromKeychain(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AuthError.keychainError("Failed to delete from keychain: \(status)")
        }
    }
}

// MARK: - Supporting Types

struct AuthResult {
    let token: String?
    let success: Bool
}

enum AuthError: Error, LocalizedError {
    case invalidCredentials
    case networkError
    case timeout
    case keychainError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid credentials provided"
        case .networkError:
            return "Network connection failed"
        case .timeout:
            return "Request timed out"
        case .keychainError(let message):
            return "Keychain error: \(message)"
        }
    }
}

// MARK: - Timeout Helper

func withTimeout<T>(seconds: TimeInterval, operation: @escaping () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask {
            try await operation()
        }
        
        group.addTask {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            throw AuthError.timeout
        }
        
        guard let result = try await group.next() else {
            throw AuthError.timeout
        }
        
        group.cancelAll()
        return result
    }
}