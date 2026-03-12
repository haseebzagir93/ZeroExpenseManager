//
//  ContentView.swift
//  ExpenseManager
//
//  Created by Mohamed Haseeb on 10/03/26.
//

import SwiftUI

struct ContentView: View {
    @State private var store = ExpenseStore()
    
    var body: some View {
        HomeView(store: store)
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
