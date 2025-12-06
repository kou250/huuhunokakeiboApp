//
//  KyoutuuView.swift
//  huuhunokakeibo
//  View関連の共通部分をこちらにまとめる
//
//  Created by kou on 2024/04/20.
//

import SwiftUI

struct GenView<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content){
        self.content = content()
    }
    var body: some View {
        content
    }
}

/* 入出金の日時ラベル表出用 */
struct nyuusyutukinHeaderDateView: View {
    @Binding var dateCmpts: DateComponents
    
    var body: some View {
        let weekStrList = ["", "(日)", "(月)", "(火)", "(水)", "(木)", "(金)", "(土)"]
        let formatter: NumberFormatter = NumberFormatter()
        VStack() {
            Text("\(formatter.string(from:NSNumber(integerLiteral:dateCmpts.year!))!)-\(dateCmpts.month!)-\(dateCmpts.day!) \(weekStrList[dateCmpts.weekday!])").bold()
            Divider()
        }
    }
}

/* 電卓のボタン用楕円View */
struct RadiusButton: View {
    var title: String
    var width: CGFloat
    var height: CGFloat
    var color: Color?
    var handler: () -> Void
    
    var body: some View {
        Button(title) {
            self.handler()
        }
        .frame(width: width, height: height)
        .background(color ?? Color.init(.systemGray2))
        .cornerRadius(40)
    }
}

/* 独自トグルボタン(振替ON/OFF等で使用) */
struct NewToggleStyle: ToggleStyle {
    @Binding var hurikaeToggle: Bool
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            RoundedRectangle(cornerRadius: 25.0)
                .frame(width: 35, height: 25, alignment: .center)
                .overlay((
                    Circle()
                        .foregroundColor(Color(.systemBackground))
                        .padding(3)
                        .offset(x: configuration.isOn ? 7 : -7, y: 0)
                        .animation(.linear(duration: 0.1), value: hurikaeToggle)
                ))
                .foregroundColor(Color(.gray))
                .onTapGesture(perform: {
                    configuration.isOn.toggle()
                })
        }
    }
}

/* 独自トグルボタン(お気に入りON/OFFで使用) */
struct FavoriteToggleStyle: ToggleStyle {
    var onFavEntry: (() -> Void) /* お気に入り登録ボタンが押された時の処理 */
    var onFavCancel: (() -> Void) /* お気に入り解除ボタンが押された時の処理 */
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .frame(width: 40, height: 40)
                    .foregroundColor(configuration.isOn ? .brown : .gray)
                    .opacity(configuration.isOn ? 1 : 1)
                    .overlay(
                        configuration.isOn ? AnyView(RoundedRectangle(cornerRadius: 8)
                            .stroke(.gray, lineWidth: 1)) :
                            AnyView(RoundedRectangle(cornerRadius: 8)
                                .stroke(.gray, lineWidth: 1))
                    )
                /*TODO: あとで背景の色黒系に変える*/
                Image("favorite_100")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30.0, height: 30.0)
                    .background(configuration.isOn ? Color.brown : Color.gray)
                /*
                Text("お気に")
                    .font(.caption2)
                    .bold()
                    .foregroundColor(configuration.isOn ? Color.white : Color.white)
                Text(configuration.isOn ? "解除" : "登録")
                        .font(.caption2)
                        .bold()
                        .foregroundColor(configuration.isOn ? Color.white : Color.white)
                        .offset(y: 10.0)
                 */
            }.onTapGesture {
                configuration.$isOn.wrappedValue.toggle()
                LogMng.print("fav hontai(\(configuration.isOn)")
                if configuration.isOn == true {
                    /* お気に入り登録処理 */
                    onFavEntry()
                } else {
                    /* お気に入り解除処理 */
                    onFavCancel()
                }
            }
        }
    }
}

/* 独自EditButton(選択or編集モード切り替えボタンで使用) */
struct MyEditButton: View {
    @Environment(\.editMode) var editMode
    
    var body: some View {
        Button(action: {
            withAnimation() {
                if editMode?.wrappedValue.isEditing == true {
                    editMode?.wrappedValue = .inactive
                } else {
                    editMode?.wrappedValue = .active
                }
            }
        }) {
            Image(editMode?.wrappedValue.isEditing == true ? "list_100": "edit_100")
                .resizable()
                .scaledToFit()
                .frame(width: 30.0, height: 30.0)
        }
    }
}

/* 編集/登録成功ダイアログ */
struct ToastView: View {
    var viewText: String
    
    var body: some View {
        Text(viewText)
            .frame(width: 200, height: 50)
            .foregroundColor(.black)
            .background(Color(red: 0.9, green: 0.9, blue: 0.9, opacity: 0.9))
            .cornerRadius(10)
    }
}

/* 確認ダイアログ(etc.本当に削除しますか?等) */
struct ConfirmDialog: View {
    struct Content {
        let title: String /* ダイアログのタイトル */
        let message: String /* ダイアログの本文 */
        var confirmText: String = "OK" /* ダイアログの確定ボタンに表示するテキスト */
        var cancelText: String = "Cancel" /* ダイアログのキャンセルボタンに表示するテキスト */
        var onConfirm: (() -> Void)? /* 確定ボタンが押された時の処理 */
        var onCancel: (() -> Void)? /* キャンセルボタンが押された時の処理 */
    }
    var content: Content
    var onDismiss: (() -> Void) /* 画面を閉じる処理 */
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                
                VStack {
                    Text(content.title).font(.title2)
                    Divider()
                    Text(content.message)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                    HStack {
                        Button(action: {
                            /* キャンセルボタン押下時の処理 */
                            content.onCancel?()
                            onDismiss()
                        }) {
                            Text(content.cancelText)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .foregroundColor(.gray)
                                .bold()
                        }
                        Button(action: {
                            /* 確定ボタン押下時の処理 */
                            content.onConfirm?()
                            onDismiss()
                        }) {
                            Text(content.confirmText)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .foregroundColor(.black)
                                .bold()
                        }
                    }
                    .frame(height: 56)
                }
                .padding([.top, .horizontal])
                .frame(width: proxy.size.width * 0.8, height: proxy.size.height * 0.3)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16.0))
            }
        }
    }
}

/* Environmentを利用する為のお作法的な記載 */
struct ShowDialogAction {
    var action: ((ConfirmDialog.Content) -> Void) /* 戻り値なしのクロージャを宣言 */
    
    /* これを記載することで呼び出しがわでメソッド名なしで呼び出すことが可能 */
    func callAsFunction(_ content: ConfirmDialog.Content) {
        action(content)
    }
}

/* Environmentを利用する為のお作法的な記載 */
struct ShowDialogKey: EnvironmentKey {
    static var defaultValue: ShowDialogAction = .init(action: { _ in })
}

/* ダイアログのViewModifier定義 複数のViewに定義するレイアウトを汎用的に定義できる */
struct DialogModifier: ViewModifier {
    @State private var dialogContent: ConfirmDialog.Content?

    func body(content: Content) -> some View {
        content
            .overlay {
                /* 子ビューでshowDialogが呼び出されてからダイアログを表出する */
                if let dialogContent {
                    ConfirmDialog(content: dialogContent, onDismiss: { self.dialogContent = nil })
                }
            }
            /* 子ビューでshowDialogが呼び出されると代入される。その際dialogContentに値が入る仕組み */
            .environment(\.showDialog, ShowDialogAction(action: { dialogContent = $0 }))
    }
}

/* パスワード入力用 */
struct PasswordField: View {
    let titleKey: LocalizedStringKey
    @Binding var text: String

    @State var isShowSecure = false
    @FocusState var isTextFieldFocused: Bool
    @FocusState var isSecureFieldFocused: Bool
    @State var isFirstEntryAfterToggle = false

    init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        self.titleKey = titleKey
        _text = text
    }

    var body: some View {
        HStack {
            ZStack {
                TextField(titleKey, text: $text)
                    .focused($isTextFieldFocused)
                    .keyboardType(.asciiCapable)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.none)
                    .opacity(isShowSecure ? 1 : 0)

                SecureField(titleKey, text: $text)
                    .focused($isSecureFieldFocused)
                    .opacity(isShowSecure ? 0 : 1)
            }

            Button {
                if isShowSecure {
                    isShowSecure = false
                    isSecureFieldFocused = true
                   if !text.isEmpty {
                       isFirstEntryAfterToggle = true
                   }
                } else {
                    isShowSecure = true
                    isTextFieldFocused = true
                   isFirstEntryAfterToggle = false
                }

            } label: {
                Image(systemName: isShowSecure ? "eye" : "eye.slash")
            }
            .buttonStyle(.plain)
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary, lineWidth: 1)
        )
       .onChange(of: text) { [text] newValue in
           if newValue.count == 1 && isFirstEntryAfterToggle {
               UINotificationFeedbackGenerator().notificationOccurred(.success)
               self.text = text + newValue
           }
           isFirstEntryAfterToggle = false
       }
    }
}

/* 共通プログレスバー */
struct ProgressViewOrg: View {
    var showText: String
    
    var body: some View {
        Color.white
            .opacity(0.7)
            .edgesIgnoringSafeArea(.all)
            .overlay(
                ProgressView(showText)
                    .foregroundColor(.black)
            )
    }
}
