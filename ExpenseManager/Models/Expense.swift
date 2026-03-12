//
//  Expense.swift
//  ExpenseManager
//

import Foundation

// MARK: - Currency
enum Currency: String, CaseIterable, Codable {
    case rupees = "Rupees"
    case dollar = "Dollar"
    case euro = "Euro"
    case dinar = "Dinar"
    
    var symbol: String {
        switch self {
        case .rupees: return "₹"
        case .dollar: return "$"
        case .euro: return "€"
        case .dinar: return "د.ك"
        }
    }
}

// MARK: - Expense Category
enum ExpenseCategory: String, CaseIterable, Codable {
    case movie = "movie"
    case shopping = "shopping"
    case food = "food"
    case rent = "rent"
    case others = "others"
    
    var displayName: String { rawValue }
    
    var iconName: String {
        switch self {
        case .movie: return "film"
        case .shopping: return "cart"
        case .food: return "fork.knife"
        case .rent: return "house"
        case .others: return "ellipsis.circle"
        }
    }
}

// MARK: - Payment Method
enum PaymentMethod: String, CaseIterable, Codable {
    case cash = "Cash"
    case upi = "UPI"
    case card = "Card"
    case online = "Online"
    
    var iconName: String {
        switch self {
        case .cash: return "banknote"
        case .upi: return "indianrupeesign.circle"
        case .card: return "creditcard"
        case .online: return "globe"
        }
    }
}

// MARK: - Sort Options
enum SortOrder: String, CaseIterable {
    case newest = "Newest First"
    case oldest = "Oldest First"
}

enum AmountFilter: String, CaseIterable {
    case all = "All"
    case below1000 = "Below ₹1,000"
    case range1kTo5k = "₹1,000 – ₹5,000"
    case range5kTo10k = "₹5,000 – ₹10,000"
    case above10k = "Above ₹10,000"
}

// MARK: - Expense Model
struct Expense: Identifiable, Codable {
    let id: UUID
    var amount: Double
    var description: String
    var category: ExpenseCategory
    var tags: [String]
    var date: Date
    var paymentMethod: PaymentMethod
    var splitWithCount: Int?
    var location: String?
    var currency: Currency
    
    init(
        id: UUID = UUID(),
        amount: Double,
        description: String,
        category: ExpenseCategory,
        tags: [String] = [],
        date: Date,
        paymentMethod: PaymentMethod = .cash,
        splitWithCount: Int? = nil,
        location: String? = nil,
        currency: Currency = .rupees
    ) {
        self.id = id
        self.amount = amount
        self.description = description
        self.category = category
        self.tags = tags
        self.date = date
        self.paymentMethod = paymentMethod
        self.splitWithCount = splitWithCount
        self.location = location
        self.currency = currency
    }
}

// MARK: - Grouped Expenses
struct DailyExpenseGroup: Identifiable {
    let id = UUID()
    let date: Date
    let expenses: [Expense]
    
    var totalAmount: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM ''yy"
        return formatter.string(from: date).uppercased()
    }
}
