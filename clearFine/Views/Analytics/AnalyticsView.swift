//
//  AnalyticsView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @ObservedObject var dataService: DataService
    @State private var selectedPeriod: AnalyticsPeriod = .year
    @State private var showingExportOptions = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Period selector
                    periodSelector
                    
                    // Overview cards
                    overviewSection
                    
                    // Charts section
                    chartsSection
                    
                    // Insights section
                    insightsSection
                }
                .padding()
            }
            .primaryBackground()
            .navigationTitle("Analytics")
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
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingExportOptions = true }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(Color.textPrimary)
                    }
                }
            }
            .confirmationDialog("Export Options", isPresented: $showingExportOptions) {
                Button("Export CSV") {
                    exportCSV()
                }
                
                Button("Share Report") {
                    shareReport()
                }
                
                Button("Cancel", role: .cancel) { }
            }
        }
    }
    
    private var periodSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Period")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            Picker("Period", selection: $selectedPeriod) {
                ForEach(AnalyticsPeriod.allCases, id: \.self) { period in
                    Text(period.displayName).tag(period)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            .cardBackground()
        }
    }
    
    private var overviewSection: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.accentGreen)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                AnalyticsCard(
                    title: "Total Paid",
                    value: "£\(String(format: "%.0f", dataService.getTotalPaidAmount()))",
                    subtitle: "This year",
                    icon: "checkmark.circle.fill",
                    color: Color.accentGreen
                )
                
                AnalyticsCard(
                    title: "Outstanding",
                    value: "£\(String(format: "%.0f", dataService.getTotalUnpaidAmount()))",
                    subtitle: "Unpaid + Overdue",
                    icon: "exclamationmark.circle.fill",
                    color: Color.warningOrange
                )
                
                AnalyticsCard(
                    title: "Avg Monthly",
                    value: "£\(String(format: "%.0f", dataService.getAverageFineMonthlyCost()))",
                    subtitle: "Last 12 months",
                    icon: "calendar",
                    color: Color.brightBlue
                )
                
                AnalyticsCard(
                    title: "Total Fines",
                    value: "\(dataService.fines.count)",
                    subtitle: "All time",
                    icon: "doc.text",
                    color: Color.primaryPurple
                )
            }
        }
    }
    
    private var chartsSection: some View {
        VStack(spacing: 20) {
            // Monthly spending chart
            VStack(alignment: .leading, spacing: 12) {
                Text("Monthly Spending")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textOnWhite)
                
                MonthlySpendingChart(data: dataService.getMonthlySpending())
                    .frame(height: 200)
            }
            .padding()
            .cardBackground()
            
            // Status distribution chart
            VStack(alignment: .leading, spacing: 12) {
                Text("Fine Status Distribution")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textOnWhite)
                
                StatusDistributionChart(data: dataService.getFineCountByStatus())
                    .frame(height: 200)
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Insights")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.accentGreen)
            
            VStack(spacing: 12) {
                // Most common locations
                InsightCard(
                    title: "Most Common Locations",
                    icon: "location.fill",
                    color: Color.errorRed
                ) {
                    VStack(spacing: 8) {
                        ForEach(dataService.getMostCommonLocations(), id: \.location) { item in
                            HStack {
                                Text(item.location)
                                    .font(.subheadline)
                                    .foregroundColor(Color.textOnWhite)
                                Spacer()
                                Text("\(item.count)")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color.textOnWhite.opacity(0.7))
                            }
                        }
                    }
                }
                
                // Tips and recommendations
                InsightCard(
                    title: "Recommendations",
                    icon: "lightbulb.fill",
                    color: Color.warningOrange
                ) {
                    VStack(alignment: .leading, spacing: 8) {
                        if dataService.getTotalUnpaidAmount() > 0 {
                            RecommendationRow(
                                icon: "clock.fill",
                                text: "You have unpaid fines. Pay early to avoid late fees!",
                                color: Color.warningOrange
                            )
                        }
                        
                        if hasUpcomingDiscountExpiry() {
                            RecommendationRow(
                                icon: "percent",
                                text: "Early payment discounts expiring soon!",
                                color: Color.accentGreen
                            )
                        }
                        
                        RecommendationRow(
                            icon: "bell.fill",
                            text: "Enable notifications to never miss payment deadlines",
                            color: Color.brightBlue
                        )
                    }
                }
            }
        }
    }
    
    private func hasUpcomingDiscountExpiry() -> Bool {
        let upcomingExpiry = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        return dataService.fines.contains { fine in
            fine.hasEarlyPaymentDiscount &&
            fine.statusEnum == .unpaid &&
            fine.discountExpiryDate ?? Date.distantPast < upcomingExpiry
        }
    }
    
    private func exportCSV() {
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
    
    private func shareReport() {
        // Generate a summary report
        let report = generateSummaryReport()
        let activityVC = UIActivityViewController(
            activityItems: [report],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityVC, animated: true)
        }
    }
    
    private func generateSummaryReport() -> String {
        let totalPaid = dataService.getTotalPaidAmount()
        let totalUnpaid = dataService.getTotalUnpaidAmount()
        let totalFines = dataService.fines.count
        let averageMonthly = dataService.getAverageFineMonthlyCost()
        
        return """
        ClearFine Analytics Report
        Generated: \(DateFormatter.full.string(from: Date()))
        
        Summary:
        • Total Fines: \(totalFines)
        • Total Paid: £\(String(format: "%.2f", totalPaid))
        • Total Outstanding: £\(String(format: "%.2f", totalUnpaid))
        • Average Monthly Cost: £\(String(format: "%.2f", averageMonthly))
        
        Status Breakdown:
        • Paid: \(dataService.getFineCountByStatus()[.paid] ?? 0)
        • Unpaid: \(dataService.getFineCountByStatus()[.unpaid] ?? 0)
        • Overdue: \(dataService.getFineCountByStatus()[.overdue] ?? 0)
        • Disputed: \(dataService.getFineCountByStatus()[.disputed] ?? 0)
        
        Generated by ClearFine - Your Smart Parking Fine Manager
        """
    }
}

enum AnalyticsPeriod: CaseIterable {
    case month, quarter, year, all
    
    var displayName: String {
        switch self {
        case .month: return "Month"
        case .quarter: return "Quarter"
        case .year: return "Year"
        case .all: return "All Time"
        }
    }
}

struct AnalyticsCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 16, weight: .semibold))
                }
                
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.textOnWhite)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.textOnWhite)
            
            Text(subtitle)
                .font(.caption)
                .foregroundColor(Color.textOnWhite.opacity(0.7))
        }
        .padding()
        .cardBackground()
    }
}

struct InsightCard<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    let content: Content
    
    init(title: String, icon: String, color: Color, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.color = color
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 28, height: 28)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 14, weight: .semibold))
                }
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textOnWhite)
            }
            
            content
        }
        .padding()
        .cardBackground()
    }
}

struct RecommendationRow: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 20, height: 20)
                
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 10, weight: .semibold))
            }
            
            Text(text)
                .font(.caption)
                .foregroundColor(Color.textOnWhite.opacity(0.8))
            
            Spacer()
        }
    }
}

struct MonthlySpendingChart: View {
    let data: [String: Double]
    
    var body: some View {
        if data.isEmpty {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.accentGreen.opacity(0.1))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "chart.bar")
                        .font(.system(size: 32))
                        .foregroundColor(Color.accentGreen)
                }
                
                Text("No payment data available")
                    .font(.subheadline)
                    .foregroundColor(Color.textOnWhite.opacity(0.7))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            // For iOS 16+, you can use the Charts framework
            // For now, we'll show a simple bar representation
            VStack(spacing: 8) {
                ForEach(Array(data.sorted(by: { $0.key < $1.key }).prefix(6)), id: \.key) { month, amount in
                    HStack {
                        Text(month)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textOnWhite)
                            .frame(width: 60, alignment: .leading)
                        
                        GeometryReader { geometry in
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.accentGreen)
                                .frame(width: max(20, CGFloat(amount / (data.values.max() ?? 1)) * geometry.size.width * 0.8))
                        }
                        .frame(height: 24)
                        
                        Text("£\(String(format: "%.0f", amount))")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textOnWhite)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
        }
    }
}

struct StatusDistributionChart: View {
    let data: [FineStatus: Int]
    
    var body: some View {
        let total = data.values.reduce(0, +)
        
        if total == 0 {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.accentGreen.opacity(0.1))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "chart.pie")
                        .font(.system(size: 32))
                        .foregroundColor(Color.accentGreen)
                }
                
                Text("No fine data available")
                    .font(.subheadline)
                    .foregroundColor(Color.textOnWhite.opacity(0.7))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 12) {
                // Simple pie chart representation using circles
                HStack(spacing: 20) {
                    ForEach(FineStatus.allCases, id: \.self) { status in
                        let count = data[status] ?? 0
                        let percentage = Double(count) / Double(total)
                        
                        if count > 0 {
                            VStack(spacing: 6) {
                                Circle()
                                    .fill(statusColor(for: status))
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Text("\(Int(percentage * 100))%")
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    )
                                
                                Text(status.displayName)
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundColor(Color.textOnWhite)
                                
                                Text("\(count)")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color.textOnWhite.opacity(0.7))
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func statusColor(for status: FineStatus) -> Color {
        switch status {
        case .unpaid: return Color.warningOrange
        case .paid: return Color.accentGreen
        case .disputed: return Color.brightBlue
        case .overdue: return Color.errorRed
        }
    }
}

extension DateFormatter {
    static let full: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview {
    AnalyticsView(dataService: DataService(context: PersistenceController.preview.container.viewContext))
} 