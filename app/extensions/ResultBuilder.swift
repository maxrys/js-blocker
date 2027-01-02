
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

@resultBuilder struct ViewBuilderArray<T> {

    static func buildBlock(_ components: T...) -> [T] {
        components
    }

}
