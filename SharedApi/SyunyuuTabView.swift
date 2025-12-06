//
//  SyunyuuTabView.swift
//  huuhunokakeibo
//  入力画面 収入タブ
//  収入タブ押下時に呼ばれるview、なぜ分ける必要があったか忘れてしまった。
//  TODO: 後で構成再検討
//
//  Created by 高橋洸 on 2022/01/09.
//

import SwiftUI

/* 入力画面 収入タブ */
struct SyunyuuTabView: View {
    @Binding var selectDate: Date /* 日付ピッカー用日付格納変数 */
    @Binding var memo: String  /* memoテキストフィールド用memo格納変数 */
    @Binding var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var isEditCategory: Bool /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @Binding var isEdit: Bool  /* 入力画面:false, 編集画面:true */
    var nyuusyutukinItem: NyuusyutukinListItem /* 編集画面用入出金Obj */
    var body: some View {
        SyuushiKyoutuu(selectDate: $selectDate, memo: $memo, who: $who, isEditCategory: $isEditCategory, toWho: Binding.constant(-1), hurikaeToggle: Binding.constant(false), isEdit: $isEdit, nyuusyutukinItem: nyuusyutukinItem,  syuushiType: 1)
    }
}
