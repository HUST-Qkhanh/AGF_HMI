// Copyright (C) 2021 The Qt Company Ltd.
// SPDX-License-Identifier: LicenseRef-Qt-Commercial OR GPL-3.0-only

import QtQuick 6.2
import QtQuick.Controls 6.2
import QtQuick.Layouts 6.2
import QtQuick.VirtualKeyboard 6.7
import RosQML2
import QtQuick.Studio.DesignEffects
import CustomControls

Window {
    id: window
    width: 900
    height: 600
    visible: true
    color: Constants.surfaceColor
    // flags: Qt.FramelessWindowHint
    // visibility: Window.FullScreen
    title: "HMI_appication"
    // Biến trạng thái đăng nhập
    property bool isLoggedIn: false
    property string user_logined: ""

    // Thêm Timer để tự động đăng xuất sau 2 phút không có sự kiện
    Timer {
        id: logoutTimer
        interval: 60000 // 2 phút (120000 ms)
        running: false
        repeat: false
        onTriggered: {
            isLoggedIn = false
            text_user.text = ""
            console.log("Đã tự động đăng xuất sau 2 phút không hoạt động")
        }
    }

    Popup {
        id: keyboardOverlay
        height: parent.height * 0.5
        width: parent.width
        visible: Qt.inputMethod.visible

        // Position the Popup at the bottom of the window
        x: 0
        y: parent.height - height  // Aligns the Popup's bottom edge with the window's bottom edge
        contentItem: Rectangle {
            anchors.fill: parent
            color: "transparent"  // Ensure there's no background color interfering
        }
        Keyboard {
            id: inputPanel
            active: true
            visible: true
            anchors.fill: parent
        }
    }

    // Popup for showing the logout message
    Popup {
        id: logoutPopup
        width: 300
        height: 200
        anchors.centerIn: parent
        modal: true
        closePolicy: Popup.CloseOnEscape

        Rectangle {
            id: logoutPopup_reg
            anchors.fill: parent
            color: "#000000"
            radius: 10
            border.color: "#00e1f3"
            border.width: 2

            Timer {
                id: closeTimer
                interval: 2000 // Thời gian hiển thị popup (2 giây)
                running: false
                repeat: false
                onTriggered: {
                    logoutPopup.close()
                    isLoggedIn = false
                    text_logout.text = qsTr("Xác nhận đăng xuất?")
                    buttonRow.visible = true
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 10

                Text {
                    id: text_logout
                    text: qsTr("Xác nhận đăng xuất?")
                    font.pixelSize: 16
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Row {
                    id: buttonRow
                    spacing: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: true // Ban đầu hiển thị

                    Button {
                        id: agreeButton
                        text: qsTr("Đồng ý")
                        background: Rectangle {
                            color: "#00e1f3" // Màu nền của nút
                            radius: 10
                        }
                        onClicked: {
                            console.log("Người dùng đồng ý đăng xuất")
                            text_logout.text = "Đăng xuất thành công!" // Thay đổi nội dung text
                            text_user.text = ""
                            buttonRow.visible = false // Ẩn các nút
                            closeTimer.start() // Bắt đầu bộ đếm thời gian để đóng popup
                        }
                    }

                    Button {
                        id: exitButton
                        text: qsTr("Thoát")
                        background: Rectangle {
                            color: "#00e1f3" // Màu nền của nút
                            radius: 10
                        }
                        onClicked: {
                            console.log("Người dùng thoát")
                            logoutPopup.visible = false
                            logoutPopup.close() // Đóng popup ngay lập tức
                        }
                    }
                }
            }
        }
    }

    PropertyAnimation {
        id: fadeIn
        target: loader
        property: "opacity"
        to: 1
        duration: 500
    }

    Component {
        id: pageComponent
        Page {
            id: change_language

            Button {
                id: eng
                width: change_language.width * 0.45
                height: change_language.width * 0.25
                text: qsTr("ENGLISH")
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                font.pointSize: 50

                display: AbstractButton.TextOnly
                background: Rectangle {
                    color: Constants.buttonColorPrimary
                    radius: 20
                    border.color: "#FFFFFF"
                    border.width: 5
                }
                onClicked: {
                    backend.change_to_eng();
                }
                onPressedChanged: {
                    if (pressed) {
                        background.color = "#B0BEC5";
                    } else {
                        background.color = "#F5F5F5";
                    }
                }
            }

            Button {
                id: japan

                width: change_language.width * 0.45
                height: change_language.width * 0.25
                text: qsTr("JAPANESE")
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 20
                font.pointSize: 50
                display: AbstractButton.TextOnly
                background: Rectangle {
                    color: Constants.buttonColorPrimary
                    radius: 20
                    border.color: "#FFFFFF"
                    border.width: 5
                }
                onClicked: {
                    backend.change_to_japan();
                }
                onPressedChanged: {
                    if (pressed) {
                        background.color = "#B0BEC5";
                    } else {
                        background.color = "#F5F5F5";
                    }
                }
            }
        }
    }

    Rectangle {
        id: rectangle
        color: Constants.backgroundColor
        anchors.left: parent.left
        anchors.right: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: 0
        anchors.rightMargin: -parent.width * 0.08
        anchors.topMargin: 0
        anchors.bottomMargin: 0

        Image {
            id: meikoLogo
            source: "asset/MeikoLogo.svg"
            height: parent.height * 0.1
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10 * parent.height / 1080
            fillMode: Image.PreserveAspectFit
        }
        ColumnLayout {
            id: columnLayout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: meikoLogo.bottom
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            anchors.topMargin: 50 * parent.height / 1080
            spacing: 20
            Layout.margins: 10

            RoundButton {
                id: dashboard_button
                Layout.preferredHeight: width*0.8 // (toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                font.bold: false
                font.family: "ubuntu"
                // icon.source: "qrc:/RosQML2Content/asset/Vector 48 (Stroke).svg"
                icon.source: "asset/Vector 48 (Stroke).svg"
                display: AbstractButton.TextUnderIcon

                text: qsTr("DASHBOARD")
                flat: true
                font.weight: Font.Normal
                font.pointSize: 6
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                bottomInset: 0
                topInset: 0
                rightInset: 0
                leftInset: 0
                icon.color: Constants.secondaryColor
                icon.height: 1000
                icon.width: 1000
                padding: 50 * parent.height / 1080
                highlighted: false
                Layout.fillWidth: true

                // background: Rectangle {
                //     color: "#F5F5F5"
                //     radius: Constants.borderRadiusMedium
                // }

                onClicked: {
                    loader.setSource("qrc:/RosQML2Content/Screen01.qml");
                    Qt.callLater(function () {
                        backend.updateFetchedList();
                    });
                }
            }

            RoundButton {
                id: mission_button
                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                text: qsTr("MONITORING")
                font.weight: Font.Normal
                font.pointSize: 5
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                rightInset: 0
                leftInset: 0
                bottomInset: 0
                topInset: 0
                padding: 50 * parent.height / 1080
                icon.height: 1000
                icon.width: 1000
                Layout.fillWidth: true
                highlighted: false
                flat: true
                font.family: "ubuntu"
                font.bold: false
                icon.color: Constants.secondaryColor//"#1d1d1d"
                // icon.source: "qrc:/RosQML2Content/asset/dart-mission-goal-success-svgrepo-com.svg"
                icon.source: "asset/dart-mission-goal-success-svgrepo-com.svg"
                display: AbstractButton.IconOnly
                onClicked: loader.setSource("qrc:/RosQML2Content/component_test.qml")
            }

            RoundButton {
                id: setup_button
                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                font.bold: false
                font.family: "ubuntu"
                icon.color: Constants.secondaryColor
                // icon.source: "qrc:/RosQML2Content/asset/setup.svg"
                icon.source: "asset/setup.svg"
                display: AbstractButton.IconOnly
                text: qsTr("SETUP")
                flat: true
                font.weight: Font.Normal
                font.pointSize: 5
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                layer.samplerName: "source0"
                baselineOffset: 0
                rightInset: 0
                leftInset: 0
                bottomInset: 0
                topInset: 0
                padding: 50 * parent.height / 1080
                icon.height: 500
                icon.width: 500
                Layout.fillWidth: true
                onClicked: loader.setSource("qrc:/RosQML2Content/Screen02.qml")
            }

            RoundButton {
                id: monitoring_button
                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                text: qsTr("MONITORING")
                flat: true
                font.weight: Font.Normal
                font.pointSize: 5
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                baselineOffset: 0
                rightInset: 0
                leftInset: 0
                bottomInset: 0
                topInset: 0
                padding: 50 * parent.height / 1080
                icon.height: 100
                icon.width: 100
                Layout.fillWidth: true
                palette.buttonText: Constants.buttonColorPrimary
                font.family: "ubuntu"
                font.bold: false
                icon.color: Constants.secondaryColor
                // icon.source: "qrc:/RosQML2Content/asset/tv.svg"
                icon.source: "asset/tv.svg"
                display: AbstractButton.IconOnly
                onClicked: loader.setSource("qrc:/RosQML2Content/Screen03.qml")
            }

            RoundButton {
                id: system_button
                text: qsTr("SYSTEM")
                flat: true
                font.weight: Font.Normal
                font.pointSize: 5
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                rightInset: 0
                leftInset: 0
                bottomInset: 0
                topInset: 0
                padding: 50 * parent.height / 1080
                icon.height: 500
                icon.width: 500
                Layout.preferredHeight: width
                Layout.fillWidth: true
                height: width*0.8
                radius: Constants.borderRadiusSmall
                font.family: "ubuntu"
                focusPolicy: Qt.NoFocus
                font.bold: false
                // icon.source: "qrc:/RosQML2Content/asset/Setting.svg"
                icon.source: "asset/Setting.svg"
                icon.color: Constants.secondaryColor
                display: AbstractButton.IconOnly

                onClicked:
                    if (page1) {
                        loader.setSource("qrc:/RosQML2Content/component_test_2.ui.qml")
                    }
                    // loader.setSource("qrc:/RosQML2Content/component_test_2.ui.qml")
            }

            RoundButton {
                id: logout_button
                text: qsTr("SYSTEM")
                flat: true
                font.weight: Font.Normal
                font.pointSize: 5
                spacing: 0
                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                rightInset: 0
                leftInset: 0
                bottomInset: 0
                topInset: 0
                padding: 50 * parent.height / 1080
                icon.height: 500
                icon.width: 500
                Layout.preferredHeight: width
                Layout.fillWidth: true
                height: width*0.8
                radius: Constants.borderRadiusSmall
                font.family: "ubuntu"
                focusPolicy: Qt.NoFocus
                font.bold: false
                // icon.source: "qrc:/RosQML2Content/asset/Setting.svg"
                icon.source: "asset/logout.png"
                icon.color: Constants.secondaryColor
                display: AbstractButton.IconOnly

                onClicked:
                    if (isLoggedIn) {
                        // isLoggedIn = false
                        logoutPopup.open()
                    }
            }

        }

        DesignEffect {
            effects: [
                DesignDropShadow {
                    offsetX: 2
                    offsetY: 0
                    showBehind: true
                }
            ]
        }
    }

    RowLayout {
        id: rowLayout3
        height: 30 * parent.height / 1080
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 5
        anchors.topMargin: 5
        RoundButton {
            id: minimal_button
            radius: Constants.borderRadiusSmall
            flat: true
            rightInset: 0
            leftInset: 0
            padding: 0
            icon.color: Constants.textColorOnPrimary
            bottomInset: 0
            topInset: 0
            rightPadding: 0
            leftPadding: 0
            bottomPadding: 0
            topPadding: 0
            Layout.fillHeight: true
            Layout.preferredWidth: height
            icon.height: 200
            icon.width: 200
            display: AbstractButton.IconOnly
            icon.source: "asset/minimize-8.svg"
            onClicked: {
                window.showNormal();  // Restore to normal size if currently fullscreen
                window.width = window.screen.width / 1.5;
                window.height = window.screen.height / 1.5;
                window.x = (window.screen.width - window.width) / 2;
                window.y = (window.screen.height - window.height) / 2;
                window.showMinimized();
            }
        }

        RoundButton {
            id: close_button
            radius: Constants.borderRadiusSmall
            flat: true
            rightInset: 0
            leftInset: 0
            padding: 0
            icon.color: Constants.textColorOnPrimary
            bottomInset: 0
            topInset: 0
            rightPadding: 0
            leftPadding: 0
            bottomPadding: 0
            topPadding: 0
            Layout.fillHeight: true
            Layout.preferredWidth: height
            icon.height: 200
            icon.width: 200
            display: AbstractButton.IconOnly
            icon.source: "asset/close_round.svg"
            onClicked: {
                Qt.quit();
            }
        }

        RoundButton {
            id: zoom_button
            radius: Constants.borderRadiusSmall
            flat: true
            rightInset: 0
            leftInset: 0
            padding: 0
            icon.color: Constants.textColorOnPrimary
            bottomInset: 0
            topInset: 0
            rightPadding: 0
            leftPadding: 0
            bottomPadding: 0
            topPadding: 0
            Layout.fillHeight: true
            Layout.preferredWidth: height
            icon.height: 200
            icon.width: 200
            display: AbstractButton.IconOnly
            icon.source: "asset/full.svg"
            onClicked: {
                print("Zooming to:", window.screen.width, window.screen.height);

                if (window.visibility === Window.FullScreen) {
                    window.showNormal();  // Restore to normal size if currently fullscreen
                    window.width = window.screen.width / 1.5;
                    window.height = window.screen.height / 1.5;
                    window.x = (window.screen.width - window.width) / 2;
                    window.y = (window.screen.height - window.height) / 2;
                } else {
                    window.visibility = Window.FullScreen;
                }
            }
        }
    }

    Loader {
        id: loader
        x: 82
        y: 71
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        source: "qrc:/RosQML2Content/Screen01.qml"
        onLoaded: {
            fadeIn.start(); // Start fade-in animation after content is loaded

        }

        // Property to control the opacity for animation
        opacity: 0
        anchors.left: rectangle.right
        anchors.right: parent.right
        anchors.top: rowLayout3.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: 0
        anchors.rightMargin: 0
    }

    // Popup Login
    LoginPopup {
        id: loginPopup
        visible: false
        y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2 // Top màn hình nếu bàn phím mở, giữa màn hình nếu bàn phím đóng

        onCloseRequested: {
            isLoggedIn = true
            loginPopup.visible = false
            text_user.text = user_logined
        }
    }

    // MouseArea xử lý sự kiện chạm yêu cầu login
    MouseArea {
        id: touchArea
        anchors.fill: parent
        enabled: !isLoggedIn  // Disable MouseArea once logged in
        onClicked: {
            loginPopup.visible = true
        }
    }

    RowLayout {
        id: rowLayout
        x: window.width / 2
        y: 2
        width: 200 // Điều chỉnh chiều rộng
        height: 40 * parent.height / 1080
        spacing: 5// Khoảng cách giữa các phần tử

        RoundButton {
            id: fake_icon
            visible: true
            radius: Constants.borderRadiusSmall
            hoverEnabled: false
            enabled: false
            checkable: false
            highlighted: false
            flat: true
            rightInset: 0
            leftInset: 0
            padding: 0
            icon.color: Constants.textColorOnPrimary
            bottomInset: 0
            topInset: 0
            rightPadding: 0
            leftPadding: 0
            bottomPadding: 0
            topPadding: 0
            Layout.fillHeight: true
            Layout.preferredWidth: height
            icon.height: 20 // Giảm kích thước của icon nếu cần
            icon.width: 20 // Giảm kích thước của icon nếu cần
            display: AbstractButton.IconOnly
            icon.source: "asset/user.png"
        }

        Text {
            id: text_user
            text: "" // Nội dung văn bản
            font.pixelSize: 16
            verticalAlignment: Text.AlignVCenter
            color: "#000000"
            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter // Căn giữa cả chiều dọc và ngang
            Layout.fillHeight: true // Căn chỉnh chiều cao với nút
            Layout.fillWidth: true  // Căn chỉnh chiều rộng với RowLayout
        }
    }

    MouseTouchHandler {
        anchors.fill: parent
        enabled: isLoggedIn // Vô hiệu hóa khi đã đăng nhập
        onMouseEvent: {
            console.log("Mouse event:", type, x, y)
            // Reset bộ đếm thời gian khi có tương tác chuột
            logoutTimer.stop()
            logoutTimer.start()
        }
        onTouchEvent: {
            console.log("Touch event:", type, x, y)
            // Reset bộ đếm thời gian khi có tương tác cảm ứng
            logoutTimer.stop()
            logoutTimer.start()
        }
    }
    // // MouseArea xử lý sự kiện chạm
    // MouseArea {
    //     id: touch_time
    //     anchors.fill: parent
    //     enabled: isLoggedIn  // Occupy the entire window (but transparent)
    //     // Ensure MouseArea is enabled only when logged in
    //     z: 10  // Ensure this has a lower layer than other UI elements
    //     onClicked: {
    //         // When there is a mouse click or touch event, reset the timer
    //         logoutTimer.stop()
    //         logoutTimer.start()
    //     }
    //     opacity: 0  // Make the MouseArea invisible so it doesn't block other interactions
    // }
    // MouseArea {
    //     anchors.fill: parent
    //     enabled: isLoggedIn  // Disable MouseArea once logged in
    //     onClicked: {
    //         // Khi có sự kiện chuột, reset bộ đếm thời gian
    //         logoutTimer.stop()
    //         logoutTimer.start()
    //     }
    // }
}

// Popup {
//     id: logoutPopup
//     width: 300
//     height: 200
//     anchors.centerIn: parent
//     modal: true
//     closePolicy: Popup.CloseOnEscape

//     onVisibleChanged: {
//         if (logoutPopup.visible) {
//             closeTimer.start()
//         }
//     }

//     Rectangle {
//         id: logoutPopup_reg
//         anchors.fill: parent
//         color: "#000000"
//         radius: 10
//         border.color: "#00e1f3"
//         border.width: 2

//         Timer {
//             id: closeTimer
//             interval: 2000 // Thời gian hiển thị popup (2 giây)
//             running: false
//             repeat: false
//             onTriggered: {
//                 logoutPopup.close()
//             }
//         }

//         Column {
//             anchors.centerIn: parent
//             spacing: 10

//             Text {
//                 text: qsTr("Đã đăng xuất!")
//                 font.pixelSize: 16
//                 color: "#ffffff"
//                 horizontalAlignment: Text.AlignHCenter
//                 verticalAlignment: Text.AlignVCenter
//             }
//         }
//     }
// }



