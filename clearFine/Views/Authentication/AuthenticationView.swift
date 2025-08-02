//
//  AuthenticationView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct AuthenticationView: View {
    @ObservedObject var authService: AuthenticationService
    @State private var isSignUp = false
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phoneNumber = ""
    @State private var showingAlert = false
    @State private var useBiometrics = false
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 60)
                    
                    // App logo and title
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.accentGreen.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "car.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color.accentGreen)
                        }
                        
                        Text("ClearFine")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Your smart parking fine manager")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                    }
                    .padding(.bottom, 20)
                    
                    // Auth form
                    VStack(spacing: 16) {
                        if isSignUp {
                            signUpForm
                        } else {
                            signInForm
                        }
                        
                        // Switch between sign in/sign up
                        HStack {
                            Text(isSignUp ? "Already have an account?" : "Don't have an account?")
                                .foregroundColor(.textSecondary)
                            
                            Button(isSignUp ? "Sign In" : "Sign Up") {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isSignUp.toggle()
                                    clearForm()
                                }
                            }
                            .foregroundColor(Color.accentGreen)
                            .fontWeight(.medium)
                        }
                        .padding(.top, 8)
                        
                        // Biometric authentication option (for existing users)
                        if !isSignUp && authService.currentUser?.enableBiometricAuth == true {
                            Divider()
                                .padding(.vertical, 8)
                            
                            Button(action: {
                                authService.authenticateWithBiometrics()
                            }) {
                                HStack {
                                    Image(systemName: "faceid")
                                        .font(.title2)
                                    Text("Use Face ID / Touch ID")
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(Color.accentGreen)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.accentGreen.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer(minLength: 40)
                }
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(Color.backgroundPrimary)
        .alert("Authentication Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(authService.authenticationError ?? "An unknown error occurred")
        }
        .onChange(of: authService.authenticationError) { error in
            if error != nil {
                showingAlert = true
            }
        }
    }
    
    private var signInForm: some View {
        VStack(spacing: 16) {
            CustomTextField(
                title: "Email",
                text: $email,
                icon: "envelope",
                keyboardType: .emailAddress
            )
            
            CustomSecureField(
                title: "Password",
                text: $password,
                icon: "lock"
            )
            
            Button(action: signIn) {
                HStack {
                    if authService.isAuthenticated {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Sign In")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.gradientStart, Color.gradientEnd]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(email.isEmpty || password.isEmpty)
            .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)
        }
    }
    
    private var signUpForm: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                CustomTextField(
                    title: "First Name",
                    text: $firstName,
                    icon: "person"
                )
                
                CustomTextField(
                    title: "Last Name",
                    text: $lastName,
                    icon: "person"
                )
            }
            
            CustomTextField(
                title: "Email",
                text: $email,
                icon: "envelope",
                keyboardType: .emailAddress
            )
            
            CustomTextField(
                title: "Phone (Optional)",
                text: $phoneNumber,
                icon: "phone",
                keyboardType: .phonePad
            )
            
            CustomSecureField(
                title: "Password",
                text: $password,
                icon: "lock"
            )
            
            CustomSecureField(
                title: "Confirm Password",
                text: $confirmPassword,
                icon: "lock"
            )
            
            Button(action: signUp) {
                Text("Create Account")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gradientStart, Color.gradientEnd]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!isSignUpValid)
            .opacity(isSignUpValid ? 1.0 : 0.6)
        }
    }
    
    private var isSignUpValid: Bool {
        !email.isEmpty && !password.isEmpty && !firstName.isEmpty && !lastName.isEmpty && 
        password == confirmPassword && password.count >= 8
    }
    
    private func signIn() {
        authService.signIn(email: email, password: password)
    }
    
    private func signUp() {
        guard password == confirmPassword else {
            authService.authenticationError = "Passwords do not match"
            return
        }
        
        authService.signUp(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
            phoneNumber: phoneNumber.isEmpty ? nil : phoneNumber
        )
    }
    
    private func clearForm() {
        email = ""
        password = ""
        confirmPassword = ""
        firstName = ""
        lastName = ""
        phoneNumber = ""
    }
}

struct CustomTextField: View {
    let title: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.textSecondary)
                .frame(width: 20)
            
            TextField(title, text: $text)
                .keyboardType(keyboardType)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .foregroundColor(.textPrimary)
        }
        .padding()
        .background(Color.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct CustomSecureField: View {
    let title: String
    @Binding var text: String
    let icon: String
    @State private var isSecure = true
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.textSecondary)
                .frame(width: 20)
            
            if isSecure {
                SecureField(title, text: $text)
                    .foregroundColor(.textPrimary)
            } else {
                TextField(title, text: $text)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .foregroundColor(.textPrimary)
            }
            
            Button(action: { isSecure.toggle() }) {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .foregroundColor(.textSecondary)
            }
        }
        .padding()
        .background(Color.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    AuthenticationView(authService: AuthenticationService(context: PersistenceController.preview.container.viewContext))
} 