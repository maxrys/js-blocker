
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

extension Array {

    subscript<I: BinaryInteger>(safe index: I) -> Element? {
        guard let intIndex = Int(exactly: index) else { return nil }
        guard indices.contains(intIndex)         else { return nil }
        return self[intIndex]
    }

    subscript<I: BinaryInteger>(safe index: I, default value: Element) -> Element {
        guard let intIndex = Int(exactly: index) else { return value }
        guard indices.contains(intIndex)         else { return value }
        return self[intIndex]
    }

}
