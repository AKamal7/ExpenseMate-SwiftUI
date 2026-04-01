//
//  ReportsView.swift
//  ReportsFeature
//
//  Created by ahmedkamal on 25/03/2026.
//

import SwiftUI
import Charts
import CoreKit
import AnalyticsKit
import DesignSystem

public struct ReportsView: View {
    @StateObject var viewModel: ReportsViewModel
    @State private var selectedSection: ReportsSection = .overview
    
    public init(viewModel: ReportsViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                monthHeader
                sectionPicker

                if let summary = viewModel.summary {
                    sectionContent(summary)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 300)
                }
            }
            .padding()
            .padding(.bottom, 90)
        }
        .navigationTitle("Reports")
        .background(Color(.systemGroupedBackground))
    }
}

private extension ReportsView {
    var monthHeader: some View {
        HStack {
            Button {
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .padding(10)
                    .background(Color(.secondarySystemBackground), in: Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            Text(viewModel.selectedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.title3.weight(.bold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color(.secondarySystemBackground))
                )

            Spacer()

            Button {
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .padding(10)
                    .background(Color(.secondarySystemBackground), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    var sectionPicker: some View {
        Picker("Reports Section", selection: $selectedSection.animation(.easeInOut(duration: 0.25))) {
            ForEach(ReportsSection.allCases, id: \.self) { section in
                Text(section.title)
                    .tag(section)
            }
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder
    func sectionContent(_ summary: ReportsSummary) -> some View {
        switch selectedSection {
        case .overview:
            VStack(spacing: 16) {
                heroComparisonCard(summary)
                insightsSection(summary)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))

        case .categories:
            VStack(spacing: 16) {
                categoryChangesSection(summary)
                topExpensesSection(summary)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))

        case .trends:
            VStack(spacing: 16) {
                weekdayChartSection(summary)
                trendHighlightsSection(summary)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    func heroComparisonCard(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Monthly Comparison")
                        .font(.headline)

                    Text(comparisonSubtitle(summary))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.accentColor.opacity(0.14))
                        .frame(width: 44, height: 44)

                    Image(systemName: summary.percentageChange >= 0 ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
            }

            HStack(spacing: 12) {
                comparisonPill(
                    title: "This Month",
                    value: CurrencyFormatting.dollars(summary.currentMonthTotal)
                )

                comparisonPill(
                    title: "Last Month",
                    value: CurrencyFormatting.dollars(summary.previousMonthTotal)
                )
            }

            HStack(spacing: 12) {
                comparisonPill(
                    title: "Difference",
                    value: formattedSignedCurrency(summary.difference)
                )

                comparisonPill(
                    title: "% Change",
                    value: formattedSignedPercent(summary)
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(.secondarySystemBackground),
                            Color.accentColor.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    func comparisonPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.tertiarySystemBackground))
        )
    }

    func insightsSection(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insights")
                .font(.headline)

            VStack(spacing: 10) {
                insightRow(
                    title: "Highest Spending Day",
                    value: summary.highestSpendingDay.map {
                        "\(CurrencyFormatting.dollars($0.total)) • \($0.date.formatted(date: .abbreviated, time: .omitted))"
                    } ?? "No data",
                    icon: "flame.fill"
                )

                insightRow(
                    title: "Most Expensive Weekday",
                    value: summary.mostExpensiveWeekday.map {
                        "\($0.title) • \(CurrencyFormatting.dollars($0.total))"
                    } ?? "No data",
                    icon: "calendar.badge.clock"
                )

                insightRow(
                    title: "Biggest Category Increase",
                    value: biggestCategoryIncreaseText(summary),
                    icon: "arrow.up.forward.circle.fill"
                )
            }
        }
        .reportCard()
    }

    func weekdayChartSection(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekday Spending")
                .font(.headline)

            if summary.weekdaySpending.isEmpty {
                Text("No weekday data available.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(summary.weekdaySpending) { item in
                    BarMark(
                        x: .value("Weekday", item.title),
                        y: .value("Amount", NSDecimalNumber(decimal: item.total).doubleValue)
                    )
                    .cornerRadius(8)
                }
                .frame(height: 220)
            }
        }
        .reportCard()
    }

    func trendHighlightsSection(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trend Highlights")
                .font(.headline)

            VStack(spacing: 10) {
                insightRow(
                    title: "Most Expensive Weekday",
                    value: summary.mostExpensiveWeekday.map {
                        "\($0.title) • \(CurrencyFormatting.dollars($0.total))"
                    } ?? "No data",
                    icon: "calendar.badge.clock"
                )

                insightRow(
                    title: "Highest Spending Day",
                    value: summary.highestSpendingDay.map {
                        "\($0.date.formatted(date: .abbreviated, time: .omitted)) • \(CurrencyFormatting.dollars($0.total))"
                    } ?? "No data",
                    icon: "flame.fill"
                )
            }
        }
        .reportCard()
    }

    func categoryChangesSection(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Category Ranking")
                .font(.headline)

            if summary.categoryChanges.isEmpty {
                Text("No category changes available.")
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) {
                    ForEach(summary.categoryChanges) { item in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: item.colorHex).opacity(0.18))
                                    .frame(width: 36, height: 36)

                                Image(systemName: item.icon)
                                    .foregroundStyle(Color(hex: item.colorHex))
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.subheadline.weight(.semibold))

                                Text("\(CurrencyFormatting.dollars(item.currentTotal)) this month")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 3) {
                                Text(formattedSignedCurrency(item.difference))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(item.difference >= 0 ? .red : .green)

                                Text(deltaCaption(item))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if item.id != summary.categoryChanges.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .reportCard()
    }

    func topExpensesSection(_ summary: ReportsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Expenses")
                .font(.headline)

            if summary.topExpenses.isEmpty {
                Text("No expenses available.")
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) {
                    ForEach(summary.topExpenses) { expense in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text((expense.note?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? expense.note! : "Untitled Expense")
                                    .font(.subheadline.weight(.medium))

                                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(CurrencyFormatting.dollars(expense.amount))
                                .font(.subheadline.weight(.semibold))
                        }

                        if expense.id != summary.topExpenses.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .reportCard()
    }

    func insightRow(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentColor.opacity(0.12))
                    .frame(width: 34, height: 34)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline.weight(.semibold))
            }

            Spacer()
        }
    }

    func biggestCategoryIncreaseText(_ summary: ReportsSummary) -> String {
        guard let item = summary.categoryChanges.max(by: {
            NSDecimalNumber(decimal: $0.difference).doubleValue <
            NSDecimalNumber(decimal: $1.difference).doubleValue
        }), item.difference > 0 else {
            return "No increase detected"
        }

        return "\(item.name) • \(formattedSignedCurrency(item.difference))"
    }

    func deltaCaption(_ item: CategoryChange) -> String {
        if item.previousTotal == 0, item.currentTotal > 0 {
            return "new this month"
        } else if item.difference == 0 {
            return "no change"
        } else {
            return "vs last month"
        }
    }

    func comparisonSubtitle(_ summary: ReportsSummary) -> String {
        if summary.previousMonthTotal == 0 && summary.currentMonthTotal == 0 {
            return "No spending in both months"
        } else if summary.previousMonthTotal == 0 && summary.currentMonthTotal > 0 {
            return "No spending last month"
        } else if summary.currentMonthTotal == 0 && summary.previousMonthTotal > 0 {
            return "No spending this month"
        } else if summary.percentageChange > 0 {
            return "higher than last month"
        } else if summary.percentageChange < 0 {
            return "lower than last month"
        } else {
            return "same as last month"
        }
    }

    func formattedSignedCurrency(_ value: Decimal) -> String {
        let absValue = value < 0 ? -value : value
        let sign = value > 0 ? "+" : (value < 0 ? "-" : "")
        return sign + CurrencyFormatting.dollars(absValue)
    }

    func formattedSignedPercent(_ summary: ReportsSummary) -> String {
        if summary.previousMonthTotal == 0 && summary.currentMonthTotal > 0 {
            return "New"
        } else if summary.previousMonthTotal == 0 && summary.currentMonthTotal == 0 {
            return "0.0%"
        }

        let value = summary.percentageChange
        let sign = value > 0 ? "+" : (value < 0 ? "-" : "")
        return "\(sign)\(String(format: "%.1f", abs(value)))%"
    }
}

private extension View {
    func reportCard() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.black.opacity(0.04), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}
