extension DateFormatter {
    
    enum AppLocalizedTimeFormat: String {
        case dateOnly = "dd MMM", timeOnly = "hmmssa", dateTime = "dd MMM yyyy h:mm a", dateMonthYear = "ddMMMyyyy", yearOnly = "yyyy"
    }
    
    enum AppDateFormat {
        static let dayMoYear = "dd MMM yyyy"
        static let dayMoYearNumeric = "dd/MM/yyyy"
        static let fullDescriptive = "E, MMM dd, yyyy • h:mm:ss a"
        static let timeMinAm = "hh:mm a"
        static let apiFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX"//"YYYY-MM-dd" + "%20" + "HH:mm:ss"
    }
    
    class func localizedFormat(_ format: AppLocalizedTimeFormat) -> String? {
        DateFormatter.dateFormat(fromTemplate: format.rawValue, options: 0, locale: .current)
    }
    
    class var serverDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }
    
    static let iso8601: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX"
        return formatter
    }()
    
    func formatDate(string: String, to formatter: DateFormatter) -> String? {
        guard let date = date(from: string) else { return nil }
        return formatter.string(from: date)
    }
    
    func formatDate(_ date: Date, to format: DateFormatter.AppLocalizedTimeFormat) -> String {
        dateFormat = DateFormatter.localizedFormat(format)
        return string(from: date)
    }
    
    func formatDate(_ date: Date, to format: String = DateFormatter.AppDateFormat.dayMoYear) -> String {
        dateFormat = format

        return string(from: date)
    }
    
}

extension String {
    func getConvertedDate(dateFormat: String = "dd MMM yyy") -> String {
        let formatter = DateFormatter()
        var strDate = ""
        
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
//        if GetUserDefaults.appLanguage == "AR" {
//            formatter.locale = Locale(identifier: "ar")
//            formatter.calendar = Calendar(identifier: .gregorian)
//        }
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        if let date = formatter.date(from: self) {
            formatter.dateFormat = dateFormat
            strDate = formatter.string(from: date)
        }
        return strDate
    }
    
    func getDate() -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        dateFormatter.timeZone = TimeZone.current
        dateFormatter.locale = Locale.current
        return dateFormatter.date(from: self) // replace Date String
    }
    
    func tokenAddressFormate() -> String {
        let prefixChar = self.prefix(6)
        let suffixChar = self.suffix(4)
        return prefixChar + "..." + suffixChar
    }
}

extension Date {
    func getServerFormat() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.formatDate(self)
    }
    /// Returns the amount of years from another date
    func years(from date: Date) -> Int {
        return Calendar.current.dateComponents([.year], from: date, to: self).year ?? 0
    }
    /// Returns the amount of months from another date
    func months(from date: Date) -> Int {
        return Calendar.current.dateComponents([.month], from: date, to: self).month ?? 0
    }
    /// Returns the amount of weeks from another date
    func weeks(from date: Date) -> Int {
        return Calendar.current.dateComponents([.weekOfMonth], from: date, to: self).weekOfMonth ?? 0
    }
    /// Returns the amount of days from another date
    func days(from date: Date) -> Int {
        return Calendar.current.dateComponents([.day], from: date, to: self).day ?? 0
    }
    /// Returns the amount of hours from another date
    func hours(from date: Date) -> Int {
        return Calendar.current.dateComponents([.hour], from: date, to: self).hour ?? 0
    }
    /// Returns the amount of minutes from another date
    func minutes(from date: Date) -> Int {
        return Calendar.current.dateComponents([.minute], from: date, to: self).minute ?? 0
    }
    /// Returns the amount of seconds from another date
    func seconds(from date: Date) -> Int {
        return Calendar.current.dateComponents([.second], from: date, to: self).second ?? 0
    }
    /// Returns the a custom time interval description from another date
    func offset(from date: Date) -> String {
        if years(from: date)   > 0 { return years(from: date) > 1 ? "\(years(from: date)) " + "years ago" : "\(years(from: date)) " + "year ago" }
        if months(from: date)  > 0 { return months(from: date) > 1 ? "\(months(from: date)) " + "months ago" : "\(months(from: date)) " + "month ago"  }
        if weeks(from: date)   > 0 { return weeks(from: date) > 1 ? "\(weeks(from: date)) " + "weeks ago" : "\(weeks(from: date)) " + "week ago"   }
        if days(from: date)    > 0 { return days(from: date) > 1 ? "\(days(from: date)) " + "days ago" : "\(days(from: date)) " + "day ago"    }
        if hours(from: date)   > 0 { return hours(from: date) > 1 ? "\(hours(from: date)) " + "hours ago" : "\(hours(from: date)) " + "hour ago"   }
        if minutes(from: date) > 0 { return minutes(from: date) > 1 ? "\(minutes(from: date)) " + "minutes ago" : "\(minutes(from: date)) " + "minute ago" }
        if seconds(from: date) > 0 { return "Just now" }
        return ""
    }
}
//
//  DateFormat + Extension.swift
//  Reltime
//
//  Created by Abhijith on 27/12/21.
//

import Foundation
