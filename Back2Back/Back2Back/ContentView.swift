//
//  ContentView.swift
//  Back2Back
//
//  Created by Developer on [Date]
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthenticationManager()
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                MainAppView()
                    .environmentObject(authManager)
            } else {
                LoginView()
                    .environmentObject(authManager)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authManager.isAuthenticated)
    }
}

struct MainAppView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Welcome to Back2Back!")
                    .font(.title)
                    .padding()
                
                Text("You have successfully logged in.")
                    .foregroundColor(.secondary)
                    .padding(.bottom, 30)
                
                Button("Sign Out") {
                    authManager.logout()
                }
                .foregroundColor(.red)
                
                Spacer()
            }
            .navigationTitle("Back2Back")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

#Preview {
    ContentView()
}