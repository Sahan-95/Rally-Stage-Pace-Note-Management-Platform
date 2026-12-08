// Copyright ©2023 Rally Solutions. All rights reserved.

import UniformTypeIdentifiers

extension UTType {
    static var rcTypeImport: UTType {
        UTType(importedAs: "com.rallysolutions.rallycodriver.rc",
               conformingTo: .data)
    }

    static var rcTypeExport: UTType {
        UTType(exportedAs: "com.rallysolutions.rallycodriver.rc",
               conformingTo: .data)
    }
}
