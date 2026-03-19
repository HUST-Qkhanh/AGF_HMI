import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: language_page
    property string status_update_info: ""
    property bool initialized: false
    radius: 10
    // Định nghĩa hàm cập nhật ComboBox từ backend
    function updateComboBox() {
        var langCode = backend.currentLanguage;
        console.log("updateComboBox " + langCode);
        if (langCode === "vi") comboBox.currentIndex = 0;
        else if (langCode === "en") comboBox.currentIndex = 1;
        else if (langCode === "ja") comboBox.currentIndex = 2;
        console.log("idComboBox " + comboBox.currentIndex);
    }

    // Lắng nghe sự kiện `languageChanged` để cập nhật lại ComboBox nếu có thay đổi
    Connections {
        target: backend
        onLanguageChanged: updateComboBox();
    }
    Text {
        id: status_header
        text: qsTr("Ngôn ngữ")
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.05
        font.pixelSize: parent.height * 0.08
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenter: parent.horizontalCenter
        font.bold: true
    }

    Rectangle {
        id: rectangle
        width: parent.width * 0.4
        height: parent.height * 0.15
        color: "#9ffbff"
        radius: 10
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.2
        anchors.horizontalCenter: parent.horizontalCenter

        ComboBox {
            id: comboBox
            anchors.fill: parent
            font.pointSize: parent.height * 0.25
            model: [qsTr("Tiếng Việt"), qsTr("Tiếng Anh"), qsTr("Tiếng Nhật")]

            // Chọn đúng ngôn ngữ hiện tại khi load trang
            Component.onCompleted: {
                updateComboBox();
                initialized = true; // Chỉ cho phép xử lý sự kiện sau khi đã khởi tạo
            }

            onCurrentIndexChanged: {
                if (!initialized) return; // Bỏ qua sự kiện khi chưa khởi tạo xong
                var langCode = currentIndex === 0 ? "vi" :
                            currentIndex === 1 ? "en" : "ja";
                backend.setLanguage(langCode);
                    // Cập nhật ngôn ngữ ngay lập tức
                Qt.locale(langCode);
            }
        }


    }
}
