//
//  CustomKyoutuu.swift
//  huuhunokakeibo
//  カスタム共通画面
//  基本家計簿共通画面と同じ構成
//
//  Created by 高橋洸 on 2022/01/23.
//

import SwiftUI

/* カスタム共通画面(whoタブ共通処理) */
struct CustomKyoutuu: View {
    @Binding var graphHideFlg: Bool /* グラフ表示フラグ */
    @Binding var startDate: Date /* 集計開始日 */
    @Binding var endDate: Date /* 集計終了日 */
    @Binding var isMonday: Bool /* 曜日フラグ */
    @Binding var isTuesday: Bool /* 曜日フラグ */
    @Binding var isWednesday: Bool /* 曜日フラグ */
    @Binding var isThursday: Bool /* 曜日フラグ */
    @Binding var isFriday: Bool /* 曜日フラグ */
    @Binding var isSaturday: Bool /* 曜日フラグ */
    @Binding var isSunday: Bool /* 曜日フラグ */
    @Binding var searchText: String /* メモ検索文字列 */
    @State var who: Int = 0 /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @State var syuushiType = 0 /* 0:支出、1:収入 */
    var body: some View {
        VStack {
            /* タブ部分 */
            HStack(spacing: 20) {
                switch who {
                case 0:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.gray)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                case 6:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                case 1:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                case 2:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                case 3:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                case 4:
                    Text("全体")
                        .onTapGesture {
                            who = 0 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通")
                        .onTapGesture {
                            who = 6 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(妻)")
                        .onTapGesture {
                            who = 3 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.gray)
                    Text("共通(夫)")
                        .onTapGesture {
                            who = 4 // タップしたら自身をselectedに
                        }
                        .foregroundColor(Color.black)
                default:
                    VStack {
                        
                    }
                }
            }
            .padding(.horizontal, 20.0)
            HStack(spacing: 20) {
                if syuushiType == 0 {
                    Text("支出")
                        .onTapGesture {
                            syuushiType = 0 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.black)
                    Text("収入")
                        .onTapGesture {
                            syuushiType = 1 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.gray)
                } else {
                    Text("支出")
                        .onTapGesture {
                            syuushiType = 0 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.gray)
                    Text("収入")
                        .onTapGesture {
                            syuushiType = 1 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.black)
                }
            }
            .padding(.top, 5.0)
            .padding(.bottom, 10.0)
            .padding(.horizontal, 20.0)
            HStack {
                /* 支出合計を取得 */
                let syuushi = 0//Nyuusyutukin.getNyuusyutukinMonthSumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "small", weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                Text("支出：\(-1 * syuushi)").padding(.trailing, 10)
                /* 収入合計を取得 */
                let syuunyuu = 0//Nyuusyutukin.getNyuusyutukinMonthSumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "large", weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                Text("収入：\(syuunyuu)")
            }
            Spacer()
            /* タブビュー */
            if (syuushiType == 0) {
                CustomSyuushiKyoutuu(graphHideFlg: Binding.constant(graphHideFlg), who: Binding.constant(who), startDate: Binding.constant(startDate), endDate: Binding.constant(endDate), isMonday: Binding.constant(isMonday), isTuesday: Binding.constant(isTuesday), isWednesday: Binding.constant(isWednesday), isThursday: Binding.constant(isThursday), isFriday: Binding.constant(isFriday), isSaturday: Binding.constant(isSaturday), isSunday: Binding.constant(isSunday), syuushiType: Binding.constant(syuushiType), searchText: Binding.constant(searchText))
            } else {
                CustomSyuushiKyoutuu(graphHideFlg: Binding.constant(graphHideFlg), who: Binding.constant(who), startDate: Binding.constant(startDate), endDate: Binding.constant(endDate), isMonday: Binding.constant(isMonday), isTuesday: Binding.constant(isTuesday), isWednesday: Binding.constant(isWednesday), isThursday: Binding.constant(isThursday), isFriday: Binding.constant(isFriday), isSaturday: Binding.constant(isSaturday), isSunday: Binding.constant(isSunday), syuushiType: Binding.constant(syuushiType), searchText: Binding.constant(searchText))
            }
        }
    }
}
