//
//  ApiKyoutuu.swift
//  huuhunokakeibo
//  家計簿データ操作API関連
//
//  Created by kou on 2024/11/30.
//

import Foundation

/* トークン保持 */
var token: String = ""
/* プログレスバー表示フラグ */
struct progressStatus {
    static var isShowProgress = false
}
/* APIのURL(共通部分) */
let BASE_URL = "https://dev.taroro.xyz/api"

/* APIステータス ※ここに記載以外のステータスが返ってきたら想定外なのでエラー処理する */
struct ApiResultStatus {
    static let ok = "ok"
    static let ng = "ng"
}

/* 格ITEMの空データ場合のデータを定数で持っておく */
let NO_DATA_CATEGORY_ITEM = CategoryItem(large_category_id: nil, middle_category_id: nil, small_category_id: nil, icon_name: "", category_name: "", category_size: "", syuushi_type: 0)
let NO_DATA_CATEGORY_SYUUSHI_ITEM = CategoryWithSyuushiItem(id: 0, middle_category_id: 0, small_category_id: 0, icon_name: "", large_category_name: "", middle_category_name: nil, small_category_name: nil, syuushi_type: 0, who: 0, year_month: "", year_month_no: 0, large_syuushi_main: 0, large_syuushi_sub: 0, middle_syuushi_main: 0, middle_syuushi_sub: 0, small_syuushi_main: 0, small_syuushi_sub: 0)
let NO_DATA_NYUUSYUTUKIN_LIST_ITEM = NyuusyutukinListItem(id: -1, main_large_category_id: 0, main_middle_category_id: 0, main_small_category_id: 0, sub_large_category_id: 0, sub_middle_category_id: 0, sub_small_category_id: 0, syuushi_type: 0, who: 0, date: Date(), nyuusyutukin: 0, memo: "", week: 0, hurikae_flg: 0, to_who: 0, main_category_icon_name: "", main_category_name: "", sub_category_icon_name: "", sub_category_name: "", year_month: "", year_month_no: 0)
let NO_DATA_NYUUSYUTUKIN_ITEM = NyuusyutukinItem(id: -1, main_large_category_id: nil, main_middle_category_id: 0, main_small_category_id: 0, sub_large_category_id: 0, sub_middle_category_id: 0, sub_small_category_id: 0, syuushi_type: 0, who: 0, date: Date(), nyuusyutukin: 0, memo: "", week: 0, hurikae_flg: 0, to_who: 0)
let NO_DATA_API_DATA_NYUUSYUTUKIN_MONTH_SUM_ITEM = NyuusyutukinMonthSumItem(year_month: "", year_month_no: 0, who: 0, shisyutu: 0, syuunyuu: 0, id: nil)
let NO_DATA_API_DATA_TOKEN = ApiDataToken(status: "", errors: [], token: "")
let NO_DATA_API_DATA_POST = ApiDataPost(status: "", errors: [])

// APIのレスポンスを格納するための構造体（カテゴリ）
struct CategoryItem: Codable, Hashable {
    let large_category_id: Int?
    let middle_category_id: Int?
    let small_category_id: Int?
    let icon_name: String
    let category_name: String
    let category_size: String
    let syuushi_type: Int?
}

// APIのレスポンスを格納するための構造体（カテゴリ別収支）
/*
struct CategoryWithSyuushiItem: Codable, Hashable {
    let id: Int
    let parent_category_id: Int?
    let icon_name: String
    let category_name: String
    let category_size: String
    let syuushi_type: Int?
    let syuushi_main: Int
    let syuushi_sub: Int
}
 */
// APIのレスポンスを格納するための構造体（カテゴリ別収支）
struct CategoryWithSyuushiItem: Codable, Hashable, MonthListable {
    let id: Int
    let middle_category_id: Int?
    let small_category_id: Int?
    let icon_name: String
    let large_category_name: String
    let middle_category_name: String?
    let small_category_name: String?
    let syuushi_type: Int?
    let who: Int?
    let year_month: String /* 年月(YYMM) */
    let year_month_no: Int /* 年月no(古い月順でno付) */
    let large_syuushi_main: Int
    let large_syuushi_sub: Int
    let middle_syuushi_main: Int
    let middle_syuushi_sub: Int
    let small_syuushi_main: Int
    let small_syuushi_sub: Int
}

// APIのレスポンスを格納するための構造体（入出金）
struct NyuusyutukinListItem: Codable, Hashable, MonthListable {
    let id: Int /* ID */
    let main_large_category_id: Int?  /* メイン大カテゴリID */
    let main_middle_category_id: Int?  /* メイン中カテゴリID */
    let main_small_category_id: Int?  /* メイン小カテゴリID */
    let sub_large_category_id: Int?  /* サブ大カテゴリID */
    let sub_middle_category_id: Int?  /* サブ中カテゴリID */
    let sub_small_category_id: Int?  /* サブ小カテゴリID */
    let syuushi_type: Int  /* 収支タイプ(支出: 0, 収支: 1) */
    let who: Int  /* 誰の(妻:0、夫:1、妻共通:2、夫共通:3、共通:4) */
    let date: Date /* 日付 */
    let nyuusyutukin: Int  /* 入出金 */
    let memo:  String  /* メモ(ect:誕生日プレゼントのネックレス) */
    let week: Int  /* 曜日(日:0、月:1、火:2、水:3、木:4、金:5、土:6) */
    let hurikae_flg: Int  /* 振替フラグ */
    let to_who: Int?  /* 誰へ(振替機能用) */
    let main_category_icon_name: String?  /* 入出金に紐付いているカテゴリのアイコン名 */
    let main_category_name: String?  /* 入出金に紐付いているカテゴリ名 */
    let sub_category_icon_name: String?  /* 入出金に紐付いているサブカテゴリのアイコン名 */
    let sub_category_name: String?  /* 入出金に紐付いているサブカテゴリ名 */
    let year_month: String /* 年月(YYMM) */
    let year_month_no: Int /* 年月no(古い月順でno付) */
}

// APIのレスポンスを格納するための構造体（入出金）addやedit等で使用
struct NyuusyutukinItem: Codable, Hashable {
    let id: Int /* ID */
    let main_large_category_id: Int?  /* メイン大カテゴリID */
    let main_middle_category_id: Int?  /* メイン中カテゴリID */
    let main_small_category_id: Int?  /* メイン小カテゴリID */
    let sub_large_category_id: Int?  /* サブ大カテゴリID */
    let sub_middle_category_id: Int?  /* サブ中カテゴリID */
    let sub_small_category_id: Int?  /* サブ小カテゴリID */
    let syuushi_type: Int  /* 収支タイプ(支出: 0, 収支: 1) */
    let who: Int  /* 誰の(妻:0、夫:1、妻共通:2、夫共通:3、共通:4) */
    let date: Date /* 日付 */
    let nyuusyutukin: Int  /* 入出金 */
    let memo:  String  /* メモ(ect:誕生日プレゼントのネックレス) */
    let week: Int  /* 曜日(日:0、月:1、火:2、水:3、木:4、金:5、土:6) */
    let hurikae_flg: Int  /* 振替フラグ */
    let to_who: Int?  /* 誰へ(振替機能用) */
}

// APIのレスポンスを格納するための構造体（月の収支格納)
struct NyuusyutukinMonthSumItem: Codable, Hashable, MonthListable {
    let year_month: String
    let year_month_no: Int
    let who: Int
    let shisyutu: Int
    let syuunyuu: Int
    let id: Int? /* 使わないが取得されてしまうので一旦暫定処置 */
}

// カテゴリ一覧取得用、ステータスとエラーメッセージは持っておく
struct ApiDataCategoryList: Codable, Hashable {
    let status: String
    let errors: [String]
    let data: Array<CategoryItem>
}
// 収支付カテゴリ一覧取得用、ステータスとエラーメッセージは持っておく
struct ApiDataCategoryWithSyuushiList: Codable, Hashable {
    let status: String
    let errors: [String]
    let data: Array<CategoryWithSyuushiItem>
}
// 入出金一覧取得用、ステータスとエラーメッセージは持っておく
struct ApiDataNyuusyutukinList: Codable, Hashable {
    let status: String
    let errors: [String]
    let data: Array<NyuusyutukinListItem>
}
// APIのレスポンスを格納するための構造体（月の収支格納)
struct ApiDataNyuusyutukinMonthSum: Codable, Hashable {
    let status: String
    let errors: [String]
    let data: Array<NyuusyutukinMonthSumItem>
}

// ユーザー登録、ログイン処理用
struct ApiDataUser: Codable {
    let email: String
    let password: String
}
// ログイン処理、トークン取得用
struct ApiDataToken: Codable {
    let status: String
    let errors: [String]
    let token: String
}
// データの追加、編集処理の結果格納用(成否とエラーメッセージ)
struct ApiDataPost: Codable {
    let status: String
    let errors: [String]
}

// エラーを表すカスタムenum
enum ApiError: Error {
    case invalidUrl
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError
    case unknownError
}

// HTTPメソッドを表すenum
enum HttpMethod {
    case get
    case post
    // 他のHTTPメソッドも追加可能
}

/* リクエストのプロトコル */
protocol Requestable {
    associatedtype Model /* ジェネリクス用 */
    var url: String { get } /* url取得用 */
    var httpMethod: String { get } /* get or post */
    var headers: [String: String] { get } /* ヘッダをディクショナリーで保持 */
    var body: Data? { get } /* post通信用 */
    func decode(from data: Data) throws -> Model /* 基本リクエスト毎(url毎)に中身違う */
}

/* リクエストのプロトコル拡張 */
extension Requestable {
    /* リクエスト作成 */
    var urlRequest: URLRequest? {
        LogMng.print("urlRequest start url: \(url)")
        guard let url = URL(string: url) else { return nil }
        LogMng.print("urlRequest create URL OK url: \(url)")
        var request = URLRequest(url: url)
        request.httpMethod = httpMethod
        /* ヘッダー設定 */
        headers.forEach { key, value in
            request.addValue(value, forHTTPHeaderField: key)
        }
        /* postでデータ送る時用 */
        if let body = body {
            request.httpBody = body
        }
        LogMng.print("API Response token: \(token)")
        return request
    }
}

/* 月別リストのプロトコル */
protocol MonthListable {
    var year_month: String { get }  /* 年月 */
    var year_month_no: Int { get } /* 年月no */
}

/* サインイン用リクエスト */
struct SinginAPIRequest: Requestable {
    typealias Model = ApiDataToken
    var body: Data?
    
    var url: String {
      return "\(BASE_URL)/user/send_mail"
    }

    var httpMethod: String {
      return "POST"
    }

    var headers: [String : String] {
        return ["content-type" : "application/json"]
    }
    
    func decode(from data: Data) throws -> ApiDataToken {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataToken.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    mutating func setParams(email: String, password: String) {
        let user = ApiDataUser(email: email, password: password)
        
        do {
            // JSON形式にエンコードしてbodyにセット
            self.body = try JSONEncoder().encode(user)
        } catch {
            print("不正なデータです")
        }
    }
}

/* ログイン用リクエスト */
struct LoginAPIRequest: Requestable {
    typealias Model = ApiDataToken
    var body: Data?
    
    var url: String {
      return "\(BASE_URL)/sessions/create"
    }

    var httpMethod: String {
      return "POST"
    }

    var headers: [String : String] {
        return ["content-type" : "application/json"]
    }
    
    func decode(from data: Data) throws -> ApiDataToken {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataToken.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    mutating func setParams(email: String, password: String) {
        let user = ApiDataUser(email: email, password: password)
        
        do {
            // JSON形式にエンコードしてbodyにセット
            self.body = try JSONEncoder().encode(user)
        } catch {
            print("不正なデータです")
        }
    }
}

/* カテゴリALL取得用リクエスト */
struct CategoryGetByIdAPIRequest: Requestable {
    typealias Model = ApiDataCategoryList
    var body: Data?
    /* apiに送るパラメタ */
    var categorySize = ""
    var categoryId = 0
    
    var url: String {
      return "\(BASE_URL)/category/get_by_id?categorySize=\(categorySize)&categoryId=\(categoryId)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataCategoryList {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataCategoryList.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(categorySize: String, categoryId: Int) {
        self.categorySize = categorySize
        self.categoryId = categoryId
    }
}

/* 支出、収入のどちらかのカテゴリリスト取得用リクエスト */
struct CategoryAllWithTypeAPIRequest: Requestable {
    typealias Model = ApiDataCategoryList
    var body: Data?
    /* apiに送るパラメタ */
    var syuushiType = 0
    var categorySize = ""
    
    var url: String {
      return "\(BASE_URL)/category/all_with_type?syuushiType=\(syuushiType)&categorySize=\(categorySize)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataCategoryList {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataCategoryList.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(syuushiType: Int, categorySize: String) {
        self.syuushiType = syuushiType
        self.categorySize = categorySize
    }
}

/* カテゴリ別収支付カテゴリリスト取得用リクエスト */
struct CategoryAllWithSyuushiAPIRequest: Requestable {
    typealias Model = ApiDataCategoryWithSyuushiList
    var body: Data?
    /* apiに送るパラメタ */
    var syuushiType: Int = 0       /* 支出:0, 収入:1 */
    var categorySize: String = ""  /* large, middle, small */
    var startDate: String = ""     /* 集計開始日 */
    var endDate: String = ""       /* 集計終了日 */
    
    var url: String {
      return "\(BASE_URL)/category/all_with_syuushi?startDate=\(startDate)&endDate=\(endDate)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataCategoryWithSyuushiList {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataCategoryWithSyuushiList.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(aggRange: AggRange) {
        LogMng.print("API CategoryAllWithSyuushiAPIRequest setParams: aggRange=\(aggRange)")
        self.startDate = DateUtils.stringFromDate(date: aggRange.startOfDay, format: "yyyy-MM-dd")
        self.endDate = DateUtils.stringFromDate(date: aggRange.endOfDay, format: "yyyy-MM-dd")
    }
}

/* 大カテゴリor中カテゴリに紐付くカテゴリリスト取得用リクエスト */
struct CategoryAllByIdAPIRequest: Requestable {
    typealias Model = ApiDataCategoryList
    var body: Data?
    /* apiに送るパラメタ */
    var syuushiType = 0
    var categorySizeObList = ""
    var categorySizeObId = ""
    var categoryId = -1
    
    var url: String {
      return "\(BASE_URL)/category/all_by_id?syuushiType=\(syuushiType)&categorySizeObList=\(categorySizeObList)&categorySizeObId=\(categorySizeObId)&categoryId=\(categoryId)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataCategoryList {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataCategoryList.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(syuushiType: Int, categorySizeObList: String, categorySizeObId: String, categoryId: Int) {
        self.syuushiType = syuushiType
        self.categorySizeObList = categorySizeObList
        self.categorySizeObId = categorySizeObId
        self.categoryId = categoryId
    }
}

/* 入出金ALL取得用リクエスト */
struct NyuusyutukinALLAPIRequest: Requestable {
    typealias Model = ApiDataNyuusyutukinList
    var body: Data?
    /* apiに送るパラメタ */
    var startDate: String = ""     /* 集計開始日 */
    var endDate: String = ""       /* 集計終了日 */
    
    var url: String {
      return "\(BASE_URL)/nyuusyutukin/all_with_category?startDate=\(startDate)&endDate=\(endDate)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataNyuusyutukinList {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(.iso8601dayOnly)
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataNyuusyutukinList.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(aggRange: AggRange) {
        LogMng.print("API NyuusyutukinALLAPIRequest setParams: aggRange=\(aggRange)")
        self.startDate = DateUtils.stringFromDate(date: aggRange.startOfDay, format: "yyyy-MM-dd")
        self.endDate = DateUtils.stringFromDate(date: aggRange.endOfDay, format: "yyyy-MM-dd")
    }
}

/* 月の収支取得用リクエスト */
struct GetMonthSumAPIRequest: Requestable {
    typealias Model = ApiDataNyuusyutukinMonthSum
    var body: Data?
    /* apiに送るパラメタ */
    var startOfDay: String = ""
    var endOfDay: String = ""
    
    var url: String {
      return "\(BASE_URL)/nyuusyutukin/get_month_sum?startOfDay=\(startOfDay)&endOfDay=\(endOfDay)"
    }

    var httpMethod: String {
      return "GET"
    }

    var headers: [String : String] {
        return ["Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataNyuusyutukinMonthSum {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(.iso8601dayOnly)
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataNyuusyutukinMonthSum.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    /* apiに送るパラメタセット */
    mutating func setParams(aggRange: AggRange) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .formatted(.iso8601dayOnly)
        self.startOfDay = DateUtils.stringFromDate(date: aggRange.startOfDay, format: "yyyy-MM-dd")
        self.endOfDay = DateUtils.stringFromDate(date: aggRange.endOfDay, format: "yyyy-MM-dd")
    }
}

/* 入出金入力用リクエスト */
struct AddNyuusyutukinAPIRequest: Requestable {
    typealias Model = ApiDataPost
    var body: Data?
    
    var url: String {
      return "\(BASE_URL)/nyuusyutukin/add"
    }

    var httpMethod: String {
      return "POST"
    }

    var headers: [String : String] {
        return ["content-type" : "application/json", "Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataPost {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataPost.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    mutating func setParams(main_large_category_id: Int?, main_middle_category_id: Int?, main_small_category_id: Int?, sub_large_category_id: Int?, sub_middle_category_id: Int?, sub_small_category_id: Int?, syuushiType: Int, who: Int, date: Date, nyuusyutukin: Int, memo: String, week: Int, hurikae_flg: Int, to_who: Int?) {
        
        var nyuusyutukinObj = NO_DATA_NYUUSYUTUKIN_ITEM
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .formatted(.iso8601dayOnly)
            nyuusyutukinObj = NyuusyutukinItem(id: -1, main_large_category_id: main_large_category_id, main_middle_category_id: main_middle_category_id, main_small_category_id: main_small_category_id, sub_large_category_id: sub_large_category_id, sub_middle_category_id: sub_middle_category_id, sub_small_category_id: sub_small_category_id, syuushi_type: syuushiType, who: who, date: date, nyuusyutukin: nyuusyutukin, memo: memo, week: week, hurikae_flg: hurikae_flg, to_who: to_who)
            self.body = try encoder.encode(nyuusyutukinObj)
            LogMng.print("API Request nyuusyutukin add body=: \(String(data: self.body!, encoding: .utf8))")
        } catch {
            LogMng.print("不正なデータです")
        }
    }
}

/* 入出金編集用リクエスト */
struct EditNyuusyutukinAPIRequest: Requestable {
    typealias Model = ApiDataPost
    var body: Data?
    
    var url: String {
      return "\(BASE_URL)/nyuusyutukin/edit"
    }

    var httpMethod: String {
      return "POST"
    }

    var headers: [String : String] {
        return ["content-type" : "application/json", "Authorization" : token]
    }
    
    func decode(from data: Data) throws -> ApiDataPost {
        let decoder = JSONDecoder()
        LogMng.print("API Request OK data=: \(String(describing: String(data: data, encoding: .utf8)))")
        guard let decodedData = try? decoder.decode(ApiDataPost.self, from: data) else {
           fatalError("JOSN読み込みエラー")
        }
        return decodedData
    }
    
    mutating func setParams(id: Int, main_large_category_id: Int?, main_middle_category_id: Int?, main_small_category_id: Int?, sub_large_category_id: Int?, sub_middle_category_id: Int?, sub_small_category_id: Int?, syuushiType: Int, who: Int, date: Date, nyuusyutukin: Int, memo: String, week: Int, hurikae_flg: Int, to_who: Int?) {
        
        var nyuusyutukinObj = NO_DATA_NYUUSYUTUKIN_ITEM
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .formatted(.iso8601dayOnly)
            nyuusyutukinObj = NyuusyutukinItem(id: id, main_large_category_id: main_large_category_id, main_middle_category_id: main_middle_category_id, main_small_category_id: main_small_category_id, sub_large_category_id: sub_large_category_id, sub_middle_category_id: sub_middle_category_id, sub_small_category_id: sub_small_category_id, syuushi_type: syuushiType, who: who, date: date, nyuusyutukin: nyuusyutukin, memo: memo, week: week, hurikae_flg: hurikae_flg, to_who: to_who)
            self.body = try encoder.encode(nyuusyutukinObj)
            LogMng.print("API Request nyuusyutukin add body=: \(String(data: self.body!, encoding: .utf8))")
        } catch {
            LogMng.print("不正なデータです")
        }
    }
}

// APIクライアントのクラス
class ApiClient {
    func fetchData<T: Requestable>(_ requestable: T, completion: @escaping(T.Model?) -> Void, failure: @escaping() -> Void = {}) async {
        LogMng.print("getMonthSum apiClient start model:\(String(describing: completion))")
        guard let request = requestable.urlRequest else { return }
        LogMng.print("getMonthSum urlRequest: \(String(describing: request))")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw ApiError.serverError(statusCode: (response as? HTTPURLResponse)?.statusCode ?? 0)
            }
            print(data)
            let model = try? requestable.decode(from: data)
            completion(model)
        } catch {
            // ここのエラーはクライアントサイドのエラー(ホストに接続できないなど)
            LogMng.print("getMonthSum apiClient クライアントエラー:\(error.localizedDescription)")
            failure()
        }
    }
}
