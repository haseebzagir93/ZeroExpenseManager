//
//  ExpenseSummaryCard.swift
//  ExpenseManager
//

import SwiftUI

struct ExpenseSummaryCard: View {
    let monthLabel: String
    let total: Double
    let percentageChange: Int
    let splitOwed: Double
    let budget: Double
    let budgetProgress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Month label
            Text("TOTAL IN \(monthLabel)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(.systemGray))
                .tracking(1.5)
            
            // Amount + percentage badge
            HStack(alignment: .top, spacing: 8) {
                Text("₹\(formattedAmount(total))")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Percentage badge
                Text("↑ \(percentageChange)%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red)
                    .clipShape(Capsule())
                    .offset(y: 6)
                
                Spacer()
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(.systemGray5).opacity(0.3))
                        .frame(height: 5)
                    
                    // Filled portion
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            LinearGradient(
                                colors: [Color.green, Color.green.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * budgetProgress, height: 5)
                }
            }
            .frame(height: 5)
            .padding(.top, 4)
            
            // Split info + budget
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("—")
                            .foregroundColor(.green)
                        Text("₹\(formattedAmount(splitOwed))")
                            .foregroundColor(.green)
                            .font(.system(size: 15, weight: .semibold))
                    }
                    Text("you get back from split")
                        .font(.system(size: 12))
                        .foregroundColor(Color(.systemGray))
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("₹\(formattedAmount(budget))")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(.systemGray))
                    
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                        .foregroundColor(Color(.systemGray2))
                }
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 0)
                .fill(Color.black)
        )
    }
    
    private func formattedAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

#Preview {
    ExpenseSummaryCard(
        monthLabel: "AUG '24",
        total: 60025.00,
        percentageChange: 15,
        splitOwed: 20400,
        budget: 99000,
        budgetProgress: 0.6
    )
    .background(Color.black)
}
