//
//  OperatorButtons.swift
//  huuhunokakeibo
//  オペレータボタン画面
//  入力画面の電卓Viewのオペレータ部分(+/-/x/÷/=等)
//
//  Created by 高橋洸 on 2022/01/09.
//
import SwiftUI

/* 入力画面の電卓Viewのオペレータ部分 */
struct OperatorButtons: View {
    
    @ObservedObject var calc: Calc /* 電卓用共通クラス定義 */
    var buttonWidth: CGFloat /* ボタン幅 */
    var buttonHeight: CGFloat /* ボタン高さ */
    
    var body: some View {
        VStack {
            /* 電卓の÷x-+=それぞれのボタンの表出 */
            RadiusButton(title: "÷", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                if calc.middleNum != 0 {
                    calc.operatorType = .devide
                    calculate()
                }
            }
            .padding(CalcConst.verticalPading)
            RadiusButton(title: "×", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                if calc.middleNum != 0 {
                    calc.operatorType = .multiple
                    calculate()
                }
            }
            .padding(CalcConst.verticalPading)
            RadiusButton(title: "ー", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                if calc.middleNum != 0 {
                    calc.operatorType = .minus
                    calculate()
                }
            }
            .padding(CalcConst.verticalPading)
            RadiusButton(title: "+", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                if calc.middleNum != 0 {
                    calc.operatorType = .plus
                    calculate()
                }
            }
            .padding(CalcConst.verticalPading)
            RadiusButton(title: "＝", width: buttonWidth, height: buttonHeight, color: Color.gray) {
                if calc.middleNum != 0 {
                    calc.operatorType = .equal
                    calculate()
                    /* 最後の演算を終えたら入力途中の数値はリセット */
                    if (calc.fixNum == 0) {
                        calc.fixNum = calc.middleNum
                    }
                    calc.middleNum = 0
                }
            }
            .padding(CalcConst.verticalPading)
        }
    }
    
    /* 電卓の÷x-+=それぞれのボタン押下時の処理 */
    private func calculate() {
        /* 今押されたオペレータボタンでなく、1つ前に押されたオペレータボタンの確定処理 */
        switch calc.opePref {
        case .plus:
            /* 電卓でまだ未確定の数値が入力されていればその数値を確定済み数値に加算 */
            calc.fixNum += calc.middleNum
            calc.middleNum = 0
            break
        case .minus:
            /* 電卓でまだ未確定の数値が入力されていればその数値を確定済み数値に減算 */
            calc.fixNum -= calc.middleNum
            calc.middleNum = 0
            break
        case .multiple:
            /* 電卓でまだ未確定の数値が入力されていればその数値を確定済み数値に掛け算 */
            calc.fixNum *= calc.middleNum
            calc.middleNum = 0
            break
        case .devide:
            /* 電卓でまだ未確定の数値が入力されていればその数値を確定済み数値に割り算 */
            calc.fixNum /= calc.middleNum
            calc.middleNum = 0
            break
        case .equal:
            break
        case .no:
            break
        }
        /* 前回のオペレータボタンに今回押下されたオペレータボタン情報を保存 */
        calc.opePref = calc.operatorType
        /* 前回のオペレータボタンに今回押下されたオペレータボタン情報を保存(ナンバープレート用) */
        calc.numOpePref = calc.opePref
    }
}
