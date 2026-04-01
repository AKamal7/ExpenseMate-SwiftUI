//
//  CategoryBreakdownBarChartView.swift
//  DashboardFeature
//
//  Created by ahmedkamal on 25/03/2026.
//

import SwiftUI
import CoreKit
import DesignSystem

struct CategoryBreakdownBarChartView: View {
    let items: [CategoryExpenseSummary]

    private var maxValue: Double {
        items.map { NSDecimalNumber(decimal: $0.total).doubleValue }.max() ?? 1
    }

    var body: some View {
        VStack(spacing: 12) {
            ForEach(items) { item in
                let value = NSDecimalNumber(decimal: item.total).doubleValue
                let widthRatio = maxValue == 0 ? 0 : value / maxValue

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        HStack(spacing: 8) {
                            Image(systemName: item.icon)
                            Text(item.categoryName)
                                .lineLimit(1)
                        }

                        Spacer()

                        Text(CurrencyFormatting.dollars(item.total))
                            .font(.subheadline.weight(.semibold))
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.15))
                                .frame(height: 10)

                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(hex: item.colorHex))
                                .frame(width: geo.size.width * widthRatio, height: 10)
                        }
                    }
                    .frame(height: 10)

                    Text("\(item.percentage.formatted(.number.precision(.fractionLength(0...1))))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
    }
}
