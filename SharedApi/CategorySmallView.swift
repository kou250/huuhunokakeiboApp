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

/* カテゴリ小選択/編集メイン画面 */
struct CategorySmallView: View {
    var resultCategoryIdsTmp: SelectCategoryInfoTmp  /* カテゴリID一時保存変数 */
    var categoryType: Int  /* メインカテゴリ: 0, サブカテゴリ: 1 */
    var categoryMiddleIdTmp: Int?  /* 中カテゴリID一時保存変数(小カテゴリ画面の特殊な構成上別途引数でもらう必要があった) */
    @Binding var isEditCategory: Bool  /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @State var categoryText: String = ""  /* カテゴリ名テキストエディタの文字列保管用変数 */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo  /* カテゴリ情報保存変数 */
    @State var categoryList: Array<CategoryItem> = Array<CategoryItem>() /* 遷移前選択した大カテゴリのIDに対応した中カテゴリリストを取得 */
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
                                let result = false//CategorySmall().addCategory(middle_id: resultCategoryIdsTmp.middle_category_id!, name: categoryText)
                                /* 小カテゴリ追加が成功した場合の処理 */
                                if (result) {
                                    /* テキストフィールドを初期化し、カテゴリリストを更新 */
                                    categoryText = ""
                                    if let tmp_middle_category_id = resultCategoryIdsTmp.middle_category_id {
                                        Task {
                                            do {
                                                /* カテゴリリスト更新 */
                                                categoryList = try await Category.allById(syuushiType: 0, categorySizeObList: "small",categorySizeObId: "middle", categoryId: tmp_middle_category_id)
                                            }
                                        }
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
            /* カテゴリリスト一覧のセクション */
            Section {
                ForEach(categoryList , id: \.small_category_id) { category in
                    if (categoryList.count > 0) {
                        HStack {
                            Image(category.icon_name)
                                .padding(.trailing, 10)
                            Text(category.category_name)
                            Spacer()
                            VStack {
                                Text("選択")
                                    .onTapGesture {
                                        /* 選択ボタン押下でカテゴリIDを保存 */
                                        if categoryType == 0 {
                                            categoryInfo.mainCategoryItem = category
                                        } else {
                                            categoryInfo.subCategoryItem = category
                                        }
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
                                    resultCategoryIdsTmp.small_category_id = category.small_category_id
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
            LogMng.print("categorySmallListTest: tmp_main_category_id=\(String(describing: resultCategoryIdsTmp.middle_category_id))")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.categorySmall.toString) {
                if let tmp_middle_category_id = resultCategoryIdsTmp.middle_category_id {
                    Task {
                        do {
                            /* カテゴリリスト更新 */
                            categoryList = try await Category.allById(syuushiType: 0, categorySizeObList: "small",categorySizeObId: "middle", categoryId: tmp_middle_category_id)
                        }
                    }
                }
            }
        }
    }
}
