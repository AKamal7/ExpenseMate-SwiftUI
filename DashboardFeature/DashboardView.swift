//
//  DashboardView.swift
//  DashboardFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import SwiftUI
import Charts
import CoreKit
import AnalyticsKit
import DesignSystem

public struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    @State private var chartStyle: CategoryBreakdownChartStyle = .pie
    
    public init(viewModel: DashboardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthSelector

                    if let summary = viewModel.summary {
                        totalCard(summary)
                        averageCard(summary)
                        topCategoryCard(summary)
                        categoryChartCard(summary)
                        dailyTrendCard(summary)
                        recentExpensesCard(summary)
                    } else {
                        ContentUnavailableView(
                            "No Dashboard Data",
                            systemImage: "chart.pie",
                            description: Text("Start adding expenses to see your dashboard.")
                        )
                    }
                }
                .padding()
            }
            .scrollContentBackground(.hidden)
            .contentMargins(.bottom, 80, for: .scrollContent)
            .navigationTitle("Dashboard")
        }
    }

    private var monthSelector: some View {
        HStack {
            Button {
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()

            Text(viewModel.selectedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.headline)

            Spacer()

            Button {
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }

    private func totalCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Spent This Month")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(CurrencyFormatting.dollars(summary.monthlyTotal))
                .font(.system(size: 30, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }

    private func averageCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Average Per Day")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(CurrencyFormatting.dollars(summary.averagePerDay))
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }

    private func topCategoryCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Category")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let topCategory = summary.topCategory {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: topCategory.colorHex).opacity(0.15))
                            .frame(width: 44, height: 44)

                        Image(systemName: topCategory.icon)
                            .foregroundStyle(Color(hex: topCategory.colorHex))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(topCategory.categoryName)
                            .font(.headline)

                        Text("\(topCategory.percentage.formatted(.number.precision(.fractionLength(0...1))))% of monthly spending")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(CurrencyFormatting.dollars(topCategory.total))
                        .font(.headline.bold())
                }
            } else {
                Text("No category data yet")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }

    private func categoryChartCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Category Breakdown")
                    .font(.headline)

                Spacer()

                VStack(spacing: 4) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            chartStyle = chartStyle == .pie ? .bars : .pie
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: chartStyle == .pie ? "chart.bar.fill" : "chart.pie.fill")
                                .font(.system(size: 14, weight: .semibold))

                            Text(chartStyle == .pie ? "Bars" : "Pie")
                                .font(.caption.weight(.semibold))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.accentColor.opacity(0.9),
                                    Color.accentColor.opacity(0.6)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .foregroundStyle(.white)
                        .shadow(color: Color.accentColor.opacity(0.3), radius: 6, x: 0, y: 3)
                    }
                }
                .buttonStyle(.plain)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(chartStyle == .pie ? Color.yellow : Color.purple)
                )
            }

            if summary.categoryBreakdown.isEmpty {
                Text("No category data available.")
                    .foregroundStyle(.secondary)
            } else {
                Group {
                    switch chartStyle {
                    case .pie:
                        VStack(spacing: 12) {
                            Chart(summary.categoryBreakdown) { item in
                                SectorMark(
                                    angle: .value("Amount", NSDecimalNumber(decimal: item.total).doubleValue),
                                    innerRadius: .ratio(0.6),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(Color(hex: item.colorHex))
                            }
                            .frame(height: 220)

                            VStack(spacing: 10) {
                                ForEach(summary.categoryBreakdown) { item in
                                    HStack(spacing: 10) {
                                        Circle()
                                            .fill(Color(hex: item.colorHex))
                                            .frame(width: 10, height: 10)

                                        Text(item.categoryName)
                                            .font(.subheadline)

                                        Spacer()

                                        Text("\(item.percentage.formatted(.number.precision(.fractionLength(0...1))))%")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }

                    case .bars:
                        CategoryBreakdownBarChartView(items: summary.categoryBreakdown)
                    }
                }
                .transition(.opacity.combined(with: .scale))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }

    private func dailyTrendCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily Spending Trend")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if summary.dailyTrend.isEmpty {
                Text("No daily trend available yet.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(summary.dailyTrend) { point in
                    BarMark(
                        x: .value("Day", point.date, unit: .day),
                        y: .value("Amount", NSDecimalNumber(decimal: point.total).doubleValue)
                    )
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 7)) { value in
                        AxisGridLine()
                        AxisTick()

                        AxisValueLabel(format: .dateTime.day())
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .trailing)
                }
                .frame(height: 220)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }

    private func recentExpensesCard(_ summary: DashboardSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Expenses")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if summary.recentExpenses.isEmpty {
                Text("No recent expenses yet")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(summary.recentExpenses) { expense in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(expense.note ?? "No Note")
                                .font(.headline)
                                .lineLimit(1)

                            Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(CurrencyFormatting.dollars(expense.amount))
                            .font(.headline.bold())
                    }
                    .padding(.vertical, 4)

                    if expense.id != summary.recentExpenses.last?.id {
                        Divider()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))
    }
}
 
