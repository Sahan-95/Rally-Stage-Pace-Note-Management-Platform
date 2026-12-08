// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI

struct DropDownView: View {
    @State private var selectedValue = 0
    @State private var isMenuOpen = false
    @Binding var selectedOption: String

    let options = [1, 2, 3, 4, 5, 6]

    var body: some View {
        VStack {
            Spacer()
            VStack {
                Button(action: {
                    isMenuOpen.toggle()
                }) {
                    HStack {
                        Text("\(selectedValue)")
                            .foregroundColor(.black)
                        Image(systemName: isMenuOpen ? "chevron.up" : "chevron.down")
                            .foregroundColor(Color.black)
                    }
                    .padding()
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity,
                           alignment: .center)                                  .background(isMenuOpen ? Color.colorBackgroundLightest : Color.colorBackgroundLightest)

                        .cornerRadius(5)
                }

                if isMenuOpen {
                    VStack (spacing: 0) {
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                selectedValue = option
                                isMenuOpen = false
                            }) {
                                Text("\(option)")
                                    .foregroundColor(.black)
                                    .padding()
                                    .frame(width: .infinity,
                                           height: .infinity)
                            }
                        }
                    }
                    .background(Color.colorBackgroundLightest)
                    .cornerRadius(5)
                }
            }

            Spacer()
        }
    }
}

struct DropDown_Previews: PreviewProvider {
    static var previews: some View {
        DropDownView(selectedOption: .constant("0"))
            .frame(height: 100)

    }
}

