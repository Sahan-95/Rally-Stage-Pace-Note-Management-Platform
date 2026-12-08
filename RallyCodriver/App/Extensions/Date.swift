// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

extension Date {
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        formatter.timeZone = TimeZone.current

        return formatter.string(from: self)
    }

    var formattedShortTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone.current

        return formatter.string(from: self)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY/MM/dd"
        formatter.timeZone = TimeZone.current

        return formatter.string(from: self)
    }

    var formattedDateLocale: String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        return formatter.string(from: self)
    }
    
    var formattedLongDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone.current

        return formatter.string(from: self)
    }

    var formattedToYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY"
        formatter.timeZone = TimeZone.current

        return formatter.string(from: self)
    }

    var isDuringDaytime: Bool {
        let calendar = Calendar.current
        guard let month = calendar.dateComponents([.month], from: self).month,
              let sunrise = calendar.date(bySettingHour: (month < 6 || month > 8) ? 8 : 6, minute: 0, second: 0, of: self),
              let sunset = calendar.date(bySettingHour: (month < 6 || month > 8) ? 18 : 20, minute: 0, second: 0, of: self) else {
            return false
        }

        return self > sunrise && self < sunset
    }

    var removingSeconds: Date {
        Calendar.current.date(bySetting: .second, value: 0, of: self) ?? self
    }

    func isEarlier(than date: Date, byDays numDays: Int) -> Bool {
        if let dateByNumDays = Calendar.current.date(byAdding: .day, value: -(numDays + 1), to: date) {
            Calendar.current.compare(self, to: dateByNumDays, toGranularity: .day) != .orderedDescending
        } else {
            false
        }
    }
}
