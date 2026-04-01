//
//  CustomTabBar.swift
//  ExpenseMate
//
//  Created by ahmedkamal on 23/03/2026.
//

import SwiftUI

 struct CustomTabBar: View {
    @Binding var selectedTab: AppTab
    let onAddTapped: () -> Void

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                tabButton(
                    systemImage: "folder",
                    tab: .categories
                )

                Spacer(minLength: 12)

                tabButton(
                    systemImage: "list.bullet",
                    tab: .expenses
                )

                Spacer(minLength: 72)

                tabButton(
                    systemImage: "chart.pie",
                    tab: .dashboard
                )

                Spacer(minLength: 12)

                tabButton(
                    systemImage: "chart.bar",
                    tab: .reports
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.black.opacity(0.05))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.3))
            )
            .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: -2)
            .padding(.horizontal, 14)
            .padding(.top, 6)
            .padding(.bottom, 10)

            Button(action: onAddTapped) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 58, height: 58)
                    .background(Color.blue)
                    .clipShape(Circle())
                    .shadow(color: .blue.opacity(0.25), radius: 8, x: 0, y: 4)
            }
            .offset(y: -10)
        }
        .background(Color.clear)
    }

    @ViewBuilder
    private func tabButton(
        systemImage: String,
        tab: AppTab
    ) -> some View {
        Button {
            selectedTab = tab
        } label: {
            ZStack {
                if selectedTab == tab {
                    Capsule()
                        .fill(Color.blue.opacity(0.12))
                        .frame(width: 52, height: 38)
                }

                Image(systemName: systemImage)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(selectedTab == tab ? Color.blue : Color.gray)
            }
            .frame(width: 56, height: 40)
        }
        .buttonStyle(.plain)
    }
}
