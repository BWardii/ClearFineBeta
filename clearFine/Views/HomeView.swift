//
//  HomeView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var appViewModel: AppViewModel
    @State private var animateGradient = false
    
    var body: some View {
        ZStack {
            // Subtle animated gradient background
            ZStack {
                // Dominant solid blue background
                Color.primaryBlue
                    .ignoresSafeArea()
                
                // Very subtle green accent overlay
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.primaryBlue,
                        Color.primaryBlue,
                        Color.accentGreen.opacity(0.15),
                        Color.primaryBlue
                    ]),
                    startPoint: animateGradient ? .topTrailing : .bottomLeading,
                    endPoint: animateGradient ? .bottomLeading : .topTrailing
                )
                .ignoresSafeArea()
                .onAppear {
                    withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                        animateGradient.toggle()
                    }
                }
            }
            
            // Content
            VStack(spacing: 0) {
                Spacer()
                
                // Logo and title section
                VStack(spacing: 40) {
                    // ClearFine Logo - Much Bigger
                    VStack(spacing: 24) {
                        Image("ClearFineLogo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 400, height: 160)
                            .shadow(color: Color.black.opacity(0.4), radius: 25, x: 0, y: 12)
                        
                        Text("Your Smart Parking Fine Manager")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                }
                
                Spacer()
                
                // Features section
                VStack(spacing: 20) {
                    featureRow(
                        icon: "camera.fill",
                        title: "Smart OCR Scanning",
                        description: "Instantly extract fine details from photos"
                    )
                    
                    featureRow(
                        icon: "bell.fill",
                        title: "Smart Notifications",
                        description: "Never miss payment deadlines again"
                    )
                    
                    featureRow(
                        icon: "chart.bar.fill",
                        title: "Analytics & Insights",
                        description: "Track spending and identify patterns"
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 16) {
                    Button(action: {
                        HapticFeedback.medium()
                        appViewModel.continueAsGuest()
                    }) {
                        HStack {
                            Image(systemName: "play.circle.fill")
                                .font(.title2)
                            Text("Continue as Guest")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(Color.primaryBlue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.mainWhite)
                        .cornerRadius(28)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                    }
                    
                    Button(action: {
                        HapticFeedback.light()
                        appViewModel.showAuthenticationView()
                    }) {
                        HStack {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.title2)
                            Text("Sign In / Sign Up")
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(Color.white.opacity(0.9))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(28)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
        }
    }
    
    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Color.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.white)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(Color.white.opacity(0.8))
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
    }
}



#Preview {
    HomeView(appViewModel: AppViewModel(context: PersistenceController.preview.container.viewContext))
} 