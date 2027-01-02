
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

extension Color {

    @MainActor enum LifetimeColorSet {
        static let infoOpener                  = Color("color Lifetime Info Opener")
        static var popupTitle                  = Color("color Lifetime Popup Title")
        static let popupTitleBackground        = Color("color Lifetime Popup Title Background")
        static var popupTitleBorder            = Color("color Lifetime Popup Title Border")
        static let popupValueUnlimitBackground = Color("color Lifetime Popup Value-Unlimit Background")
    }

    static let lifetime = LifetimeColorSet.self

}
