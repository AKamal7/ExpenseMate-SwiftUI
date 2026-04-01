//
//  NumericInputHelper.swift
//  ExpenseMate
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation

public enum NumericInputHelper {
    public static func sanitizeDecimalInput(_ text: String) -> String {
        let allowed = "0123456789.,"
        let filtered = text.filter { allowed.contains($0) }

        var result = ""
        var hasSeparator = false

        for char in filtered {
            if char == "." || char == "," {
                if !hasSeparator {
                    result.append(".")
                    hasSeparator = true
                }
            } else {
                result.append(char)
            }
        }

        return result
    }
}
