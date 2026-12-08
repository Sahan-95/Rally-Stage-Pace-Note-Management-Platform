// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import UIKit

extension URL {
    var creationDate: Date? {
        do {
            let resourceValues = try self.resourceValues(forKeys: Set([.creationDateKey]))
            return resourceValues.allValues[.creationDateKey] as? Date
        } catch {
            return nil
        }
    }

    var modificationDate: Date? {
        do {
            let resourceValues = try self.resourceValues(forKeys: Set([.contentModificationDateKey]))
            return resourceValues.allValues[.contentModificationDateKey] as? Date
        } catch {
            return nil
        }
    }
}
