// Copyright ©2023 Rally Solutions. All rights reserved.

import PDFKit
import SwiftUI

struct RCPDFView: View {
    // MARK: - View objects
    @Environment(\.presentationMode) var presentationMode

    // MARK: - Public properties
    var title: String?
    var pdfURL: URL

    // MARK: - Private properties
    @State private var numPage: Int
    fileprivate static var staticPageNumber: Int = 0

    init(title: String? = nil,
         pdfURL: URL,
         numPage: Int = 0) {
        self.title = title
        self.pdfURL = pdfURL
        self._numPage = State(initialValue: numPage)
    }

    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BackHeaderView(showOKSOS: false, title: title, onBackPressed:  {
                withAnimation {
                    presentationMode.wrappedValue.dismiss()
                }
            })
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(Color.grayMediumDark)

            if let data = try? Data(contentsOf: pdfURL, options: .uncached) {
                PDFKitRepresentedView(data, initialPage: (numPage))
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
            } else {
                EmptyView()
            }
        }
        .onDisappear {
            NotificationCenter.default.post(
                name: Notification.notificationPdfClosed,
                object: nil,
                userInfo: [
                    Constants.pdfURLKey : pdfURL,
                    Constants.pdfClosedPageNumberKey : RCPDFView.staticPageNumber
                ]
            )
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
        .background(Color.colorBackgroundLightest)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
}

// MARK: - View Previews
struct RCPDFView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    RCPDFView(pdfURL: URL(filePath: ""))
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

// MARK: - PDF VIEW -
private struct PDFKitRepresentedView: UIViewRepresentable {
    typealias UIViewType = PDFView

    var data: Data
    var initialPage: Int
    var singlePage: Bool = false

    init(_ data: Data, initialPage: Int, singlePage: Bool = false) {
        self.singlePage = singlePage
        self.data = data
        self.initialPage =  initialPage - 1
    }

    func makeUIView(context: Context) -> UIViewType {
        let pdfView = PDFView()
        pdfView.document = PDFDocument(data: data)
        pdfView.autoScales = true

        if singlePage {
            pdfView.displayMode = .singlePage
        }

        if let pdfDocument = pdfView.document,
           let page = pdfDocument.page(at: initialPage){
            let destination = PDFDestination(page: page, at: CGPoint.zero)
            Task { @MainActor in
                pdfView.go(to: destination)
            }
        }
        
        NotificationCenter.default.addObserver(forName: NSNotification.Name.PDFViewPageChanged, object: nil, queue: .main) { [weak pdfView] _ in
            if let pdfView = pdfView, let currentPage = pdfView.currentPage?.pageRef?.pageNumber {
                RCPDFView.staticPageNumber = (currentPage - 1)
            }
        }

        return pdfView
    }

    func updateUIView(_ pdfView: UIViewType, context: Context) {
        pdfView.document = PDFDocument(data: data)
    }
}
