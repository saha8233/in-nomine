//
//  MainTabView.swift
//  In Nomine
//
//  Created by Sam  Harris on 8/31/26.
//

import SwiftUI

  struct MainTabView: View {
      @Binding var isLoggedIn: Bool

      var body: some View {
          TabView {
              TodayView(isLoggedIn: $isLoggedIn)
                  .tabItem {
                      Label("Today", systemImage: "sun.max")
                  }

              PrayersView()
                  .tabItem {
                      Label("Prayers", systemImage: "hands.and.sparkles")
                  }

              ConfessionView()
                  .tabItem {
                      Label("Confession", systemImage: "cross")
                  }
          }
      }
  }
