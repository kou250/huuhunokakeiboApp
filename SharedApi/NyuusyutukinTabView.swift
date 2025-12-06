//
//  NyuusyutukinTabView.swift
//  huuhunokakeibo
//  入出金一覧画面
//  その名の通りで入出金の一覧を表示。この画面では集計はしていない。
//
//  Created by 高橋洸 on 2022/01/04.
//

import SwiftUI

/* 入出金一覧画面 */
struct NyuusyutukinTabView: View {
    @Binding var nyuusyutukinAllList: Array<NyuusyutukinListItem> /* 入出金リスト */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        let calendar = Calendar(identifier: .gregorian)
        /* タブが分裂するバグ対策 */
        ScrollView([], showsIndicators: false) {
            /* 縦スクロール */
            ScrollView([.vertical]) {
                if (nyuusyutukinAllList.count == 0) {
                    /* 入出金がなかったらデータが無い旨をテキストで表示(データがある時と高さ合わせる) */
                    Text("No Data")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 20)
                } else {
                    /* 入出金は全期間出すのでlazyで必要な分だけ小出しする */
                    LazyVStack(spacing: 10) {
                        ForEach(Array(nyuusyutukinAllList.enumerated()), id: \.element) { index, nyuusyutukin in
                            Text("")
                            let nowCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nyuusyutukin.date)
                            if index == 0 {
                                /* 日時ラベルは基本入出金本体データの後に表出するが最初だけ先頭で実行する */
                                nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nowCmpts))
                            }
                            
                            nyuusyutukinMainDataView(nyuusyutukin: Binding.constant(nyuusyutukin))
                            
                            Divider()
                            if nyuusyutukinAllList.count > (index + 1) {
                                let nextObj = nyuusyutukinAllList[index + 1]
                                let nextCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nextObj.date)
                                if (nextCmpts.day != nowCmpts.day) {
                                    nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nextCmpts))
                                }
                                
                            }
                        }
                    }
                }
            }
            .padding(10)
            .onAppear {
                /* 入出金更新 */
                LogMng.print("onAp nyuusyutukinTab")
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.list.toString) {
                    Task {
                        viewModel.isShowProgress = true
                        do {
                            nyuusyutukinAllList = try await Nyuusyutukin.allApi(aggRange: Common.getAggRangeMaxAndMin())
                        } catch {
                            LogMng.print("API Request Error: \(error)")
                        }
                        viewModel.isShowProgress = false
                    }
                    //LogMng.print(nyuusyutukinAllList)
                }
            }
        }
    }
}
/* 入出金のメインデータ表出(カテゴリ名や入出金額等) */
struct nyuusyutukinMainDataView: View {
    @Binding var nyuusyutukin: NyuusyutukinListItem /* 入出金オブジェクト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        let WHO_STR_ARRAY = ["妻", "夫", "共通(妻)", "共通(夫)"] /* 「誰か」の文字列リスト ※CDからの変換用 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット TODO:あとで直す */
            pathMng.pushPath(screenId: ScreenNames.nyuuryoku, nextView: NyuuryokuView(isEdit: true, nyuusyutukinItem: nyuusyutukin, selectTab: ScreenNames.list))
        }) {
            HStack {
                /* 入出金が「支出」時の処理 */
                if nyuusyutukin.hurikae_flg == 0 {
                    Text(WHO_STR_ARRAY[nyuusyutukin.who])
                }
                VStack(alignment: .leading) {
                    if nyuusyutukin.hurikae_flg == 1 {
                        /* 振替フラグONの時 */
                        HStack {
                            Text("振替")
                                .foregroundColor(.white)
                                .padding(2)
                        }
                        .background(.gray)
                        HStack {
                            Text(WHO_STR_ARRAY[nyuusyutukin.who])
                            Text("->")
                            if let toWho = nyuusyutukin.to_who {
                                Text(WHO_STR_ARRAY[toWho])
                            }
                        }
                    } else {
                        /* 振替フラグOFFの時 */
                        /* 対応するカテゴリアイコン表出 カテゴリ名/アイコン名ない時は非表示 */
                        if let icon_name = nyuusyutukin.main_category_icon_name, let category_name = nyuusyutukin.main_category_name {
                            HStack {
                                Image(icon_name)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20.0, height: 20.0)
                                /* 対応するカテゴリ名表出 */
                                Text(category_name)
                                    .font(.body)
                            }
                        }
                        /* サブカテゴリも登録されている場合はサブカテゴリ情報も表出 */
                        if let icon_name = nyuusyutukin.sub_category_icon_name, let category_name = nyuusyutukin.sub_category_name {
                            HStack {
                                Image(icon_name)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 15.0, height: 15.0)
                                Text(category_name)
                                    .font(.subheadline)
                            }.padding(.leading, 5)
                        }
                    }
                    if (nyuusyutukin.memo.count > 0) {
                        /* メモが登録されていたらメモも表出 */
                        Text("\(nyuusyutukin.memo)").font(.caption)
                    }
                }
            }
            Spacer()
            Text("¥\(nyuusyutukin.nyuusyutukin)")
        }
    }
}
