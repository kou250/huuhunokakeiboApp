//
//  LoginView.swift
//  huuhunokakeibo
//
//  Created by kou on 2025/01/05.
//

import SwiftUI

struct LoginView: View {
    @State var email: String = "ta.ka.abc18@gmail.com" /* email */
    @State var password: String = "aaaaaaaa" /* パスワード */
    @State var isSinin: Bool = false /* サインインモードフラグ ※デフォルトはログインモード */
    @State var responsApiSignin: ApiDataToken = ApiDataToken(status: "error", errors: [], token: "")
    @State var responsApiLogin: ApiDataToken = ApiDataToken(status: "error", errors: [], token: "")
    /* エラーメッセージ */
    @State var errorMes: String = ""
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    
    var body: some View {
        Text(errorMes)
            .foregroundColor(.red)
            .font(.caption)
            .padding(.bottom, 5)
        /* Email入力欄 */
        Text("Email").padding(.leading, 20)
        TextField("xxxx@xxx", text: $email)
                    .keyboardType(.emailAddress)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.none)
        if (isSinin == false) {
            /* パスワード入力欄 */
            Text("パスワード").padding(.leading, 20)
            PasswordField("****", text: $password)
        }
        Button(action: {
            LogMng.print("LoginView 実行Click start")
            /* 非同期でAPIからカテゴリALL取得してみるサンプル */
            Task {
                viewModel.isShowProgress = true
                do {
                    if (isSinin == true) {
                        /* サインイン処理 */
                        responsApiSignin = try await User.signin(email: email)
                        LogMng.print("API Request getSigninStatus: \(responsApiSignin)")
                        errorMes = responsApiSignin.status == "ng" ? MesUtils.createErrorMessage(errors: responsApiSignin.errors) : "登録したメールアドレスにメールが届きます、メールのリンクから登録完了させて下さい"
                    }
                    else {
                        /* ログイン処理　※ログイン成功でホーム画面へ */
                        responsApiLogin = try await User.login(email: email, password: password)
                        LogMng.print("API Request getLoginStatus: \(responsApiLogin)")
                        errorMes = responsApiLogin.status == "ng" ? responsApiLogin.errors[0] : ""
                        pathMng.setIsLogin(isLogin: responsApiLogin.status == "ok")
                    }
                } catch {
                    LogMng.print("API Request Error: \(error)")
                }
                viewModel.isShowProgress = false
            }
        }) {
            VStack {
                Text("実行")
                    .foregroundColor(Color.black)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.black, lineWidth: 2)
            )
        }
        .padding(.vertical, 5)
        /* サインイン/ログイン切り替えボタン */
        Text(isSinin ? "ログインする" : "サインインする")
            .onTapGesture {
                isSinin = !isSinin
                print("test sinin ok")
            }
            .padding(.vertical, 10)
            .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
    }
}
