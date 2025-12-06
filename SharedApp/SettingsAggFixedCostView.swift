//
//  SettingsAggFixedCostView.swift
//  huuhunokakeibo
//  固定費/変動費設定TOP画面
//  固定費/変動費の目標と実費を一覧で表出
//
//  Created by kou on 2024/04/27.
//

import SwiftUI
import RealmSwift
import GoogleMobileAds

/* 固定費/変動費設定TOP画面(妻or夫) */
struct SettingsAggFixedCostView: View {
    @State var selectTab: Int = 1 /* 妻夫切り替えタブ選択状態(妻：１, 夫：2) */
    @State var fixedCostListKoteihi = FixedCost.allWithWho(who: 1, costType: 0) /* 固定費リスト */
    @State var fixedCostListHendouhi = FixedCost.allWithWho(who: 1, costType: 1) /* 変動費リスト */
    @State var fixedCostKoteihiSum = 0 /* 固定費合計 */
    @State var fixedCostHendouhiSum = 0 /* 変動費合計 */
    @State var fixedCostKoteihiJippiSum = 0 /* 固定費使用額合計 */
    @State var fixedCostHendouhiJippiSum = 0 /* 変動費使用額合計 */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        ZStack {
            VStack(alignment: .center, spacing: 10) {
                /* タブ部分 */
                HStack {
                    if selectTab == 1 {
                        Text("妻")
                            .onTapGesture {
                                selectTab = 1 // タップしたら自身をselectedに.
                                /* 固定費/変動費リストや集計値を更新 */
                                updateValue()
                            }
                            .foregroundColor(Color.black)
                            .padding(.trailing, 10)
                        Text("夫")
                            .onTapGesture {
                                selectTab = 2 // タップしたら自身をselectedに.
                                /* 固定費/変動費リストや集計値を更新 */
                                updateValue()
                            }
                            .foregroundColor(Color.gray)
                    } else {
                        Text("妻")
                            .onTapGesture {
                                selectTab = 1 // タップしたら自身をselectedに.
                                /* 固定費/変動費リストや集計値を更新 */
                                updateValue()
                            }
                            .foregroundColor(Color.gray)
                            .padding(.trailing, 10)
                        Text("夫")
                            .onTapGesture {
                                selectTab = 2 // タップしたら自身をselectedに.
                                /* 固定費/変動費リストや集計値を更新 */
                                updateValue()
                            }
                            .foregroundColor(Color.black)
                    }
                }
                .padding(.top, 10)
                /* 設定TOP画面(固定費/変動費一覧表示部分)(妻夫共通) */
                List {
                    Section {
                        HStack {
                            Spacer()
                            /* 貯金給与固定費設定画面へ遷移ボタン */
                            VStack {
                                Text("固定費/変動費設定")
                                    .foregroundColor(Color.white)
                                    .padding(15)
                            }
                            .background(Color.gray)
                            .cornerRadius(25)
                            .padding(5)
                            .onTapGesture {
                                /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                pathMng.pushPath(screenId: ScreenNames.settingsfixedCost, nextView: SettingsFixedCostView(who:selectTab))
                            }
                            Spacer()
                        }
                    }
                    Section {
                        /* 固定費 */
                        HStack {
                            Spacer()
                            Text("固定費").bold().font(.title3)
                            Spacer()
                        }
                        .listRowSeparator(.hidden)
                        /* 固定費合計 */
                        HStack {
                            Spacer()
                            Text("合計").bold()
                            Spacer()
                        }.listRowSeparator(.hidden)
                        HStack(alignment: .center) {
                            /* 固定費の合計実費と合計目標値を表出 */
                            Text("実費:¥：\(fixedCostKoteihiJippiSum)").foregroundColor((fixedCostKoteihiSum + fixedCostKoteihiJippiSum) >= 0 ? Color.black : Color.red)
                            Spacer()
                            Text("目標：¥\(fixedCostKoteihiSum)")
                        }
                        /* 固定費一覧 */
                        ForEach(fixedCostListKoteihi, id: \.id) { fixedCost in
                            /* 実費計算 ※0円の時は遷移させない制御に使用する為ここで計算してしまう */
                            let jippi = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: selectTab, month: Common.getAggRangeWithSettingAggRange(date: Date()), categorySize: fixedCost.category_size, category_id: fixedCost.category_id)
                            if jippi == 0 {
                                /* 実費0円の時は遷移させない */
                                fixedCostView(who: $selectTab, fixedCost: fixedCost, jippi: jippi)
                            } else {
                                /* 実費があるときはタップで該当カテゴリのカテゴリ別集計画面に遷移 */
                                fixedCostView(who: $selectTab, fixedCost: fixedCost, jippi: jippi)
                                    .onTapGesture {
                                        /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                        pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(categorySize: fixedCost.category_size, categoryId: fixedCost.category_id, who: selectTab, month: Common.getAggRange(date: Date()), selection: (monthList.count - 1)))
                                    }
                            }
                        }
                    }
                    Section {
                        /* 変動費 */
                        HStack {
                            Spacer()
                            Text("変動費").bold().font(.title3)
                            Spacer()
                        }
                        .listRowSeparator(.hidden)
                        /* 変動費合計 */
                        HStack {
                            Spacer()
                            Text("合計").bold()
                            Spacer()
                        }.listRowSeparator(.hidden)
                        HStack(alignment: .center) {
                            /* 固定費の合計実費と合計目標値を表出 */
                            Text("実費:¥：\(fixedCostHendouhiJippiSum)").foregroundColor((fixedCostHendouhiSum + fixedCostHendouhiJippiSum) >= 0 ? Color.black : Color.red)
                            Spacer()
                            Text("目標：¥\(fixedCostHendouhiSum)")
                        }
                        /* 変動費一覧 */
                        ForEach(fixedCostListHendouhi, id: \.id) { fixedCost in
                            /* 実費計算 ※0円の時は遷移させない制御に使用する為ここで計算してしまう */
                            let jippi = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: selectTab, month: Common.getAggRangeWithSettingAggRange(date: Date()), categorySize: fixedCost.category_size, category_id: fixedCost.category_id)
                            if jippi == 0 {
                                /* 実費0円の時は遷移させない */
                                fixedCostView(who: $selectTab, fixedCost: fixedCost, jippi: jippi)
                            } else {
                                /* 実費があるときはタップで該当カテゴリのカテゴリ別集計画面に遷移 */
                                fixedCostView(who: $selectTab, fixedCost: fixedCost, jippi: jippi)
                                    .onTapGesture {
                                        /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                        pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(categorySize: fixedCost.category_size, categoryId: fixedCost.category_id, who: selectTab, month: Common.getAggRange(date: Date()), selection: (monthList.count - 1)))
                                    }
                            }
                        }
                    }
                }
                .onAppear {
                    /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                    if (pathMng.getScreenName() == ScreenNames.settingsAggfixedCost.toString) {
                        /* 固定費/変動費リストや集計値を更新 */
                        updateValue()
                    }
                }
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
        /* 課金確認ダイアログ */
        if viewModel.isShowProgress{
            Color.white
                .opacity(0.7)
                .edgesIgnoringSafeArea(.all)
                .overlay(
                    ProgressView("課金確認中...")
                        .foregroundColor(.black)
                )
        }
    }
    /* 固定費/変動費リストや集計値を更新 */
    private func updateValue() {
        /* 固定費、変動費一覧初期化 */
        fixedCostListKoteihi = FixedCost.allWithWho(who: selectTab, costType: 0)
        fixedCostListHendouhi = FixedCost.allWithWho(who: selectTab, costType: 1)
        /* 固定費/変動費合計集計 */
        fixedCostKoteihiSum = FixedCost.getSumFixedCost(who: selectTab, costType: 0)
        fixedCostHendouhiSum = FixedCost.getSumFixedCost(who: selectTab, costType: 1)
        /* 固定費/変動費使用額合計集計 */
        fixedCostKoteihiJippiSum = Nyuusyutukin.getNyuusyutukinFixedCostUse(who: selectTab, month: Common.getAggRangeWithSettingAggRange(date: Date()), costType: 0)
        fixedCostHendouhiJippiSum = Nyuusyutukin.getNyuusyutukinFixedCostUse(who: selectTab, month: Common.getAggRangeWithSettingAggRange(date: Date()), costType: 1)
    }
}

/* 固定費/変動費表示部分(妻夫共通) */
struct fixedCostView: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    var fixedCost: FixedCost /* 固定費オブジェクト */
    var jippi: Int /* 実費 */
    
    var body: some View {
        VStack {
            HStack {
                /* 振替の収支だったら振替ラベル表出 */
                if (fixedCost.hurikae_flg == true) {
                    ZStack {
                        Text("振替")
                            .foregroundColor(.white)
                            .padding(2)
                    }
                    .background(.gray)
                }
                Spacer()
                /* 固定費に設定されているカテゴリサイズのカテゴリ情報表出 */
                if (fixedCost.category_size == "large") {
                    let largeCategory = CategoryLarge.getById(id: fixedCost.category_id)
                    Image(largeCategory.icon_name)
                    Text(largeCategory.category_name)
                    Text("(大)")
                } else if (fixedCost.category_size == "middle") {
                    let middleCategory = CategoryMiddle.getById(id: fixedCost.category_id)
                    Image(middleCategory.icon_name)
                    Text(middleCategory.category_name)
                    Text("(中)")
                } else {
                    let smallCategory = CategorySmall.getById(id: fixedCost.category_id)
                    Image(smallCategory.icon_name)
                    Text(smallCategory.category_name)
                    Text("(小)")
                }
                Spacer()
            }
            HStack(alignment: .center) {
                /* 固定費の実費と目標値を表出 */
                Text("実費:¥\(jippi)").foregroundColor((fixedCost.cost + jippi) >= 0 ? Color.black : Color.red)
                Spacer()
                Text("目標:¥\(fixedCost.cost)")
            }
        }
    }
}
