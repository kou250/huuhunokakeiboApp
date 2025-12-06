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
    @Binding var categoryList: Array<CategoryWithSyuushiItem> /* 指定月のカテゴリリスト */
    @Binding var monthSum: NyuusyutukinMonthSumItem /* 指定月の収支情報 */
    @Binding var nyuusyutukinAllList: Array<NyuusyutukinListItem> /* 全期間入出金リスト */
    var updateCategoryList: () -> Void
    
    var body: some View {
        
        /* タブ部分 */
        HStack(spacing: 20) {
            if syuushiType == 0 {
                /* 支出タブ選択時 */
                Text("支出")
                    .onTapGesture {
                        syuushiType = 0
                        /* 月絞り込みカテゴリリスト更新 */
                        updateCategoryList()
                    }
                    .foregroundColor(Color.black)
                Text("収入")
                    .onTapGesture {
                        syuushiType = 1 // タップしたら自身をselectedに.
                        /* 月絞り込みカテゴリリスト更新 */
                        updateCategoryList()
                    }
                    .foregroundColor(Color.gray)
            } else {
                /* 収入タブ選択時 */
                Text("支出")
                    .onTapGesture {
                        syuushiType = 0
                        /* 月絞り込みカテゴリリスト更新 */
                        updateCategoryList()
                    }
                    .foregroundColor(Color.gray)
                Text("収入")
                    .onTapGesture {
                        syuushiType = 1
                        /* 月絞り込みカテゴリリスト更新 */
                        updateCategoryList()
                    }
                    .foregroundColor(Color.black)
            }
        }
        .padding(.top, 5.0)
        .padding(.bottom, 10.0)
        .padding(.horizontal, 20.0)
        /* 月の支出と収入 */
        HStack {
            Text("支出：\(monthSum.shisyutu)").padding(.trailing, 10)
            Text("収入：\(monthSum.syuunyuu)")
        }
        Spacer()
        /* タブビュー */
        if (syuushiType == 0) {
            KakeiboSyuushiKyoutuu(who:$who, monthScrollIndex: $monthScrollIndex, syuushiType: $syuushiType, categoryList: $categoryList, nyuusyutukinAllList: $nyuusyutukinAllList)
        } else  {
            KakeiboSyuushiKyoutuu(who:$who, monthScrollIndex: $monthScrollIndex, syuushiType: $syuushiType, categoryList: $categoryList,  nyuusyutukinAllList: $nyuusyutukinAllList)
        }
    }
}
