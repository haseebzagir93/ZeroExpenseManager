//
//  HomeView.swift
//  ExpenseManager
//

import SwiftUI

struct HomeView: View {
    @Bindable var store: ExpenseStore
    @State private var showAddExpense = false
    @State private var showMonthPicker = false
    @State private var showDateSort = false
    @State private var showPaymentFilter = false
    @State private var showAmountFilter = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Main content
            VStack(spacing: 0) {
                // Header (search or normal)
                if store.isSearchActive {
                    searchHeader
                } else {
                    headerSection
                }
                
                // Filter chips
                filterSection
                    .padding(.top, 10)
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Summary card
                        ExpenseSummaryCard(
                            monthLabel: store.selectedMonthShortLabel,
                            total: store.totalForMonth,
                            percentageChange: store.percentageChange,
                            splitOwed: store.splitOwed,
                            budget: store.monthlyBudget,
                            budgetProgress: store.budgetProgress
                        )
                        .padding(.top, 8)
                        
                        // Drag handle
                        dragHandle
                            .padding(.top, 16)
                        
                        // Daily expense sections
                        expenseListSection
                            .padding(.top, 8)
                    }
                }
            }
            .background(Color.black)
            
            // FAB
            Button {
                showAddExpense = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.black)
                    .frame(width: 56, height: 56)
                    .background(Color.green)
                    .clipShape(Circle())
                    .shadow(color: .green.opacity(0.4), radius: 8, y: 4)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 24)
        }
        .fullScreenCover(isPresented: $showAddExpense) {
            AddExpenseView(store: store)
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        HStack {
            Text("my expense")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            HStack(spacing: 18) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        store.isSearchActive = true
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
                
                Button { } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
                
                Button { } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(90))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
    
    // MARK: - Search Header
    
    private var searchHeader: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15))
                    .foregroundColor(Color(.systemGray2))
                
                TextField("Search expenses...", text: $store.searchText)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .autocorrectionDisabled()
                
                if !store.searchText.isEmpty {
                    Button {
                        store.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color(.systemGray2))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(white: 0.12))
            )
            
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    store.isSearchActive = false
                    store.searchText = ""
                }
            } label: {
                Text("Cancel")
                    .font(.system(size: 15))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - Filters
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Month picker
                Menu {
                    ForEach(store.allMonths, id: \.label) { item in
                        Button {
                            store.selectedMonth = item.month
                            store.selectedYear = item.year
                        } label: {
                            HStack {
                                Text(item.label)
                                if item.month == store.selectedMonth && item.year == store.selectedYear {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    FilterChipView(label: store.selectedMonthName, isSelected: true)
                }
                
                // Date sort
                Menu {
                    ForEach(SortOrder.allCases, id: \.self) { order in
                        Button {
                            store.selectedSortOrder = order
                        } label: {
                            HStack {
                                Text(order.rawValue)
                                if store.selectedSortOrder == order {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    FilterChipView(
                        label: "date",
                        isSelected: store.selectedSortOrder != .newest,
                        hasDropdown: true
                    )
                }
                
                // Payment method filter
                Menu {
                    Button {
                        store.selectedPaymentFilter = nil
                    } label: {
                        HStack {
                            Text("All")
                            if store.selectedPaymentFilter == nil {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    ForEach(PaymentMethod.allCases, id: \.self) { method in
                        Button {
                            store.selectedPaymentFilter = method
                        } label: {
                            HStack {
                                Image(systemName: method.iconName)
                                Text(method.rawValue)
                                if store.selectedPaymentFilter == method {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    FilterChipView(
                        label: store.selectedPaymentFilter?.rawValue.lowercased() ?? "payment method",
                        isSelected: store.selectedPaymentFilter != nil,
                        hasDropdown: true
                    )
                }
                
                // Amount filter
                Menu {
                    ForEach(AmountFilter.allCases, id: \.self) { filter in
                        Button {
                            store.selectedAmountFilter = filter
                        } label: {
                            HStack {
                                Text(filter.rawValue)
                                if store.selectedAmountFilter == filter {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    FilterChipView(
                        label: store.selectedAmountFilter == .all ? "amount" : store.selectedAmountFilter.rawValue,
                        isSelected: store.selectedAmountFilter != .all,
                        hasDropdown: true
                    )
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Drag Handle
    
    private var dragHandle: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(Color(.systemGray3))
            .frame(width: 40, height: 5)
    }
    
    // MARK: - Expense List
    
    private var expenseListSection: some View {
        LazyVStack(spacing: 0, pinnedViews: .sectionHeaders) {
            if store.groupedExpenses.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 40))
                        .foregroundColor(Color(.systemGray3))
                    Text("No expenses found")
                        .font(.system(size: 15))
                        .foregroundColor(Color(.systemGray2))
                }
                .padding(.top, 60)
            } else {
                ForEach(store.groupedExpenses) { group in
                    Section {
                        ForEach(group.expenses) { expense in
                            ExpenseRowView(expense: expense)
                            
                            if expense.id != group.expenses.last?.id {
                                Divider()
                                    .background(Color(.systemGray6).opacity(0.3))
                                    .padding(.leading, 74)
                            }
                        }
                    } header: {
                        dailySectionHeader(group: group)
                    }
                }
            }
        }
    }
    
    private func dailySectionHeader(group: DailyExpenseGroup) -> some View {
        HStack {
            Text("₹\(formattedAmount(group.totalAmount))")
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(.systemGray))
            
            Spacer()
            
            HStack(spacing: 4) {
                Text(group.formattedDate)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(.systemGray))
                
                Image(systemName: "chevron.up")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(.systemGray))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.black)
    }
    
    private func formattedAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

#Preview {
    HomeView(store: ExpenseStore())
        .preferredColorScheme(.dark)
}
