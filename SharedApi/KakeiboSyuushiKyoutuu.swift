//
//  KakeiboSyuushiKyoutuu.swift
//  huuhunokakeibo
//  家計簿収支共通画面
//  家計簿集計のメインの処理を記載。グラフ、収支の表示全てここに詰まっている。
//
//  Created by 高橋洸 on 2022/01/22.
//

import SwiftUI

/* 家計簿共通画面(収支タブ共通処理) */
struct KakeiboSyuushiKyoutuu: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var syuushiType: Int  /* 支出：0, 収入：1 */
    @Binding var categoryList: Array<CategoryWithSyuushiItem> /* 指定月のカテゴリリスト */
    @Binding var nyuusyutukinAllList: Array<NyuusyutukinListItem> /* 入出金リスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        if (syuushiType == 0) {
            KakeiboSyuushiKyoutuuGraph(who: Binding.constant(who), monthScrollIndex: Binding.constant(monthScrollIndex), categoryList: $categoryList)
        }
        ScrollView([], showsIndicators: false) {
            ScrollView([.vertical]) {
                LazyVStack(spacing: 10) {
                    ForEach(Array(categoryList.enumerated()), id: \.element) { index, category in
                        /* 大カテゴリ */
                        if (index == 0 || category.id != categoryList[index - 1].id) {
                            /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
                            Button(action: {
                                /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                                pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(category: category, who: who, selection: monthScrollIndex, nyuusyutukinList: Common.getListWithCategoryBetuNyuusyutukin(list: nyuusyutukinAllList, year_month_no: monthScrollIndex, who: who, syuushi_type: syuushiType, category: category)))
                            }) {
                                /* 各大カテゴリの収支情報表示 */
                                HStack {
                                    Image(category.icon_name)
                                    Text(category.large_category_name)
                                    Spacer()
                                    Text("¥\(category.large_syuushi_main + category.large_syuushi_sub)").padding(.trailing, 10)
                                }
                            }
                        }
                        /* 中カテゴリ */
                        if (index == 0 || category.middle_category_id != categoryList[index - 1].middle_category_id) {
                            /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
                            Button(action: {
                                /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                                pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(category: category, who: who, selection: monthScrollIndex, nyuusyutukinList: Common.getListWithCategoryBetuNyuusyutukin(list: nyuusyutukinAllList, year_month_no: monthScrollIndex, who: who, syuushi_type: syuushiType, category: category)))
                            }) {
                                /* 各中カテゴリの収支情報表示 */
                                if let category_name = category.middle_category_name {
                                    HStack {
                                        Image(category.icon_name)
                                            .resizable()
                                            .frame(width: 20, height: 20, alignment: .center)
                                            .padding(.leading, 10)
                                        Text(category_name)
                                        Spacer()
                                        Text("¥\(category.middle_syuushi_main + category.middle_syuushi_sub)").padding(.trailing, 10)
                                    }
                                }
                            }
                        }
                        /* 小カテゴリ */
                        /* リストを押下したらカテゴリ別入出金一覧画面に遷移 */
                        Button(action: {
                            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                            pathMng.pushPath(screenId: ScreenNames.categoryBetu, nextView: CategoryBetuListView(category: category, who: who, selection: monthScrollIndex, nyuusyutukinList: Common.getListWithCategoryBetuNyuusyutukin(list: nyuusyutukinAllList, year_month_no: monthScrollIndex, who: who, syuushi_type: syuushiType, category: category)))
                        }) {
                            /* 各小カテゴリの収支情報表示 */
                            if let category_name = category.small_category_name {
                                HStack {
                                    Image(category.icon_name)
                                        .resizable()
                                        .frame(width: 10, height: 10, alignment: .center)
                                        .padding(.leading, 20)
                                    Text(category_name)
                                    Spacer()
                                    Text("¥\(category.small_syuushi_main + category.small_syuushi_sub)")
                                        .padding(.trailing, -8)
                                    Text("(サブ:¥\(category.small_syuushi_sub))")
                                        .font(.caption)
                                        .padding(.trailing, 10)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .onAppear {
                        LogMng.print("KakeiboSyuushiKyoutuu: onAppear!! index=\(monthScrollIndex), who=\(who)")
                        /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                        if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                            
                        }
                    }
                }
                .padding(.horizontal, 10)
            }
        }
    }
}

/* 家計簿共通画面画面(収支タブ共通処理)のグラフ処理 */
struct KakeiboSyuushiKyoutuuGraph: View {
    @Binding var who: Int  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var monthScrollIndex: Int  /* 選択されている月リストのインデックス */
    @Binding var categoryList: Array<CategoryWithSyuushiItem> /* 指定月のカテゴリリスト */
    
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
            /* 支出が高いカテゴリ順のグラフ描画に必要なデータリストを取得(monthScrollIndexが更新される度に再取得する) */
            let graphDataList = Nyuusyutukin.getGraphData(who: who, month: monthList[monthScrollIndex], categoryList: categoryList)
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
