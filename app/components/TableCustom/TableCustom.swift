
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

struct TableCustom: View {

    enum Selection {
        case single  (Binding<UInt?>)
        case multiple(Binding<Set<UInt>>)
        case none
    }

    @Environment(\.colorScheme) private var colorScheme
    @State private var lastSelected: UInt? = nil
    @State private var appIsFocused: Bool = true

    private let selection: Selection
    private let windowID: String?
    private let isVisibleHeader: Bool
    private let isFocusable: Bool
    private let isScrollable: Bool
    private let headCellPadding: EdgeInsets
    private let bodyCellPadding: EdgeInsets
    private let headCells: [TableCustom_HeadCell]
    private let bodyCells: [AnyView]

    private var headCellsCount: UInt { UInt(self.headCells.count) }
    private var bodyCellsCount: UInt { UInt(self.bodyCells.count) }
    private var rowsCount: UInt { self.bodyCellsCount / self.headCellsCount }

    init?(
        selection: Selection = .none,
        windowID: String? = nil,
        isVisibleHeader: Bool = true,
        isFocusable: Bool = true,
        isScrollable: Bool = true,
        headCellPadding: EdgeInsets = .init(top: 7, leading: 10, bottom: 7, trailing: 10),
        bodyCellPadding: EdgeInsets = .init(top: 4, leading:  8, bottom: 4, trailing:  8),
        @ViewBuilderArray<TableCustom_HeadCell> head headCells: () -> [TableCustom_HeadCell],
        bodyAsArray bodyCells: [any View]
    ) {
        let resolvedHeadCells = headCells()
        guard !resolvedHeadCells.isEmpty else { return nil }
        self.selection = selection
        self.windowID = windowID
        self.isVisibleHeader = isVisibleHeader
        self.isFocusable = isFocusable
        self.isScrollable = isScrollable
        self.headCellPadding = headCellPadding
        self.bodyCellPadding = bodyCellPadding
        self.headCells = resolvedHeadCells
        self.bodyCells = bodyCells.map({ item in
            AnyView(item)
        })
    }

    init?(
        selection: Selection = .none,
        windowID: String? = nil,
        isVisibleHeader: Bool = true,
        isFocusable: Bool = true,
        isScrollable: Bool = true,
        headCellPadding: EdgeInsets = .init(top: 7, leading: 10, bottom: 7, trailing: 10),
        bodyCellPadding: EdgeInsets = .init(top: 4, leading:  8, bottom: 4, trailing:  8),
        @ViewBuilderArray<TableCustom_HeadCell> head headCells: () -> [TableCustom_HeadCell],
        @ViewBuilderArray<View> bodyAsViews bodyCells: () -> [any View]
    ) {
        let resolvedHeadCells = headCells()
        guard !resolvedHeadCells.isEmpty else { return nil }
        self.selection = selection
        self.windowID = windowID
        self.isVisibleHeader = isVisibleHeader
        self.isFocusable = isFocusable
        self.isScrollable = isScrollable
        self.headCellPadding = headCellPadding
        self.bodyCellPadding = bodyCellPadding
        self.headCells = resolvedHeadCells
        self.bodyCells = bodyCells().map { item in
            AnyView(item)
        }
    }

    private var gridColumns: [GridItem] {
        (0 ... self.headCellsCount - 1).reduce(into: [GridItem]()) { result, index in
            if let cell = self.headCells[safe: index] {
                result.append(GridItem(cell.size, spacing: cell.spacing, alignment: cell.alignment))
            }
        }
    }

    public var body: some View {
        VStack(spacing: 0) {

            /* MARK: Head */

            if (self.isVisibleHeader) { VStack(spacing: 0) {

                LazyVGrid(columns: gridColumns, spacing: 0) {
                    ForEach(self.headCells.indices, id: \.self) { index in
                        if let cell = self.headCells[safe: index] {
                            cell.id(index)
                                .padding(self.headCellPadding)
                                .frame(maxWidth: .infinity, maxHeight: .infinity,
                                    alignment: cell.alignment ?? .center
                                )
                        }
                    }
                }.background(Color.tableCustom.headBackground)

                self.DelimiterView()

            }}

            /* MARK: Body */

            let bodyGrid = LazyVGrid(columns: gridColumns, spacing: 0) {
                ForEach(0 ..< self.bodyCellsCount, id: \.self) { index in
                    if let cell = self.bodyCells[safe: index] {
                        let rowIndex = index / self.headCellsCount
                        let colIndex = index % self.headCellsCount
                        let isEven = rowIndex % 2 == 0
                        let isSelected: Bool = {
                            switch (self.selection) {
                                case .multiple(let binding): return binding.wrappedValue.contains(rowIndex)
                                case .single  (let binding): return binding.wrappedValue == rowIndex
                                case .none: return false
                            }
                        }()
                        cell.id(index)
                            .padding(self.bodyCellPadding)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: self.headCells[safe: colIndex]?.alignment ?? .center)
                            .foregroundPolyfill(Color.tableCustom.rowTextColor(isSelected, self.appIsFocused, self.colorScheme))
                            .background(Color.tableCustom.rowBackgroundColor(isSelected, isEven, self.appIsFocused, self.colorScheme))
                            .onTapGesture { self.onClickRow(rowIndex) }
                    }
                }
            }

            if self.isScrollable {
                ScrollView { bodyGrid }.background(Color.tableCustom.bodyBackground)
            } else         { bodyGrid  .background(Color.tableCustom.bodyBackground) }

        }
        .focusable(self.isFocusable)
        .onKeyPressForSelectAll {
            Task {
                if case .multiple(let binding) = self.selection, self.rowsCount > 0 {
                    binding.wrappedValue = Set(0 ..< self.rowsCount)
                }
            }
        }
        .onWinBecomeForeground { window in if (self.windowID != nil && window.ID == self.windowID) { self.appIsFocused = true } }
        .onWinBecomeBackground { window in if (self.windowID != nil && window.ID == self.windowID) { self.appIsFocused = false } }
        .onAppBecomeForeground {           if (self.windowID == nil                              ) { self.appIsFocused = true } }
        .onAppBecomeBackground {           if (self.windowID == nil                              ) { self.appIsFocused = false } }
    }

    @ViewBuilder private func DelimiterView() -> some View {
        Color(
            self.colorScheme == .dark ?
                .white :
                .black
        )
        .frame(height: 1)
        .opacity(0.2)
    }

    public func onClickRow(_ rowIndex: UInt) {
        switch (self.selection) {

            case .multiple(let binding):
                if (NSEvent.isPressedCommandButton) {
                    binding.wrappedValue.toggle(rowIndex)
                } else if (NSEvent.isPressedShiftButton) {
                    if let lastSelected, lastSelected < self.rowsCount {
                        if (lastSelected >= rowIndex)
                             { binding.wrappedValue.formUnion(rowIndex ... lastSelected) }
                        else { binding.wrappedValue.formUnion(lastSelected ... rowIndex) }
                    }   else { binding.wrappedValue.formUnion(0 ... rowIndex) }
                } else {
                    binding.wrappedValue = [rowIndex]
                }
                self.lastSelected = rowIndex

            case .single(let binding):
                if (NSEvent.isPressedCommandButton)
                     { binding.wrappedValue = binding.wrappedValue == rowIndex ? nil : rowIndex }
                else { binding.wrappedValue = rowIndex }

            case .none: break
        }
    }

}



/* ############################################################# */
/* ########################## PREVIEW ########################## */
/* ############################################################# */

struct TableCustom_Previews1: PreviewProvider {
    struct ViewWithState: View {
        @State private var selected: Set<UInt> = [4]
        var body: some View {
            VStack(spacing: 0) {
                Previewer(axis: .horizontal, padding: 20) {
                    TableCustom(
                        selection: .multiple(self.$selected),
                        isVisibleHeader: true,
                        isFocusable: true,
                        head: {
                            TableCustom_HeadCell(
                                size: .flexible(),
                                spacing: 0,
                                alignment: .leading
                            ) { Text(NSLocalizedString("Values", comment: "")).font(.system(size: 11)) }
                            TableCustom_HeadCell(
                                size: .fixed(30),
                                spacing: 0
                            ) { EmptyView() }
                        },
                        bodyAsArray: [
                            AnyView(Text("Value 1")), AnyView(Image(systemName: "1.circle")),
                            AnyView(Text("Value 2")), AnyView(Image(systemName: "2.circle")),
                            AnyView(Text("Value 3")), AnyView(Image(systemName: "3.circle")),
                            AnyView(Text("Value 4")), AnyView(Image(systemName: "4.circle")),
                            AnyView(Text("Value 5")), AnyView(Image(systemName: "5.circle")),
                        ]
                    )
                }.frame(width: 400)
                let selectedReport = selected.sorted().map(String.init).joined(separator: ", ")
                Text("selected: \(!selectedReport.isEmpty ? selectedReport : "—")")
                    .padding(10)
                    .frame(width: 400)
                    .background(Color.white)
            }
        }
    }
    static var previews: some View {
        ViewWithState()
    }
}

struct TableCustom_Previews2: PreviewProvider {
    struct ViewWithState: View {
        @State private var selected: Set<UInt> = [4]
        var body: some View {
            VStack(spacing: 0) {
                Previewer(axis: .horizontal, padding: 20) {
                    TableCustom(
                        selection: .multiple(self.$selected),
                        isVisibleHeader: true,
                        isFocusable: true,
                        head: {
                            TableCustom_HeadCell(
                                size: .flexible(),
                                spacing: 0,
                                alignment: .leading
                            ) { Text(NSLocalizedString("Values", comment: "")).font(.system(size: 11)) }
                            TableCustom_HeadCell(
                                size: .fixed(30),
                                spacing: 0
                            ) { EmptyView() }
                        },
                        bodyAsViews: {
                            Text("Value 1"); Image(systemName: "1.circle")
                            Text("Value 2"); Image(systemName: "2.circle")
                            Text("Value 3"); Image(systemName: "3.circle")
                            Text("Value 4"); Image(systemName: "4.circle")
                            Text("Value 5"); Image(systemName: "5.circle")
                        }
                    )
                }.frame(width: 400)
                let selectedReport = selected.sorted().map(String.init).joined(separator: ", ")
                Text("selected: \(!selectedReport.isEmpty ? selectedReport : "—")")
                    .padding(10)
                    .frame(width: 400)
                    .background(Color.white)
            }
        }
    }
    static var previews: some View {
        ViewWithState()
    }
}
