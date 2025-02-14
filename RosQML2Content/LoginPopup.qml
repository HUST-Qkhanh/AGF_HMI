import QtQuick
import QtQuick.Controls
import RosQML2 1.0
import QtQuick.Layouts
import QtQuick.Studio.DesignEffects

Popup {
    id: loginPopup
    width: 600
    height: 400
    // anchors.centerIn: parent
    x: (parent.width - width) / 2 // Căn giữa theo chiều ngang
    y: parent.height * 0.1
    modal: true
    closePolicy: Popup.CloseOnEscape
    property string _text_war : qsTr("Vui lòng đăng nhập tài khoản để sử dụng AGF!")
    signal closeRequested()
    function updateLanguage() {
        _text_war = qsTr("Vui lòng đăng nhập tài khoản để sử dụng AGF!")
        login_label.text = qsTr("Đăng nhập")
        username.text = qsTr("Tài khoản :")
        password.text = qsTr("Mật khẩu :")
        register_button.text = qsTr("Đăng ký")
        login_button.text = qsTr("Đăng nhập")
        feedback_text.text = _text_war
    }
    Rectangle {
        id: login_page
        width: 600
        height: 400
        color: "#000000"
        radius: 0
        border.color: "#00e1f3"
        border.width: 0
        enabled: true
        smooth: false
        anchors.fill: parent

        Rectangle {
            id: rectangle1
            x: 66
            y: 65
            width: 469
            height: 270
            color: "#000000"
            radius: 20
            border.color: "#00e1f3"
            border.width: 2

            Column {
                id: column_login
                x: 8
                y: 8
                width: 453
                height: 254
                spacing: 10
                Text {
                    id: login_label
                    x: 207
                    y: 8
                    width: 55
                    height: 33
                    color: "#ffffff"
                    text: qsTr("Đăng nhập")
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.bold: true
                }
                Rectangle {
                    id: rectangle2
                    x: 103
                    y: 47
                    width: 263
                    height: 3
                    color: "#00e1f3"
                }
            }

            Text {
                id: username
                x: 20
                y: 76
                width: 81
                height: 30
                color: "#ffffff"
                text: qsTr("Tài khoản :")
                font.pixelSize: 14
                verticalAlignment: Text.AlignVCenter
                font.bold: true
            }

            Text {
                id: password
                x: 20
                y: 146
                width: 81
                height: 30
                color: "#ffffff"
                text: qsTr("Mật khẩu :")
                font.pixelSize: 14
                verticalAlignment: Text.AlignVCenter
                font.bold: true
            }

            Button {
                id: register_button
                x: 273
                y: 205
                width: 128
                height: 54
                text: qsTr("Đăng ký")
                highlighted: false
                flat: false
                background: Rectangle {
                    implicitWidth: 104
                    implicitHeight: 52
                    color: "#00e1f3" // Màu nền cho nút
                    radius: 10 // Tùy chỉnh bo tròn góc
                    border.color: "#00799e" // Màu viền
                    // border.width: 2
                }
            }

            Button {
                id: login_button
                x: 70
                y: 205
                width: 128
                height: 54
                text: qsTr("Đăng nhập")
                flat: false
                highlighted: false
                background: Rectangle {
                    implicitWidth: 104
                    implicitHeight: 52
                    color: "#00e1f3" // Màu nền cho nút
                    radius: 10 // Tùy chỉnh bo tròn góc
                    border.color: "#00799e" // Màu viền
                    // border.width: 2
                }
                onClicked: {
                    // if (textInput_user.text === "admin" && textInput_pass.text === "1234") {
                    if (backend.check_account(textInput_user.text, textInput_pass.text)) {
                        isLoggedIn = true
                        user_logined = textInput_user.text
                        console.log("-------------")
                        console.log(user_logined)
                        textInput_user.text = ""
                        textInput_pass.text = ""
                        loginPopup.closeRequested()
                        console.log("User logged in successfully")
                    } else {
                        feedback_text.text = qsTr("Tài khoản hoặc mật khẩu không đúng!")
                        console.log("Invalid login credentials")
                    }
                    var langCode = backend.currentLanguage;
                    backend.setLanguage(langCode);
                }
            }
        }

        Rectangle {
            id: rectangle3
            x: 177
            y: 136
            width: 308
            height: 46
            color: "#ffffff"
            radius: 10

            TextInput {
                id: textInput_user
                x: 8
                y: 0
                width: 292
                height: 46
                color: "#000000"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                passwordCharacter: ""
                echoMode: TextInput.Normal
                mouseSelectionMode: TextInput.SelectCharacters
                font.italic: false
                font.bold: false
            }
        }

        Rectangle {
            id: rectangle4
            x: 177
            y: 207
            width: 308
            height: 46
            color: "#ffffff"
            radius: 10
            TextInput {
                id: textInput_pass
                x: 8
                y: 0
                width: 248 // Đảm bảo chiều rộng cố định
                height: 46 // Đảm bảo chiều cao cố định
                color: "#000000"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                Layout.fillWidth: false // Không cho phép thay đổi theo bố cục
                Layout.fillHeight: false
                readOnly: false
                passwordCharacter: "*"
                cursorVisible: false
                inputMask: ""
                mouseSelectionMode: TextInput.SelectCharacters
                echoMode: TextInput.Password // Hiển thị mật khẩu dạng ẩn
                font.italic: false
                font.bold: false
                clip: true // Giữ nội dung trong giới hạn TextInput
            }

            RoundButton {
                id: check_pass_button
                width: 46
                height: 46
                text: "" // Không cần text vì nút hiển thị icon
                icon.source: "asset/hide.png" // Biểu tượng mặc định là "hide"
                Layout.fillHeight: true
                Layout.fillWidth: false
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter

                property bool isVisible: false
                x: 262
                y: 0 // Biến trạng thái để theo dõi

                onClicked: {
                    isVisible = !isVisible; // Đảo trạng thái bật/tắt

                    if (isVisible) {
                        icon.source = "asset/view.png"; // Cập nhật biểu tượng "view"
                        textInput_pass.echoMode = TextInput.Normal;   // Hiện nội dung
                    } else {
                        icon.source = "asset/hide.png"; // Cập nhật biểu tượng "hide"
                        textInput_pass.echoMode = TextInput.Password; // Ẩn nội dung
                    }
                }
            }
        }


        Text {
            id: feedback_text
            x: 115
            y: 0
            width: 371
            height: 51
            color: "#ff0000"
            text: _text_war
            font.pixelSize: 18
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            styleColor: "#ffffff"
            font.bold: true
        }

        RoundButton {
            id: roundButton
            x: 537
            y: 0
            width: 40
            height: 40
            radius: 15
            text: "X"
            display: AbstractButton.TextOnly
            font.bold: true
            highlighted: false
            flat: false
            background: Rectangle {
                implicitWidth: 30
                implicitHeight: 30
                color: "#00e1f3" // Màu nền cho nút
                radius: 15// Tùy chỉnh bo tròn góc
                border.color: "#00799e"

                // Màu viền
                // border.width: 2
            }
            onClicked: {
                loginPopup.visible = false // Đóng popup
                textInput_user.text = ""
                textInput_pass.text = ""
                var langCode = backend.currentLanguage
                backend.setLanguage(langCode)
                feedback_text.text = _text_war
            }
        }

    }
}

