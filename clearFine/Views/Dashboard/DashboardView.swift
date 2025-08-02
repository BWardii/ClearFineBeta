//
//  DashboardView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct DashboardView: View {
    @ObservedObject var dataService: DataService
    @ObservedObject var authService: AuthenticationService
    @State private var showingFineEntry = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome header
                    welcomeHeader
                    
                    // Summary cards
                    summaryCards
                    
                    // Recent fines
                    recentFinesSection
                    
                    // Quick actions
                    quickActionsSection
                }
                .padding()
            }
            .primaryBackground()
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.primaryBlue, for: .navigationBar)
            .onAppear {
                // Set navigation title color to green
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = UIColor(Color.primaryBlue)
                appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.accentGreen)]
                appearance.titleTextAttributes = [.foregroundColor: UIColor(Color.accentGreen)]
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
            }
            .refreshable {
                dataService.fetchFines()
            }
        }
    }
    
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back,")
                        .font(.subheadline)
                        .foregroundColor(Color.textSecondary)
                    
                    Text(authService.currentUser?.firstName ?? "User")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary)
                }
                
                Spacer()
                
                // Notification badge
                Button(action: {}) {
                    ZStack {
                        Circle()
                            .fill(Color.accentGreen.opacity(0.2))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "bell.fill")
                            .font(.title3)
                            .foregroundColor(Color.accentGreen)
                    }
                }
            }
            
            Text("Manage your parking fines efficiently")
                .font(.subheadline)
                .foregroundColor(Color.textSecondary)
        }
        .padding(.horizontal, 4)
    }
    
    private var summaryCards: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.textPrimary)
            
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                                    SummaryCard(
                    title: "Unpaid",
                    value: "£\(String(format: "%.0f", dataService.getTotalUnpaidAmount()))",
                    icon: "exclamationmark.circle.fill",
                    color: Color.accentOrange
                )
                
                SummaryCard(
                    title: "This Year",
                    value: "£\(String(format: "%.0f", dataService.getTotalPaidAmount()))",
                    icon: "checkmark.circle.fill",
                    color: Color.accentGreen
                )
                }
                
                HStack(spacing: 16) {
                    SummaryCard(
                        title: "Active",
                        value: "\(dataService.getFineCountByStatus()[.unpaid] ?? 0)",
                        icon: "timer",
                        color: Color.accentBlue
                    )
                    
                    SummaryCard(
                        title: "Overdue",
                        value: "\(dataService.getFineCountByStatus()[.overdue] ?? 0)",
                        icon: "alarm.fill",
                        color: Color.errorRed
                    )
                }
            }
        }
    }
    
    private var recentFinesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Fines")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.textPrimary)
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Latest Activity")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textOnWhite)
                    
                    Spacer()
                    
                    NavigationLink("View All") {
                        FineListView(dataService: dataService)
                    }
                    .font(.caption)
                    .foregroundColor(Color.accentGreen)
                }
                
                if dataService.fines.isEmpty {
                    EmptyStateView(
                        title: "No Fines Yet",
                        subtitle: "Add your first parking fine to get started",
                        imageName: "doc.badge.plus",
                        buttonTitle: "Add Fine",
                        buttonAction: { showingFineEntry = true }
                    )
                } else {
                    LazyVStack(spacing: 8) {
                        ForEach(Array(dataService.fines.prefix(3)), id: \.id) { fine in
                            FineRowView(fine: fine, dataService: dataService)
                        }
                    }
                }
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.textPrimary)
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Get Things Done")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textOnWhite)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    QuickActionCard(
                        title: "Add Fine",
                        subtitle: "Scan or enter manually",
                        icon: "plus.circle.fill",
                        color: Color.accentGreen
                    ) {
                        showingFineEntry = true
                    }
                    
                    QuickActionCard(
                        title: "Payment Portal",
                        subtitle: "Pay online",
                        icon: "creditcard.fill",
                        color: Color.accentBlue
                    ) {
                        // Open payment portal
                    }
                    
                    QuickActionCard(
                        title: "Export Data",
                        subtitle: "Download CSV",
                        icon: "square.and.arrow.up.fill",
                        color: Color.accentPurple
                    ) {
                        exportData()
                    }
                    
                    QuickActionCard(
                        title: "Analytics",
                        subtitle: "View insights",
                        icon: "chart.bar.fill",
                        color: Color.accentOrange
                    ) {
                        // Navigate to analytics
                    }
                }
            }
            .padding()
            .cardBackground()
        }
        .sheet(isPresented: $showingFineEntry) {
            NavigationView {
                FineEntryView(
                    fineEntryViewModel: FineEntryViewModel(
                        dataService: dataService,
                        ocrService: OCRService(),
                        authService: authService
                    )
                )
            }
        }
    }
    
    private func exportData() {
        let csvData = dataService.exportToCSV()
        let activityVC = UIActivityViewController(
            activityItems: [csvData],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityVC, animated: true)
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                
                Spacer()
                
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textOnWhite)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(Color.textOnWhite.opacity(0.7))
        }
        .padding()
        .background(Color.mainWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)
                    
                    Spacer()
                }
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textOnWhite)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Color.textOnWhite.opacity(0.7))
            }
            .padding()
            .background(Color.mainWhite)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String
    let imageName: String
    let buttonTitle: String
    let buttonAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.accentGreen.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: imageName)
                    .font(.system(size: 32))
                    .foregroundColor(Color.accentGreen)
            }
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textOnWhite)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Color.textOnWhite.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            Button(action: buttonAction) {
                Text(buttonTitle)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gradientStart, Color.gradientEnd]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardView(
        dataService: DataService(context: PersistenceController.preview.container.viewContext),
        authService: AuthenticationService(context: PersistenceController.preview.container.viewContext)
    )
} 