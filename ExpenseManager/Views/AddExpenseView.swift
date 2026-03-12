//
//  AddExpenseView.swift
//  ExpenseManager
//

import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: ExpenseStore
    
    @State private var amountString = "00.00"
    @State private var descriptionText = ""
    @State private var selectedCurrency: Currency = .rupees
    @State private var selectedDescription: String? = nil
    @State private var hasDecimal = false
    @State private var decimalDigits = 0
    
    private let columns = [
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1)
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Top area
            topSection
            
            // Calculator + currency
            calculatorSection
        }
        .background(Color.black)
        .ignoresSafeArea(.container, edges: .bottom)
    }
    
    // MARK: - Top Section
    
    private var topSection: some View {
        VStack(spacing: 20) {
            // Close button
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(.systemGray))
                        .frame(width: 36, height: 36)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            
            // Title
            Text("add expense")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            // Amount display
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(selectedCurrency.symbol)
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(Color(.systemGray))
                Text(amountString)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.top, 4)
            
            // Dotted underline
            DottedLine()
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .foregroundColor(Color(.systemGray3))
                .frame(height: 1)
                .padding(.horizontal, 60)
            
            // Description field
            ZStack {
                if descriptionText.isEmpty && selectedDescription == nil {
                    Text("what's this paid for?")
                        .font(.system(size: 14))
                        .foregroundColor(Color(.systemGray2))
                }
                TextField("", text: $descriptionText)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6).opacity(0.2))
            )
            .padding(.horizontal, 60)
            
            // Recent description chips
            recentChips
                .padding(.top, 4)
            
            Spacer()
            
            // Confirm FAB
            HStack {
                Spacer()
                Button {
                    saveAndDismiss()
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 56, height: 56)
                        .background(Color.green)
                        .clipShape(Circle())
                        .shadow(color: .green.opacity(0.4), radius: 8, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 16)
            }
        }
    }
    
    // MARK: - Recent Chips
    
    private var recentChips: some View {
        let chips = store.recentDescriptions
        
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 8) {
                ForEach(chips, id: \.self) { desc in
                    Button {
                        selectedDescription = desc
                        descriptionText = desc
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "creditcard")
                                .font(.system(size: 11))
                                .foregroundColor(Color(.systemGray2))
                            Text(desc)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(selectedDescription == desc ? .white : Color(.systemGray))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemGray6).opacity(selectedDescription == desc ? 0.35 : 0.15))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(selectedDescription == desc ? Color.white.opacity(0.3) : Color.clear, lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .frame(height: 40)
    }
    
    // MARK: - Calculator Section
    
    private var calculatorSection: some View {
        VStack(spacing: 0) {
            // Currency selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Currency.allCases, id: \.self) { currency in
                        Button {
                            selectedCurrency = currency
                        } label: {
                            HStack(spacing: 6) {
                                Text(currency.symbol)
                                    .font(.system(size: 13, weight: .semibold))
                                Text(currency.rawValue)
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .foregroundColor(selectedCurrency == currency ? .white : Color(.systemGray))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedCurrency == currency ? Color.white.opacity(0.12) : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(selectedCurrency == currency ? Color.white.opacity(0.5) : Color(.systemGray4), lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            
            // Calculator grid
            VStack(spacing: 1) {
                calcRow(keys: [.paren("("), .paren(")"), .backspace, .op("÷")])
                calcRow(keys: [.num("1"), .num("2"), .num("3"), .op("×")])
                calcRow(keys: [.num("4"), .num("5"), .num("6"), .op("−")])
                calcRow(keys: [.num("7"), .num("8"), .num("9"), .op("+")])
                calcRow(keys: [.num(","), .num("0"), .num("."), .equals])
            }
        }
        .background(Color(white: 0.12))
    }
    
    // MARK: - Calc Key Types
    
    enum CalcKey: Hashable {
        case num(String)
        case op(String)
        case paren(String)
        case backspace
        case equals
        
        var label: String {
            switch self {
            case .num(let s): return s
            case .op(let s): return s
            case .paren(let s): return s
            case .backspace: return "⌫"
            case .equals: return "="
            }
        }
        
        var isOperator: Bool {
            switch self {
            case .op, .equals: return true
            default: return false
            }
        }
    }
    
    private func calcRow(keys: [CalcKey]) -> some View {
        HStack(spacing: 1) {
            ForEach(keys, id: \.self) { key in
                Button {
                    handleKey(key)
                } label: {
                    Text(key.label)
                        .font(.system(size: key == .equals ? 26 : 22, weight: key.isOperator ? .medium : .regular))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(keyBackground(for: key))
                }
            }
        }
    }
    
    private func keyBackground(for key: CalcKey) -> Color {
        switch key {
        case .op: return Color(white: 0.2)
        case .equals: return Color(white: 0.18)
        case .paren, .backspace: return Color(white: 0.16)
        default: return Color(white: 0.14)
        }
    }
    
    // MARK: - Key Handling
    
    private func handleKey(_ key: CalcKey) {
        switch key {
        case .num(let digit):
            if digit == "." {
                if !hasDecimal {
                    hasDecimal = true
                    decimalDigits = 0
                    if amountString == "00.00" { amountString = "0." }
                    else {
                        // Remove trailing decimals and add dot
                        if let dotIdx = amountString.firstIndex(of: ".") {
                            amountString = String(amountString[..<dotIdx]) + "."
                        }
                    }
                }
            } else if digit == "," {
                // comma is a no-op on amount
            } else {
                appendDigit(digit)
            }
        case .backspace:
            deleteLastDigit()
        case .op, .paren, .equals:
            // Simple calculator — operators ignored for MVP
            break
        }
    }
    
    private func appendDigit(_ d: String) {
        if amountString == "00.00" {
            if hasDecimal {
                amountString = "0." + d
                decimalDigits = 1
            } else {
                amountString = d
            }
            return
        }
        
        if hasDecimal {
            if decimalDigits < 2 {
                amountString += d
                decimalDigits += 1
            }
        } else {
            amountString += d
            // format with commas
            if let val = Double(amountString.replacingOccurrences(of: ",", with: "")) {
                let formatter = NumberFormatter()
                formatter.numberStyle = .decimal
                formatter.maximumFractionDigits = 0
                formatter.groupingSeparator = ","
                amountString = formatter.string(from: NSNumber(value: val)) ?? amountString
            }
        }
    }
    
    private func deleteLastDigit() {
        if amountString.count <= 1 || amountString == "00.00" {
            amountString = "00.00"
            hasDecimal = false
            decimalDigits = 0
            return
        }
        
        let last = amountString.last
        amountString.removeLast()
        
        if last == "." {
            hasDecimal = false
            decimalDigits = 0
        } else if hasDecimal {
            decimalDigits = max(0, decimalDigits - 1)
            if decimalDigits == 0 && !amountString.hasSuffix(".") {
                hasDecimal = false
            }
        }
        
        // Re-format
        if !hasDecimal {
            let clean = amountString.replacingOccurrences(of: ",", with: "")
            if let val = Double(clean), val > 0 {
                let formatter = NumberFormatter()
                formatter.numberStyle = .decimal
                formatter.maximumFractionDigits = 0
                formatter.groupingSeparator = ","
                amountString = formatter.string(from: NSNumber(value: val)) ?? amountString
            }
        }
        
        if amountString.isEmpty {
            amountString = "00.00"
            hasDecimal = false
            decimalDigits = 0
        }
    }
    
    // MARK: - Save
    
    private func saveAndDismiss() {
        let cleanAmount = amountString.replacingOccurrences(of: ",", with: "")
        guard let value = Double(cleanAmount), value > 0 else { return }
        
        let desc = descriptionText.isEmpty ? "what's this paid for?" : descriptionText
        
        let expense = Expense(
            amount: value,
            description: desc,
            category: .others,
            tags: [ExpenseCategory.others.displayName],
            date: Date(),
            paymentMethod: .cash,
            currency: selectedCurrency
        )
        store.addExpense(expense)
        dismiss()
    }
}

// MARK: - Dotted Line Shape

struct DottedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    AddExpenseView(store: ExpenseStore())
}
