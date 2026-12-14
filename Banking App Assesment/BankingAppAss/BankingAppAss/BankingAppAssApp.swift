//
//  BankingAppAssApp.swift
//  BankingAppAss
//
//  Created by Faaiq Akhtar on 11/12/26.
//

import SwiftUI

@main
struct BankingAppAssApp: App {
    
    @StateObject private var coordinator = AppCoordinator(sessionStore: KeychainSessionStore())
    private let dependencies = AppDependencies.live

       var body: some Scene {
           WindowGroup {
               RootView(dependencies: dependencies)
                   .environmentObject(coordinator)
           }
       }
}
