//
//  ContentView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var appViewModel: AppViewModel
    
    init() {
        let context = PersistenceController.shared.container.viewContext
        _appViewModel = StateObject(wrappedValue: AppViewModel(context: context))
    }
    
    var body: some View {
        Group {
            if appViewModel.showOnboarding {
                OnboardingView(appViewModel: appViewModel)
                    .primaryBackground()
            } else if appViewModel.showAuthentication {
                AuthenticationView(authService: appViewModel.authService)
                    .primaryBackground()
                    .overlay(
                        // Close button for authentication view
                        VStack {
                            HStack {
                                Spacer()
                                Button(action: {
                                    appViewModel.hideAuthenticationView()
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.textSecondary)
                                        .background(Color.backgroundCard)
                                        .clipShape(Circle())
                                }
                                .padding()
                            }
                            Spacer()
                        }
                    )
            } else if appViewModel.authService.isAuthenticated || appViewModel.isGuestMode {
                MainTabView(appViewModel: appViewModel)
                    .primaryBackground()
            } else {
                HomeView(appViewModel: appViewModel)
            }
        }
    }
}

struct MainTabView: View {
    @ObservedObject var appViewModel: AppViewModel
    
    var body: some View {
        TabView(selection: $appViewModel.selectedTab) {
            DashboardView(
                dataService: appViewModel.dataService,
                authService: appViewModel.authService
            )
            .tabItem {
                Image(systemName: "house.fill")
                Text("Dashboard")
            }
            .tag(0)
            
            FineEntryView(
                fineEntryViewModel: FineEntryViewModel(
                    dataService: appViewModel.dataService,
                    ocrService: appViewModel.ocrService,
                    authService: appViewModel.authService
                )
            )
            .tabItem {
                Image(systemName: "plus.circle.fill")
                Text("Add Fine")
            }
            .tag(1)
            
            FineListView(dataService: appViewModel.dataService)
            .tabItem {
                Image(systemName: "list.bullet")
                Text("My Fines")
            }
            .tag(2)
            
            AnalyticsView(dataService: appViewModel.dataService)
            .tabItem {
                Image(systemName: "chart.bar.fill")
                Text("Analytics")
            }
            .tag(3)
            
            if appViewModel.isGuestMode {
                GuestProfileView(appViewModel: appViewModel)
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("Account")
                    }
                    .tag(4)
            } else {
                ProfileView(
                    authService: appViewModel.authService,
                    dataService: appViewModel.dataService
                )
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
                .tag(4)
            }
        }
        .accentColor(Color.accentGreen)
        .primaryBackground()
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
