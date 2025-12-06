//
//  CategorySmallVIew.swift
//  huuhunokakeibo
//  小カテゴリ一覧画面
//  カテゴリを選択したり、カテゴリ編集画面に遷移する
//  作りの問題でカテゴリの削除は難しいので編集機能をつけることで妥協
//
//  Created by 高橋洸 on 2022/01/05.
//

import SwiftUI
import RealmSwift

/* カテゴリ小選択/編集メイン画面 */
struct CategorySmallView: View {
    var resultCategoryIdsTmp: SelectCategoryInfoTmp  /* カテゴリID一時保存変数 */
    var categoryType: Int  /* メインカテゴリ: 0, サブカテゴリ: 1 */
    var categoryMiddleIdTmp: Int  /* 中カテゴリID一時保存変数(小カテゴリ画面の特殊な構成上別途引数でもらう必要があった) */
    @Binding var isEditCategory: Bool  /* 小カテゴリ画面が編集モードかどうかのフラグ */
    let realm = try! Realm()  /* Realmオブジェクト */
    @State var categoryText: String = ""  /* カテゴリ名テキストエディタの文字列保管用変数 */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo  /* カテゴリ情報保存変数 */
    @EnvironmentObject var secondCategoryIds: SelectSecondCategoryInfo  /* サブカテゴリ情報保存変数 */
    @State var categoryList: Results<CategorySmall> = CategoryList.categorySmallList /* 遷移前選択した大カテゴリのIDに対応した中カテゴリリストを取得 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        List {
            /* 新規カテゴリ追加セクション */
            Section {
                HStack {
                    TextField("好きなカテゴリ名", text:$categoryText)
                        .padding(.trailing, 10)
                        .frame(width: 200, height: 30, alignment: .center)
                        .background(Color.white)
                    VStack {
                        Text("追加")
                            .onTapGesture {
                                let result = categoryType == 0 ? CategorySmall().addCategory(middle_id: resultCategoryIdsTmp.middle_category_id, name: categoryText) : CategorySmall().addCategory(middle_id: resultCategoryIdsTmp.second_middle_category_id, name: categoryText)
                                /* 小カテゴリ追加が成功した場合の処理 */
                                if (result) {
                                    /* テキストフィールドを初期化し、カテゴリリストを更新 */
                                    categoryText = ""
                                    if (categoryType == 0) {
                                        /* メインカテゴリの場合 */
                                        /* カテゴリリスト更新 */
                                        categoryList = CategorySmall.allWithMiddleId(middle_id: resultCategoryIdsTmp.middle_category_id)
                                    } else {
                                        /* サブカテゴリの場合 */
                                        /* カテゴリリスト更新 */
                                        categoryList = CategorySmall.allWithMiddleId(middle_id: resultCategoryIdsTmp.second_middle_category_id)
                                    }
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
            Text("test選択")
                .onTapGesture {
                    /* 選択ボタン押下でカテゴリIDを一時保存変数から本登録変数に保存 */
                    LogMng.print("categorySelect: test選択 , categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
                }
            /* カテゴリリスト一覧のセクション */
            Section {
                ForEach(categoryList , id: \.id) { category in
                    if (categoryList.count > 0) {
                        HStack {
                            Image(category.icon_name)
                                .padding(.trailing, 10)
                            Text(category.category_name)
                            Spacer()
                            VStack {
                                Text("選択")
                                    .onTapGesture {
                                        /* 選択ボタン押下でカテゴリIDを一時保存変数から本登録変数に保存 */
                                        LogMng.print("categorySelect: 小カテゴリ選択 start: categorySmall=\(category), categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
                                        if (categoryType == 0) {
                                            categoryInfo.large_category_id = resultCategoryIdsTmp.large_category_id
                                            categoryInfo.middle_category_id = resultCategoryIdsTmp.middle_category_id
                                            categoryInfo.small_category_id = category.id
                                            
                                        } else {
                                            secondCategoryIds.large_category_id = resultCategoryIdsTmp.second_large_category_id
                                            secondCategoryIds.middle_category_id = resultCategoryIdsTmp.second_middle_category_id
                                            secondCategoryIds.small_category_id = category.id
                                        }
                                        /* 固定費/変動費のカテゴリ選択で使用(どのカテゴリサイズを選んだか) */
                                        categoryInfo.category_size = "small"
                                        LogMng.print("categorySelect: 小カテゴリ選択 end: categorySmall=\(category), categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
                                        LogMng.print("navTest push back \(pathMng.getScreenName())")
                                        /* 遷移前画面に一気に戻る */
                                        pathMng.popPath(count: 3)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.black, lineWidth: 2)
                                    )
                            }
                            .padding(.trailing, 10)
                            Image("edit_100")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30.0, height: 30.0)
                                .onTapGesture {
                                    /* 編集(鉛筆アイコン)を押下で、小カテゴリIDを仮保存し、カテゴリ編集画面へ遷移 */
                                    if (categoryType == 0) {
                                        resultCategoryIdsTmp.small_category_id = category.id
                                    } else {
                                        resultCategoryIdsTmp.second_small_category_id = category.id
                                    }
                                    isEditCategory = true
                                    /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                                    pathMng.pushPath(screenId: ScreenNames.categorySmallEdit, nextView: CategorySmallEditView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: categoryType))
                                }
                        }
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
        .onAppear {
            /* 遷移前選択した中カテゴリのIDに対応した小カテゴリリストを取得 */
            /* (メインカテゴリの場合とサブカテゴリの場合で)             */
            LogMng.print("categorySmallListTest: start Appear categoryType=\(categoryType), categoryListCount=\(categoryList.count), tmp_main_category_id=\(resultCategoryIdsTmp.middle_category_id), tmp_second_category_id=\(resultCategoryIdsTmp.second_middle_category_id)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.categorySmall.toString) {
                if (categoryType == 0) {
                    /* メインカテゴリの場合 */
                    /* カテゴリリスト更新 */
                    categoryList = CategorySmall.allWithMiddleId(middle_id: resultCategoryIdsTmp.middle_category_id)
                } else {
                    /* サブカテゴリの場合 */
                    /* カテゴリリスト更新 */
                    categoryList = CategorySmall.allWithMiddleId(middle_id: resultCategoryIdsTmp.second_middle_category_id)
                }
                LogMng.print("categorySelect: onAppear categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
                LogMng.print("categorySmallListTest: end Appear categoryListCount=\(categoryList.count)")
            }
        }
    }
}
