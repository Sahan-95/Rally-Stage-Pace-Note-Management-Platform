// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation


extension TimeInterval {
    var formattedTime: String {
        guard self > 0 else {
            return "00:00.00"
        }
        let hours = Int(self / 3600)
        let minutes = Int((truncatingRemainder(dividingBy: 3600)) / 60)
        let seconds = Int(truncatingRemainder(dividingBy: 60))

        if hours > 0 {
            let milliseconds = Int((truncatingRemainder(dividingBy: 1)) * 10)
            return String(format: "%02d:%02d:%02d.%01d", hours, minutes, seconds, milliseconds)
        } else {
            let milliseconds = Int((truncatingRemainder(dividingBy: 1)) * 100)
            return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
        }
    }
    
    var formattedFrom1970: String {
        guard self > 0 else {
            return "00:00.00"
        }

        return Date(timeIntervalSince1970: self).formattedTime
    }

    var formattedSplitTime: String {
        guard self > 0 else {
            return "00:00.00"
        }
        let hours = Int(self / 3600)
        let minutes = Int((truncatingRemainder(dividingBy: 3600)) / 60)
        let seconds = Int(truncatingRemainder(dividingBy: 60))

        if hours > 0 {
            let milliseconds = Int((truncatingRemainder(dividingBy: 1)) * 10)
            return String(format: "%d:%02d:%02d.%01d", hours, minutes, seconds, milliseconds)
        } else if minutes > 0 {
            let milliseconds = Int((truncatingRemainder(dividingBy: 1)) * 10)
            return String(format: "%d:%02d.%01d", minutes, seconds, milliseconds)
        } else {
            let milliseconds = Int((truncatingRemainder(dividingBy: 1)) * 10)
            return String(format: "%d.%01d", seconds, milliseconds)
        }
        
        /*
        guard self > 0 else {
            return "0.0"
        }
        
        let minutes = Int(self / 60)
        let seconds = Int(self.truncatingRemainder(dividingBy: 60))
        let milliseconds = Int((self.truncatingRemainder(dividingBy: 1)) * 10)

        if minutes > 0 {
            return String(format: "%d'%02d.%01d", minutes, seconds, milliseconds)
        } else {
            return String(format: "%d.%01d", seconds, milliseconds)
        }
         */
    }
}

extension Optional where Wrapped == TimeInterval {
    var formattedTime: String {
        guard let self else { return "00:00.00" }
        return self.formattedTime
    }

    var formattedFrom1970: String {
        guard let self else { return "00:00.00" }
        return self.formattedFrom1970
    }
}

extension String {
    var toTimeInterval: TimeInterval? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm:ss"

        if let date = dateFormatter.date(from: self) {
            let calendar = Calendar.current
            let dateTime = calendar.date(bySettingHour: calendar.component(.hour, from: date),
                                         minute: calendar.component(.minute, from: date),
                                         second: calendar.component(.second, from: date),
                                         of: Date())

            return dateTime?.timeIntervalSince1970
        } else {
            return nil
        }
    }
    
    var splitToTimeInterval: Double? {
        
        let stringWithoutSymbol = self.removeCharacters(from: "-+")
        let components = stringWithoutSymbol.components(separatedBy: ":")
        
        var hours: Double = 0.0
        var minutes: Double = 0.0
        var seconds: Double = 0.0
        var decimals: Double = 0.0
        
        if components.count == 3 {
            hours = components[0].doubleValue ?? 0.0
            minutes = components[1].doubleValue ?? 0.0
            
            let decimalsComponents = components[2].components(separatedBy: ".")
            if decimalsComponents.count == 2 {
                seconds  = decimalsComponents[0].doubleValue ?? 0.0
                decimals = decimalsComponents[1].doubleValue ?? 0.0
            }
        }
        else if components.count == 2 {
            minutes = components[0].doubleValue ?? 0.0
            
            let decimalsComponents = components[1].components(separatedBy: ".")
            if decimalsComponents.count == 2 {
                seconds  = decimalsComponents[0].doubleValue ?? 0.0
                decimals = decimalsComponents[1].doubleValue ?? 0.0
            }
        }
        else if components.count == 1 {
            let decimalsComponents = components[0].components(separatedBy: ".")
            if decimalsComponents.count == 2 {
                seconds  = decimalsComponents[0].doubleValue ?? 0.0
                decimals = decimalsComponents[1].doubleValue ?? 0.0
            }
        }
        
        let hoursSecond = (Double(hours) * 3600)
        let minutesSecond = (Double(minutes) * 60)
        let secondsSecond = (Double(seconds))
        let decimalsSecond = Double(decimals).truncatingRemainder(dividingBy: 10) * 0.1
        
        var dvalue: Double = Double(hoursSecond + minutesSecond + secondsSecond + decimalsSecond)
        
        let componentsSub = self.components(separatedBy: "-")
        if componentsSub.count == 2 {
            dvalue = -dvalue
        }

        return dvalue
    }
    
    func removeCharacters(from forbiddenChars: CharacterSet) -> String {
            let passed = self.unicodeScalars.filter { !forbiddenChars.contains($0) }
            return String(String.UnicodeScalarView(passed))
        }
    
    func removeCharacters(from: String) -> String {
        return removeCharacters(from: CharacterSet(charactersIn: from))
    }
}

