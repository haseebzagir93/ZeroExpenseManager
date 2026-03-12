//
//  FilterChipView.swift
//  ExpenseManager
//

import SwiftUI

struct FilterChipView: View {
    let label: String
    var isSelected: Bool = false
    var hasDropdown: Bool = false
    
    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? .white : Color(.systemGray))
            
            if hasDropdown {
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(isSelected ? .white : Color(.systemGray))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(isSelected ? Color.white.opacity(0.1) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isSelected ? Color.white.opacity(0.6) : Color(.systemGray4), lineWidth: 1)
        )
    }
}

#Preview {
    HStack {
        FilterChipView(label: "AUG", isSelected: true)
        FilterChipView(label: "date", hasDropdown: true)
        FilterChipView(label: "payment method", hasDropdown: true)
    }
    .padding()
    .background(Color.black)
}
