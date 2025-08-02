# ClearFine - Smart Parking Fine Manager

A professional iOS application built with SwiftUI that helps users track, manage, and receive timely reminders for parking fines to avoid late fees and penalties.

## 🚗 Features

### Core Functionality
- **Smart Fine Entry**: Manual input with OCR scanning support for automatic data extraction
- **Intelligent Notifications**: Customizable reminders for payment deadlines and early payment discounts
- **Comprehensive Tracking**: Monitor fine status (paid, unpaid, disputed, overdue)
- **Analytics Dashboard**: Spending insights, location analysis, and payment tracking
- **Data Export**: CSV export and sharing capabilities

### User Experience
- **Modern UI/UX**: Clean, intuitive interface following Apple's Human Interface Guidelines
- **Dark Mode Support**: Automatic system theme adaptation
- **Accessibility**: VoiceOver support, Dynamic Type, high contrast modes
- **Biometric Security**: Face ID/Touch ID authentication option

### Privacy & Security
- **Local-First**: Data stored securely on device with optional iCloud sync
- **Encryption**: Sensitive data encrypted at rest
- **Privacy Controls**: Granular data sharing and sync preferences

## 🏗 Architecture

### MVVM Pattern
- **Models**: Core Data entities for Fine and User management
- **Views**: SwiftUI components organized by feature
- **ViewModels**: Business logic and state management
- **Services**: Dedicated services for authentication, notifications, OCR, and data management

### Project Structure
```
ClearFine/
├── Models/
│   ├── Fine.swift                 # Core Data model for parking fines
│   ├── User.swift                 # User profile and preferences
│   └── CoreDataModels/
│       ├── PersistenceController.swift
│       └── DataModel.xcdatamodeld
├── Views/
│   ├── Authentication/
│   │   ├── OnboardingView.swift
│   │   └── AuthenticationView.swift
│   ├── Dashboard/
│   │   └── DashboardView.swift
│   ├── FineEntry/
│   │   └── FineEntryView.swift
│   ├── FineList/
│   │   └── FineListView.swift
│   ├── FineDetail/
│   │   └── FineDetailView.swift
│   ├── Analytics/
│   │   └── AnalyticsView.swift
│   └── Profile/
│       └── ProfileView.swift
├── ViewModels/
│   ├── AppViewModel.swift
│   └── FineEntryViewModel.swift
├── Services/
│   ├── AuthenticationService.swift # User authentication and profile management
│   ├── NotificationService.swift   # Smart reminder system
│   ├── OCRService.swift           # Image text recognition
│   └── DataService.swift         # Fine management and analytics
└── Utilities/
    └── Extensions.swift           # Common utility extensions
```

## 🛠 Technical Requirements

- **iOS**: 15.0+
- **Swift**: 5.9+
- **Xcode**: 14.0+
- **Frameworks**:
  - SwiftUI for UI
  - Core Data for local storage
  - Vision for OCR
  - UserNotifications for reminders
  - LocalAuthentication for biometrics
  - Combine for reactive programming

## 🚀 Getting Started

### Prerequisites
- Xcode 14.0 or later
- iOS 15.0+ device or simulator
- Apple Developer account (for device testing)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/clearfine.git
   cd clearfine
   ```

2. Open the project in Xcode:
   ```bash
   open clearFine.xcodeproj
   ```

3. Select your target device or simulator

4. Build and run the project (⌘+R)

### Configuration
The app works out-of-the-box with default settings. For production deployment:

1. Update the bundle identifier in project settings
2. Configure App Store Connect for distribution
3. Add privacy usage descriptions in Info.plist:
   - `NSCameraUsageDescription`
   - `NSPhotoLibraryUsageDescription`
   - `NSFaceIDUsageDescription`

## 📱 Usage

### First Launch
1. Complete the onboarding flow
2. Create an account or sign in
3. Grant notification permissions for optimal experience

### Adding Fines
1. Tap "Add Fine" on the dashboard
2. Choose between camera scanning or manual entry
3. Review and correct OCR-extracted data
4. Save the fine to enable automatic reminders

### Managing Notifications
1. Access Profile → Notification Settings
2. Customize reminder types and timing
3. Set days-before-due preferences

### Analytics
- View spending trends and patterns
- Identify most common fine locations
- Track payment history and savings

## 🔒 Privacy & Security

ClearFine is built with privacy-first principles:

- **Local Storage**: All data stored locally by default
- **Optional Sync**: iCloud sync can be enabled in settings
- **Data Encryption**: Sensitive information encrypted at rest
- **Minimal Collection**: Only essential data is collected
- **User Control**: Full control over data sharing and deletion

## 🧪 Testing

### Unit Tests
Run unit tests from Xcode:
```bash
⌘+U
```

### Test Coverage
- Authentication flow
- Fine creation and management
- Notification scheduling
- Data validation and export

### Manual Testing Scenarios
1. **OCR Accuracy**: Test with various fine formats
2. **Notification Timing**: Verify reminder schedules
3. **Data Integrity**: Test sync and backup scenarios
4. **Edge Cases**: Handle network issues, storage limits

## 🔄 Core Data Schema

### Fine Entity
- `id`: UUID (Primary Key)
- `referenceNumber`: String
- `issueDate`: Date
- `dueDate`: Date
- `discountExpiryDate`: Date (Optional)
- `location`: String
- `amount`: Double
- `discountAmount`: Double
- `issuingAuthority`: String
- `vehicleRegistration`: String
- `offenseType`: String
- `offenseDescription`: String
- `status`: String (unpaid/paid/disputed/overdue)
- `paymentDate`: Date (Optional)
- `isDisputed`: Bool
- `fineImageData`: Data (Optional)
- `notes`: String (Optional)
- `createdDate`: Date
- `updatedDate`: Date

### User Entity
- `id`: UUID (Primary Key)
- `email`: String
- `firstName`: String
- `lastName`: String
- `phoneNumber`: String (Optional)
- `isAuthenticated`: Bool
- Notification preferences
- Privacy settings
- `createdDate`: Date
- `updatedDate`: Date

## 🎨 Design System

### Colors
- **Primary Blue**: #1E3A8A
- **Background Gray**: #F8FAFC
- **Accent Orange**: #EA580C (alerts/warnings)
- **Success Green**: #059669

### Typography
- System fonts with support for Dynamic Type
- Consistent weight hierarchy (regular, medium, semibold, bold)

### Components
- Reusable cards and buttons
- Consistent spacing and corner radius
- SF Symbols for iconography

## 🔮 Future Enhancements

### Planned Features
- [ ] Apple Watch companion app
- [ ] Widget support for quick fine overview
- [ ] Integration with more payment portals
- [ ] Machine learning for better OCR accuracy
- [ ] Multi-language support
- [ ] Advanced analytics with Charts framework

### Technical Improvements
- [ ] CloudKit integration for seamless sync
- [ ] Background app refresh for automatic updates
- [ ] StoreKit integration for in-app purchases
- [ ] Improved accessibility features

## 🤝 Contributing

We welcome contributions! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
- Follow Swift API Design Guidelines
- Use SwiftLint for consistent formatting
- Add comprehensive comments for complex logic
- Write unit tests for new features

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

- **Email**: support@clearfine.app
- **Issues**: [GitHub Issues](https://github.com/yourusername/clearfine/issues)
- **Documentation**: [Wiki](https://github.com/yourusername/clearfine/wiki)

## 📈 Acknowledgments

- Apple's Human Interface Guidelines
- SwiftUI community resources
- Core Data best practices
- Vision framework documentation

---

**ClearFine** - Never miss a parking fine payment again! 🚗💙 