
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    visible: true
    width: 400
    height: 600
    title: "Wi-Fi Settings"

    ColumnLayout {
        anchors.fill: parent
        spacing: 20

        Text {
            text: "Wi-Fi Networks"
            font.bold: true
            font.pixelSize: 20
            Layout.alignment: Qt.AlignHCenter
        }

        Button {
            text: "Scan Wi-Fi"
            Layout.alignment: Qt.AlignHCenter
            onClicked: wifiManager.scanWifi()
        }

        ListView {
            id: wifiListView
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: wifiManager.wifiList

            delegate: Item {
                width: wifiListView.width
                height: 50

                RowLayout {
                    anchors.fill: parent
                    spacing: 10

                    Text {
                        text: modelData
                        font.pixelSize: 16
                        Layout.fillWidth: true
                    }

                    Button {
                        text: "Connect"
                        onClicked: wifiPasswordDialog.open(modelData)
                    }
                }
            }
        }

        Text {
            text: wifiManager.connectionStatus
            color: "green"
            Layout.alignment: Qt.AlignHCenter
        }
    }

    Dialog {
        id: wifiPasswordDialog
        title: "Enter Wi-Fi Password"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        property string selectedSSID: ""

        onOpened: {
            passwordField.text = ""
        }

        function open(ssid) {
            selectedSSID = ssid
            open()
        }

        ColumnLayout {
            spacing: 10
            anchors.fill: parent

            Text {
                text: "SSID: " + wifiPasswordDialog.selectedSSID
                font.bold: true
            }

            TextField {
                id: passwordField
                echoMode: TextInput.Password
                placeholderText: "Enter password"
            }
        }

        onAccepted: {
            wifiManager.connectToWifi(selectedSSID, passwordField.text)
        }
    }
}