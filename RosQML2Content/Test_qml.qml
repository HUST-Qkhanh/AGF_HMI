import QtQuick
import QtQuick.Controls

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
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 10

        Text {
            text: qsTr("Xác nhận đăng xuất?")
            font.pixelSize: 16
            color: "#ffffff"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Row {
            spacing: 10
            anchors.horizontalCenter: parent.horizontalCenter

            Button {
                id: agreeButton
                text: qsTr("Đồng ý")
                onClicked: {
                    console.log("Người dùng đồng ý đăng xuất")
                    closeTimer.start() // Bắt đầu bộ đếm thời gian để đóng popup
                }
            }

            Button {
                id: exitButton
                text: qsTr("Thoát")
                onClicked: {
                    console.log("Người dùng thoát")
                    logoutPopup.close() // Đóng popup ngay lập tức
                }
            }
        }
    }
}
