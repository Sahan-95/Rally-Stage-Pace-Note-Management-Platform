// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit
import SwiftUI

func onShowDropDown(_ toolId: String?) {
    NotificationCenter.default.post(Notification(name: Notification.notificationToolDropdown,
                                                 object: toolId))
}

final class Constants {
    static var pencilMaxSize: CGFloat {
        pencilSizes.last ?? 16
    }

    static var pencilMinSize: CGFloat {
        pencilSizes[safe: pencilMinSizeIndex] ?? 2
    }

    static var pencilMinSizeIndex: Int {
        1
    }

    static var markerMaxSize: CGFloat {
        markerSizes.last ?? 20
    }

    static var markerMinSize: CGFloat {
        markerSizes.first ?? 4
    }

    static var markerMinSizeIndex: Int {
        0
    }

    static var correctorMaxSize: CGFloat {
        correctorSizes.last ?? 100
    }

    static var correctorMinSize: CGFloat {
        correctorSizes.first ?? 70
    }

    static var correctorMinSizeIndex: Int {
        0
    }
    
    static var correctorDefaultSizeIndex: Int {
            correctorSizes.count - 1
    }

    static var correctorDefaultColorIndex: Int {
            1 // index of toolCorrectorWhite in [toolCorrectorGray, toolCorrectorWhite, toolCorrectorSepia]
    }

    static var eraserMaxSize: CGFloat {
        eraserSizes.last ?? 128
    }

    static var eraserMinSize: CGFloat {
        eraserSizes[safe: eraserMinSizeIndex] ?? 4
    }

    static var eraserMinSizeIndex: Int {
        1
    }
    
    static var penDefault: CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .inkingTool,
            tool: PKInkingTool(
                ink: .init(.pen),
                width: pencilMinSize
            ),
            values: [Color.white],
            sizes: pencilSizes
        )
    }
    
    static var markerDefault:CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .inkingTool,
            tool: PKInkingTool(
                ink: .init(.marker),
                width: markerMinSize
            ),
            values: [Color.white],
            sizes: markerSizes)
        
    }
    
    static var correctorDefault: CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .inkingCorrectorTool,
            tool: PKInkingTool(
                ink: .init(.pen),
                width: correctorMaxSize
            ),
            values: [Color.white],
            sizes: correctorSizes
        )
    }
    
    static var pixelEraserDefault: CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .eraserTool,
            tool: PKEraserTool(
                .fixedWidthBitmap,
                width: eraserMaxSize
            ),
            values: eraserSizes,
            sizes: eraserSizes,
            indexSizeSelectedValue: eraserSizes.count - 1,
            isSelectable: true
        )
    }
    
    static var splitDefault:CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .splitTime
        )
    }
    
    static var vectorEraserDefault: CanvasTool {
        CanvasTool(
            id: UUID().uuidString,
            type: .vectorEraserTool,
            tool: PKEraserTool(.vector),
            values: [],
            isSelectable: true
        )
    }

    static let eraserWidthPickerSizes: [CGFloat] = [8, 16, 24, 32]
    static let lineWidthPickerSizes: [CGFloat] = [2, 4, 8, 16]

    static let pencilSizes: [CGFloat] = [2, 4, 6, 10]
    static let markerSizes: [CGFloat] = [4, 8, 12, 18]
    static let correctorSizes: [CGFloat] = [10, 300, 800, 1000]
    static let eraserSizes: [CGFloat] = [4, 32, 64, 128]

    static let longPressureDuration: CGFloat = 0.6
    static let addAnimationDuration: CGFloat = 0.8

    // Fields validations extensions
    static let charactersFolderLimit: Int = 30
    static let charactersDocumentNameLimit: Int = 30
    static let charactersFilenameLimit: Int = 30
    static let charactersProfileLimit: Int = 20
    static let charactersDistanceLimit: Int = 8
    static let charactersDriverLimit: Int = 45
    static let charactersCarLimit: Int = 25
    static let charactersRunNumLimit: Int = 5
    static let charactersRunNameLimit: Int = 30

    // File extensions
    static let rootAppFolder = "Documents"
    static let rootFolder = "Codriver"
    static let rootPersonalDocumentsFolder = "Personal Documents"

    static let settingsFolder = ".settings"
    static let trashSettingsFolder = ".trashSettings"
    static let settingsDefaultLines = 5
    static let settingsDefaultFilename = "codriver_original_settings"
    static let settingsDefaultName = "RC Notebook Settings"

    static let pdfImageRect = CGRect(origin: .zero, size: CGSize(width: 595.276, height: 841.890))

    static let emptyStartTime = "-:-"
    static let emptyStartTimeSeconds = "-:-:-"
    static let emptyDistance = "-.-"
    static let zeroDistance = "0.000"
    static let emptyChronometer = "00:00.0"

    static let stageRunShakedownNum = "SD"
    static let stageRunShakedownQualifyingNum = "QS"

    static let emailCodriverContact = "info@rallycodriver.app"
    static let webCodriverApp = "<>"
    static let webCodriverAppManual = "<>"
    static let webCodriverAppPrivacy = "<>"
    static let webCodriverAppLegalTermns = "<>"
    
    static let webCodriverTutorialES = "<>"
    static let webCodriverTutorialEN = "<>"
    
    static let availableRallyYears = (2000...2100).reversed()

    static let pdfURLKey = "pdfURL"
    static let pdfClosedPageNumberKey = "currentPage"

    static let trashDaysToDelete: Int = 15
    
    // Subscriptions extensions
    static let skSubscriptionGrouptId = "21430724"
    static let skSubscriptionAnnualProductId = "RC_ANUAL"
    static let skSubscriptionQuarterlyProductId = "RC_TRIMESTRAL"
    static let skSubscriptionMonthlyProductId = "RC_MENSUAL"
    
    static let subscriptionFeatures: [SubscriptionFeature] =
    [SubscriptionFeature(description: .subscriptionFeature1,
                         includedInNoActiva: false,
                         includedInActiva: true),
     SubscriptionFeature(description: .subscriptionFeature2,
                         includedInNoActiva: false,
                         includedInActiva: true),
     SubscriptionFeature(description: .subscriptionFeature3,
                         includedInNoActiva: true,
                         includedInActiva: true),
     SubscriptionFeature(description: .subscriptionFeature4,
                         includedInNoActiva: true,
                         includedInActiva: true),
     SubscriptionFeature(description: .subscriptionFeature5,
                         includedInNoActiva: true,
                         includedInActiva: true)]
    
    // iCloud extensions
    static let iCloudContainerIdentifier = "iCloud.com.rallysolutions.rallycodriver"
    
    // Versional control
    static let appStoreId = "6469563477"
    
    // Block sizes
    static let exportPDFBlockSize: Int = 25
    static let importPDFBlockSize: Int = 5
    
    // Download Cloud files
    static let downloadCloudFileRetryCount: Int = 2
    static let downloadCloudFileRetryDelay: UInt64 = 2_000_000_000
    static let downloadCloudFileDelay: UInt64 = 1_000_000_000
    static let downloadCloudFileTimeout: TimeInterval = 60
}

enum Versions {
    static let document = "1.0"
    static let stageData = "1.0"
    static let notes = "1.0"
    static let settings = "1.0"
    static let splits = "1.0"
}
