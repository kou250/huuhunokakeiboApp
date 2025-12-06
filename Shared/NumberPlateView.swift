//
//  NumberPlateView.swift
//  huuhunokakeibo
//  ナンバープレート画面
//  入力画面の電卓Viewのナンバープレート部分(0~9と戻りボタンもここに記載)
//
//  Created by 高橋洸 on 2022/01/09.
//
import SwiftUI

/* 入力画面の電卓Viewのナンバープレート部分 */
struct NumberPlateView: View {
    @ObservedObject var calc: Calc /* 電卓用共通クラス定義 */
    var buttonWidth: CGFloat /* ボタン幅 */
    var buttonHeight: CGFloat /* ボタン高さ */
    
    var body: some View {
        VStack {
            /* 電卓数値部分の1段目 */
            HStack(spacing: CalcConst.spacing) {
                RadiusButton(title: "7", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 7)
                })
                RadiusButton(title: "8", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 8)
                })
                RadiusButton(title: "9", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 9)
                })
            }
            .padding(EdgeInsets(top: 0, leading: 0, bottom: CalcConst.verticalPading, trailing: 0))
            /* 電卓数値部分の2段目 */
            HStack(spacing: CalcConst.spacing) {
                RadiusButton(title: "4", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 4)
                })
                RadiusButton(title: "5", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 5)
                })
                RadiusButton(title: "6", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 6)
                })
            }
            .padding(EdgeInsets(top: 0, leading: 0, bottom: CalcConst.verticalPading, trailing: 0))
            /* 電卓数値部分の3段目 */
            HStack(spacing: CalcConst.spacing) {
                RadiusButton(title: "1", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 1)
                })
                RadiusButton(title: "2", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 2)
                })
                RadiusButton(title: "3", width: buttonWidth, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 3)
                })
            }
            .padding(EdgeInsets(top: 0, leading: 0, bottom: CalcConst.verticalPading, trailing: 0))
            /* 電卓数値部分の4段目 0だけは他の数字より幅広目に設定 */
            HStack(spacing: CalcConst.spacing) {
                RadiusButton(title: "0", width: buttonWidth * 2, height: buttonHeight, handler: {
                    calc.operatorType = .no
                    insertionNumber(num: 0)
                })
                /* 戻るボタン※入力中の数値を1文字削除 */
                RadiusButton(title: "◀︎", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                    /* 1の位を削除 */
                    calc.middleNum = calc.middleNum / 10
                }
            }
        }
    }
    /* 数値ボタンが押された時の処理 */
    private func insertionNumber(num: Int) {
        switch calc.numOpePref {
        case .equal:
            /* =ボタンが押された直後ナンバープレートを押下した時の処理 */
            /* クリアボタン押した後数値ボタンを押したのと同じ挙動とする */
            calc.fixNum = 0
            calc.middleNum = num
            calc.numOpePref = .no
            break
        case .no:
            /* 数値を連続で打ち込んだ時の処理、1,3,5と連続で打ち込んだら135となる */
            calc.middleNum = calc.middleNum * 10 + num
            break
        default:
            /* =以外のオペレータボタン押下直後ナンバープレート押下時の処理 */
            /* オペレータボタン押下前に入力していた数値はfixして今回入力したものをmiddleに入力 */
            /* 前回が3、+ボタン、今回4を入力で画面上 3 + 4 と表示される */
            calc.fixNum = calc.fixNum + calc.middleNum
            calc.middleNum = num
            calc.numOpePref = .no
            break
        }
    }
}
