// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum FileType: String, Comparable, CaseIterable, Codable {
    static func < (lhs: FileType, rhs: FileType) -> Bool {
        if lhs == .rc {
            return true
        } else if rhs == .rc {
            return false
        } else if lhs == .pdf {
            return true
        } else if rhs == .pdf {
            return false
        } else if lhs.isImage {
            return true
        } else if rhs.isImage {
            return false
        } else if lhs.isAudio {
            return true
        } else if rhs.isAudio {
            return false
        } else if lhs.isVideo {
            return true
        } else if rhs.isVideo {
            return false
        } else {
            return lhs.rawValue < rhs.rawValue
        }
    }

    case rc = "rc"
    case pdf = "pdf"
    case jpg, jpeg, png, tif, heic, heif, svg
    case mp3, aac, m4a, wav, alac
    case mp4, avi, mov, mpeg, mpg
    case rcs = "rcs"
    case unknown = "unknown"
    
    var isRcFile: Bool {
        return [.rc, .rcs].contains(self)
    }
    
    var isPDF: Bool {
        return [.pdf].contains(self)
    }

    var isImage: Bool {
        return [.jpg, .jpeg, .png, .tif, .heic, .heif, .svg].contains(self)
    }

    var isAudio: Bool {
        return [.mp3, .aac, .m4a, .wav, .alac].contains(self)
    }

    var isVideo: Bool {
        return [.mp4, .avi, .mov, .mpeg, .mpg].contains(self)
    }

    var icon: Image {
        switch self {
            case .rc: return Image.iconDocumentsFileRCN
            case .pdf: return Image.iconDocumentsFilePDF
            case _ where isImage: return Image.iconDocumentsFileImage
            case _ where isAudio: return Image.iconDocumentsFileAudio
            case _ where isVideo: return Image.iconDocumentsFileVideo
            default: return Image.iconDocumentsFileUnknown
        }
    }

    init(rawValue: String) {
        let type = FileType.allCases.first { $0.rawValue == rawValue.lowercased() } ?? .unknown
        self = type
    }
}

struct FileData: ArchiveProtocol {
    var id: UUID = UUID()
    var creationDate: Date?
    var modificationDate: Date?
    var name: String
    var stageNum: String?
    var url: URL
    var type: ArchiveType
    var fileType: FileType

    var nameWithoutExtension: String {
        url.deletingPathExtension().lastPathComponent
    }

    var nameExtension: String {
        url.pathExtension
    }
}
