//
//  OtherOperatorButtons.swift
//  huuhunokakeibo
//  その他オペレータボタン画面
//  入力画面の電卓ViewのCLEAR部分を記載。サイズや位置が他のオペレータボタンと独立しているので分けた。
//
//  Created by 高橋洸 on 2022/01/09.
//
import SwiftUI

/* 入力画面の電卓ViewのCLEAR部分 */
struct OtherOperatorButtons: View {
    
    @ObservedObject var calc: Calc /* 電卓用共通クラス定義 */
    var buttonWidth: CGFloat /* ボタン幅 */
    var buttonHeight: CGFloat /* ボタン高さ */
    
    var body: some View {
        HStack {
            /* クリアボタン表示処理 */
            RadiusButton(title: "CLEAR", width: buttonWidth*3+CalcConst.spacing*2, height: buttonHeight, color: Color.black) {
                /* 押下されたら変数初期化 */
                calc.initCalc()
            }
        }
    }
}
