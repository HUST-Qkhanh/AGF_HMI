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
	property bool confirmLogout: false
    property bool isExpanded_warning: false

    // Thêm Timer để tự động đăng xuất sau 1 phút không có sự kiện
	Timer {
		id: logoutTimer
        interval: 180000 // 3 phút (120000 ms)
        running: false
		repeat: false
		onTriggered: {
			isLoggedIn = false
			text_user.text = ""
            userPopup.closed()
            console.log("Đã tự động đăng xuất sau 3 phút không hoạt động")
		}
	}

	Connections {
		target: backend
		function onLanguageChanged() {
			console.log("reload screen_02")
			loader.setSource("qrc:/RosQML2Content/Screen02.qml"); // Tải lại trang
		}
		function onWifiDisconnected() {
			console.log("Wifi disconnected")
			wifi_icon.icon.source = "images/internet_disconnected.png"
			wifi_icon.icon.color = "#000000"
		}
		function onWifiConnected() {
			console.log("Wifi connected")
			wifi_icon.icon.source = "images/internet_connected.png"
			wifi_icon.icon.color = "#00b7ff"
		}
		function onWifiConnectionFailed() {
			console.log("Wifi connection failed")
			wifi_icon.icon.source = "images/without_internet.png"
			wifi_icon.icon.color = "#000000"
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
		function updateLanguage() {
			// if (confirmLogout) {
			// 	text_logout.text = qsTr("Đăng xuất thành công!")
			// } else {
			// 	text_logout.text = qsTr("Xác nhận đăng xuất?")
			// }
			text_logout.text = qsTr("Xác nhận đăng xuất?")
			agreeButton.text = qsTr("Đồng ý")
			exitButton.text = qsTr("Thoát")
		}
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
					confirmLogout = false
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
							console.log(backend.currentLanguage)
							confirmLogout = true
							console.log("Người dùng đồng ý đăng xuất")
                            text_logout.text = qsTr("Đăng xuất thành công!") // Thay đổi nội dung text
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

	// Component {
	// 	id: pageComponent
	// 	Page {
	// 		id: change_language

	// 		Button {
	// 			id: eng
	// 			width: change_language.width * 0.45
	// 			height: change_language.width * 0.25
	// 			text: qsTr("ENGLISH")
	// 			anchors.verticalCenter: parent.verticalCenter
	// 			anchors.left: parent.left
	// 			font.pointSize: 50

	// 			display: AbstractButton.TextOnly
	// 			background: Rectangle {
	// 				color: Constants.buttonColorPrimary
	// 				radius: 20
	// 				border.color: "#FFFFFF"
	// 				border.width: 5
	// 			}
	// 			onClicked: {
	// 				backend.change_to_eng();
	// 			}
	// 			onPressedChanged: {
	// 				if (pressed) {
	// 					background.color = "#B0BEC5";
	// 				} else {
	// 					background.color = "#F5F5F5";
	// 				}
	// 			}
	// 		}

	// 		Button {
	// 			id: japan

	// 			width: change_language.width * 0.45
	// 			height: change_language.width * 0.25
	// 			text: qsTr("JAPANESE")
	// 			anchors.verticalCenter: parent.verticalCenter
	// 			anchors.right: parent.right
	// 			anchors.rightMargin: 20
	// 			font.pointSize: 50
	// 			display: AbstractButton.TextOnly
	// 			background: Rectangle {
	// 				color: Constants.buttonColorPrimary
	// 				radius: 20
	// 				border.color: "#FFFFFF"
	// 				border.width: 5
	// 			}
	// 			onClicked: {
	// 				backend.change_to_japan();
	// 			}
	// 			onPressedChanged: {
	// 				if (pressed) {
	// 					background.color = "#B0BEC5";
	// 				} else {
	// 					background.color = "#F5F5F5";
	// 				}
	// 			}
	// 		}
	// 	}
	// }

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
                    backend.setLanguage(backend.currentLanguage);
					Qt.callLater(function () {
						backend.updateFetchedList();
					});
                    num_warning_id.text = qsTr("Trạng thái")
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
                onClicked: {
                    loader.setSource("qrc:/RosQML2Content/component_test.qml");
                    backend.setLanguage(backend.currentLanguage);
                }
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
                onClicked: {
                    loader.setSource("qrc:/RosQML2Content/Screen02.qml");
                    backend.setLanguage(backend.currentLanguage);
                }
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
                onClicked: {
                    loader.setSource("qrc:/RosQML2Content/Screen03.qml");
                    backend.setLanguage(backend.currentLanguage);
                }
			}

            RoundButton {
                id: system_button
                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                text: qsTr("SYSTEM")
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
                icon.height: 500
                icon.width: 500
                Layout.fillWidth: true
                palette.buttonText: Constants.buttonColorPrimary
                font.family: "ubuntu"
                font.bold: false
                icon.color: Constants.secondaryColor
                // icon.source: "qrc:/RosQML2Content/asset/tv.svg"
                icon.source: "images/sensor_icon.png"
                display: AbstractButton.IconOnly
                onClicked: {
                    loader.setSource("qrc:/RosQML2Content/Sensors_monitor.qml")
                    backend.setLanguage(backend.currentLanguage)
                }
            }

            // RoundButton {
            // 	id: system_button
            // 	text: qsTr("SYSTEM")
            // 	flat: true
            // 	font.weight: Font.Normal
            // 	font.pointSize: 5
            // 	spacing: 0
            // 	Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            // 	rightInset: 0
            // 	leftInset: 0
            // 	bottomInset: 0
            // 	topInset: 0
            // 	padding: 50 * parent.height / 1080
            // 	icon.height: 500
            // 	icon.width: 500
            // 	Layout.preferredHeight: width
            // 	Layout.fillWidth: true
            // 	height: width*0.8
            // 	radius: Constants.borderRadiusSmall
            // 	font.family: "ubuntu"
            // 	focusPolicy: Qt.NoFocus
            // 	font.bold: false
            // 	// icon.source: "qrc:/RosQML2Content/asset/Setting.svg"


            RoundButton {
                id: logout_button
                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                radius: Constants.borderRadiusSmall
                text: qsTr("LOGOUT")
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
                icon.height: 500
                icon.width: 500
                Layout.fillWidth: true
                palette.buttonText: Constants.buttonColorPrimary
                font.family: "ubuntu"
                font.bold: false
                icon.color: Constants.secondaryColor
                icon.source: "asset/logout.png"
                display: AbstractButton.IconOnly
				onClicked:{
					if (isLoggedIn) {
						// isLoggedIn = false
                        logoutPopup.open()
						backend.setLanguage(backend.currentLanguage)
						logoutPopup.updateLanguage()
					}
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
        // rotation: -0.386
		onLoaded: {
			fadeIn.start(); // Start fade-in animation after content is loaded

		}

		// Property to control the opacity for animation
		opacity: 0
		anchors.left: rectangle.right
		anchors.right: parent.right
        anchors.top: rowLayout_warning.bottom
		anchors.bottom: parent.bottom
        anchors.leftMargin: 6
        anchors.rightMargin: -6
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

	RowLayout {
		id: rowLayout
        x: window.width / 11
        width: 0.2 * parent.width // Điều chỉnh chiều rộng
        height: 50 * parent.height / 1080
        anchors.top: parent.top
        anchors.topMargin: 2
        spacing: 0.002*parent.width// Khoảng cách giữa các phần tử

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
            icon.height: 25 // Giảm kích thước của icon nếu cần
            icon.width: 25 // Giảm kích thước của icon nếu cần
            display: AbstractButton.IconOnly
            icon.source: "asset/user.png"
        }

        Text {
            id: text_user
            text: "" // Nội dung văn bản
            font.pixelSize: 0.5 * parent.height
            verticalAlignment: Text.AlignVCenter
            color: "#000000"
            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter // Căn giữa cả chiều dọc và ngang
            Layout.fillHeight: true // Căn chỉnh chiều cao với nút
            Layout.fillWidth: true  // Căn chỉnh chiều rộng với RowLayout
        }


	}

    RowLayout {
        id: rowLayout_warning
        // width: 0.15 * parent.width // Điều chỉnh chiều rộng phù hợp
        height: 0.05 * parent.height
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 0.45*parent.width
        anchors.topMargin: 2
        spacing: 0.004 * parent.width // Khoảng cách giữa các phần tử

        Text {
            id: num_warning_id
            text: qsTr("Trạng thái") // Nội dung văn bản
            font.pixelSize: 0.7 * parent.height
            verticalAlignment: Text.AlignVCenter
            color: "#000000"
            Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft // Căn giữa theo chiều dọc và căn trái
            Layout.fillHeight: true // Căn chỉnh chiều cao với nút
            Layout.fillWidth: true  // Để nó lấp đầy khoảng trống còn lại
        }

        Rectangle {
            id: rectangle1
            width: parent.height
            Layout.fillHeight: true
            color: "#ffffff" // Màu nền
            border.color: "#000000" // Màu viền
            border.width: 2 // Độ dày viền
            radius: 5 // Bo tròn góc
            Layout.preferredWidth: height // Giữ hình vuông

            RoundButton {
                id: button_warning
                width: parent.height  // Giảm kích thước so với hình chữ nhật
                height: parent.height
                anchors.centerIn: parent // Căn giữa trong hình chữ nhật
                radius: Constants.borderRadiusSmall
                hoverEnabled: true
                enabled: true
                checkable: false
                highlighted: false
                flat: true
                padding: 0
                Layout.fillHeight: true
                Layout.preferredWidth: height

                // Tăng kích thước icon
                icon.height: parent.height
                icon.width: parent.height
                display: AbstractButton.IconOnly
                icon.source: "images/icons_warning_100.png"

                // Thay đổi màu icon dựa trên số cảnh báo
                icon.color: listView_war.model.count === 0 ? "#00b03d" : "#ff0000"

                onClicked: {
                    isExpanded_warning = !isExpanded_warning
                    console.log("isExpanded_warning:", isExpanded_warning)
                }
            }
        }
        // Text {
        //     id: num_warning_id
        //     text: qsTr("Số lỗi:")+" " + listView_war.model.count // Nội dung văn bản
        //     font.pixelSize: 0.7 * parent.height
        //     verticalAlignment: Text.AlignVCenter
        //     color: "#000000"
        //     Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft // Căn giữa theo chiều dọc và căn trái
        //     Layout.fillHeight: true // Căn chỉnh chiều cao với nút
        //     Layout.fillWidth: true  // Để nó lấp đầy khoảng trống còn lại
        // }
    }

    RowLayout {
        id: rowLayout_wifi
        x: window.width / 1.17
        width: 0.06 * parent.width // Điều chỉnh chiều rộng
        height: 60 * parent.height / 1080
        anchors.right: rowLayout3.left
        anchors.top: parent.top
        anchors.rightMargin: 0.015*parent.width
        anchors.topMargin: 2
        layoutDirection: Qt.RightToLeft
        spacing: 0.002*parent.width// Khoảng cách giữa các phần tử
        RoundButton {
            id: wifi_icon
            visible: true
            radius: Constants.borderRadiusSmall
            icon.color: "#000000"
            topPadding: 0
            topInset: 0
            rightPadding: 0
            rightInset: 0
            padding: 0
            leftPadding: 0
            leftInset: 0
            icon.width: parent.height
            icon.source: "images/internet_disconnected.png"
            icon.height: parent.height
            hoverEnabled: false
            highlighted: false
            flat: true
            enabled: false
            display: AbstractButton.IconOnly
            checkable: false
            bottomPadding: 0
            bottomInset: 0
            Layout.preferredWidth: height
            Layout.fillHeight: true
        }
    }



    Rectangle {
        id: rectangle_list_war
        visible: isExpanded_warning
        color: "#120030"
        radius: 4
        border.color: "#d8d8d8"
        anchors.left: rectangle.right
        anchors.right: parent.right
        anchors.top: rowLayout_warning.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 6
        anchors.bottomMargin: 0.6 * parent.height
        clip: true

        // Main error model
        ListModel {
            id: listModel_war
        }

        // Sub-error model
        ListModel {
            id: subErrorModel
        }

        // Update the list with errors and sub-errors from the C++ backend
        Connections {
            target: backend  // Ensure this matches your C++ instance that emits the signal
            onUpdateErrorList: function(errors, subErrors) {
                // Clear current models
                listModel_war.clear();
                subErrorModel.clear();

                // Populate main errors
                for (var i = 0; i < errors.length; i++) {
                    listModel_war.append({
                        idError: errors[i].idError,
                        errorText: errors[i].errorText
                    });
                }

                // Populate sub-errors
                for (var j = 0; j < subErrors.length; j++) {
                    subErrorModel.append({
                        parentId: subErrors[j].parentId,
                        subErrorText: subErrors[j].subErrorText
                    });
                }
            }
        }
        // ListView for main errors
        ListView {
            id: listView_war
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.topMargin: 8
            anchors.bottomMargin: 8
            clip: true
            orientation: ListView.Vertical
            layoutDirection: Qt.LeftToRight
            model: listModel_war

            delegate: Item {
                width: parent.width
                height: column.height

                Column {
                    id: column
                    width: parent.width
                    spacing: 5
                    Row {
                        width: parent.width
                        height: 30
                        spacing: 10

                        Text {
                            color: "#ffffff"
                            text: errorText
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 10
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            font.pointSize: 0.6*parent.height
                        }
                        RoundButton {
                            id: button_show
                            width: parent.height
                            height: parent.height
                            visible: true
                            radius: Constants.borderRadiusSmall
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            icon.color: "#ffffff"
                            hoverEnabled: true
                            enabled: true
                            checkable: false
                            highlighted: false
                            flat: true
                            rightInset: 0
                            leftInset: 0
                            padding: 0
                            bottomInset: 0
                            topInset: 0
                            rightPadding: 0
                            leftPadding: 0
                            bottomPadding: 0
                            topPadding: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: height
                            icon.height: 20
                            icon.width: 20
                            display: AbstractButton.IconOnly
                            icon.source: subListView.visible ? "images/icons_up.png" : "images/icons_down.png"
                            onClicked: {
                                if (subListView.visible) {
                                    subListView.visible = false
                                } else {
                                    subErrorTempModel.clear()
                                    for (var i = 0; i < subErrorModel.count; i++) {
                                        if (subErrorModel.get(i).parentId === idError) {
                                            subErrorTempModel.append({
                                                subErrorText: subErrorModel.get(i).subErrorText
                                            })
                                        }
                                    }
                                    subListView.visible = subErrorTempModel.count > 0
                                }
                            }
                        }
                    }

                    ListModel { id: subErrorTempModel }

                    // Sub-errors ListView
                    ListView {
                        id: subListView
                        width: parent.width
                        visible: false
                        implicitHeight: visible ? contentHeight : 0
                        model: subErrorTempModel

                        delegate: Rectangle {
                            width: parent.width
                            height: 30
                            color: "#564077"

                            Text {
                                text: subErrorText
                                color: "#ffffff"
                                font.pointSize: 0.6*parent.height
                                anchors.left: parent.left
                                anchors.leftMargin: 30
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Behavior on implicitHeight {
                            NumberAnimation { duration: 200 }
                        }
                    }
                }
            }
        }
    }

    // MouseArea xử lý sự kiện chạm yêu cầu login
    MouseArea {
        id: touchArea
        anchors.fill: parent
        enabled: !isLoggedIn  // Disable MouseArea once logged in
        onClicked: {
            loginPopup.visible = true
            backend.setLanguage(backend.currentLanguage)
            loginPopup.updateLanguage()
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
}


