//
//  MainTabView.swift
//  In Nomine
//
//  Created by Sam  Harris on 8/31/26.
//

import SwiftUI

  struct MainTabView: View {
      var body: some View {
          TabView {
              TodayView()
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
