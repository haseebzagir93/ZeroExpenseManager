//
//  ExpenseStore.swift
//  ExpenseManager
//

import Foundation
import SwiftUI

@Observable
class ExpenseStore {
    var expenses: [Expense] = []
    var selectedMonth: Int = 8   // August
    var selectedYear: Int = 2024
    var monthlyBudget: Double = 99000
    
    // Filter & search state
    var searchText: String = ""
    var isSearchActive: Bool = false
    var selectedPaymentFilter: PaymentMethod? = nil
    var selectedSortOrder: SortOrder = .newest
    var selectedAmountFilter: AmountFilter = .all
    
    // MARK: - Computed Properties
    
    var allMonths: [(month: Int, year: Int, label: String)] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        var seen = Set<String>()
        var result: [(month: Int, year: Int, label: String)] = []
        for expense in expenses {
            let m = calendar.component(.month, from: expense.date)
            let y = calendar.component(.year, from: expense.date)
            let key = "\(m)-\(y)"
            if !seen.contains(key) {
                seen.insert(key)
                var comps = DateComponents()
                comps.month = m; comps.year = y
                let d = calendar.date(from: comps) ?? Date()
                result.append((m, y, formatter.string(from: d).uppercased()))
            }
        }
        return result.sorted { ($0.year * 100 + $0.month) > ($1.year * 100 + $1.month) }
    }
    
    var selectedMonthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        var components = DateComponents()
        components.month = selectedMonth
        components.year = selectedYear
        let date = Calendar.current.date(from: components) ?? Date()
        return formatter.string(from: date).uppercased()
    }
    
    var selectedMonthShortLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM ''yy"
        var components = DateComponents()
        components.month = selectedMonth
        components.year = selectedYear
        let date = Calendar.current.date(from: components) ?? Date()
        return formatter.string(from: date).uppercased()
    }
    
    var totalForMonth: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }
    
    var percentageChange: Int {
        return 15 // sample
    }
    
    var splitOwed: Double {
        return 20400 // sample
    }
    
    var budgetProgress: Double {
        guard monthlyBudget > 0 else { return 0 }
        return min(totalForMonth / monthlyBudget, 1.0)
    }
    
    var filteredExpenses: [Expense] {
        var result = expenses.filter { expense in
            let calendar = Calendar.current
            let month = calendar.component(.month, from: expense.date)
            let year = calendar.component(.year, from: expense.date)
            return month == selectedMonth && year == selectedYear
        }
        
        // Payment filter
        if let payment = selectedPaymentFilter {
            result = result.filter { $0.paymentMethod == payment }
        }
        
        // Amount filter
        switch selectedAmountFilter {
        case .all: break
        case .below1000: result = result.filter { $0.amount < 1000 }
        case .range1kTo5k: result = result.filter { $0.amount >= 1000 && $0.amount <= 5000 }
        case .range5kTo10k: result = result.filter { $0.amount >= 5000 && $0.amount <= 10000 }
        case .above10k: result = result.filter { $0.amount > 10000 }
        }
        
        // Search
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { expense in
                expense.description.lowercased().contains(query) ||
                expense.tags.contains(where: { $0.lowercased().contains(query) }) ||
                expense.category.displayName.lowercased().contains(query) ||
                expense.location?.lowercased().contains(query) == true
            }
        }
        
        // Sort
        switch selectedSortOrder {
        case .newest: result.sort { $0.date > $1.date }
        case .oldest: result.sort { $0.date < $1.date }
        }
        
        return result
    }
    
    var groupedExpenses: [DailyExpenseGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredExpenses) { expense in
            calendar.startOfDay(for: expense.date)
        }
        return grouped.map { DailyExpenseGroup(date: $0.key, expenses: $0.value) }
            .sorted { $0.date > $1.date }
    }
    
    /// Recent unique descriptions for quick-add chips
    var recentDescriptions: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for expense in expenses.sorted(by: { $0.date > $1.date }) {
            let desc = expense.description
            if !seen.contains(desc) && desc != "what's this paid for?" {
                seen.insert(desc)
                result.append(desc)
            }
            if result.count >= 7 { break }
        }
        return result
    }
    
    // MARK: - Init
    
    init() {
        loadSampleData()
    }
    
    // MARK: - Actions
    
    func addExpense(_ expense: Expense) {
        expenses.append(expense)
    }
    
    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
    }
    
    // MARK: - Sample Data
    
    private func loadSampleData() {
        let cal = Calendar.current
        
        func makeDate(day: Int, hour: Int, minute: Int) -> Date {
            var components = DateComponents()
            components.year = 2024
            components.month = 8
            components.day = day
            components.hour = hour
            components.minute = minute
            return cal.date(from: components) ?? Date()
        }
        
        expenses = [
            // Aug 9
            Expense(
                amount: 2000,
                description: "what's this paid for?",
                category: .movie,
                tags: ["movie", "cochin"],
                date: makeDate(day: 9, hour: 22, minute: 30),
                paymentMethod: .upi
            ),
            Expense(
                amount: 12000,
                description: "Ashwin restaurant",
                category: .shopping,
                tags: ["shopping", "JBH"],
                date: makeDate(day: 9, hour: 22, minute: 5),
                paymentMethod: .card
            ),
            Expense(
                amount: 2000,
                description: "Lulu hypermarket",
                category: .shopping,
                tags: ["shopping", "JBH"],
                date: makeDate(day: 9, hour: 22, minute: 30),
                paymentMethod: .cash,
                splitWithCount: 3
            ),
            Expense(
                amount: 2400,
                description: "Room rent",
                category: .others,
                tags: ["others"],
                date: makeDate(day: 9, hour: 12, minute: 45),
                paymentMethod: .upi
            ),
            Expense(
                amount: 2000,
                description: "Lulu hypermarket",
                category: .shopping,
                tags: ["shopping", "JBH"],
                date: makeDate(day: 9, hour: 22, minute: 30),
                paymentMethod: .cash,
                splitWithCount: 3
            ),
            
            // Aug 8
            Expense(
                amount: 5500,
                description: "Grocery shopping",
                category: .food,
                tags: ["food", "grocery"],
                date: makeDate(day: 8, hour: 18, minute: 20),
                paymentMethod: .upi
            ),
            Expense(
                amount: 1200,
                description: "Uber ride",
                category: .others,
                tags: ["transport"],
                date: makeDate(day: 8, hour: 9, minute: 15),
                paymentMethod: .online
            ),
            
            // Aug 7
            Expense(
                amount: 15000,
                description: "Electronics store",
                category: .shopping,
                tags: ["shopping", "electronics"],
                date: makeDate(day: 7, hour: 14, minute: 0),
                paymentMethod: .card,
                splitWithCount: 2
            ),
            Expense(
                amount: 3500,
                description: "Dinner at Marriott",
                category: .food,
                tags: ["food", "dining"],
                date: makeDate(day: 7, hour: 21, minute: 30),
                paymentMethod: .card
            ),
            
            // Aug 5
            Expense(
                amount: 14425,
                description: "Monthly groceries",
                category: .food,
                tags: ["food", "grocery"],
                date: makeDate(day: 5, hour: 11, minute: 0),
                paymentMethod: .cash
            ),
        ]
    }
}
