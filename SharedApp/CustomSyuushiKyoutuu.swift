//
//  CustomSyuushiKyoutuu.swift
//  huuhunokakeibo
//  カスタム収支共通画面
//  基本家計簿収支共通画面と同じ構成
//
//  Created by 高橋洸 on 2022/01/23.
//

import SwiftUI
import RealmSwift

/* カスタム共通画面(収支タブ共通処理) */
struct CustomSyuushiKyoutuu: View {
    @Binding var graphHideFlg: Bool /* グラフ表示フラグ */
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var startDate: Date  /* 集計開始日 */
    @Binding var endDate: Date  /* 集計終了日 */
    @Binding var isMonday: Bool  /* 曜日フラグ */
    @Binding var isTuesday: Bool  /* 曜日フラグ */
    @Binding var isWednesday: Bool  /* 曜日フラグ */
    @Binding var isThursday: Bool  /* 曜日フラグ */
    @Binding var isFriday: Bool  /* 曜日フラグ */
    @Binding var isSaturday: Bool  /* 曜日フラグ */
    @Binding var isSunday: Bool  /* 曜日フラグ */
    @Binding var syuushiType: Int  /* 支出: 0, 収入: 1 */
    @Binding var searchText: String  /* メモ検索文字列 */
    @State var categoryLargeList: Results<CategoryLarge> = CategoryList.categoryLargeList  /* 大カテゴリリスト */
    @State var categoryMiddleList: Results<CategoryMiddle> = CategoryList.categoryMiddleList  /* 中カテゴリリスト */
    @State var categorySmallList: Results<CategorySmall> = CategoryList.categorySmallList  /* 小カテゴリリスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    
    var body: some View {
        ScrollView([], showsIndicators: false) {
            if (syuushiType == 0 && graphHideFlg == false) {
                CustomSyuushiKyoutuuGraph(who: Binding.constant(who), startDate: Binding.constant(startDate), endDate: Binding.constant(endDate), isMonday: Binding.constant(isMonday), isTuesday:Binding.constant(isTuesday), isWednesday:Binding.constant(isWednesday), isThursday:Binding.constant(isThursday), isFriday:Binding.constant(isFriday), isSaturday:Binding.constant(isSaturday), isSunday: Binding.constant(isSunday), searchText: Binding.constant(searchText))
            }
            ScrollView([.vertical]) {
                LazyVStack(spacing: 10) {
                    /* 大カテゴリ一覧表示 */
                    ForEach(categoryLargeList, id:\.id) { category in
                        /* 大カテゴリのリストの構成 */
                        CustomKakeiboSyuushiKyoutuuLargeCategorySum(who: $who, startDate: $startDate, endDate: $endDate, isMonday: $isMonday, isTuesday: $isTuesday, isWednesday: $isWednesday, isThursday: $isThursday, isFriday: $isFriday, isSaturday: $isSaturday, isSunday: $isSunday, searchText: $searchText, category: category)
                        Divider()
                        /* 中カテゴリループ */
                        ForEach(categoryMiddleList, id:\.id) { mCategory in
                            /* 大カテゴリに対応した中カテゴリを順に表示する */
                            if (category.id == mCategory.large_category_id) {
                                /* 中カテゴリのリストの構成 */
                                CustomKakeiboSyuushiKyoutuuMiddleCategorySum(who: $who, startDate: $startDate, endDate: $endDate, isMonday: $isMonday, isTuesday: $isTuesday, isWednesday: $isWednesday, isThursday: $isThursday, isFriday: $isFriday, isSaturday: $isSaturday, isSunday: $isSunday, searchText: $searchText, category: mCategory)
                                Divider().padding(.horizontal, 5)
                                /* 小カテゴリループ */
                                ForEach(categorySmallList, id:\.id) { sCategory in
                                    /* 中カテゴリに対応した小カテゴリを順に表示する */
                                    if (mCategory.id == sCategory.middle_category_id) {
                                        /* 小カテゴリのリストの構成 */
                                        CustomKakeiboSyuushiKyoutuuSmallCategorySum(who: $who, startDate: $startDate, endDate: $endDate, isMonday: $isMonday, isTuesday: $isTuesday, isWednesday: $isWednesday, isThursday: $isThursday, isFriday: $isFriday, isSaturday: $isSaturday, isSunday: $isSunday, searchText: $searchText, category: sCategory)
                                        Divider().padding(.horizontal, 10)
                                    }
                                }
                            }
                        }
                    }
                }
                .onAppear {
                    LogMng.print("onAp CustomSyuushiKyoutuu syuushiType:\(syuushiType), who:\(who)")
                    /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                    if (pathMng.getScreenName() == ScreenNames.custom.toString) {
                        /* カテゴリリストの更新 */
                        categoryLargeList = CategoryLarge.allWithType(syuushiType: syuushiType)
                        categoryMiddleList = CategoryMiddle.all()
                        categorySmallList = CategorySmall.all()
                    }
                }
            }
        }
        .padding(.horizontal, 10)
    }
}

/* 各大カテゴリのカスタム収支情報表示 */
struct CustomKakeiboSyuushiKyoutuuLargeCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var startDate: Date  /* 集計開始日 */
    @Binding var endDate: Date  /* 集計終了日 */
    @Binding var isMonday: Bool  /* 曜日フラグ */
    @Binding var isTuesday: Bool  /* 曜日フラグ */
    @Binding var isWednesday: Bool  /* 曜日フラグ */
    @Binding var isThursday: Bool  /* 曜日フラグ */
    @Binding var isFriday: Bool  /* 曜日フラグ */
    @Binding var isSaturday: Bool  /* 曜日フラグ */
    @Binding var isSunday: Bool  /* 曜日フラグ */
    @Binding var searchText: String  /* メモ検索文字列 */
    var category: CategoryLarge  /* 大カテゴリオブジェクト */
    @State private var categorySum: Int = 0 /* 収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetuCustom, nextView: CustomCategoryBetuListView(categorySize: "large", categoryId: category.id, who: who, startDate: startDate, endDate: endDate, isMonday: isMonday, isTuesday: isTuesday, isWednesday: isWednesday, isThursday: isThursday, isFriday: isFriday, isSaturday: isSaturday, isSunday: isSunday, searchText: searchText))
        }) {
            /* 大カテゴリのリストの構成 */
            HStack {
                Image(category.icon_name)
                Text(category.category_name)
                Spacer()
                Text("¥\(categorySum)")
            }
        }
        .onAppear {
            LogMng.print("onAp CustomKakeiboSyuushiKyoutuuLargeCategorySum start category:\(category.category_name), who=\(who), startDate=\(startDate), endDate=\(endDate), sum=\(categorySum)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.custom.toString) {
                /* 収支更新 */
                categorySum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "large", category_id: category.id, weekArray: [isSunday, isMonday, isTuesday, isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
            }
            LogMng.print("onAp CustomKakeiboSyuushiKyoutuuLargeCategorySum end category:\(category.category_name), who=\(who), startDate=\(startDate), endDate=\(endDate), sum=\(categorySum)")
        }
    }
}
/* 各中カテゴリのカスタム収支情報表示 */
struct CustomKakeiboSyuushiKyoutuuMiddleCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var startDate: Date  /* 集計開始日 */
    @Binding var endDate: Date  /* 集計終了日 */
    @Binding var isMonday: Bool  /* 曜日フラグ */
    @Binding var isTuesday: Bool  /* 曜日フラグ */
    @Binding var isWednesday: Bool  /* 曜日フラグ */
    @Binding var isThursday: Bool  /* 曜日フラグ */
    @Binding var isFriday: Bool  /* 曜日フラグ */
    @Binding var isSaturday: Bool  /* 曜日フラグ */
    @Binding var isSunday: Bool  /* 曜日フラグ */
    @Binding var searchText: String  /* メモ検索文字列 */
    var category: CategoryMiddle  /* 中カテゴリオブジェクト */
    @State private var categorySum: Int = 0 /* 収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetuCustom, nextView: CustomCategoryBetuListView(categorySize: "middle", categoryId: category.id, who: who, startDate: startDate, endDate: endDate, isMonday: isMonday, isTuesday: isTuesday, isWednesday: isWednesday, isThursday: isThursday, isFriday: isFriday, isSaturday: isSaturday, isSunday: isSunday, searchText: searchText))
        }) {
            /* 中カテゴリのリストの構成 */
            HStack {
                /* 大カテゴリよりアイコン小さめにする */
                Image(category.icon_name)
                    .resizable()
                    .frame(width: 20, height: 20, alignment: .center)
                    .padding(.leading, 10)
                Text(category.category_name)
                Spacer()
                Text("¥\(Nyuusyutukin.getNyuusyutukinMonthMainCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "middle", category_id: category.id, weekArray: [isSunday, isMonday, isTuesday, isWednesday, isThursday, isFriday, isSaturday], searchText: searchText))")
            }
        }
        .onAppear {
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.custom.toString) {
                /* 収支更新 */
                categorySum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "middle", category_id: category.id, weekArray: [isSunday, isMonday, isTuesday, isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                LogMng.print("onAp CustomKakeiboSyuushiKyoutuuMiddleCategorySum category:\(category.category_name), who=\(who), startDate=\(startDate), endDate=\(endDate), sum=\(categorySum)")
            }
        }
    }
}
/* 各小カテゴリのカスタム収支情報表示 */
struct CustomKakeiboSyuushiKyoutuuSmallCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var startDate: Date  /* 集計開始日 */
    @Binding var endDate: Date  /* 集計終了日 */
    @Binding var isMonday: Bool  /* 曜日フラグ */
    @Binding var isTuesday: Bool  /* 曜日フラグ */
    @Binding var isWednesday: Bool  /* 曜日フラグ */
    @Binding var isThursday: Bool  /* 曜日フラグ */
    @Binding var isFriday: Bool  /* 曜日フラグ */
    @Binding var isSaturday: Bool  /* 曜日フラグ */
    @Binding var isSunday: Bool  /* 曜日フラグ */
    @Binding var searchText: String  /* メモ検索文字列 */
    var category: CategorySmall  /* 小カテゴリオブジェクト */
    @State private var mainCategorySum: Int = 0 /* メインカテゴリ収支を格納する */
    @State private var subCategorySum: Int = 0 /* サブカテゴリ収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetuCustom, nextView: CustomCategoryBetuListView(categorySize: "small", categoryId: category.id, who: who, startDate: startDate, endDate: endDate, isMonday: isMonday, isTuesday: isTuesday, isWednesday: isWednesday, isThursday: isThursday, isFriday: isFriday, isSaturday: isSaturday, isSunday: isSunday, searchText: searchText))
        }) {
            /* 小カテゴリのリストの構成 */
            HStack {
                /* 小カテゴリよりアイコン小さめにする */
                Image(category.icon_name)
                    .resizable()
                    .frame(width: 10, height: 10, alignment: .center)
                    .padding(.leading, 20)
                Text(category.category_name)
                Spacer()
                Text("¥\(mainCategorySum + subCategorySum)").padding(.trailing, -8)
                Text("(サブ:¥\(subCategorySum))").font(.caption).padding(.trailing, 10)
            }
        }
        .onAppear {
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.custom.toString) {
                /* メイン収支更新 */
                mainCategorySum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "small", category_id: category.id, weekArray: [isSunday, isMonday, isTuesday, isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                /* サブ収支更新 */
                subCategorySum = Nyuusyutukin.getNyuusyutukinMonthSubCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "small", category_id: category.id, weekArray: [isSunday, isMonday, isTuesday, isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
            }
            LogMng.print("onAp CustomKakeiboSyuushiKyoutuuSmallCategorySum category:\(category.category_name), who=\(who), startDate=\(startDate), endDate=\(endDate), mainCategorySum=\(mainCategorySum) , mainCategorySum=\(mainCategorySum), subCategorySum=\(subCategorySum)")
        }
    }
}

/* 家計簿共通画面画面(収支タブ共通処理)のグラフ処理 */
struct CustomSyuushiKyoutuuGraph: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var startDate: Date
    @Binding var endDate: Date
    @Binding var isMonday: Bool  /* 曜日フラグ */
    @Binding var isTuesday: Bool  /* 曜日フラグ */
    @Binding var isWednesday: Bool  /* 曜日フラグ */
    @Binding var isThursday: Bool  /* 曜日フラグ */
    @Binding var isFriday: Bool  /* 曜日フラグ */
    @Binding var isSaturday: Bool  /* 曜日フラグ */
    @Binding var isSunday: Bool  /* 曜日フラグ */
    @Binding var searchText: String  /* メモ検索文字列 */
    
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
            /* 支出が高いカテゴリ順のグラフ描画に必要なデータリストを取得(monthScrollIndexが更新される度に再取得する) */
            let graphDataList = Nyuusyutukin.getGraphDataCustom(who: who, startDate: startDate, endDate: endDate, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
            HStack(alignment: .center) {
                if (graphDataList.count == 0) {
                    /* 支出がなかったらデータが無い旨をテキストで表示(データがある時と高さ合わせる) */
                    Text("No Data").font(.headline).frame(height: 100)
                } else {
                    /* 支出があればグラフを表示 */
                    GeometryReader { geometry in
                        ForEach(graphDataList.indices, id: \.self) { index in
                            /* データは最大６件の想定なので大丈夫かと思うが念の為の処理 */
                            if (GraphConst.graphColors.count > index) {
                                /* 全体の支出に対するカテゴリの支出の割合分孤状に描画し、円グラフにする */
                                Path { path in
                                    path.move(to: CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2))
                                    path.addArc(center: .init(x: geometry.size.width / 2, y: geometry.size.height / 2),
                                                radius: GraphConst.radius,
                                                startAngle: Angle(degrees: graphDataList[index].startDegrees),
                                                endAngle: Angle(degrees: graphDataList[index].endDegrees),
                                                clockwise: false)
                                }
                                .fill(GraphConst.graphColors[index]) /* カテゴリ別のグラフ毎に色を変える */
                            }
                        }
                        /* 後から描画したカテゴリのグラフ(弧)にカテゴリ名が重なって見えなくなるので */
                        /* 全てのグラフ描画後にグラフの上にカテゴリ名を表示 */
                        ForEach(graphDataList.indices, id: \.self) { index in
                            if (GraphConst.graphColors.count > index) {
                                /* 順位、 */
                                Text(graphDataList[index].categoryName).position(x:(geometry.size.width / 2) + graphDataList[index].labelOffsetX, y: (geometry.size.height / 2) + graphDataList[index].labelOffsetY).font(.caption)
                            }
                        }
                    }.frame(width: 120, height: 100)
                    /* カテゴリ別支出の一覧も横に作る */
                    VStack(alignment: .leading, spacing: 1.0) {
                        ForEach(graphDataList.indices, id: \.self) { index in
                            if (GraphConst.graphColors.count > index) {
                                /* 順位、カテゴリアイコン、カテゴリ名、支出をカテゴリ毎に一覧で表示 */
                                HStack {
                                    Text("\(index + 1).").font(.caption)
                                    Image(graphDataList[index].iconName)
                                        .resizable()
                                        .frame(width: 10.0, height: 10.0)
                                    Text(graphDataList[index].categoryName).font(.caption)
                                    Text("：¥\(graphDataList[index].syuushi)").font(.caption)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
