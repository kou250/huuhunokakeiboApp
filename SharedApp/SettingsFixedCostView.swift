//
//  SettingsKyuuryouView.swift
//  huuhunokakeibo
//  固定費/変動費設定画面(妻夫共通)
//
//  Created by kou on 2022/05/21.
//

import SwiftUI
import RealmSwift

/* 固定費/変動費設定画面(妻夫共通) タブ処理や初期化を記載 */
struct SettingsFixedCostView: View {
    @State var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo /* カテゴリ画面で選択されたカテゴリ情報を格納 */
    @State var costType = 0 /* コストタイプ(固定費: 0, 変動費:1) */
    @State var fixedCostList = FixedCost.allWithWho(who: 0, costType: 0) /* 固定費/変動費リスト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
            /* 誰かタブ部分 */
            HStack {
                if who == 1 {
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.black)
                        .padding(.trailing, 10)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.gray)
                } else {
                    Text("妻")
                        .onTapGesture {
                            who = 1 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.gray)
                        .padding(.trailing, 10)
                    Text("夫")
                        .onTapGesture {
                            who = 2 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.black)
                }
            }
            .padding(.top, 10)
            /* コストタイプタブ部分 */
            HStack(spacing: 20) {
                if costType == 0 {
                    Text("固定費")
                        .onTapGesture {
                            costType = 0 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.black)
                    Text("変動費")
                        .onTapGesture {
                            costType = 1 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.gray)
                } else {
                    Text("固定費")
                        .onTapGesture {
                            costType = 0 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.gray)
                    Text("変動費")
                        .onTapGesture {
                            costType = 1 // タップしたら自身をselectedに.
                            /* 固定費/変動費リストや集計値を更新 */
                            updateValue()
                        }
                        .foregroundColor(Color.black)
                }
            }
            /* 固定費/変動費設定詳細画面 */
            SettingsFixedCostShowView(who: who, costType: Binding.constant(costType), fixedCostList: Binding.constant(fixedCostList))
            .navigationBarBackButtonHidden(true)
            .navigationBarTitle(Text("\(pathMng.getScreenName())"), displayMode: .inline)
            .toolbar {
                /* ナビゲーションバー左 */
                ToolbarItem(placement: .navigationBarLeading){
                    Button(action: {
                        /* 1つ前の画面に戻る */
                        pathMng.popPath(count: 1)
                    }) {
                        Text("< \(pathMng.getPreScreenName())")
                            .foregroundColor(Color.white)
                            .font(.headline)
                    }
                }
            }
            .padding(.top, 10.0)
            .padding(.horizontal, 20.0)
            .onAppear() {
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.settingsfixedCost.toString) {
                    /* 固定費/変動費リストや集計値を更新 */
                    updateValue()
                }
            }
    }
    /* 固定費/変動費リストを更新 */
    private func updateValue() {
        /* 固定費、変動費一覧初期化 */
        fixedCostList = FixedCost.allWithWho(who: who, costType: costType)
    }
}

/* 固定費/変動費設定詳細画面(夫/妻共通) メインの処理を記載 */
struct SettingsFixedCostShowView: View {
    var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var costType: Int /* コストタイプ(固定費: 0, 変動費: 1) */
    @Binding var fixedCostList: Results<FixedCost> /* 固定費/変動費リスト */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo /* カテゴリ画面で選択されたカテゴリ情報を格納 */
    @State var isOverlayPresented = false /* 登録成功ダイアログ表示フラグ */
    @State var fixedCostText: String = "" /* 固定費/変動費テキストフィールド用変数 */
    @State var viewTypeText: String = "" /* 登録成功ダイアログ用テキスト保持(貯金額or給料) */
    @State var alertDetailText = "" /* エラーメッセージを格納 */
    @State var hurikaeToggle: Bool = false /* 振替トグルボタンで使用するbool変数 */
    @State var showAlert = false /* エラーメッセージ表示フラグ */
    var resultCategoryIdsTmp: SelectCategoryInfoTmp = SelectCategoryInfoTmp() /* カテゴリ画面で選択されたカテゴリ一時情報を格納 */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        /* コストタイプをテキストで確保 */
        let costTypeText = costType == 0 ? "固定費" : "変動費"
        ZStack {
            List {
                Section {
                    HStack {
                        Text("\(costTypeText):")
                            .padding(.trailing, 10)
                        VStack {
                            /* どちらのタブが選択されているかで振替先の表示文字を変える */
                            Text(who == 1 ? "妻 → 夫" : "夫 → 妻").font(.caption2)
                                .frame(width: 180)
                            /* 振替トグル */
                            Toggle(hurikaeToggle ? "振替する" : "振替しない", isOn: $hurikaeToggle)
                                .toggleStyle(NewToggleStyle(hurikaeToggle: $hurikaeToggle))
                                .padding(.horizontal)
                                .frame(width: 180)
                            /* 固定値/変動費にどのカテゴリサイズ(大中小カテゴリ)が設定されているかで処理を分ける */
                            if (categoryInfo.category_size == "large") {
                                /* 設定されている大カテゴリ情報取得 */
                                let categoryLarge = CategoryLarge.getById(id: categoryInfo.large_category_id)
                                HStack {
                                    /* 設定されているカテゴリ情報表出 */
                                    if (categoryLarge.icon_name != "") {
                                        Image(String(categoryLarge.icon_name))
                                        Text(String(categoryLarge.category_name))
                                        Text("(大)")
                                    } else {
                                        /* 何も設定していない場合はnoimage */
                                        Image("noimage")
                                        Text("カテゴリ")
                                    }
                                }
                                .frame(width: 180)
                                .onTapGesture {
                                    /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                    pathMng.pushPath(screenId: ScreenNames.categoryLarge, nextView: CategoryLargeView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: 0, isEditCategory: Binding.constant(false), syuushiType: Binding.constant(0), selectViewFlg: false))
                                }
                            } else if(categoryInfo.category_size == "middle") {
                                /* 設定されている中カテゴリ情報取得 */
                                let categoryMiddle = CategoryMiddle.getById(id: categoryInfo.middle_category_id)
                                HStack {
                                    /* 設定されているカテゴリ情報表出 */
                                    if (categoryMiddle.icon_name != "") {
                                        Image(String(categoryMiddle.icon_name))
                                        Text(String(categoryMiddle.category_name))
                                        Text("(中)")
                                    } else {
                                        /* 何も設定していない場合はnoimage */
                                        Image("noimage")
                                        Text("カテゴリ")
                                    }
                                }
                                .frame(width: 180)
                                .onTapGesture {
                                    /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                    pathMng.pushPath(screenId: ScreenNames.categoryLarge, nextView: CategoryLargeView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: 0, isEditCategory: Binding.constant(false), syuushiType: Binding.constant(0), selectViewFlg: false))
                                }
                            } else {
                                /* 設定されている小カテゴリ情報取得 */
                                let categorySmall = CategorySmall.getById(id: categoryInfo.small_category_id)
                                HStack {
                                    /* 設定されているカテゴリ情報表出 */
                                    if (categorySmall.icon_name != "") {
                                        Image(String(categorySmall.icon_name))
                                        Text(String(categorySmall.category_name))
                                        Text("(小)")
                                    } else {
                                        /* 何も設定していない場合はnoimage */
                                        Image("noimage")
                                        Text("カテゴリ")
                                    }
                                }
                                .frame(width: 180)
                                .onTapGesture {
                                    /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                    pathMng.pushPath(screenId: ScreenNames.categoryLarge, nextView: CategoryLargeView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: 0, isEditCategory: Binding.constant(false), syuushiType: Binding.constant(0), selectViewFlg: false))
                                }
                            }
                            /* 設定されている固定費/変動費を表出 */
                            TextField("\(costTypeText)", text: $fixedCostText)
                                .keyboardType(.numberPad)
                                .padding(.trailing, 10)
                                .frame(width: 180, height: 30, alignment: .center)
                                .background(Color.white)
                        }
                        Text("追加")
                            .onTapGesture {
                                /* 追加ボタン押下時の処理 */
                                var categoryId = -1 /* カテゴリIDの初期化 */
                                /* カテゴリサイズ毎に処理を場合わけ */
                                if (categoryInfo.category_size == "large") {
                                    /* 大カテゴリ選択時は大カテゴリIDを取得 */
                                    categoryId = categoryInfo.large_category_id
                                } else if (categoryInfo.category_size == "middle") {
                                    /* 中カテゴリ選択時は中カテゴリIDを取得 */
                                    categoryId = categoryInfo.middle_category_id
                                } else {
                                    /* 小カテゴリ選択時は小カテゴリIDを取得 */
                                    categoryId = categoryInfo.small_category_id
                                }
                                /* 固定費/変動費追加 */
                                showAlert = !FixedCost.addFixedCost(costText: fixedCostText, categorySize: categoryInfo.category_size, categoryId: categoryId, who: who, costType: costType, hurikaeFlg: hurikaeToggle)
                                if showAlert == true {
                                    /* 登録失敗した時はエラーメッセージを表示　ここではエラーメッセージを作成している */
                                    LogMng.print("失敗")
                                    alertDetailText = categoryId < 0 ? "「カテゴリ」を選択して下さい" : ""
                                    alertDetailText += fixedCostText == "" ? alertDetailText == "" ? "「\(costTypeText)」を入力して下さい" : "\n「\(costTypeText)」を選択して下さい" : ""
                                } else {
                                    /* 登録成功したら登録成功ダイアログを表示（1秒後に自動で非表示） */
                                    viewTypeText = costTypeText
                                    withAnimation(.easeIn(duration: 0.2)) {
                                        isOverlayPresented = true
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation(.easeOut(duration: 0.1)) {
                                            isOverlayPresented = false
                                        }
                                    }
                                    /* 変数の初期化と固定費/変動費一覧の更新 */
                                    fixedCostText = ""
                                    categoryInfo.small_category_id = -1
                                    fixedCostList = FixedCost.allWithWho(who: who, costType: costType)
                                }
                                /* キーボード非表示 */
                                UIApplication.shared.endEditing()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.black, lineWidth: 2)
                            )
                            .alert(isPresented: $showAlert) {
                                /* エラーメッセージ表示 */
                                return Alert(title: Text("\(costTypeText)を追加出来ませんでした"), message: Text(alertDetailText))
                            }
                    }.listRowBackground(Color(.systemGray4))
                }
                .foregroundColor(Color.black)
                Section {
                    /* 固定費/変動費一覧表出 */
                    ForEach(fixedCostList.indices, id: \.self) { index in
                        Button(action: {
                            /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                            pathMng.pushPath(screenId: ScreenNames.settingsfixedCostEdit, nextView: SettingsFixedCostEditView(fixedCostId: fixedCostList[index].id, categoryId: fixedCostList[index].category_id, categorySize: fixedCostList[index].category_size, fixedCostText: "\(fixedCostList[index].cost)", hurikaeToggle: fixedCostList[index].hurikae_flg, costType: costType))
                        }) {
                            /* view押下で編集画面へ */
                            HStack {
                                VStack(alignment: .leading) {
                                    /* 振替で登録されていれば振替と表出する */
                                    if (fixedCostList[index].hurikae_flg == true) {
                                        HStack {
                                            Text("振替")
                                                .foregroundColor(.white)
                                                .padding(2)
                                        }
                                        .background(.gray)
                                    }
                                    /* カテゴリサイズ毎に処理を分ける */
                                    if (fixedCostList[index].category_size == "large") {
                                        /* 大カテゴリ情報を表出 */
                                        let largeCategory = CategoryLarge.getById(id: fixedCostList[index].category_id)
                                        Image(largeCategory.icon_name)
                                        Text(largeCategory.category_name)
                                            .foregroundColor(Color.black)
                                        /* 大カテゴリと判別しやすい表に表出。製品版はもうちょっと考えたい */
                                        Text("(大)")
                                            .foregroundColor(Color.black)
                                    } else if (fixedCostList[index].category_size == "middle") {
                                        /* 中カテゴリ情報を表出 */
                                        let middleCategory = CategoryMiddle.getById(id: fixedCostList[index].category_id)
                                        Image(middleCategory.icon_name)
                                        Text(middleCategory.category_name)
                                            .foregroundColor(Color.black)
                                        /* 中カテゴリと判別しやすい表に表出。製品版はもうちょっと考えたい */
                                        Text("(中)")
                                            .foregroundColor(Color.black)
                                    } else {
                                        /* 小カテゴリ情報を表出 */
                                        let smallCategory = CategorySmall.getById(id: fixedCostList[index].category_id)
                                        Image(smallCategory.icon_name)
                                        Text(smallCategory.category_name)
                                            .foregroundColor(Color.black)
                                        /* 小カテゴリと判別しやすい表に表出。製品版はもうちょっと考えたい */
                                        Text("(小)")
                                            .foregroundColor(Color.black)
                                    }
                                }
                                Spacer()
                                /* 固定費/変動費表出 */
                                Text("¥\(fixedCostList[index].cost)")
                                    .foregroundColor(Color.black)
                            }
                        }
                    }
                }
            }
            .listRowBackground(Color(.systemGray4))
            .onAppear() {
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.settingsfixedCost.toString) {
                    /* 変数初期化 */
                    fixedCostList = FixedCost.allWithWho(who: who, costType: costType)
                }
            }
        }
        /* 登録成功ダイアログ表出 */
        if isOverlayPresented {
            ToastView(viewText: viewTypeText+"を更新しました!")
        }
    }
}
