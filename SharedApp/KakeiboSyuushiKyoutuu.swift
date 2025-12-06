//
//  KakeiboSyuushiKyoutuu.swift
//  huuhunokakeibo
//  家計簿収支共通画面
//  家計簿集計のメインの処理を記載。グラフ、収支の表示全てここに詰まっている。
//
//  Created by 高橋洸 on 2022/01/22.
//

import SwiftUI
import RealmSwift

/* 家計簿共通画面(収支タブ共通処理) */
struct KakeiboSyuushiKyoutuu: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int  /* 支出：0, 収入：1 */
    @State var categoryLargeList: Results<CategoryLarge> = CategoryList.categoryLargeList  /* 大カテゴリリスト */
    @State var categoryMiddleList: Results<CategoryMiddle> = CategoryList.categoryMiddleList  /* 中カテゴリリスト */
    @State var categorySmallList: Results<CategorySmall> = CategoryList.categorySmallList  /* 小カテゴリリスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        if (syuushiType == 0) {
            KakeiboSyuushiKyoutuuGraph(who: Binding.constant(who), monthScrollIndex: Binding.constant(monthScrollIndex))
        }
        ScrollView([], showsIndicators: false) {
            ScrollView([.vertical]) {
                LazyVStack(spacing: 10) {
                    /* 大カテゴリ一覧表示 */
                    ForEach(categoryLargeList, id:\.id) { category in
                        KakeiboSyuushiKyoutuuLargeCategorySum(who: Binding.constant(who), monthScrollIndex: Binding.constant(monthScrollIndex), syuushiType: Binding.constant(syuushiType), category: Binding.constant(category))
                        Divider()
                        /* 大カテゴリに紐づいた中カテゴリ一覧表示 */
                        ForEach(categoryMiddleList, id:\.id) { mCategory in
                            if (category.id == mCategory.large_category_id) {
                                KakeiboSyuushiKyoutuuMiddleCategorySum(who: Binding.constant(who), monthScrollIndex: Binding.constant(monthScrollIndex), syuushiType: Binding.constant(syuushiType), category: Binding.constant(mCategory))
                                Divider().padding(.horizontal, 5)
                                /* 中カテゴリに紐づいた小カテゴリ一覧表示 */
                                ForEach(categorySmallList, id:\.id) { sCategory in
                                    if (mCategory.id == sCategory.middle_category_id) {
                                        KakeiboSyuushiKyoutuuSmallCategorySum(who: Binding.constant(who), monthScrollIndex: Binding.constant(monthScrollIndex), syuushiType: Binding.constant(syuushiType), category: Binding.constant(sCategory))
                                        Divider().padding(.horizontal, 10)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .onAppear {
                    LogMng.print("onAp KakeiboSyuushiKyoutuu syuushiType:\(syuushiType)")
                    /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                    if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                        /* カテゴリリストの更新 */
                        categoryLargeList = CategoryLarge.allWithType(syuushiType: syuushiType)
                        categoryMiddleList = CategoryMiddle.all()
                        categorySmallList = CategorySmall.all()
                    }
                }
            }
        }
    }
}

/* 各大カテゴリの収支情報表示 */
struct KakeiboSyuushiKyoutuuLargeCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int  /* 支出：0, 収入：1 */
    @Binding var category: CategoryLarge  /* 大カテゴリオブジェクト */
    @State private var categorySum: Int = 0 /* 収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(categorySize: "large", categoryId: category.id, who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], selection: monthScrollIndex))
        }) {
            /* 各大カテゴリの収支情報表示 */
            HStack {
                Image(category.icon_name)
                Text(category.category_name)
                Spacer()
                Text("¥\(categorySum)").padding(.trailing, 10)
            }
        }
        .onAppear {
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                categorySum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], categorySize: "large", category_id: category.id)
            }
            LogMng.print("onAp KakeiboSyuushiKyoutuuLargeCategorySum category:\(category.category_name), syuushi=\(categorySum), monthScrollIndex=\(monthScrollIndex), who=\(who), syuushiType=\(syuushiType), monthList=\(monthList[monthScrollIndex])")
        }
    }
}

/* 各中カテゴリの収支情報表示 */
struct KakeiboSyuushiKyoutuuMiddleCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int  /* 支出：0, 収入：1 */
    @Binding var category: CategoryMiddle  /* 中カテゴリオブジェクト */
    @State private var categorySum: Int = 0 /* 収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(categorySize: "middle", categoryId: category.id, who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], selection: monthScrollIndex))
        }) {
            /* 各中カテゴリの収支情報表示 */
            HStack {
                Image(category.icon_name)
                    .resizable()
                    .frame(width: 20, height: 20, alignment: .center)
                    .padding(.leading, 10)
                Text(category.category_name)
                Spacer()
                Text("¥\(categorySum)").padding(.trailing, 10)
            }
        }
        .onAppear {
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                categorySum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], categorySize: "middle", category_id: category.id)
            }
            LogMng.print("onAp KakeiboSyuushiKyoutuuMiddleCategorySum category:\(category.category_name), syuushi=\(categorySum), monthScrollIndex=\(monthScrollIndex), who=\(who), syuushiType=\(syuushiType), monthList=\(monthList[monthScrollIndex])")
        }
    }
}

/* 各小カテゴリの収支情報表示 */
struct KakeiboSyuushiKyoutuuSmallCategorySum: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int  /* 支出：0, 収入：1 */
    @Binding var category: CategorySmall  /* 小カテゴリオブジェクト */
    @State private var categoryMainSum: Int = 0 /* メイン収支を格納する */
    @State private var categorySubSum: Int = 0 /* サブ収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(categorySize: "small", categoryId: category.id, who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], selection: monthScrollIndex))
        }) {
            /* 各小カテゴリの収支情報表示 */
            HStack {
                Image(category.icon_name)
                    .resizable()
                    .frame(width: 10, height: 10, alignment: .center)
                    .padding(.leading, 20)
                Text(category.category_name)
                Spacer()
                Text("¥\(categoryMainSum + categorySubSum)").padding(.trailing, -8)
                Text("(サブ:¥\(categorySubSum))").font(.caption).padding(.trailing, 10)
            }
        }
        .onAppear {
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                /* メインカテゴリの集計 */
                categoryMainSum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], categorySize: "small", category_id: category.id)
                /* サブカテゴリの集計 */
                categorySubSum = Nyuusyutukin.getNyuusyutukinMonthSubCategorySum(who: who, month: monthList[monthScrollIndex >= monthList.count || monthScrollIndex < 0 ? monthList.count - 1 : monthScrollIndex], categorySize: "small", category_id: category.id)
            }
            LogMng.print("onAp KakeiboSyuushiKyoutuuSmallCategorySum category:\(category.category_name), categoryMainSum=\(categoryMainSum), categorySubSum=\(categorySubSum), monthScrollIndex=\(monthScrollIndex), who=\(who), syuushiType=\(syuushiType), monthList=\(monthList[monthScrollIndex])")
        }
    }
}

/* 家計簿共通画面画面(収支タブ共通処理)のグラフ処理 */
struct KakeiboSyuushiKyoutuuGraph: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
            /* 支出が高いカテゴリ順のグラフ描画に必要なデータリストを取得(monthScrollIndexが更新される度に再取得する) */
            let graphDataList = Nyuusyutukin.getGraphData(who: who, month: monthList[monthScrollIndex])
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
