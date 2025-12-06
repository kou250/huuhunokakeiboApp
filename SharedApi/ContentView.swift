//
//  ContentView.swift
//  huuhunokakeibo
//  ベース画面
//  全画面の共通の処理やアプリ起動時に最初に実施したい処理を記載。
//
//  Created by 高橋洸 on 2022/01/25.
//

import SwiftUI
import GoogleMobileAds
import Purchases

/* メイン画面 */
struct ContentView: View {
    @State private var navigationTitle: String = ScreenNames.home.toString /* タイトルをホーム画面に初期化 */
    @State private var selectedTab: ScreenNames = .home  /* メインタブ列挙をホーム画面に初期化 */
    @State private var graphHideFlg: Bool = false /* グラフ表示フラグ */
    @State private var kakeiboViewId: UUID = UUID() /* 家計簿view強制リフレッシュ用viewID */
    @State var monthSumAllList: Array<NyuusyutukinMonthSumItem> = Array<NyuusyutukinMonthSumItem>()  /* 月毎の収支格納 */
    @State var categoryAllList: Array<CategoryWithSyuushiItem> = Array<CategoryWithSyuushiItem>()  /* 全期間のカテゴリリスト */
    @State var nyuusyutukinAllList: Array<NyuusyutukinListItem> = Array<NyuusyutukinListItem>() /* 全期間入出金リスト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    
    /* 初期化 */
    init() {
#if DEBUG
        /* 広告APIスタート */
        if PAY_STATUS != PayMode.NO_PAY_AD {
            /* 広告/課金無効モードでない時のみ実施 */
            //MobileAds.shared.start(completionHandler: nil)
        }
        /* 課金APIスタート */
        if PAY_STATUS == PayMode.ACTIVE_PAY {
            /* DEVビルドでは課金APIの設定は課金モードが有効の時だけ */
            Purchases.configure(withAPIKey: "appl_ZerREOWpPepvOlZakDNKzPdEzsI")
        }
#else
        /* 広告APIスタート */
        //MobileAds.sharedInstance().start(completionHandler: nil)
        /* 課金APIスタート */
        Purchases.configure(withAPIKey: "appl_ZerREOWpPepvOlZakDNKzPdEzsI")
#endif
        /* 初期化(主にDB) */
        setUp()
        /* ナビゲーションバー初期化 */
        setupNavigationBar()
    }
    
    /* ナビゲーションバーの初期化 */
    func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .lightGray
        appearance.titleTextAttributes = [.font : UIFont(name: "Georgia-Bold", size: 20)!, .foregroundColor: UIColor.white]
        UIBarButtonItem.appearance().tintColor = .white
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().backgroundColor = UIColor.lightGray
        UITabBar.appearance().unselectedItemTintColor = UIColor.white
    }
    
    var body: some View {
        NavigationStack(path: pathMng.getPath()) {
            ZStack {
                if (pathMng.getIsLogin() == false) {
                    VStack {
                        LoginView()
                    }
                } else {
                    VStack {
                        if PAY_STATUS != PayMode.NO_PAY_AD {
                            /* 広告/課金無効モードでない時のみ実施 */
                            if viewModel.userPurchases == false {
                                /* 未課金の場合は広告を表示する */
                                AdMobView(kGADAdSizeBanner: adSizeFor(cgSize: CGSize(width: 320, height: 50)))
                                    .frame(width: 150, height: 60).padding()
                                Spacer()
                            }
                        }
                        TabView(selection: $selectedTab) {
                            /* ホーム画面 */
                            HomeTabView().tabItem {
                                Image("home2")
                                Text("HOME")
                            }.tag(ScreenNames.home)
                            /* 入力金画面 */
                            NyuusyutukinTabView(nyuusyutukinAllList: $nyuusyutukinAllList).tabItem {
                                Image("nyuusyutukin")
                                Text("入出金")
                            }
                            .tag(ScreenNames.list)
                            /* 家計簿画面 */
                            KakeiboTabView(kakeiboViewId: $kakeiboViewId, monthSumAllList: $monthSumAllList, categoryAllList: $categoryAllList, nyuusyutukinAllList: $nyuusyutukinAllList).tabItem {
                                Image("syuukei")
                                Text("家計簿")
                            }.tag(ScreenNames.kakeibo)
                            /* カスタム集計画面 */
                            CustomTabView(graphHideFlg: Binding.constant(graphHideFlg)).tabItem {
                                Image("customTab")
                                Text("カスタム")
                            }.tag(ScreenNames.custom)
                        }
                        .navigationBarBackButtonHidden(true)
                        .navigationBarTitle(Text("\(pathMng.getScreenName())"), displayMode: .inline)
                        .onChange(of: selectedTab) { tab in
                            /* タブが切り替わったらタイトル更新 */
                            pathMng.changePath(screenId: selectedTab, preScreenName: "")
                        }
                        .toolbar {
                            /* ナビゲーションバー左 */
                            ToolbarItem(placement: .navigationBarLeading){
                                if (pathMng.isMainTab() == false) {
                                    /* メインタブ以外は戻りボタン表示 */
                                    Button(action: {
                                        LogMng.print("navTest push back \(pathMng.getScreenName())")
                                        /* 1つ前の画面に戻る */
                                        //pathMng.popPath(count: 1)
                                    }) {
                                        Text("< \(pathMng.getPreScreenName())")
                                            .foregroundColor(Color.white)
                                            .font(.headline)
                                    }
                                }
                            }
                            /// ナビゲーションバー右
                            ToolbarItem(placement: .navigationBarTrailing) {
                                HStack {
                                    /* 設定ボタン表示 */
                                    ZStack {
                                        if (selectedTab == .custom) {
                                            Button(action: {
                                                graphHideFlg = !graphHideFlg
                                            }){
                                                Image(graphHideFlg == true ? "graph_toggle_img_show" : "graph_toggle_img_hide")
                                            }
                                        } else {
                                            Button(action: {
                                                LogMng.print("navTest: settings push")
                                                /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                                                pathMng.pushPath(screenId: ScreenNames.settings, nextView: SettingsView())
                                            }){
                                                Image("setting")
                                            }
                                            .padding(.leading, 20)
                                            
                                        }
                                        /* プログレスバー表示中は設定アイコンをぼやけさせる */
                                        if viewModel.isShowProgress {
                                            Color.white
                                                .opacity(0.7)
                                                .edgesIgnoringSafeArea(.all)
                                                .padding(.leading, 20)
                                        }
                                    }
                                }
                            }
                        }
                        .accentColor(.black)
                    }
                }
                /* 入力ボタン表示 */
                FloatingButton(selectedTab: selectedTab)
                    .padding(.bottom, 50)
                    .onAppear {
                        print("遷移元 onAppear")
                        if (viewModel.isDataRefresh == true) {
                            kakeiboViewId = UUID()
                        }
#if DEBUG
                        if PAY_STATUS == PayMode.ACTIVE_PAY {
                            /* 課金モードONの時はプログレスバーと課金処理を行う */
                            /* プログレスバー表示 */
                            viewModel.isShowProgress = true
                            /* 課金確認処理 */
                            viewModel.makeRestore()
                        }
#endif
                    }
                    .onDisappear {
                        print("遷移元 onDisappear")
                    }
                /* 遷移の処理をまとめて記述 */
                    .navigationDestination(for: ScreenNames.self, destination: { path in
                        switch path {
                        case .settings:
                            /* 設定画面表示 */
                            pathMng.getNextView() as SettingsView?
                        case .nyuuryoku:
                            /* 入力画面表示 */
                            pathMng.getNextView() as NyuuryokuView?
                        case .categoryBetu:
                            /* カテゴリ別収支画面表示 */
                            pathMng.getNextView() as CategoryBetuListView?
                        case .categoryBetuCustom:
                            /* カテゴリ別カスタム収支画面表示 */
                            pathMng.getNextView() as CustomCategoryBetuListView?
                        case .settingsAggRange:
                            /* 集計範囲設定画面表示 */
                            pathMng.getNextView() as SettingsAggRangeView?
                        case .settingsKyuuryou:
                            /* 貯金/給与設定画面表示 */
                            pathMng.getNextView() as SettingsKyuuryouView?
                        case .settingsAggfixedCost:
                            /* 固定費/変動費TOP画面表示 */
                            pathMng.getNextView() as SettingsAggFixedCostView?
                        case .settingsfixedCost:
                            /* 固定費/変動費設定画面表示 */
                            pathMng.getNextView() as SettingsFixedCostView?
                        case .settingsfixedCostEdit:
                            /* 固定費/変動費設定画面表示 */
                            pathMng.getNextView() as SettingsFixedCostEditView?
                        case .favorite:
                            /* お気に入り画面表示 */
                            pathMng.getNextView() as FavoriteView?
                        case .categoryLarge:
                            /* カテゴリ大画面表示 */
                            pathMng.getNextView() as CategoryLargeView?
                        case .categoryMiddle:
                            /* カテゴリ中画面表示 */
                            pathMng.getNextView() as CategoryMiddleView?
                        case .categorySmall:
                            /* カテゴリ小画面表示 */
                            pathMng.getNextView() as CategorySmallView?
                        case .categorySmallEdit:
                            /* カテゴリ小編集画面表示 */
                            pathMng.getNextView() as CategorySmallEditView?
                        default:
                            EmptyView()
                        }
                    })
                /* 課金確認中はプログレスバー表示 */
                if viewModel.isShowProgress {
                    ProgressViewOrg(showText: "通信中...")
                }
            }
        }
    }
    
    func setUp() {
        /* アプリインストールしてから初めての起動かどうかを取得 */
        let visit = UserDefaults.standard.bool(forKey: "isfarst")
        //TEST
        //UserDefaults.standard.set(false, forKey: "isfarst")
        //let visit4 = UserDefaults.standard.bool(forKey: "isfarst4")
        /*if visit4 == false {
         let res = Nyuusyutukin.editAllNyuusyutukin()
         UserDefaults.standard.set(true, forKey: "isfarst4")
         }*/
        if visit == true {
            /* 初めてじゃなかったら何もしない */
#if DEBUG
            /* testデータ投入 */
            //Nyuusyutukin.addTestData()
            /* お気に入り全削除test用 */
            //Favorite.deleteAll()
#endif
        } else {
            /* 初めてだったらDB初期化して、初めてじゃないフラグを立てる */
            LogMng.print("First Access")
            initTable()
            UserDefaults.standard.set(true, forKey: "isfarst")
        }
        /* マイグレーション(カラム追加等した時用) */
        //MigrationOrg.migration()
    }
    
    /* 初期カテゴリ等を追加 */
    func initTable() {
    }
}

/* 入力画面遷移ボタン */
struct FloatingButton: View {
    var selectedTab: ScreenNames
    @ObservedObject var viewModel = ViewModel()  /* 課金関連クラスオブジェクト */
    @ObservedObject var calc: Calc = Calc()  /* 計算機用変数 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                /* 入力ボタンを押下したら入力画面に遷移(編集フラグはOFF) */
                VStack {
                    Image(systemName: "pencil")
                        .foregroundColor(.white)
                        .font(.system(size: 24))
                }
                .frame(width: 60, height: 60)
                .background(Color.black)
                .cornerRadius(30.0)
                .shadow(color: .gray, radius: 3, x: 3, y: 3)
                .padding(EdgeInsets(top: 0, leading: 0, bottom: 16.0, trailing: 16.0))
                .onTapGesture {
                    LogMng.print("navTest: pencil click")
                    /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                    pathMng.pushPath(screenId: ScreenNames.nyuuryoku, nextView: NyuuryokuView(isEdit: false, nyuusyutukinItem: NO_DATA_NYUUSYUTUKIN_LIST_ITEM, selectTab: selectedTab))
                }
                
            }
        }
    }
}

/* 広告関連の定義 */
struct AdMobView: UIViewRepresentable {
    let kGADAdSizeBanner: AdSize
    func makeUIView(context: UIViewRepresentableContext<AdMobView>) -> BannerView{
        let banner = BannerView(adSize: kGADAdSizeBanner)
        
        banner.adUnitID = "ca-app-pub-3940256099942544/2934735716"
        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes.first as? UIWindowScene
        let window = windowScene?.windows.first
        banner.rootViewController = window!.rootViewController
        banner.load(Request())
        return banner
    }
    
    func updateUIView(_ uiView: BannerView, context:  UIViewRepresentableContext<AdMobView>) {
    }
}
