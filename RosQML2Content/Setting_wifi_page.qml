import QtQuick
import QtQuick.Controls
import RosQML2 1.0
import QtQuick.Layouts

Rectangle {
    id: wifi_setting_page
    property string status_update_info: ""
    radius: Constants.borderRadiusMedium

    Connections {
        target: backend
        function onScanFinished() {
            loadingIndicator.running = false
            console.log("LoadingIndicator running:", loadingIndicator.running)
            console.log("Wi-Fi scan completed:", backend.wifiList)
        }
        function onWifiListChanged() {
            console.log("Wi-Fi list updated:", backend.wifiList)
        }
        function onConnectionStatusChanged(status) {
            console.log("Connection status updated:", status)
        }
        function onRefreshWifiList() {
            console.log("Refreshing Wi-Fi list")
            backend.scanWifi()
        }
    }

    Text {
        id: status_header
        text: qsTr("Wi-Fi")
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.05
        font.pixelSize: parent.height * 0.06
        horizontalAlignment: Text.AlignHCenter
        anchors.horizontalCenter: parent.horizontalCenter
        font.bold: true
    }

    Text {
        id: _text
        text: qsTr("Mạng khả dụng:")
        anchors.left: parent.left
        anchors.top: status_header.bottom
        anchors.leftMargin: 30
        anchors.topMargin: 20
        font.pixelSize: 24
        font.bold: true
    }

    RoundButton {
        id: roundButton
        height: 0.1 * parent.height
        text: qsTr("Tìm kiếm")
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 0.75 * parent.width
        anchors.rightMargin: 0.05 * parent.width
        anchors.topMargin: 0.03 * parent.height
        font.pointSize: 18
        icon.height: 0.06 * parent.height
        icon.width: 0.06 * parent.height
        icon.source: "images/search_wireless.png"
        font.bold: true
        highlighted: true
        icon.color: "#dd000000"
        display: AbstractButton.TextBesideIcon
        onClicked: {
            console.log("Scan Wi-Fi")
            loadingIndicator.running = true
            console.log("LoadingIndicator running:", loadingIndicator.running)
            backend.scanWifi()
        }
    }

    Rectangle {
        id: rectangle_wifi_list
        color: "#e2e2e2"
        radius: 10
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: _text.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: parent.width * 0.032
        anchors.rightMargin: parent.width * 0.032
        anchors.topMargin: 20
        anchors.bottomMargin: parent.height * 0.065

        ListView {
            id: wifiListView
            anchors.fill: parent
            model: backend.wifiList
            clip: true

            delegate: Item {
                id: _item
                width: wifiListView.width
                height: 65

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: 15

                        Text {
                            text: modelData
                            font.pixelSize: 16
                            verticalAlignment: Text.AlignVCenter
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            elide: Text.ElideRight
                        }

                        Button {
                            id: connectButton
                            property bool isConnected: backend.connectionStatus === "Connected to " + modelData
                            text: isConnected ? qsTr("Ngắt kết nối") : qsTr("Kết nối")
                            icon.color: "#000000"
                            highlighted: false
                            Layout.preferredHeight: 40
                            Layout.alignment: Qt.AlignVCenter

                            // Tùy chỉnh màu nền
                            background: Rectangle {
                                implicitWidth: 100
                                implicitHeight: 40
                                radius: 5
                                color: connectButton.isConnected ? "red" : "#00a6e7" // Đỏ khi "Ngắt kết nối", xanh khi "Kết nối"
                            }
                            // Đặt màu chữ thành đen
                            // color: "black"
                            onClicked: {
                                if (isConnected) {
                                    console.log("Disconnecting from SSID:", modelData)
                                    backend.disconnectWifi(modelData)
                                } else {
                                    console.log("Clicked Connect for SSID:", modelData)
                                    wifiPasswordDialog.showDialog_pass(modelData)
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 2
                        color: "#cccccc"
                        visible: index < wifiListView.count - 1
                    }
                }
            }
        }

        BusyIndicator {
            id: loadingIndicator
            anchors.centerIn: parent
            running: false
            width: 100
            height: 100
            z: 1
            Rectangle {
                anchors.fill: parent
                color: "gray"
                radius: 10
                opacity: 0.5
                visible: loadingIndicator.running
            }
        }
    }

    Dialog {
        id: wifiPasswordDialog
        title: qsTr("Nhập mật khẩu Wi-Fi")
        modal: true
        y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
        x: parent.width / 2 - width / 2
        property string selectedSSID: ""

        onOpened: {
            console.log("Dialog opened for SSID:", selectedSSID)
            passwordField.text = ""
        }

        function showDialog_pass(ssid) {
            selectedSSID = ssid || ""
            console.log("Opening dialog for SSID:", selectedSSID)
            open()
        }

        ColumnLayout {
            spacing: 10
            Text {
                text: "SSID: " + wifiPasswordDialog.selectedSSID
                font.bold: true
            }
            Rectangle {
                id: rectangle_password
                width: 308
                height: 46
                color: "#ffffff"
                radius: 10

                TextInput {
                    id: passwordField
                    x: 8
                    y: 0
                    width: 248
                    height: 46
                    color: "#000000"
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    Layout.fillWidth: false
                    Layout.fillHeight: false
                    readOnly: false
                    passwordCharacter: "*"
                    cursorVisible: false
                    inputMask: ""
                    mouseSelectionMode: TextInput.SelectCharacters
                    echoMode: TextInput.Password
                    font.italic: false
                    font.bold: false
                    clip: true
                }

                RoundButton {
                    id: check_pass_button
                    width: 46
                    height: 46
                    text: ""
                    icon.source: "asset/hide.png"
                    Layout.fillHeight: true
                    Layout.fillWidth: false
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    x: 262
                    y: 0
                    property bool isVisible: false

                    onClicked: {
                        isVisible = !isVisible
                        if (isVisible) {
                            icon.source = "asset/view.png"
                            passwordField.echoMode = TextInput.Normal
                        } else {
                            icon.source = "asset/hide.png"
                            passwordField.echoMode = TextInput.Password
                        }
                    }
                }
            }
        }

        footer: DialogButtonBox {
            Button {
                text: qsTr("Đồng ý")
                highlighted: true
                DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
            }
            Button {
                text: qsTr("Hủy")
                highlighted: false
                DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
            }
        }

        onAccepted: {
            var password = passwordField.text || ""
            console.log("Connecting to", selectedSSID, "with password:", password)
            
            // Kết nối với Wi-Fi mới mà không ngắt kết nối hiện tại
            backend.connectToWifi(selectedSSID, password)
            
            // Cập nhật danh sách Wi-Fi
            console.log("Scanning Wi-Fi after connection attempt")
            backend.scanWifi()
        }

        onRejected: {
            console.log("Dialog cancelled for SSID:", selectedSSID)
        }
    }
}



// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium

//     Connections {
//         target: backend
//         function onScanFinished() {
//             loadingIndicator.running = false
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             console.log("Wi-Fi scan completed:", backend.wifiList)
//         }
//         function onWifiListChanged() {
//             console.log("Wi-Fi list updated:", backend.wifiList)
//         }
//         function onConnectionStatusChanged(status) {
//             console.log("Connection status updated:", status)
//         }
//         function onRefreshWifiList() {
//             console.log("Refreshing Wi-Fi list")
//             backend.scanWifi()
//         }
//     }

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1 * parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75 * parent.width
//         anchors.rightMargin: 0.05 * parent.width
//         anchors.topMargin: 0.03 * parent.height
//         font.pointSize: 18
//         icon.height: 0.06 * parent.height
//         icon.width: 0.06 * parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             loadingIndicator.running = true
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             backend.scanWifi()
//         }
//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15

//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight
//                         }

//                         Button {
//                             id: connectButton
//                             property bool isConnected: backend.connectionStatus === "Connected to " + modelData
//                             text: isConnected ? "Ngắt kết nối" : "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             onClicked: {
//                                 if (isConnected) {
//                                     console.log("Disconnecting from SSID:", modelData)
//                                     backend.disconnectWifi(modelData)
//                                 } else {
//                                     console.log("Clicked Connect for SSID:", modelData)
//                                     wifiPasswordDialog.showDialog_pass(modelData)
//                                 }
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//         }

//         BusyIndicator {
//             id: loadingIndicator
//             anchors.centerIn: parent
//             running: false
//             width: 100
//             height: 100
//             z: 1
//             Rectangle {
//                 anchors.fill: parent
//                 color: "gray"
//                 radius: 10
//                 opacity: 0.5
//                 visible: loadingIndicator.running
//             }
//         }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible
//                         if (isVisible) {
//                             icon.source = "asset/view.png"
//                             passwordField.echoMode = TextInput.Normal
//                         } else {
//                             icon.source = "asset/hide.png"
//                             passwordField.echoMode = TextInput.Password
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
            
//             // Kết nối với Wi-Fi mới mà không ngắt kết nối hiện tại
//             backend.connectToWifi(selectedSSID, password)
            
//             // Cập nhật danh sách Wi-Fi
//             console.log("Scanning Wi-Fi after connection attempt")
//             backend.scanWifi()
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
// }



//////////////////////////////////

// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium

//     Connections {
//         target: backend
//         function onScanFinished() {
//             loadingIndicator.running = false
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             console.log("Wi-Fi scan completed:", backend.wifiList)
//         }
//         function onWifiListChanged() {
//             console.log("Wi-Fi list updated:", backend.wifiList)
//         }
//         function onConnectionStatusChanged(status) {
//             console.log("Connection status updated:", status)
//         }
//     }

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1 * parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75 * parent.width
//         anchors.rightMargin: 0.05 * parent.width
//         anchors.topMargin: 0.03 * parent.height
//         font.pointSize: 18
//         icon.height: 0.06 * parent.height
//         icon.width: 0.06 * parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             loadingIndicator.running = true
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             backend.scanWifi()
//         }
//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15

//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight
//                         }

//                         Button {
//                             id: connectButton
//                             property bool isConnected: backend.connectionStatus === "Connected to " + modelData
//                             text: isConnected ? "Ngắt kết nối" : "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             onClicked: {
//                                 if (isConnected) {
//                                     console.log("Disconnecting from SSID:", modelData)
//                                     backend.disconnectWifi(modelData)
//                                 } else {
//                                     console.log("Clicked Connect for SSID:", modelData)
//                                     wifiPasswordDialog.showDialog_pass(modelData)
//                                 }
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//         }

//         BusyIndicator {
//             id: loadingIndicator
//             anchors.centerIn: parent
//             running: false
//             width: 100
//             height: 100
//             z: 1
//             Rectangle {
//                 anchors.fill: parent
//                 color: "gray"
//                 radius: 10
//                 opacity: 0.5
//                 visible: loadingIndicator.running
//             }
//         }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible
//                         if (isVisible) {
//                             icon.source = "asset/view.png"
//                             passwordField.echoMode = TextInput.Normal
//                         } else {
//                             icon.source = "asset/hide.png"
//                             passwordField.echoMode = TextInput.Password
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
//             backend.connectToWifi(selectedSSID, password)
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
// }





/////ok
// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium


//     Connections {
//         target: backend
//         function onScanFinished() {
//             loadingIndicator.running = false
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             console.log("Wi-Fi scan completed:", backend.wifiList)
//         }
//         function onWifiListChanged() {
//             console.log("Wi-Fi list updated:", backend.wifiList)
//         }
//         function onConnectionStatusChanged(status) {
//             console.log("Connection status updated:", status)
//         }
//     }

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1 * parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75 * parent.width
//         anchors.rightMargin: 0.05 * parent.width
//         anchors.topMargin: 0.03 * parent.height
//         font.pointSize: 18
//         icon.height: 0.06 * parent.height
//         icon.width: 0.06 * parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             loadingIndicator.running = true
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             backend.scanWifi()
//         }
//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15

//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight
//                         }

//                         Button {
//                             id: connectButton
//                             property bool isConnected: backend.connectionStatus === "Connected to " + modelData
//                             text: isConnected ? "Ngắt kết nối" : "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             onClicked: {
//                                 if (isConnected) {
//                                     console.log("Disconnecting from SSID:", modelData)
//                                     backend.disconnectWifi(modelData)
//                                 } else {
//                                     console.log("Clicked Connect for SSID:", modelData)
//                                     wifiPasswordDialog.showDialog_pass(modelData)
//                                 }
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//         }

//         BusyIndicator {
//             id: loadingIndicator
//             anchors.centerIn: parent
//             running: false
//             width: 100
//             height: 100
//             z: 1
//             Rectangle {
//                 anchors.fill: parent
//                 color: "gray"
//                 radius: 10
//                 opacity: 0.5
//                 visible: loadingIndicator.running
//             }
//         }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible
//                         if (isVisible) {
//                             icon.source = "asset/view.png"
//                             passwordField.echoMode = TextInput.Normal
//                         } else {
//                             icon.source = "asset/hide.png"
//                             passwordField.echoMode = TextInput.Password
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
//             backend.connectToWifi(selectedSSID, password)
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
// }




// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium
//     // width: 600 // Thêm kích thước để đảm bảo bố cục hiển thị
//     // height: 800

//     // Backend {
//     //     id: backend // Thêm instance Backend
//     // }


//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1 * parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75 * parent.width
//         anchors.rightMargin: 0.05 * parent.width
//         anchors.topMargin: 0.03 * parent.height
//         font.pointSize: 18
//         icon.height: 0.06 * parent.height
//         icon.width: 0.06 * parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             loadingIndicator.running = true
//             loadingTimer.start() // Bật timer để giữ loading tối thiểu 2 giây
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             backend.scanWifi()
//         }
//     }

//     // Timer để giữ BusyIndicator hiển thị tối thiểu 2 giây
//     Timer {
//         id: loadingTimer
//         interval: 2000 // 2 giây
//         repeat: false
//         onTriggered: {
//             if (backend.wifiList.length > 0) { // Chỉ tắt nếu đã có danh sách
//                 loadingIndicator.running = false
//             }
//         }
//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15

//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight
//                         }

//                         Button {
//                             id: connectButton
//                             property bool isConnected: backend.connectionStatus === "Connected to " + modelData
//                             text: isConnected ? "Ngắt kết nối" : "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             onClicked: {
//                                 if (isConnected) {
//                                     console.log("Disconnecting from SSID:", modelData)
//                                     backend.disconnectWifi(modelData)
//                                 } else {
//                                     console.log("Clicked Connect for SSID:", modelData)
//                                     wifiPasswordDialog.showDialog_pass(modelData)
//                                 }
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//         }

//         BusyIndicator {
//             id: loadingIndicator
//             anchors.centerIn: parent
//             running: false
//             visible: true
//             clip: false
//             width: 100 // Tăng kích thước để dễ thấy
//             height: 100
//             z: 1
//             Rectangle {
//                 anchors.fill: parent
//                 color: "gray"
//                 radius: 10
//                 opacity: 0.5
//                 visible: loadingIndicator.running // Chỉ hiển thị khi chạy
//             }
//         }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible
//                         if (isVisible) {
//                             icon.source = "asset/view.png"
//                             passwordField.echoMode = TextInput.Normal
//                         } else {
//                             icon.source = "asset/hide.png"
//                             passwordField.echoMode = TextInput.Password
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
//             backend.connectToWifi(selectedSSID, password)
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
    
//     Connections {
//         target: backend
//         function onWifiListChanged() {
//             loadingTimer.stop() // Dừng timer khi tìm kiếm xong
//             loadingIndicator.running = false
//             console.log("LoadingIndicator running:", loadingIndicator.running)
//             console.log("Wi-Fi scan completed:", backend.wifiList)
//         }
//         function onConnectionStatusChanged(status) {
//             console.log("Connection status updated:", status)
//         }
//     }
// }





// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium

//     Connections {
//         target: backend
//         function onWifiListChanged() {
//             loadingIndicator.running = false // Tắt animation khi tìm kiếm xong
//             console.log(loadingIndicator.running)
//             console.log("Wi-Fi scan completed:", backend.wifiList)
//         }
//         function onConnectionStatusChanged(status) {
//             console.log("Connection status updated:", status)
//         }
//     }

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1 * parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75 * parent.width
//         anchors.rightMargin: 0.05 * parent.width
//         anchors.topMargin: 0.03 * parent.height
//         font.pointSize: 18
//         icon.height: 0.06 * parent.height
//         icon.width: 0.06 * parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             loadingIndicator.running = true // Bật animation loading
//             console.log(loadingIndicator.running)
//             backend.scanWifi()
//         }
//     }



//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15

//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight
//                         }

//                         Button {
//                             id: connectButton
//                             property bool isConnected: backend.connectionStatus === "Connected to " + modelData
//                             text: isConnected ? "Ngắt kết nối" : "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             onClicked: {
//                                 if (isConnected) {
//                                     console.log("Disconnecting from SSID:", modelData)
//                                     backend.disconnectWifi(modelData) // Gọi hàm ngắt kết nối
//                                 } else {
//                                     console.log("Clicked Connect for SSID:", modelData)
//                                     wifiPasswordDialog.showDialog_pass(modelData)
//                                 }
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//         }
//         // Animation loading đặt trên cùng
            // BusyIndicator {
            //     id: loadingIndicator
            //     anchors.centerIn: parent
            //     running: false
            //     visible: true
            //     width: 100 // Tăng kích thước để dễ thấy
            //     height: 100
            //     z: 1
            //     Rectangle {
            //         anchors.fill: parent
            //         color: "gray"
            //         radius: 10
            //         opacity: 0.5
            //         visible: loadingIndicator.running // Chỉ hiển thị khi chạy
            //     }
            // }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible
//                         if (isVisible) {
//                             icon.source = "asset/view.png"
//                             passwordField.echoMode = TextInput.Normal
//                         } else {
//                             icon.source = "asset/hide.png"
//                             passwordField.echoMode = TextInput.Password
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
//             backend.connectToWifi(selectedSSID, password)
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
// }







/////////////////////////////////////
// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height * 0.05
//         font.pixelSize: parent.height * 0.06
//         horizontalAlignment: Text.AlignHCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 20 // Tăng khoảng cách
//         font.pixelSize: 24
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 0.1*parent.height
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 0.75*parent.width
//         anchors.rightMargin: 0.05*parent.width
//         anchors.topMargin: 0.03*parent.height
//         font.pointSize: 18
//         icon.height: 0.06*parent.height
//         icon.width: 0.06*parent.height
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             backend.scanWifi()
//         }
//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: _text.bottom
//         anchors.bottom: parent.bottom
//         anchors.leftMargin: parent.width * 0.032
//         anchors.rightMargin: parent.width * 0.032
//         anchors.topMargin: 20
//         anchors.bottomMargin: parent.height * 0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             model: backend.wifiList
//             clip: true

//             delegate: Item {
//                 id: _item
//                 width: wifiListView.width // Giữ nguyên chiều rộng của ListView
//                 height: 65

//                 ColumnLayout {
//                     anchors.fill: parent
//                     spacing: 0

//                     RowLayout {
//                         Layout.fillWidth: true
//                         Layout.fillHeight: true
//                         Layout.margins: 15 // Thay anchors.leftMargin và rightMargin bằng Layout.margins
                        
//                         Text {
//                             text: modelData
//                             font.pixelSize: 16
//                             verticalAlignment: Text.AlignVCenter
//                             Layout.fillWidth: true
//                             Layout.alignment: Qt.AlignVCenter
//                             elide: Text.ElideRight // Cắt bớt văn bản nếu quá dài
//                         }

//                         Button {
//                             text: "Kết nối"
//                             highlighted: true
//                             Layout.preferredHeight: 40
//                             Layout.alignment: Qt.AlignVCenter
//                             // onClicked: wifiPasswordDialog.open(modelData)
//                             onClicked: {
//                                 console.log("Clicked Connect for SSID:", modelData) // Debug sự kiện
//                                 wifiPasswordDialog.showDialog_pass(modelData)
//                             }
//                         }
//                     }

//                     Rectangle {
//                         Layout.fillWidth: true
//                         height: 2
//                         color: "#cccccc"
//                         visible: index < wifiListView.count - 1
//                     }
//                 }
//             }
//             // Text {
//             //     text: backend.connectionStatus
//             //     color: "green"
//             //     anchors.bottom: parent.bottom
//             //     anchors.horizontalCenter: parent.horizontalCenter
//             //     anchors.bottomMargin: 10
//             // }
//         }
//     }

//     Dialog {
//         id: wifiPasswordDialog
//         title: "Nhập mật khẩu Wi-Fi"
//         modal: true
//         // Bỏ standardButtons vì sẽ thay thế bằng footer
//         y: Qt.inputMethod.visible ? parent.height * 0.1 : parent.height / 2 - height / 2
//         x: parent.width / 2 - width / 2
//         property string selectedSSID: ""

//         onOpened: {
//             console.log("Dialog opened for SSID:", selectedSSID)
//             passwordField.text = ""
//         }

//         function showDialog_pass(ssid) {
//             selectedSSID = ssid || ""
//             console.log("Opening dialog for SSID:", selectedSSID)
//             wifiPasswordDialog.open()
//         }

//         ColumnLayout {
//             spacing: 10
//             Text {
//                 text: "SSID: " + wifiPasswordDialog.selectedSSID
//                 font.bold: true
//             }
//             Rectangle {
//                 id: rectangle_password
//                 width: 308
//                 height: 46
//                 color: "#ffffff"
//                 radius: 10

//                 TextInput {
//                     id: passwordField
//                     x: 8
//                     y: 0
//                     width: 248
//                     height: 46
//                     color: "#000000"
//                     font.pixelSize: 14
//                     horizontalAlignment: Text.AlignLeft
//                     verticalAlignment: Text.AlignVCenter
//                     Layout.fillWidth: false
//                     Layout.fillHeight: false
//                     readOnly: false
//                     passwordCharacter: "*"
//                     cursorVisible: false
//                     inputMask: ""
//                     mouseSelectionMode: TextInput.SelectCharacters
//                     echoMode: TextInput.Password
//                     font.italic: false
//                     font.bold: false
//                     clip: true
//                 }

//                 RoundButton {
//                     id: check_pass_button
//                     width: 46
//                     height: 46
//                     text: ""
//                     icon.source: "asset/hide.png"
//                     Layout.fillHeight: true
//                     Layout.fillWidth: false
//                     Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
//                     x: 262
//                     y: 0
//                     property bool isVisible: false

//                     onClicked: {
//                         isVisible = !isVisible;
//                         if (isVisible) {
//                             icon.source = "asset/view.png";
//                             passwordField.echoMode = TextInput.Normal;
//                         } else {
//                             icon.source = "asset/hide.png";
//                             passwordField.echoMode = TextInput.Password;
//                         }
//                     }
//                 }
//             }
//         }

//         footer: DialogButtonBox {
//             Button {
//                 text: "Đồng ý"
//                 highlighted: true // Văn bản cho nút OK
//                 DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole // Vai trò là Accept
//             }
//             Button {
//                 text: "Hủy"
//                 highlighted: true // Văn bản cho nút Cancel
//                 DialogButtonBox.buttonRole: DialogButtonBox.RejectRole // Vai trò là Reject
//             }
//         }

//         onAccepted: {
//             var password = passwordField.text || ""
//             console.log("Connecting to", selectedSSID, "with password:", password)
//             backend.connectToWifi(selectedSSID, password)
//         }

//         onRejected: {
//             console.log("Dialog cancelled for SSID:", selectedSSID)
//         }
//     }
// }









    // Text {
    //     id: status_header
    //     text: qsTr("Wi-Fi")
    //     anchors.top: parent.top
    //     anchors.topMargin: parent.height*0.05
    //     font.pixelSize: parent.height*0.06
    //     horizontalAlignment: Text.AlignHCenter
    //     verticalAlignment: Text.AlignVCenter
    //     anchors.horizontalCenter: parent.horizontalCenter
    //     font.bold: true
    // }

    // Text {
    //     id: _text
    //     text: qsTr("Mạng khả dụng:")
    //     anchors.left: parent.left
    //     anchors.top: status_header.bottom
    //     anchors.leftMargin: 30
    //     anchors.topMargin: 2
    //     font.pixelSize: 18
    //     horizontalAlignment: Text.AlignHCenter
    //     verticalAlignment: Text.AlignVCenter
    //     font.bold: true
    // }

    // RoundButton {
    //     id: roundButton
    //     height: 52
    //     text: "Tìm kiếm"
    //     anchors.left: parent.left
    //     anchors.right: parent.right
    //     anchors.top: parent.top
    //     anchors.leftMargin: 471
    //     anchors.rightMargin: 21
    //     anchors.topMargin: 15
    //     icon.source: "images/search_wireless.png"
    //     font.bold: true
    //     flat: false
    //     highlighted: true
    //     icon.color: "#dd000000"
    //     display: AbstractButton.TextBesideIcon
    //     onClicked: {
    //         console.log("Scan Wi-Fi")
    //         backend.scanWifi()
    //     }

    // }

    // Rectangle {
    //     id: rectangle_wifi_list
    //     color: "#e2e2e2"
    //     radius: 10
    //     anchors.fill: parent
    //     anchors.leftMargin: parent.width*0.032
    //     anchors.rightMargin: parent.width*0.032
    //     anchors.topMargin: parent.height*0.2
    //     anchors.bottomMargin: parent.height*0.065

    //     ListView {
    //         id: wifiListView
    //         Layout.fillWidth: true
    //         Layout.fillHeight: true
    //         model: backend.wifiList

    //         delegate: Item {
    //             width: wifiListView.width
    //             height: 50

    //             RowLayout {
    //                 anchors.fill: parent
    //                 spacing: 10

    //                 Text {
    //                     text: modelData
    //                     font.pixelSize: 16
    //                     Layout.fillWidth: true
    //                 }

    //                 Button {
    //                     text: "Connect"
    //                     onClicked: wifiPasswordDialog.open(modelData)
    //                 }
    //             }
    //         }
    //     }

    //     Text {
    //         text: backend.connectionStatus
    //         color: "green"
    //         Layout.alignment: Qt.AlignHCenter
    //     }
    // }
    // Dialog {
    //     id: wifiPasswordDialog
    //     title: "Enter Wi-Fi Password"
    //     modal: true
    //     standardButtons: Dialog.Ok | Dialog.Cancel

    //     property string selectedSSID: ""

    //     onOpened: {
    //         passwordField.text = ""
    //     }

    //     function open(ssid) {
    //         selectedSSID = ssid
    //         open()
    //     }

    //     ColumnLayout {
    //         spacing: 10
    //         anchors.fill: parent

    //         Text {
    //             text: "SSID: " + wifiPasswordDialog.selectedSSID
    //             font.bold: true
    //         }

    //         TextField {
    //             id: passwordField
    //             echoMode: TextInput.Password
    //             placeholderText: "Enter password"
    //         }
    //     }

    //     onAccepted: {
    //         backend.connectToWifi(selectedSSID, passwordField.text)
    //     }
    // }




// import QtQuick
// import QtQuick.Controls
// import RosQML2 1.0
// import QtQuick.Layouts

// Rectangle {
//     id: wifi_setting_page
//     property string status_update_info: ""
//     radius: Constants.borderRadiusMedium

//     // Connections {
//     //     target: backend
//     //     onUpdateStatusChanged: {
//     //         status_update_info += backend.updateStatus;
//     //     }
//     // }

//     Text {
//         id: status_header
//         text: qsTr("Wi-Fi")
//         anchors.top: parent.top
//         anchors.topMargin: parent.height*0.05
//         font.pixelSize: parent.height*0.06
//         horizontalAlignment: Text.AlignHCenter
//         verticalAlignment: Text.AlignVCenter
//         anchors.horizontalCenter: parent.horizontalCenter
//         font.bold: true
//     }

//     Text {
//         id: _text
//         text: qsTr("Mạng khả dụng:")
//         anchors.left: parent.left
//         anchors.top: status_header.bottom
//         anchors.leftMargin: 30
//         anchors.topMargin: 2
//         font.pixelSize: 18
//         horizontalAlignment: Text.AlignHCenter
//         verticalAlignment: Text.AlignVCenter
//         font.bold: true
//     }

//     RoundButton {
//         id: roundButton
//         height: 52
//         text: "Tìm kiếm"
//         anchors.left: parent.left
//         anchors.right: parent.right
//         anchors.top: parent.top
//         anchors.leftMargin: 471
//         anchors.rightMargin: 21
//         anchors.topMargin: 15
//         icon.source: "images/search_wireless.png"
//         font.bold: true
//         flat: false
//         highlighted: true
//         icon.color: "#dd000000"
//         display: AbstractButton.TextBesideIcon
//         onClicked: {
//             console.log("Scan Wi-Fi")
//             backend.scanWifi()
//         }

//     }

//     Rectangle {
//         id: rectangle_wifi_list
//         color: "#e2e2e2"
//         radius: 10
//         anchors.fill: parent
//         anchors.leftMargin: parent.width*0.032
//         anchors.rightMargin: parent.width*0.032
//         anchors.topMargin: parent.height*0.2
//         anchors.bottomMargin: parent.height*0.065

//         ListView {
//             id: wifiListView
//             anchors.fill: parent
//             highlightRangeMode: ListView.NoHighlightRange

//             model: ListModel {
//                 ListElement { ssid: "Network 1" }
//                 ListElement { ssid: "Network 2" }
//                 ListElement { ssid: "Network 3" }
//             }

//             delegate: Item {
//                 width: wifiListView.width
//                 height: 50

//                 Text {
//                     text: model.ssid
//                     anchors.verticalCenter: parent.verticalCenter
//                     anchors.left: parent.left
//                     anchors.leftMargin: 10
//                 }
//             }
//         }
//     }

// }


