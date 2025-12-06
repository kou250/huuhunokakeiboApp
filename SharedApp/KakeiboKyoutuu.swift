//
//  KakeiboKyoutuu.swift
//  huuhunokakeibo
//  家計簿共通画面
//  家計簿画面の共通部分を記載。主にタブの処理。
//
//  Created by kou on 2022/08/13.
//

import SwiftUI

/* 家計簿共通画面画面(whoタブ共通処理) */
struct KakeiboKyoutuu: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int /* 0:支出、1:収入 */
    
    var body: some View {
        
        /* タブ部分 */
        HStack(spacing: 20) {
            if syuushiType == 0 {
                /* 支出タブ選択時 */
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
                /* 収入タブ選択時 */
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
        /* 月の支出と収入 */
        HStack {
            let syuushi = Nyuusyutukin.getNyuusyutukinMonthSum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], syuushiType: SyuushiType.shisyutu.rawValue)
            Text("支出：\(-1 * syuushi)").padding(.trailing, 10)
            let syuunyuu = Nyuusyutukin.getNyuusyutukinMonthSum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], syuushiType: SyuushiType.syuunyuu.rawValue)
            Text("収入：\(syuunyuu)")
        }
        Spacer()
        /* タブビュー */
        if (syuushiType == 0) {
            KakeiboSyuushiKyoutuu(who:$who, monthScrollIndex: $monthScrollIndex, syuushiType: $syuushiType)
        } else  {
            KakeiboSyuushiKyoutuu(who:$who, monthScrollIndex: $monthScrollIndex, syuushiType: $syuushiType)
        }
    }
}
