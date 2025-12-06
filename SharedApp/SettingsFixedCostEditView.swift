//
//  FixedCostEditView.swift
//  huuhunokakeibo
//  固定費/変動費設定編集画面(夫/妻共通)
//  固定費/変動費を編集する。カテゴリと金額を編集出来る。
//
//  Created by kou on 2022/05/21.
//

import SwiftUI

/* 固定費/変動費設定編集画面(夫/妻共通) */
struct SettingsFixedCostEditView: View {
    var fixedCostId: Int /* 固定費/変動費ID */
    @State var categoryId: Int /* カテゴリID */
    @State var categorySize: String /* カテゴリサイズ(大中小) */
    @State var fixedCostText: String /* 固定費/変動費(テキストフィールドの値そのまま) */
    @State var hurikaeToggle: Bool /* 振替フラグ */
    @State var costType: Int /* コストタイプ(固定費: 0, 変動費: 1) */
    @State var showAlert = false /* エラーメッセージ表示フラグ(編集時) */
    @State var showAlertDelete = false /* エラーメッセージ表示フラグ(削除時) */
    @State var firstShowLCtgFlg: Bool = true  /* 大カテゴリリスト初期表示フラグ */
    @State var firstShowMCtgFlg: Bool = true  /* 中カテゴリリスト初期表示フラグ */
    @State var categoryLargeId: Int = -1  /* 大カテゴリピッカー用のID保管用変数 */
    @State var categoryMiddleId: Int = -1  /* 中カテゴリピッカー用のID保管用変数 */
    @State var categorySmallId: Int = -1  /* 小カテゴリピッカー用のID保管用変数 */
    @State var middleCategoryList = CategoryMiddle.all()  /* 中カテゴリリスト保管用 */
    @State var smallCategoryList = CategorySmall.all()  /* 小カテゴリリスト保管用 */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        /* 大カテゴリリスト取得(onChange等で使わないのでローカル変数でOK) */
        let largeCategoryList = CategoryLarge.allWithType(syuushiType: 0)
        let costTypeText = costType == 0 ? "固定費" : "変動費"
        VStack(alignment: .center, spacing: 10) {
            Text("カテゴリを選択してください。")
            HStack {
                /* 大カテゴリピッカー */
                Picker(selection: $categoryLargeId, label: Text("")) {
                    ForEach(largeCategoryList, id: \.id) { largeCategory in
                        Text(largeCategory.category_name).tag(largeCategory.id)
                    }
                }.onChange(of: categoryLargeId) { index in
                    /* 大カテゴリが変更されたら中カテゴリリストを更新する */
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryLargeId)
                    if (firstShowLCtgFlg == true) {
                        firstShowLCtgFlg = false
                        /* 初回だけは選択されたカテゴリで初期化 */
                        smallCategoryList = CategorySmall.allWithMiddleId(middle_id: categoryMiddleId)
                    } else {
                        /* 大カテゴリが変更されたら小カテゴリリストリセット */
                        smallCategoryList = CategorySmall.getEmptyList()
                        categoryMiddleId = -1
                        categorySmallId = -1
                    }
                }
                .frame(width: 100)
                .accentColor(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                /* 中カテゴリピッカー */
                Picker(selection: $categoryMiddleId, label: Text("")) {
                    Text("未選択").tag(-1)
                    ForEach(middleCategoryList, id: \.id) { middleCategory in
                        Text(middleCategory.category_name).tag(middleCategory.id)
                    }
                }.onChange(of: categoryMiddleId) { index in
                    /* 中カテゴリが変更されたら小カテゴリリストを更新する */
                    smallCategoryList = CategorySmall.allWithMiddleId(middle_id: categoryMiddleId)
                    if (firstShowMCtgFlg == true) {
                        firstShowMCtgFlg = false
                    } else {
                        /* 中カテゴリが変更されたら小カテゴリリストを更新する */
                        smallCategoryList = CategorySmall.allWithMiddleId(middle_id: categoryMiddleId)
                        categorySmallId = -1
                    }
                }
                .frame(width: 100)
                .accentColor(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                /* 小カテゴリピッカー */
                Picker(selection: $categorySmallId, label: Text("")) {
                    Text("未選択").tag(-1)
                    ForEach(smallCategoryList, id: \.id) { smallCategory in
                        Text(smallCategory.category_name).tag(smallCategory.id)
                    }
                }
                .frame(width: 100)
                .accentColor(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
            }.padding(.bottom, 10)
            Text("\(costTypeText)を入力してください。")
            TextField("金額を入力", text:$fixedCostText)
                .frame(width: 130, height: 30, alignment: .center)
                .keyboardType(.numberPad)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                .background(Color.white)
                .multilineTextAlignment(TextAlignment.center)
            VStack {
                Text("編集")
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.black, lineWidth: 2)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture {
                        /* ピッカー選択によってどのサイズが選択されたか判定 */
                        var categorySizeSel = ""
                        var categoryIdSel = -1
                        if (categoryMiddleId < 0) {
                            /* 中カテゴリが選択されていない場合、大カテゴリとして登録 */
                            categorySizeSel = "large"
                            categoryIdSel = categoryLargeId
                        } else if (categorySmallId < 0) {
                            /* 小カテゴリが選択されていない場合、中カテゴリとして登録 */
                            categorySizeSel = "middle"
                            categoryIdSel = categoryMiddleId
                        } else {
                            /* 全カテゴリ選択の場合、小カテゴリとして登録 */
                            categorySizeSel = "small"
                            categoryIdSel = categorySmallId
                        }
                        showAlert = !FixedCost.editFixedCost(id: fixedCostId, costText: fixedCostText, categorySize: categorySizeSel, categoryId: categoryIdSel, costType: costType, hurikaeFlg: hurikaeToggle)
                        if (!showAlert) {
                            /* 1つ前の画面に戻る */
                            pathMng.popPath(count: 1)
                        }
                    }.alert(isPresented: $showAlert) {
                        return Alert(title: Text("\(costTypeText)を編集出来ませんでした"))
                    }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle(pathMng.getScreenName())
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
        .toolbar {
            /* ナビゲーションバー右 固定費/変動費削除ボタン */
            ToolbarItem(placement: .navigationBarTrailing){
                /* 削除ボタン表示 */
                DeleteFixedCostButtonView(fixedCostId: fixedCostId)
            }
        }
        .dialogDisplayable() /* ダイアログ表示view指定 */
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
        .onAppear {
            LogMng.print("testFix: size=\(categorySize), categoryId=\(categoryId), fixedCostId=\(fixedCostId)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.settingsfixedCostEdit.toString) {
                /* ピッカー用リストとIDを初期化 */
                if (categorySize == "middle") {
                    /* 遷移前選択されていた中カテゴリに紐づいた大カテゴリID取得の為中カテゴリOBJ取得 */
                    let categoryMiddle = CategoryMiddle.getById(id: categoryMiddleId)
                    /* 遷移前選択されていた中カテゴリに紐づいた大カテゴリID格納 */
                    categoryLargeId = categoryMiddle.large_category_id
                    /* ピッカー用中カテゴリリスト取得 */
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryMiddle.large_category_id)
                    /* ピッカー用小カテゴリリスト取得 */
                    smallCategoryList = CategorySmall.allWithMiddleId(middle_id: categoryMiddleId)
                    /* ピッカー用に中カテゴリIDを確保 */
                    categoryMiddleId = categoryId
                } else if(categorySize == "small") {
                    /* 遷移前選択されていた小カテゴリに紐づいた中カテゴリID取得の為小カテゴリOBJ取得 */
                    let categorySmall = CategorySmall.getById(id: categoryId)
                    /* 遷移前選択されていた中カテゴリに紐づいた大カテゴリID取得の為中カテゴリOBJ取得 */
                    let categoryMiddle = CategoryMiddle.getById(id: categorySmall.middle_category_id)
                    /* 遷移前選択されていた中カテゴリに紐づいた大カテゴリID格納 */
                    categoryLargeId = categoryMiddle.large_category_id
                    /* ピッカー用に中カテゴリIDを確保 */
                    categoryMiddleId = categorySmall.middle_category_id
                    /* ピッカー用中カテゴリリスト取得 */
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryMiddle.large_category_id)
                    /* ピッカー用小カテゴリリスト取得 */
                    smallCategoryList = CategorySmall.allWithMiddleId(middle_id: categorySmall.middle_category_id)
                    /* ピッカー用に小カテゴリIDを確保 */
                    categorySmallId = categoryId
                } else {
                    /* 大カテゴリID格納 */
                    categoryLargeId = categoryId
                }
            }
        }
    }
}

/* 固定費/変動費削除ボタンVIEW 削除確認ダイアログは子ビューで呼び出す必要があるのでviewを分けた */
struct DeleteFixedCostButtonView: View {
    var fixedCostId: Int /* 編集画面用固定費/変動費ID */
    @Environment(\.showDialog) var showDialog
    @State var showAlertDelete = false  /* アラート表示フラグ(削除失敗時) */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        Button(action: {
            showDialog(.init(title: "固定費/変動費削除確認", message: "本当に削除しても大丈夫ですか？", confirmText: "削除する", cancelText: "Cancel"
                , onConfirm: { () -> Void in
                    /* 固定費/変動費の削除 */
                    showAlertDelete = !FixedCost.deleteFixedCost(id: fixedCostId)
                    if (!showAlertDelete) {
                        /* 1つ前の画面に戻る */
                        pathMng.popPath(count: 1)
                    }
                })
            )
        }) {
            ZStack {
                Image("delete_100")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30.0, height: 30.0)
                Text("削除").font(.caption2)
                    .offset(y: 6.0)
                    .foregroundColor(.white)
            }
        }
        .alert(isPresented: $showAlertDelete) {
            return Alert(title: Text("固定費/変動費を削除出来ませんでした"))
        }
    }
}
