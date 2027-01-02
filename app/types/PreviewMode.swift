
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI
import Combine

struct PreviewMode: View {

    @ObservedObject private var index = ValueState<UInt>(0)

    private let title: String?
    private let modes: [String]
    private let onChange: (UInt) -> Void

    init(
        title: String? = nil,
        modes: [String],
        onChange: @escaping (UInt) -> Void
    ) {
        self.title = title
        self.modes = modes
        self.onChange = onChange
    }

    var body: some View {
        VStack(spacing: 10) {
            if let title = self.title {
                Text(title)
                    .font(.headline)
            }
            HStack(spacing: 0) {
                ForEach(self.modes.indices, id: \.self) { index in
                    self.ButtonView(
                        index: UInt(index)
                    )
                }
            }
            .padding(5)
            .background(Color.black.opacity(0.05))
            .clipShape(Capsule())
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .onChange(of: self.index.value) { value in
            self.onChange(value)
        }
    }

    @ViewBuilder func ButtonView(index: UInt) -> some View {
        Button { self.index.value = index } label: {
            let isActive = self.index.value == index
            Text(self.modes[Int(index)])
                .padding(.horizontal, 10)
                .padding(.vertical  ,  5)
                .foregroundPolyfill(
                    isActive ?
                        Color.white :
                        Color.black
                )
                .background(
                    Capsule()
                        .fill(isActive ?
                            Color.blue :
                            Color.clear
                        )
                )
                .clipShape   (Capsule())
                .contentShape(Capsule())
                .focusEffect (Capsule())
        }
        .focusable(false)
        .buttonStyle(.plain)
        .pointerStyleLinkPolyfill()
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

struct PreviewMode_Previews: PreviewProvider {

    struct ViewWithState: View {

        static let DEMO_VALUES_X: [String] = ["a", "b", "c"]
        static let DEMO_VALUES_Y: [UInt]   = [1, 2, 3]
        static let DEMO_VALUES_Z: [Double] = [4.0, 5.0, 6.0]

        @MainActor final class DemoState: ObservableObject {
            static let shared = DemoState()
            @Published var x: String = DEMO_VALUES_X[0]
            @Published var y: UInt   = DEMO_VALUES_Y[0]
            @Published var z: Double = DEMO_VALUES_Z[0]
        }

        struct DemoView: View {
            @StateObject private var state = DemoState.shared
            public var body: some View {
                VStack(spacing: 10) {
                    Text("X = \(self.state.x)")
                    Text("Y = \(self.state.y)")
                    Text("Z = \(self.state.z)")
                }
            }
        }

        var body: some View {
            VStack(spacing: 0) {
                DemoView().padding(30)
                Spacer().frame(minWidth: 0)
                PreviewMode(
                    title: "Value X",
                    modes: ["a", "b", "c"]) { index in
                        DemoState.shared.x = Self.DEMO_VALUES_X[Int(index)]
                    }
                PreviewMode(
                    title: "Value Y",
                    modes: ["1", "2", "3"]) { index in
                        DemoState.shared.y = Self.DEMO_VALUES_Y[Int(index)]
                    }
                PreviewMode(
                    title: "Value Z",
                    modes: ["4.0", "5.0", "6.0"]) { index in
                        DemoState.shared.z = Self.DEMO_VALUES_Z[Int(index)]
                    }
            }.frame(
                width: 200, height: 380
            )
        }

    }

    static var previews: some View {
        ViewWithState()
    }

}
