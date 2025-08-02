//
//  GuestProfileView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct GuestProfileView: View {
    @ObservedObject var appViewModel: AppViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Guest user header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.accentGreen.opacity(0.2))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "person.circle")
                                .font(.system(size: 50))
                                .foregroundColor(Color.accentGreen)
                        }
                        
                        VStack(spacing: 8) {
                            Text("Guest User")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textPrimary)
                            
                            Text("Sign in to sync your data across devices")
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding()
                    .cardBackground()
                    
                    // Sign in prompt
                    VStack(spacing: 16) {
                        Button(action: {
                            HapticFeedback.medium()
                            appViewModel.showAuthenticationView()
                        }) {
                            HStack {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.title2)
                                Text("Sign In / Create Account")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.gradientStart, Color.gradientEnd]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                        }
                        
                        Text("Benefits of creating an account:")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(spacing: 12) {
                            BenefitRow(
                                icon: "icloud.fill",
                                title: "Cloud Sync",
                                description: "Access your fines on all devices"
                            )
                            
                            BenefitRow(
                                icon: "bell.fill",
                                title: "Smart Notifications",
                                description: "Never miss payment deadlines"
                            )
                            
                            BenefitRow(
                                icon: "lock.fill",
                                title: "Secure Backup",
                                description: "Your data is safely stored"
                            )
                            
                            BenefitRow(
                                icon: "chart.bar.fill",
                                title: "Advanced Analytics",
                                description: "Detailed spending insights"
                            )
                        }
                    }
                    .padding()
                    .cardBackground()
                    
                    // Guest mode features
                    VStack(spacing: 16) {
                        Text("What you can do as a guest:")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(spacing: 12) {
                            GuestFeatureRow(
                                icon: "plus.circle.fill",
                                title: "Add Fines",
                                description: "Record and manage your parking fines",
                                color: Color.successGreen
                            )
                            
                            GuestFeatureRow(
                                icon: "camera.fill",
                                title: "OCR Scanning",
                                description: "Extract details from fine photos",
                                color: Color.accentGreen
                            )
                            
                            GuestFeatureRow(
                                icon: "list.bullet",
                                title: "View & Organize",
                                description: "See all your fines in one place",
                                color: Color.accentBlue
                            )
                            
                            GuestFeatureRow(
                                icon: "chart.pie.fill",
                                title: "Basic Analytics",
                                description: "View spending summaries",
                                color: Color.accentOrange
                            )
                        }
                    }
                    .padding()
                    .cardBackground()
                    
                    // App info
                    VStack(spacing: 12) {
                        Text("ClearFine v1.0")
                            .font(.caption)
                            .foregroundColor(Color.textTertiary)
                        
                        Text("Your smart parking fine manager")
                            .font(.caption)
                            .foregroundColor(Color.textTertiary)
                    }
                    .padding(.bottom, 20)
                }
                .padding()
            }
            .primaryBackground()
            .navigationTitle("Account")
        }
    }
}

struct BenefitRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color.accentGreen)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary)
            }
            
            Spacer()
        }
    }
}

struct GuestFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundColor(Color.successGreen)
        }
    }
}

#Preview {
    GuestProfileView(appViewModel: AppViewModel(context: PersistenceController.preview.container.viewContext))
} 