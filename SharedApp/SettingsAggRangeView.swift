//
//  SettingsAggRangeView.swift
//  huuhunokakeibo
//  集計範囲設定画面
//  HOME画面の集計範囲設定画面(デフォルトは1日1〜月末)
//
//  Created by kou on 2024/01/04.
//

import SwiftUI

/* HOME画面の集計範囲設定画面(デフォルトは1日1〜月末) */
struct SettingsAggRangeView: View {
    @State var selectDay = Config.getConfig().agg_base_day /* 集計範囲の基点(1だと通常の1~31の月度集計) */
    @State var showAlert = false /* エラーアラートフラグ */
    @State var isOverlayPresented = false /* 設定完了ダイアログ表示フラグ 一定時間表示後自動でOFF */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    @EnvironmentObject var cate: SelectSecondCategoryInfo
    
    var body: some View {
        ZStack {
            VStack {
                /* ピッカーで基点になる日付を選択 */
                Text("Home画面の集計範囲").font(.title3).bold()
                Text("※デフォルトは月度(1日から月末)").font(.caption2).bold()
                Picker(selection: $selectDay, label: Text("")) {
                    /* 固定で1-27日の間で選択 */
                    ForEach(DAY_ARRAY, id: \.self) { day in
                        Text("\(day)日〜").tag(day)
                    }
                }
                .frame(width: 130)
                .accentColor(Color.black)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                /* 編集ボタン表出 */
                Text("編集")
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.gray)
                    .cornerRadius(20)
                    .foregroundColor(Color.white)
                    .contentShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture {
                        /* ピッカーで選択されている基点日を登録 */
                        showAlert = !Config.updateAggBaseDay(aggBaseDay: selectDay)
                        if (!showAlert) {
                            // ポップアップ表示（1秒後に自動で非表示）
                            withAnimation(.easeIn(duration: 0.2)) {
                                isOverlayPresented = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation(.easeOut(duration: 0.1)) {
                                    isOverlayPresented = false
                                }
                            }
                        }
                    }.alert(isPresented: $showAlert) {
                        return Alert(title: Text("集計範囲を編集出来ませんでした"))
                    }
            }
            if isOverlayPresented {
                /* 編集成功したら成功ダイアログを一定時間表示 */
                ToastView(viewText: "集計範囲を更新しました!")
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitle(Text("\(pathMng.getScreenName())"), displayMode: .inline)
        .toolbar {
            /* ナビゲーションバー左 */
            ToolbarItem(placement: .navigationBarLeading){
                if (pathMng.isMainTab() == false) {
                    /* メインタブ以外は戻りボタン表示 */
                    Button(action: {
                        LogMng.print("navTest push back \(pathMng.getScreenName())")
                        /* 1つ前の画面に戻る */
                        pathMng.popPath(count: 1)
                    }) {
                        Text("< \(pathMng.getPreScreenName())")
                            .foregroundColor(Color.white)
                            .font(.headline)
                    }
                }
            }
        }
    }
}
