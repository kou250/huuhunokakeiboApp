//
//  HomeTabView.swift
//  huuhunokakeibo
//  HOME画面
//  ユーザー目線では一番最初に見える画面
//  今月の支出や資産、使用額等を表示
//
//  Created by 高橋洸 on 2022/01/04.
//

import SwiftUI
import Charts

/* ホーム画面 */
struct HomeTabView: View {
    @State var zentaiSouAll = 0 /* 全体の資産総額 */
    @State var zentaiThisMonthShiyougaku = 0 /* 全体の今月の使用額 */
    @State var zentaiGendoGaku = 0 /* 全体の使用限度額 */
    @State var wifeSouAll = 0 /* 妻の資産総額 */
    @State var husbandSouAll = 0 /* 夫の資産総額 */
    @State var aggRangeYmd = AggRangeYMD(startOfDay: DateYMD(year: "", month: "", day: ""), endOfDay: DateYMD(year: "", month: "", day: "")) /* 現在の集計範囲を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    //@State var categoryList: Array<CategoryItem> = Array<CategoryItem>()
    //@State var responseLogin: ApiDataToken = ApiDataToken(status: "error", errors: [], token: "")
    //@State var responseCategory: ApiDataToken = ApiDataToken(status: "", token: "")
    
    var body: some View {
        VStack {
            /* ホーム画面タイトル */
            Text("夫婦の家計簿").padding(.vertical, 20).font(.largeTitle)
#if DEBUG
            Text("\(Sample.getText())") /* targetTest用 */
            //Text("ログイン結果：\(responseLogin)")
            //Text("カテゴリ取得結果：\(responseCategory)")
#endif
            Text("集計範囲：\(aggRangeYmd.startOfDay.year)年\(aggRangeYmd.startOfDay.month)月\(aggRangeYmd.startOfDay.day)日〜\(aggRangeYmd.endOfDay.year)年\(aggRangeYmd.endOfDay.month)月\(aggRangeYmd.endOfDay.day)日").padding(.top, 10).font(.caption)
            ScrollView([], showsIndicators: false) {
                ScrollView(.vertical, showsIndicators: false) {
#if DEBUG
                    /* apiテスト用1 カテゴリALLをonApperで非同期でAPIから取得したものが正しく表示されるかやってみたもの */
                    /*
                    ForEach(categoryList.indices, id: \.self) { index in
                        if (index < categoryList.count) {
                            Text("group_user_id:\(categoryList[index].group_user_id)")
                            Text("category_size:\(categoryList[index].category_size)")
                            Text("category_name:\(categoryList[index].category_name)")
                            Divider()
                        }
                    }
                     */
                     
#endif
                    /* 全体の資産情報 */
                    VStack(spacing: 10) {
                        Text("今月の家計簿(全体)").padding(.vertical, 10).font(.title2)
                        HomeSyuushiGraph()
                        /* 全体の資産情報 */
                        HStack(spacing: 20) {
                            Text("全体").foregroundColor(Color.white).frame(width: 35)
                            VStack(alignment: .leading) {
                                Text("資産総額").foregroundColor(Color.white)
                                Text("¥\(zentaiSouAll)").foregroundColor(Color.white)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.gray)
                        /* 妻の資産情報 */
                        Text("今月の変動費(妻)").padding(.vertical, 10).font(.title2)
                        HomeHendouhiGraph(who: 1)
                        HStack(spacing: 20) {
                            Text("妻")
                                .foregroundColor(Color.white)
                                .frame(width: 35)
                            VStack(alignment: .leading) {
                                Text("資産総額")
                                    .foregroundColor(Color.white)
                                Text("¥\(wifeSouAll)")
                                    .foregroundColor(Color.white)
                                    .padding(.bottom, 1)
                                Text("今月の予算(変動費)")
                                    .foregroundColor(Color.white)
                                /* 変動費横棒フラグ(妻) */
                                HomeHendouhiYokoGraph(who: 1)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.gray)
                        /* 夫の資産情報 */
                        Text("今月の変動費(夫)").padding(.vertical, 10).font(.title2)
                        HomeHendouhiGraph(who: 2)
                        HStack(spacing: 20) {
                            Text("夫")
                                .foregroundColor(Color.white)
                                .frame(width: 35)
                            VStack(alignment: .leading) {
                                Text("資産総額")
                                    .foregroundColor(Color.white)
                                Text("¥\(husbandSouAll)")
                                    .foregroundColor(Color.white)
                                    .padding(.bottom, 1)
                                Text("今月の予算(変動費)")
                                    .foregroundColor(Color.white)
                                /* 変動費横棒フラグ(夫) */
                                HomeHendouhiYokoGraph(who: 2, graphDataList:  Nyuusyutukin.getGraphDataHomeHendouYoko(month: Common.getAggRangeWithSettingAggRange(date: Date()), who: 2))
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.gray)
                        VStack {
                            
                        }
                        .frame(height: 30)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .onAppear {
            LogMng.print("HomeTest: main onAppear!!")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.home.toString) {
                /* 月情報リスト更新 */
                monthList = Common.getMonthList()
                /* 現在の集計範囲を更新 */
                aggRangeYmd = Common.getAggRangeYMD(date: Date())
                /* 妻の収支総計 */
                wifeSouAll = 0//Nyuusyutukin.getWifeSouAll()
                /* 夫の収支総計 */
                husbandSouAll = 0//Nyuusyutukin.getHusbandSouAll()
                /* 全体のの収支総計 */
                zentaiSouAll = wifeSouAll + husbandSouAll
#if DEBUG
                /* 非同期でAPIからカテゴリALL取得してみるサンプル */
                /*
                 Task {
                 do {
                 //response = try await CategoryItem.allTestApi2()
                 //responseLogin = try await CategoryItem.allTestApi2()
                 categoryList = try await CategoryItem.allTestApi()
                 } catch {
                 LogMng.print("API Request Error: \(error)")
                 }
                 }
                 */
#endif
            }
        }
    }
    
}

/* HOME画面のグラフ処理 */
struct HomeSyuushiGraph: View {
    @State var graphDataList: Array<Graph> = Array<Graph>() /* 円グラフデータリスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
            /* 支出が高いカテゴリ順のグラフ描画に必要なデータリストを取得(今月分) */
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
        .onAppear {
            LogMng.print("HomeTest: all onAppear!!")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.home.toString) {
                graphDataList = Nyuusyutukin.getGraphDataHome(who: 0)
            }
        }
    }
}

/* HOME画面の変動費円グラフ処理(夫/妻共通) */
struct HomeHendouhiGraph: View {
    var who: Int /* 妻:1, 夫:2 */
    @State var graphDataList: Array<Graph> = Array<Graph>() /* 円グラフデータリスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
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
        .onAppear {
            LogMng.print("HomeTest: hendou onAppear!!")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.home.toString) {
                /* 妻or夫の使用額を取得 */
                graphDataList = Nyuusyutukin.getGraphDataHomeHendo(who: who)
            }
        }
    }
}

/* HOME画面の変動費横グラフ処理 */
struct HomeHendouhiYokoGraph: View {
    var who: Int /* 妻:1, 夫:2 */
    @State var graphDataList: Array<GraphYoko> = GraphConst.graphHomeYokoEmpty /* 棒グラフデータリスト */
    @State var siyougaku = 0 /* 使用額(妻ro夫の支出) */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        VStack(alignment: .center, spacing: 1.0) {
            if (graphDataList.count > 0 && graphDataList[0].name == "") {
                /* 変動費が未設定の場合の処理 */
                /* 横グラフの項目毎の数値 */
                HStack {
                    Text("支出：¥-").font(.caption2).foregroundColor(Color.white)
                    Spacer()
                    Text("残予算：¥-").font(.caption2).foregroundColor(Color.white)
                }
                /* 変動費横棒フラグ(妻) */
                Chart(graphDataList) { dataRow in
                    BarMark (
                        x: .value("Value", dataRow.value),
                        y: .value("Name", dataRow.name)
                    )
                    .foregroundStyle(dataRow.color)
                }
                .frame(height: 20)
                .chartYAxis(.hidden)
                .chartXAxis(.hidden)
            } else if (graphDataList.count > 0) {
                /* 変動費設定済みの場合の処理 */
                /* 横グラフの項目毎の数値 */
                HStack {
                    Text("支出：¥\(siyougaku)").font(.caption2).foregroundColor(Color.white)
                    Spacer()
                    Text("残予算：¥\(graphDataList[1].value)").font(.caption2).foregroundColor(graphDataList[1].value >= 0 ? Color.white : Color.red)
                }
                /* 変動費横棒フラグ(妻) */
                Chart(graphDataList) { dataRow in
                    BarMark (
                        x: .value("Value", dataRow.value),
                        y: .value("Name", dataRow.name)
                    )
                    .foregroundStyle(dataRow.color)
                }
                .frame(height: 20)
                .chartYAxis(.hidden)
                .chartXAxis(.hidden)
            }
        }
        .onAppear {
            LogMng.print("HomeTest: bou onAppear!!")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.home.toString) {
                /* 棒グラフデータ取得 */
                graphDataList = Nyuusyutukin.getGraphDataHomeHendouYoko(month: Common.getAggRangeWithSettingAggRange(date: Date()), who: who)
                /* 妻or夫の使用額を取得 */
                siyougaku = 0//Nyuusyutukin.getNyuusyutukinFixedCostUse(who: who, month: Common.getAggRangeWithSettingAggRange(date: Date()), costType: 1)
            }
        }
    }
}
