import QtQuick
import QtQuick.Controls
import RosQML2 1.0
import QtQuick.Layouts

Rectangle {
    id: wifi_setting_page
    property string status_update_info: ""
    radius: Constants.borderRadiusMedium

    // Connections {
    //     target: backend
    //     onUpdateStatusChanged: {
    //         status_update_info += backend.updateStatus;
    //     }
    // }

    Text {
        id: status_header
        text: qsTr("Wi-Fi")
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05
        font.pixelSize: parent.height*0.06
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenter: parent.horizontalCenter
        font.bold: true
    }

    Text {
        id: _text
        text: qsTr("Mạng khả dụng:")
        anchors.left: parent.left
        anchors.top: status_header.bottom
        anchors.leftMargin: 30
        anchors.topMargin: 2
        font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: true
    }

    Switch {
        id: _switch
        x: 528
        y: 28
        width: 82
        anchors.right: parent.right
        anchors.top: status_header.top
        anchors.bottom: status_header.bottom
        anchors.rightMargin: parent.width*0.08
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        spacing: 0
        padding: 0
        leftPadding: 0
        topPadding: 0
        display: AbstractButton.IconOnly
    }

    Rectangle {
        id: rectangle_wifi_list
        color: "#e2e2e2"
        radius: 10
        anchors.fill: parent
        anchors.leftMargin: parent.width*0.032
        anchors.rightMargin: parent.width*0.032
        anchors.topMargin: parent.height*0.2
        anchors.bottomMargin: parent.height*0.065

        ListView {
            id: wifiListView
            anchors.fill: parent
            highlightRangeMode: ListView.NoHighlightRange

            model: ListModel {
                ListElement { ssid: "Network 1" }
                ListElement { ssid: "Network 2" }
                ListElement { ssid: "Network 3" }
            }

            delegate: Item {
                width: wifiListView.width
                height: 50

                Text {
                    text: model.ssid
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                }
            }
        }
    }

}
