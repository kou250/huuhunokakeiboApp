//  画面間共通クラス
//
//  Kyouyuu.swift
//  huuhunokakeibo
//  共通のクラスや列挙型等をこちらにまとめる。View関連の共通部分は別のファイルでまとめる
//
//  Created by 高橋洸 on 2022/01/21.
//

import Foundation
import SwiftUI

/**********************************/
/**     ビルド関連             **/
/**********************************/
/* 課金有無の列挙 */
enum PayMode: Int  {
    case NO_PAY_AD = 1 //課金/広告機能なし
    case NO_PAY = 2 //課金機能なし
    case ACTIVE_PAY = 3 //課金機能あり*課金テスト用
}
let PAY_STATUS = PayMode.NO_PAY_AD /* 課金/広告有無 */

/**********************************/
/**     アプリ関連             **/
/**********************************/
let WHO_STR_ARRAY = ["妻", "夫", "共通(妻)", "共通(夫)"] /* whoに対応した誰か表示用配列 */
let DAY_ARRAY = 1 ..< 28 /* 集計範囲の設定で使用(日付のピッカー用) */
let CATEGORY_SIZE_TO_JAN_JISYO: Dictionary<String, String> = ["large": "大", "middle": "中", "small": "小"] /* カテゴリサイズのディクショナリ */

var monthList = Common.getMonthList()  /* 月情報リスト */

/* DEBUGマネージャー print文が処理を重くする要因らしいのでこれを経由してログを記載することにする */
class LogMng {
    static func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
#if DEBUG
        Swift.print(items, separator, terminator)
#endif
    }
}

/* 現在選択されているタブ情報を格納 */
class TabState: ObservableObject {
    @Published var mainTabTitle: String = ScreenNames.home.toString
    @Published var kakeiboWhoState: Int = 5
    @Published var kakeiboSyuushiState: Int = 0
    @Published var customWhoState: Int = 5
    @Published var customSyuushiState: Int = 0
}

/* 画面名格納 ※メインタブ等ルートの第一階層に当たる画面 */
enum ScreenNames: Int {
    case login, home, list, kakeibo, custom, settings, nyuuryoku, categoryBetu, categoryBetuCustom, settingsAggRange, settingsKyuuryou, settingsAggfixedCost, settingsfixedCost, settingsfixedCostEdit, favorite, categoryLarge, categoryMiddle, categorySmall, categorySmallEdit
    var toString: String {
        ["ログイン", "HOME", "入出金一覧", "家計簿", "カスタム収支", "設定", "入力", "カテゴリ別収支", "カテゴリ別カスタム収支", "集計範囲設定", "貯金/給与設定", "固定費/変動費TOP", "固定費/変動費設定", "固定費/変動費編集", "お気に入り","カテゴリ大","カテゴリ中","カテゴリ小","カテゴリ小編集"][self.rawValue]
    }
}
/* Viewマネージャー 遷移先情報を一時的に格納し、呼出元に適した遷移先のViewを返す */
/* 本当はジェネリクスやviewbuilderを駆使して綺麗にしたかったがナビゲーションパスでの遷移で2重3重で呼び出されたりするので仕方なく画面毎に変数やメソッドを持つことにした。 */
class ViewMng {
    private var settings: SettingsView? /* 設定画面一時格納変数 */
    private var nyuuryoku: NyuuryokuView? /* 入力画面一時格納変数 */
    private var categoryBetu: CategoryBetuListView? /* カテゴリ別収支画面一時格納変数 */
    private var categoryBetuCustom: CustomCategoryBetuListView? /* カテゴリ別カスタム収支画面一時格納変数 */
    private var settingsAggRange: SettingsAggRangeView? /* 集計範囲設定画面一時格納変数 */
    private var settingsKyuuryou: SettingsKyuuryouView? /* 貯金/給与設定画面一時格納変数 */
    private var settingsAggfixedCost: SettingsAggFixedCostView? /* 固定費/変動費TOP画面一時格納変数 */
    private var settingsfixedCost: SettingsFixedCostView? /* 固定費/変動費設定画面一時格納変数 */
    private var settingsfixedCostEdit: SettingsFixedCostEditView? /* 固定費/変動費編集画面一時格納変数 */
    private var favorite: FavoriteView? /* お気に入り画面一時格納変数 */
    private var categoryLarge: CategoryLargeView? /* カテゴリ大画面一時格納変数 */
    private var categoryMiddle: CategoryMiddleView? /* カテゴリ中画面一時格納変数 */
    private var categorySmall: CategorySmallView? /* カテゴリ小画面一時格納変数 */
    private var categorySmallEdit: CategorySmallEditView? /* カテゴリ小編集画面一時格納変数 */
    
    /* 画面IDに対応したViewを変数に格納　null許容 */
    func setView(viewId :ScreenNames, view: some View) {
        switch viewId {
        case .settings:
            self.settings = (view as? SettingsView)!
        case .nyuuryoku:
            self.nyuuryoku = (view as? NyuuryokuView)!
        case .categoryBetu:
            self.categoryBetu = (view as? CategoryBetuListView)!
        case .categoryBetuCustom:
            self.categoryBetuCustom = (view as? CustomCategoryBetuListView)!
        case .settingsAggRange:
            self.settingsAggRange = (view as? SettingsAggRangeView)!
        case .settingsKyuuryou:
            self.settingsKyuuryou = (view as? SettingsKyuuryouView)!
        case .settingsAggfixedCost:
            self.settingsAggfixedCost = (view as? SettingsAggFixedCostView)!
        case .settingsfixedCost:
            self.settingsfixedCost = (view as? SettingsFixedCostView)!
        case .settingsfixedCostEdit:
            self.settingsfixedCostEdit = (view as? SettingsFixedCostEditView)!
        case .favorite:
            self.favorite = (view as? FavoriteView)!
        case .categoryLarge:
            self.categoryLarge = (view as? CategoryLargeView)!
        case .categoryMiddle:
            self.categoryMiddle = (view as? CategoryMiddleView)!
        case .categorySmall:
            self.categorySmall = (view as? CategorySmallView)!
        case .categorySmallEdit:
            self.categorySmallEdit = (view as? CategorySmallEditView)!
        default:
            break;
        }
    }
    /* オーバーロードで画面毎に返すViewを変えるようにしている */
    /* AnyViewやViewBuilderでやりたいところだがどうもナビゲーションパスとは相性が悪いよう */
    func getView() throws -> SettingsView {
        guard let view = self.settings else {
            throw NSError(domain: "SettingsView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> NyuuryokuView {
        guard let view = self.nyuuryoku else {
            throw NSError(domain: "NyuuryokuView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CategoryBetuListView {
        guard let view = self.categoryBetu else {
            throw NSError(domain: "CategoryBetuListView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CustomCategoryBetuListView {
        guard let view = self.categoryBetuCustom else {
            throw NSError(domain: "CustomCategoryBetuListView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> SettingsAggRangeView {
        guard let view = self.settingsAggRange else {
            throw NSError(domain: "SettingsAggRangeView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> SettingsKyuuryouView {
        guard let view = self.settingsKyuuryou else {
            throw NSError(domain: "SettingsKyuuryouView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> SettingsAggFixedCostView {
        guard let view = self.settingsAggfixedCost else {
            throw NSError(domain: "SettingsAggFixedCostView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> SettingsFixedCostView {
        guard let view = self.settingsfixedCost else {
            throw NSError(domain: "SettingsFixedCostView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> SettingsFixedCostEditView {
        guard let view = self.settingsfixedCostEdit else {
            throw NSError(domain: "SettingsFixedCostEditView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> FavoriteView {
        guard let view = self.favorite else {
            throw NSError(domain: "FavoriteView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CategoryLargeView {
        guard let view = self.categoryLarge else {
            throw NSError(domain: "CategoryLargeView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CategoryMiddleView {
        guard let view = self.categoryMiddle else {
            throw NSError(domain: "CategoryMiddleView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CategorySmallView {
        guard let view = self.categorySmall else {
            throw NSError(domain: "CategorySmallView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
    func getView() throws -> CategorySmallEditView {
        guard let view = self.categorySmallEdit else {
            throw NSError(domain: "CategorySmallEditView nil Error", code: -1, userInfo: nil)
        }
        return view
    }
}
/* ナビゲーションパス管理用クラス */
class PathMng: ObservableObject {
    @Published private var isLogin: Bool = false /* ログインフラグ */
    @Published private var path: [ScreenNames] = [] /* ナビゲーションパス */
    @Published private var wrapparView: ViewMng = ViewMng()
    @Published private var screenNames: [String] = [ScreenNames.home.toString] /* 画面名のパスを文字列として取っておく ※ナビゲーションパスからは過去パス見れなそうなのでこれで管理 */
    /* ナビゲーションパス取得 NavigationStackの引数にそのまま設定出来るようBindingしたものを返す */
    func getPath() -> Binding<[ScreenNames] > {
        return Binding.constant(path)
    }
    /* ログイン情報取得 */
    func getIsLogin() -> Bool {
        return isLogin
    }
    /* ログイン情報更新 */
    func setIsLogin(isLogin: Bool) -> Void {
        self.isLogin = isLogin
    }
    /* パスを更新 メインタブ用 */
    func changePath(screenId: ScreenNames, preScreenName: String) -> Void {
        LogMng.print("navTest: changePath 切り替え先画面=\(screenId), 切り替え前画面名=\(preScreenName)")
        if screenNames.isEmpty == false {
            //let last = path.popLast()
            screenNames = [screenId.toString] /* 現在の画面名を追加 タブ切り替えなので総入れ替え */
        }
    }
    /* パスを追加 */
    func pushPath(screenId: ScreenNames, nextView: some View) -> Void {
        LogMng.print("navTest: pushPath 遷移先画面=\(screenId)")
        path.append(screenId) /* 遷移先画面IDをナビゲーションパスに追加 */
        screenNames.append(screenId.toString)  /* 遷移前画面名を過去パス管理配列に追加 */
        self.wrapparView.setView(viewId: screenId, view: nextView)
    }
    /* パスを除去 count分画面戻る */
    func popPath(count: Int) -> Void {
        LogMng.print("navTest popPrePath start: pathCnt=\(String(describing:path.count)), wontPopCnt=\(String(describing:count))")
        if (path.count >= count) {
            path.removeLast(count) /* ナビゲーションパスをcount分除去 */
            screenNames.removeLast(count) /* 画面名スタックをcount分除去 */
        }
    }
    func getPathCount() -> Int {
        path.count
    }
    /* 前画面名取得 デフォルト1つ前だがいくつ前の取得するか指定出来る */
    func getPreScreenName(_ count: Int = 1) -> String {
        guard let preScreenName = screenNames.preLast(count + 1) else {
            return ""
        }
        LogMng.print("navTest getPreScreenName \(preScreenName), count:\(count)")
        return preScreenName
    }
    /* 画面名取得 */
    func getScreenName() -> String {
        guard let screenName = screenNames.last else {
            return ""
        }
        return screenName
    }
    /* メインタブかどうかチェック */
    func isMainTab() -> Bool {
        guard let screenName = screenNames.last else {
            return false
        }
        if (screenName == ScreenNames.home.toString
            || screenName == ScreenNames.list.toString
            || screenName == ScreenNames.kakeibo.toString
            || screenName == ScreenNames.custom.toString) {
            return true
        }
        return false
    }
    /* 遷移先画面のViewを返す ※navigationDestinationに使用 */
    /* 取得元と同じくオーバーロードで画面毎に返すViewを変えるようにしている ※遷移先になりうる画面分作る */
    /* AnyViewやViewBuilderでやりたいところだがどうもナビゲーションパスとは相性が悪いよう */
    func getNextView() -> SettingsView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> NyuuryokuView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: NyuuryokuViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CategoryBetuListView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CategoryBetuListViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CustomCategoryBetuListView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CustomCategoryBetuListViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> SettingsAggRangeView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsAggRangeViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> SettingsKyuuryouView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsKyuuryouViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> SettingsAggFixedCostView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsAggFixedCostViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> SettingsFixedCostView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsFixedCostViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> SettingsFixedCostEditView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: SettingsFixedCostViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> FavoriteView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: FavoriteViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CategoryLargeView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CategoryLargeViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CategoryMiddleView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CategoryMiddleViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CategorySmallView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CategorySmallViewが設定されてません")
            return nil
        }
    }
    func getNextView() -> CategorySmallEditView? {
        LogMng.print("navTest: getNextView from: \(getPreScreenName()) to: \(getScreenName())")
        do {
            return try wrapparView.getView()
        } catch {
            LogMng.print("navTest: CategorySmallEditViewが設定されてません")
            return nil
        }
    }
}

/* 収支タイプ列挙 */
enum SyuushiType: Int  {
    case shisyutu = 0
    case syuunyuu = 1
}

/* カテゴリ画面で選択されたカテゴリ情報を格納 */
class SelectCategoryInfo: ObservableObject {
    @Published var mainCategoryItem: CategoryItem = NO_DATA_CATEGORY_ITEM
    @Published var subCategoryItem: CategoryItem = NO_DATA_CATEGORY_ITEM
}

/* カテゴリ画面で選択されたカテゴリ一時情報を格納 */
class SelectCategoryInfoTmp {
    var large_category_id: Int = -1
    var middle_category_id: Int? = nil
    var small_category_id: Int? = nil
}

/* 小カテゴリ画面で小カテゴリ情報を格納(小カテゴリ画面は特殊でカテゴリ編集画面等から戻ってきた時即時一覧を更新するために使用する) */
class ObservCategory: ObservableObject, Identifiable {
    let code = UUID()
    @Published var id = 0
    @Published var middle_category_id = 0
    @Published var icon_name = ""
    @Published var category_name = ""
}

/* 小カテゴリ画面で小カテゴリ一覧情報を格納(小カテゴリ画面は特殊でカテゴリ編集画面等から戻ってきた時即時一覧を更新するために使用する) */
class ObservCategoryList: ObservableObject {
    @Published var list = Array<ObservCategory>()
}

/* 各カテゴリリスト格納 */
class CategoryList {
    static var categoryLargeList: Array<CategoryItem> = Array<CategoryItem>()
    static var categoryMiddleList: Array<CategoryItem> = Array<CategoryItem>()
    static var categorySmallList: Array<CategoryItem> = Array<CategoryItem>()
}

/* グラフ用の定数等 */
class GraphConst {
    static let radius = 50.0 /* グラフの半径 */
    /* 度からラジアンを計算 */
    static func getRadian(degres: Double) -> Double {
        return (degres - 90) * .pi / 180
    }
    /* 1~5位とその他合計のグラフカラー(順位が高いほど濃いグレー) */
    static let graphColors = [
        Color(red: 0.3, green: 0.3, blue: 0.3)
        ,Color(red: 0.4, green: 0.4, blue: 0.4)
        ,Color(red: 0.5, green: 0.5, blue: 0.5)
        ,Color(red: 0.6, green: 0.6, blue: 0.6)
        ,Color(red: 0.7, green: 0.7, blue: 0.7)
        ,Color(red: 0.8, green: 0.8, blue: 0.8)
    ]
    /* ホーム画面の変動費横グラフ用カラー(支出と変動費残) */
    static let graphHomeYokoColors = [
        Color(red: 0.5, green: 0.5, blue: 0.5) /* 支出 */
        ,Color(red: 1, green: 1, blue: 1) /* 変動費残 */
        ,Color(red: 0.4, green: 0.4, blue: 0.4) /* No Data */
    ]
    /* ホーム画面の変動費横グラフ用データ非表示時のリスト */
    static let graphHomeYokoEmpty = [
        GraphYoko(name: "", value: 1, color: graphHomeYokoColors[2])
        ,GraphYoko(name: "", value: 1, color: graphHomeYokoColors[2])
    ]
}

/* 電卓の定数等 */
class CalcConst {
    static let pading = 10.0 /* 電卓全体のパディング */
    static let spacing = 10.0 /* ボタン間スペース(幅) */
    static let verticalPading = 5.0 /* ボタン間スペース(縦) */
    static let opeSpacing = 20.0 /* 数字ボタンとオペレータボタン間のスペース */
    /* 画面幅から基本のボタンサイズ(幅)を計算 */
    static func getButtonWidth(width: CGFloat) -> CGFloat {
        return width / 4 - spacing * 2 - opeSpacing
    }
    /* 画面縦幅から基本のボタンサイズ(縦)を計算 */
    static func getButtonHeight(heigth: CGFloat) -> CGFloat {
        return heigth / 5 - verticalPading * 4
    }
}

/* 電卓用共通クラス定義 */
class Calc: ObservableObject {
    @Published var fixNum: Int = 0 /* オペレータボタンで演算済みの数値 */
    @Published var middleNum: Int = 0 /* オペレータボタン押下前の入力中の数値 */
    @Published var operatorType: OperatorType = .no /* 現在のオペレータタイプ格納変数初期化 */
    @Published var opePref: OperatorType = .no /* １つ手前のオペレータタイプ格納変数初期化 */
    @Published var numOpePref: OperatorType = .no /* １つ手前のオペレータタイプ格納変数初期化(ナンバープレート用 ※用途が違うので別途作成) */
    /* 初期化 */
    public func initCalc() {
        fixNum = 0
        middleNum = 0
        operatorType = .no
        opePref = .no
        numOpePref = .equal
    }
}

/* オペレーターボタンのタイプ */
enum OperatorType : String {
    case plus = "+"
    case minus = "-"
    case multiple = "×"
    case devide = "÷"
    case equal = "="
    case no = ""
}

class DateUtils {
    class func dateFromString(string: String, format: String) -> Date {
        let formatter: DateFormatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = format
        return formatter.date(from: string)!
    }

    class func stringFromDate(date: Date, format: String) -> String {
        let formatter: DateFormatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}

class MesUtils {
    static func createErrorMessage(errors: [String]) -> String {
        return errors[0 ..< errors.count].joined(separator: "\n")
    }
}
