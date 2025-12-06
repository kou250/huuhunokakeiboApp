//
//  NyuusyutukinTabView.swift
//  huuhunokakeibo
//  入出金一覧画面
//  その名の通りで入出金の一覧を表示。この画面では集計はしていない。
//
//  Created by 高橋洸 on 2022/01/04.
//

import SwiftUI
import RealmSwift

/* 入出金一覧画面 */
struct NyuusyutukinTabView: View {
    @State var nyuusyutukinList: Results<Nyuusyutukin> = Nyuusyutukin.initList() /* 入出金リスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        let calendar = Calendar(identifier: .gregorian)
        /* タブが分裂するバグ対策 */
        ScrollView([], showsIndicators: false) {
            /* 縦スクロール */
            ScrollView([.vertical]) {
                /* 入出金は全期間出すのでlazyで必要な分だけ小出しする */
                LazyVStack(spacing: 10) {
                    ForEach(nyuusyutukinList.indices, id: \.self) { index in
                        if (index < nyuusyutukinList.count) {
                            let nowCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nyuusyutukinList[index].date)
                            if index == 0 {
                                /* 日時ラベルは基本入出金本体データの後に表出するが最初だけ先頭で実行する */
                                nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nowCmpts))
                            }
                            nyuusyutukinMainDataView(nyuusyutukin: Binding.constant(nyuusyutukinList[index]), nyuusyutukinList: Binding.constant(nyuusyutukinList))
                            Divider()
                            if nyuusyutukinList.count > (index + 1) {
                                let nextObj = nyuusyutukinList[index + 1]
                                let nextCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nextObj.date)
                                if (nextCmpts.day != nowCmpts.day) {
                                    nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nextCmpts))
                                }
                                
                            }
                            
                        }
                    }
                }
            }.padding(10)
        }.onAppear {
            LogMng.print("onAp nyuusyutukinTab start")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.list.toString) {
                /* 入出金更新 */
                nyuusyutukinList = Nyuusyutukin.all()
            }
            LogMng.print(nyuusyutukinList)
        }
    }
}
/* 入出金のメインデータ表出(カテゴリ名や入出金額等) */
struct nyuusyutukinMainDataView: View {
    @Binding var nyuusyutukin: Nyuusyutukin /* 入出金オブジェクト */
    @Binding var nyuusyutukinList: Results<Nyuusyutukin> /* 入出金リスト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        let WHO_STR_ARRAY = ["妻", "夫", "共通(妻)", "共通(夫)"] /* 「誰か」の文字列リスト ※CDからの変換用 */
        let categoryLargeList = CategoryLarge.all() /* 大カテゴリリスト */
        let categorySmallList = CategorySmall.all() /* 小カテゴリリスト */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.nyuuryoku, nextView: NyuuryokuView(isEdit: true, nyuusyutukinId: nyuusyutukin.id, selectTab: ScreenNames.list))
        }) {
            HStack {
                if nyuusyutukin.syuushi_type == 1 {
                    /* 入出金が「収入」時の処理 */
                    Text(WHO_STR_ARRAY[nyuusyutukin.who]) /* 妻、夫等日本語で誰の入出金か表出 */
                    VStack(alignment: .leading) {
                        HStack {
                            /* 対応するカテゴリアイコン表出 */
                            Image(categoryLargeList.filter("id=\(nyuusyutukin.large_category_id)").first!.icon_name)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20.0, height: 20.0)
                            /* 対応するカテゴリ名表出 */
                            Text(categoryLargeList.filter("id=\(nyuusyutukin.large_category_id)").first!.category_name).font(.body)
                        }
                        if (nyuusyutukin.second_large_category_id >= 0) {
                            /* サブカテゴリも登録されている場合はサブカテゴリ情報も表出 */
                            HStack {
                                Image(categoryLargeList.filter("id=\(nyuusyutukin.second_large_category_id)").first!.icon_name)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 15.0, height: 15.0)
                                Text(categoryLargeList.filter("id=\(nyuusyutukin.second_large_category_id)").first!.category_name).font(.subheadline)
                            }.padding(.leading, 5)
                        }
                        if (nyuusyutukin.memo.count > 0) {
                            /* メモが登録されていたらメモも表出 */
                            Text("\(nyuusyutukin.memo)").font(.caption)
                        }
                    }
                } else {
                    /* 入出金が「支出」時の処理 */
                    if nyuusyutukin.hurikae_flg == false {
                        Text(WHO_STR_ARRAY[nyuusyutukin.who])
                    }
                    VStack(alignment: .leading) {
                        if nyuusyutukin.hurikae_flg == true {
                            HStack {
                                Text("振替")
                                    .foregroundColor(.white)
                                    .padding(2)
                            }
                            .background(.gray)
                            HStack {
                                Text(WHO_STR_ARRAY[nyuusyutukin.who])
                                Text("->")
                                Text(WHO_STR_ARRAY[nyuusyutukin.to_who])
                            }
                        } else {
                            HStack {
                                /* 対応するカテゴリアイコン表出 */
                                Image(categorySmallList.filter("id=\(nyuusyutukin.small_category_id)").first!.icon_name)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20.0, height: 20.0)
                                /* 対応するカテゴリ名表出 */
                                Text(categorySmallList.filter("id=\(nyuusyutukin.small_category_id)").first!.category_name).font(.body)
                            }
                            if (nyuusyutukin.second_small_category_id >= 0) {
                                /* サブカテゴリも登録されている場合はサブカテゴリ情報も表出 */
                                HStack {
                                    Image(categorySmallList.filter("id=\(nyuusyutukin.second_small_category_id)").first!.icon_name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 15.0, height: 15.0)
                                    Text(categorySmallList.filter("id=\(nyuusyutukin.second_small_category_id)").first!.category_name).font(.subheadline)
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
}
