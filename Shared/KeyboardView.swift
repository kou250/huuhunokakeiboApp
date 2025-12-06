//
//  KeyboardView.swift
//  huuhunokakeibo
//  電卓画面
//  入力画面で使用。電卓TOP画面
//
//  Created by 高橋洸 on 2022/01/09.
//
import SwiftUI

/* 電卓ビュー */
struct KeyboardView: View {
    @ObservedObject var calc: Calc /* 電卓用共通クラス定義 */
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width /* 電卓に使えるスペースの横幅 */
            let height = geometry.size.height /* 電卓に使えるスペースの高さ */
            let buttonWidth = CalcConst.getButtonWidth(width: width) /* 共通で設定しているボタン幅取得 */
            let buttonHeight = CalcConst.getButtonHeight(heigth: height) /* 共通で設定しているボタン高さ取得 */
            HStack {
                VStack {
                    /* Clearボタン表出 */
                    OtherOperatorButtons(calc: calc, buttonWidth: buttonWidth, buttonHeight: buttonHeight)
                        .padding(.bottom, CalcConst.spacing)
                    /* ナンバープレート表出 */
                    NumberPlateView(calc: calc, buttonWidth: buttonWidth, buttonHeight: buttonHeight)
                }
                .padding(EdgeInsets(
                    top: 0,
                    leading: 0,
                    bottom: 0,
                    trailing: CalcConst.opeSpacing
                ))
                /* オペレーションボタン表出 */
                OperatorButtons(calc: calc, buttonWidth: buttonWidth, buttonHeight: buttonHeight)
            }
            .accentColor(.white)
            .font(.title)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .center)
            .padding(CalcConst.pading)
        }
        
    }
}
