//
//  SOSView.swift
//  RallyCodriver
//
//  Created by Pablo Oramas on 5/7/24.
//

import SwiftUI

struct SOSView: View {
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.colorRed
                    .edgesIgnoringSafeArea(.all)
                
                Text(String.sos)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.6, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: geometry.size.height, height: geometry.size.width, alignment: .center)
                    .rotationEffect(.degrees(90)) // Rotar el contenido
                    .contentShape(Rectangle())
                    .onTapGesture {
                        presentationMode.wrappedValue.dismiss()
                    }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct SOSView_Previews: PreviewProvider {
    static var previews: some View {
        SOSView()
    }
}
