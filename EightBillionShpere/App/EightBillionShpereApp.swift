//
//  EightBillionShpereApp.swift
//  EightBillionShpere
//
//  Created by Krishna Reddy on 20/02/26.
//

import SwiftUI

@main
struct EightBillionShpereApp: App {
    @StateObject var router = AppIntentRouter.shared
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
        }
    }
}
