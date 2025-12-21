//
//  LoginView.swift
//  Back2Back
//
//  Created by Developer on [Date]
//

import SwiftUI

struct LoginView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var username = ""
    @State private var password = ""
    @State private var showingAlert = false
    @FocusState private var isPasswordFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Logo or App Title
                Text("Back2Back")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 30)
                
                // Login Form
                VStack(spacing: 15) {
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(authManager.isLoading)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .focused($isPasswordFieldFocused)
                        .disabled(authManager.isLoading)
                }
                .padding(.horizontal, 20)
                
                // Login Button
                Button(action: handleLogin) {
                    if authManager.isLoading {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Signing In...")
                        }
                    } else {
                        Text("Sign In")
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(authManager.isLoading ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
                .padding(.horizontal, 20)
                .disabled(authManager.isLoading || username.isEmpty || password.isEmpty)
                
                Spacer()
            }
            .navigationTitle("Login")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Login Error", isPresented: $showingAlert) {
                Button("OK") {
                    authManager.errorMessage = nil
                }
            } message: {
                Text(authManager.errorMessage ?? "An unknown error occurred")
            }
            .onChange(of: authManager.errorMessage) { errorMessage in
                showingAlert = errorMessage != nil
            }
            .onSubmit {
                if !username.isEmpty && !password.isEmpty {
                    handleLogin()
                } else if username.isEmpty {
                    // Focus remains on username field
                } else {
                    isPasswordFieldFocused = true
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private func handleLogin() {
        // Dismiss keyboard
        isPasswordFieldFocused = false
        
        // Validate input
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            authManager.errorMessage = "Please enter a username"
            showingAlert = true
            return
        }
        
        guard !password.isEmpty else {
            authManager.errorMessage = "Please enter a password"
            showingAlert = true
            return
        }
        
        // Attempt login
        authManager.login(username: username, password: password)
    }
}

#Preview {
    LoginView()
}