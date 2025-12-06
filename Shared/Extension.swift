//
//  Extension.swift
//  huuhunokakeibo
//  拡張関連を本ファイルにまとめる
//
//  Created by kou on 2024/08/11.
//

import Foundation
import SwiftUI

/* Viewの拡張 */
extension View {
    /* dialogDisplayableをviewから呼び出すことでダイアログを表示する階層を定義できるようにする */
    /* カスタムダイアログで使用 必ず親Viewで呼び出すこと */
    func dialogDisplayable() -> some View {
        self.modifier(DialogModifier())
    }
}
/* Environmentを利用する為のお作法的な記載 */
extension EnvironmentValues {
    /* カスタムダイアログで使用 */
    var showDialog: ShowDialogAction {
        get { self[ShowDialogKey.self] }
        set { self[ShowDialogKey.self] = newValue }
    }
}
/* Arrayの拡張 */
extension Array {
    /* 最後の値を取る ないのにこれ呼ぶと落ちてた気がするので落ちないように拡張 おまけ */
    var last: Element? { self.count >= 1 ? self[self.count - 1] : nil }
    /* 指定された分前の画面名が欲しい時用 */
    func preLast(_ count: Int = 2) -> Element? {
        self.count >= count ? self[self.count - count] : nil
    }
    /* pathに合わせてcount分除去出来るように拡張 */
    mutating func removeLast(_ count: Int) -> Void {
        if (self.count >= count) {
            /* count分除去 */
            for _ in (0 ..< count) {
                _ = self.popLast()
            }
        }
    }
}

/* キーボードを非表示にする処理 */
extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder),to: nil, from: nil, for: nil)
    }
}

/* 日付のみのデータフォーマット */
extension DateFormatter {
    /// ミリ秒付きのiso8601フォーマット e.g. 2019-08-22
    static let iso8601dayOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}
