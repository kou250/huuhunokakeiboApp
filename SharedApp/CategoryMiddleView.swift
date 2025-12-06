//
//  CategoryMiddle.swift
//  huuhunokakeibo
//  中カテゴリ一覧画面
//  カテゴリを選択したり、同ジャンルの小カテゴリに遷移したりする
//
//  Created by 高橋洸 on 2022/01/05.
//

import SwiftUI
import RealmSwift

/* カテゴリ中選択画面 */
struct CategoryMiddleView: View {
    let realm = try! Realm()  /* Realmオブジェクト */
    @State var categoryText: String = ""  /* カテゴリ名テキストエディタの文字列保管用変数 */
    var resultCategoryIdsTmp: SelectCategoryInfoTmp  /* カテゴリID一時保存変数 */
    var categoryType: Int  /* メインカテゴリ: 0, サブカテゴリ: 1 */
    @Binding var isEditCategory: Bool  /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @State var categoryList: Results<CategoryMiddle> = CategoryList.categoryMiddleList /* 遷移前選択した大カテゴリのIDに対応した中カテゴリリストを取得 */
    @State var selectViewFlg: Bool = false /* 中カテゴリ選択モードフラグ falseだと通常通り小カテゴリ遷移モード */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo  /* カテゴリ情報保存変数 */
    @EnvironmentObject var secondCategoryIds: SelectSecondCategoryInfo  /* サブカテゴリ情報保存変数 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        if (pathMng.getPreScreenName(2) != ScreenNames.nyuuryoku.toString) {
            /* 固定費設定時のみ小カテゴリ遷移か中カテゴリ選択か選べる */
            Toggle(selectViewFlg ? "中カテゴリ選択モード" : "小カテゴリ遷移モード", isOn: $selectViewFlg)
                .toggleStyle(NewToggleStyle(hurikaeToggle: $selectViewFlg))
                .padding(20)
        }
        List {
            /* 新規カテゴリ追加のセクション */
            Section {
                addCategoryView()
            }
            /* 中カテゴリリストを表示するセクション */
            Section {
                if (selectViewFlg == false) {
                    /* 小カテゴリ遷移モード(デフォルト) */
                    NavigationSmallCategoryView()
                } else {
                    /* 中カテゴリ選択モード */
                    SelectMiddleCategoryView()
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
        .onAppear {
            /* 遷移前選択した大カテゴリのIDに対応した中カテゴリリストを取得 */
            /* (メインカテゴリの場合とサブカテゴリの場合で)             */
            LogMng.print("categoryMiddleListTest: tmp_main_category_id=\(resultCategoryIdsTmp.large_category_id), tmp_second_category_id=\(resultCategoryIdsTmp.second_large_category_id)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.categoryMiddle.toString) {
                if (categoryType == 0) {
                    /* メインカテゴリの場合 */
                    /* カテゴリリスト更新 */
                    categoryList = CategoryMiddle.allWithLargeId(large_id: resultCategoryIdsTmp.large_category_id)
                } else {
                    /* サブカテゴリの場合 */
                    /* カテゴリリスト更新 */
                    categoryList = CategoryMiddle.allWithLargeId(large_id: resultCategoryIdsTmp.second_large_category_id)
                }
            }
        }
    }
    /* 新規カテゴリ追加(収入タブ選択時のみ) */
    func addCategoryView() -> some View {
        HStack {
            TextField("好きなカテゴリ名", text:$categoryText)
                .padding(.trailing, 10)
                .frame(width: 200, height: 30, alignment: .center)
                .background(Color.white)
            VStack {
                Text("追加")
                    .onTapGesture {
                        /* メインカテゴリの場合 */
                        if (categoryType == 0) {
                            let result = CategoryMiddle().addCategory(large_id: resultCategoryIdsTmp.large_category_id, name: categoryText)
                            if result {
                                LogMng.print("失敗")
                            }
                            /* 登録したらテキストフィールドを初期化し、リストを更新 */
                            categoryText = ""
                            categoryList = CategoryMiddle.allWithLargeId(large_id: resultCategoryIdsTmp.large_category_id)
                        /* サブカテゴリの場合 */
                        } else {
                            let result = CategoryMiddle().addCategory(large_id: resultCategoryIdsTmp.second_large_category_id, name: categoryText)
                            if result {
                                LogMng.print("失敗")
                            }
                            /* 登録したらテキストフィールドを初期化し、リストを更新 */
                            categoryText = ""
                            categoryList = CategoryMiddle.allWithLargeId(large_id: resultCategoryIdsTmp.second_large_category_id)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.black, lineWidth: 2)
                    )
            }
        }.listRowBackground(Color(.systemGray4))
    }
    /* 小カテゴリ遷移用リスト時の処理 */
    func NavigationSmallCategoryView() -> some View {
        ForEach(categoryList, id: \.id) { category in
            Button(action: {
                /* 小カテゴリ遷移前に選択した中カテゴリ情報を仮保存 */
                if (categoryType == 0) {
                    /* メインカテゴリの場合、小カテゴリ画面遷移時に中カテゴリIDを仮保存 */
                    resultCategoryIdsTmp.middle_category_id = category.id
                } else {
                    /* サブカテゴリの場合、小カテゴリ画面遷移時に中カテゴリIDを仮保存 */
                    resultCategoryIdsTmp.second_middle_category_id = category.id
                }
                LogMng.print("categorySelect: 中カテゴリ選択 mainカテゴリ: categoryMiddle=\(category), categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
                /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                pathMng.pushPath(screenId: ScreenNames.categorySmall, nextView: CategorySmallView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: categoryType, categoryMiddleIdTmp: category.id, isEditCategory: $isEditCategory))
            }) {
                HStack {
                    Image(category.icon_name)
                    Text("")  /* リストの区切り線が文字列の長さ分しか表示されなくなってしまったので暫定処置 */
                    Spacer()
                    Text(category.category_name)
                        .foregroundColor(Color.black)
                }
            }
        }
    }
    /* 中カテゴリ選択用リスト時の処理 */
    func SelectMiddleCategoryView() -> some View {
        ForEach(categoryList, id: \.id) { category in
            Button(action: {
                /* 選択した中カテゴリ情報を保存して戻る */
                if (categoryType == 0) {
                    /* メインカテゴリ選択時の処理 */
                    categoryInfo.middle_category_id = category.id
                    categoryInfo.category_size = "middle"
                } else {
                    /* サブカテゴリ選択時の処理 */
                    secondCategoryIds.middle_category_id = category.id
                }
                LogMng.print("navTest push back \(pathMng.getScreenName())")
                /* 遷移前画面に一気に戻る */
                pathMng.popPath(count: 2)
            }) {
                HStack {
                    Image(category.icon_name)
                    Text("")  /* リストの区切り線が文字列の長さ分しか表示されなくなってしまったので暫定処置 */
                    Spacer()
                    Text(category.category_name)
                        .foregroundColor(Color.black)
                }
            }
        }
    }
}
