//
//  Extensions.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import SwiftUI

// MARK: - Date Extensions
extension Date {
    func formatted(style: DateFormatter.Style) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        return formatter.string(from: self)
    }
    
    func isToday() -> Bool {
        Calendar.current.isDateInToday(self)
    }
    
    func isWithinDays(_ days: Int) -> Bool {
        let calendar = Calendar.current
        guard let futureDate = calendar.date(byAdding: .day, value: days, to: Date()) else {
            return false
        }
        return self <= futureDate
    }
    
    func daysFromNow() -> Int {
        Calendar.current.dateComponents([.day], from: Date(), to: self).day ?? 0
    }
}

// MARK: - Color Extensions
extension Color {
    // Primary Theme Colors - Dark Blue
    static let primaryBlue = Color(red: 0.051, green: 0.118, blue: 0.259) // #0D1E42 - Deep Navy
    static let primaryDark = Color(red: 0.027, green: 0.063, blue: 0.145) // #071025 - Darker Navy
    static let primaryLight = Color(red: 0.094, green: 0.176, blue: 0.365) // #182D5D - Lighter Navy
    
    // Background Colors - Dark Blue Theme
    static let backgroundPrimary = Color(red: 0.027, green: 0.063, blue: 0.145) // #071025 - Main Background
    static let backgroundSecondary = Color(red: 0.051, green: 0.118, blue: 0.259) // #0D1E42 - Secondary Background
    static let backgroundCard = Color(red: 0.094, green: 0.176, blue: 0.365) // #182D5D - Card Background
    static let backgroundGray = Color(red: 0.973, green: 0.980, blue: 0.988) // #F8FAFC - Light mode fallback
    
    // Main Colors - White
    static let mainWhite = Color.white
    static let mainOffWhite = Color(red: 0.980, green: 0.984, blue: 0.992) // #FAFBFD - Slightly off white
    static let mainGray = Color(red: 0.941, green: 0.953, blue: 0.969) // #F0F3F7 - Very light gray
    
    // Accent Colors - Green Primary
    static let accentGreen = Color(red: 0.133, green: 0.698, blue: 0.298) // #22B24C - Vibrant Green
    static let accentGreenLight = Color(red: 0.220, green: 0.804, blue: 0.412) // #38CD69 - Light Green
    static let accentGreenDark = Color(red: 0.067, green: 0.545, blue: 0.200) // #118B32 - Dark Green
    
    // Secondary Accent Colors
    static let accentBlue = Color(red: 0.235, green: 0.635, blue: 0.976) // #3CA2F9 - Bright Blue
    static let accentOrange = Color(red: 0.918, green: 0.345, blue: 0.047) // #EA580C - Orange for warnings
    static let accentPurple = Color(red: 0.537, green: 0.310, blue: 0.890) // #8950E3 - Purple for special actions
    
    // Status Colors
    static let successGreen = Color(red: 0.133, green: 0.698, blue: 0.298) // #22B24C - Success
    static let warningYellow = Color(red: 0.976, green: 0.710, blue: 0.043) // #F9B50B - Warning
    static let warningOrange = Color(red: 0.918, green: 0.345, blue: 0.047) // #EA580C - Orange for warnings
    static let errorRed = Color(red: 0.937, green: 0.263, blue: 0.263) // #EF4343 - Error
    static let infoBlue = Color(red: 0.235, green: 0.635, blue: 0.976) // #3CA2F9 - Info
    static let brightBlue = Color(red: 0.235, green: 0.635, blue: 0.976) // #3CA2F9 - Bright Blue
    static let primaryPurple = Color(red: 0.537, green: 0.310, blue: 0.890) // #8950E3 - Purple
    
    // Gradient Colors - Dark Blue to Green
    static let gradientStart = Color(red: 0.051, green: 0.118, blue: 0.259) // #0D1E42 - Dark Blue
    static let gradientEnd = Color(red: 0.133, green: 0.698, blue: 0.298) // #22B24C - Green
    
    // Text Colors
    static let textPrimary = Color.white // Primary text on dark backgrounds
    static let textSecondary = Color(red: 0.780, green: 0.824, blue: 0.890) // #C7D2E3 - Secondary text
    static let textTertiary = Color(red: 0.612, green: 0.682, blue: 0.788) // #9CAEC9 - Tertiary text
    static let textOnWhite = Color(red: 0.094, green: 0.176, blue: 0.365) // #182D5D - Text on white backgrounds
    
    // Legacy aliases for backward compatibility
    static let accentTeal = accentGreen
    static let accentPink = accentPurple
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - String Extensions
extension String {
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPred.evaluate(with: self)
    }
    
    func formattedPhoneNumber() -> String {
        let cleaned = self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        
        if cleaned.count == 10 {
            let start = cleaned.startIndex
            let area = cleaned[start..<cleaned.index(start, offsetBy: 3)]
            let middle = cleaned[cleaned.index(start, offsetBy: 3)..<cleaned.index(start, offsetBy: 6)]
            let end = cleaned[cleaned.index(start, offsetBy: 6)...]
            return "(\(area)) \(middle)-\(end)"
        }
        
        return self
    }
    
    func truncated(to length: Int) -> String {
        if self.count <= length {
            return self
        }
        return String(self.prefix(length)) + "..."
    }
}

// MARK: - Double Extensions
extension Double {
    func formatted(as currency: String = "GBP") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.locale = Locale(identifier: "en_GB")
        return formatter.string(from: NSNumber(value: self)) ?? "£\(String(format: "%.2f", self))"
    }
    
    func rounded(to places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

// MARK: - View Extensions
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    func gradientBackground() -> some View {
        self.background(
            LinearGradient(
                gradient: Gradient(colors: [Color.gradientStart, Color.gradientEnd]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
    
    func cardBackground() -> some View {
        self.background(Color.mainOffWhite)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    func primaryBackground() -> some View {
        self.background(Color.primaryBlue)
    }
}

// MARK: - Custom Shapes
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Haptic Feedback
struct HapticFeedback {
    static func light() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    static func medium() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    static func heavy() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
    
    static func success() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
    }
    
    static func warning() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.warning)
    }
    
    static func error() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.error)
    }
}

// MARK: - Network Monitor
import Network

class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    
    @Published var isConnected = true
    @Published var connectionType = ConnectionType.unknown
    
    enum ConnectionType {
        case wifi, cellular, ethernet, unknown
    }
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.getConnectionType(path)
            }
        }
        monitor.start(queue: queue)
    }
    
    private func getConnectionType(_ path: NWPath) {
        if path.usesInterfaceType(.wifi) {
            connectionType = .wifi
        } else if path.usesInterfaceType(.cellular) {
            connectionType = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            connectionType = .ethernet
        } else {
            connectionType = .unknown
        }
    }
} 