//
//  ExpenseRowView.swift
//  ExpenseManager
//

import SwiftUI

struct ExpenseRowView: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: 14) {
            // Payment method icon
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray6).opacity(0.15))
                .frame(width: 44, height: 38)
                .overlay(
                    Image(systemName: expense.paymentMethod.iconName)
                        .font(.system(size: 16))
                        .foregroundColor(paymentIconColor)
                )
            
            // Amount + description
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("\(expense.currency.symbol)\(formattedAmount(expense.amount))")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    
                    // Split indicator
                    if let splitCount = expense.splitWithCount {
                        HStack(spacing: 2) {
                            Image(systemName: "person.2")
                                .font(.system(size: 10))
                            Text("\(splitCount)")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(.yellow)
                    }
                }
                
                Text(expense.description)
                    .font(.system(size: 13))
                    .foregroundColor(Color(.systemGray))
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Tags + time
            VStack(alignment: .trailing, spacing: 5) {
                // Tags
                HStack(spacing: 4) {
                    ForEach(visibleTags, id: \.self) { tag in
                        Text(tag)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(tagColor(for: expense.category))
                    }
                    
                    if expense.tags.count > 2 {
                        Text("+\(expense.tags.count - 2)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(tagColor(for: expense.category))
                    }
                }
                
                // Time
                Text(formattedTime)
                    .font(.system(size: 12))
                    .foregroundColor(Color(.systemGray2))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
    
    private var paymentIconColor: Color {
        switch expense.paymentMethod {
        case .cash: return .green
        case .upi: return .blue
        case .card: return .orange
        case .online: return .purple
        }
    }
    
    private var visibleTags: [String] {
        Array(expense.tags.prefix(2))
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mma"
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        return formatter.string(from: expense.date)
    }
    
    private func formattedAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
    
    private func tagColor(for category: ExpenseCategory) -> Color {
        switch category {
        case .movie: return .yellow
        case .shopping: return .green
        case .food: return .orange
        case .rent: return Color(.systemGray)
        case .others: return Color(.systemGray)
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        ExpenseRowView(expense: Expense(
            amount: 2000,
            description: "what's this paid for?",
            category: .movie,
            tags: ["movie", "cochin"],
            date: Date(),
            paymentMethod: .upi
        ))
        
        Divider().background(Color(.systemGray5))
        
        ExpenseRowView(expense: Expense(
            amount: 12000,
            description: "Ashwin restaurant",
            category: .shopping,
            tags: ["shopping", "JBH"],
            date: Date(),
            paymentMethod: .card,
            splitWithCount: 3
        ))
        
        Divider().background(Color(.systemGray5))
        
        ExpenseRowView(expense: Expense(
            amount: 5000,
            description: "Groceries",
            category: .food,
            tags: ["food"],
            date: Date(),
            paymentMethod: .cash
        ))
    }
    .background(Color.black)
}
