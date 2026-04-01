//
//  CurrencyFormatting.swift
//  ExpenseMate
//
//  Created by ahmedkamal on 24/03/2026.
//

import Foundation

public enum CurrencyFormatting {
    public static func dollars(_ value: Decimal) -> String {
        let number = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: number) ?? "$0"
    }

    public static func dollars(_ value: Double) -> String {
        dollars(Decimal(value))
    }

    public static var zeroPlaceholder: String {
        "$0"
    }

    public static var amountPlaceholder: String {
        "$0.00"
    }
}
