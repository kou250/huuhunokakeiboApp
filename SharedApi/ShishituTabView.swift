//
//  ShishituTabView.swift
//  huuhunokakeibo
//  入力画面 支出タブ
//  支出タブ押下時に呼ばれるview、なぜ分ける必要があったか忘れてしまった。
//  TODO: 後で構成再検討
//
//  Created by 高橋洸 on 2022/01/09.
//

import SwiftUI

/* 入力画面 支出タブ */
struct ShishituTabView: View {
    @Binding var selectDate:Date /* 日付ピッカー用日付格納変数 */
    @Binding var memo:String  /* memoテキストフィールド用memo格納変数 */
    @Binding var who:Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var isEditCategory: Bool /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @Binding var toWho:Int? /* 誰へ(妻、夫、妻共通、夫共通、共通) 振替の宛先 */
    @Binding var hurikaeToggle: Bool /* 振替トグル */
    @Binding var isEdit: Bool  /* 入力画面:false, 編集画面:true */
    var nyuusyutukinItem: NyuusyutukinListItem /* 編集画面用入出金OBj */
    var body: some View {
        SyuushiKyoutuu(selectDate: $selectDate, memo: $memo, who: $who, isEditCategory: $isEditCategory, toWho: $toWho, hurikaeToggle: $hurikaeToggle, isEdit: $isEdit, nyuusyutukinItem: nyuusyutukinItem, syuushiType: 0)
    }
}
