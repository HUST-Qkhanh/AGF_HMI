import QtQuick 6.2
import QtQuick.Controls 6.2
import QtQuick.Layouts 6.2
import RosQML2

// import QtQuick3D.AssetUtils

Item {
    id: grid_queue
    width: 600
    height: 300
    visible: true

    property alias _id: _Id_.text
    property alias _merchandise: _Merchandise_.text
    property alias _count: _Count_.text
    property alias _height: _height_.text
    property alias _width: _width_.text
    property alias _length: _length_.text
    property alias _palletType: _pallet_type_.text
    // Alias để lấy giá trị dạng chuỗi
    // property alias _palletType: _pallet_type_.currentValue
    property alias _palletInfo: _pallet_info_.text

    property string jsonQueue: ''

    /*

                             _        __          ___                                            _
    ___ _ __ _ __ ___  _ __ (_)_ __  / _| ___    ( _ )     ___ _ __ _ __ ___  _ __  ___ ___   __| | ___
   / _ \ '__| '__/ _ \| '__|| | '_ \| |_ / _ \   / _ \/\  / _ \ '__| '__/ _ \| '__|/ __/ _ \ / _` |/ _ \
  |  __/ |  | | | (_) | |   | | | | |  _| (_) | | (_>  < |  __/ |  | | | (_) | |  | (_| (_) | (_| |  __/
   \___|_|  |_|  \___/|_|___|_|_| |_|_|  \___/   \___/\/  \___|_|  |_|  \___/|_|___\___\___/ \__,_|\___|
                       |_____|                                                |_____|

*/

    // property string errorAdd_code: ""
    // property string errorSave_code: ""
    // property string ErrorDelete_code: ""
    // property string errorAdd_info: ""
    // property string errorSave_info: ""
    // property string errorDelete_info: ""

    /*

/*

       _                   _
   ___(_) __ _ _ __   __ _| |___
  / __| |/ _` | '_ \ / _` | / __|
  \__ \ | (_| | | | | (_| | \__ \
  |___/_|\__, |_| |_|\__,_|_|___/
         |___/

*/

    // signal showConfirm(int type, string info)
    // signal addQueueDB(string jsonPallet)
    // signal removeQueueDB(string jsonFilter)
    // signal saveQueueDB(string jsonPallet)
    signal searchModel(string merchandise, string count)

    /*    __                  _   _
   / _|_   _ _ __   ___| |_(_) ___  _ __
  | |_| | | | '_ \ / __| __| |/ _ \| '_ \
  |  _| |_| | | | | (__| |_| | (_) | | | |
  |_|  \__,_|_| |_|\___|\__|_|\___/|_| |_|


*/

    function clearTextFields() {
        _merchandise = qsTr("");
        _count = qsTr("");
        _height = qsTr("");
        _width = qsTr("");
        _length = qsTr("");
        _palletType = qsTr("");
        _id = qsTr("");
    }
    //TODO:TESTED
    function updateQueuePallet(jsonStr) {
        var jsonObj = JSON.parse(jsonStr); // Parse the JSON string into a JavaScript object
        console.log("jsonObj: " + jsonStr);
        // Update the text fields with parsed data
        _merchandise = jsonObj.Merchandise ?? "";
        _count = jsonObj.Count ?? "";
        _height = jsonObj.height ?? "";
        _width = jsonObj.width ?? "";
        _length = jsonObj.length ?? "";
        _palletType = jsonObj.pallet_type ?? "";
        _id = jsonObj.queue ?? "";
        _palletInfo = jsonObj.PalletInfo ?? "";
        console.log("queue_id: " + jsonObj.queue);
    }

    function updateQueueSeekPallet(jsonStr) {
        var jsonObj = JSON.parse(jsonStr); // Parse the JSON string into a JavaScript object
        console.log("jsonObj: " + jsonStr);
        if (jsonObj) {
            _height = jsonObj.height ?? "";
            _width = jsonObj.width ?? "";
            _length = jsonObj.length ?? "";
            _palletType = jsonObj.pallet_type ?? "";
            // _id = jsonObj.queue ?? "";
        } else {
            console.error("jsonObj is null or undefined");
            // Assign default values if necessary
            _height = "";
            _width = "";
            _length = "";
            _palletType = "";
            // _id = "";
        }
    }

    //TODO: TESTED
    function addQueuePallet() {
        if (_merchandise !== "" && _count !== "" && _id !== "") {
            var jsonObject = {
                "Id": "3",
                "Model": _merchandise,
                "Merchandise": _merchandise,
                "Count": _count,
                "queue": +_id,
                "PalletInfo": _palletInfo,
                "NameModel": "GX6050",
                "Destination": "",
                "ZoneId": "1",
                "ColumnId": "1",
                "LocationId": "1"
            };
            backend.addDataQueue(JSON.stringify(jsonObject, null, 2));
        } else {
            confirmShow.info_text = qsTr("Vui lòng nhập các trường bắt buộc");
            confirmShow.header_type = 3;
            statusIndicate.open();
        }
    }
    //TODO: TESTED
    function deleteQueuePallet(queueId) {
        if (_id !== "") {
            backend.deleteDataQueue(_id);
        } else {
            confirmShow.info_text = qsTr("Trường vị trí trống");
            confirmShow.header_type = 3;
            statusIndicate.open();
        }
    }
    //TODO: TESTED
    function saveQueuePallet(queueId) {
        if (_merchandise !== "" && _count !== "" && _id !== "") {
            var jsonObject = {
                "Id": 3,
                "Model": _merchandise,
                "Merchandise": _merchandise,
                "Count": _count,
                "queue": _id,
                "PalletInfo": _palletInfo,
                "NameModel": "",
                "Destination": "",
                "ZoneId": 1,
                "ColumnId": 1,
                "LocationId": 1
            };
            backend.saveDataQueue(JSON.stringify(jsonObject, null, 2));
        } else {
            console.log("Error save to queue");
            console.log("Please input required fields");
            confirmShow.info_text = qsTr("Vui lòng nhập các trường bắt buộc");
            confirmShow.header_type = 3;
            // statusIndicate.open();
        }
    }

    function getQueuePallet() {
        var jsonQueue = backend.fetchedQueueJson;
        console.log("Fetched queue json:" + jsonQueue);
        updateQueuePallet(jsonQueue);
    }

    function getQueueSeekPallet() {
        var jsonQueue = backend.queueSeekModel;
        console.log("Seeked queue json:" + jsonQueue);
        updateQueueSeekPallet(jsonQueue);
    }

    /*

                                   _   _
    ___ ___  _ __  _ __   ___  ___| |_(_) ___  _ __  ___
   / __/ _ \| '_ \| '_ \ / _ \/ __| __| |/ _ \| '_ \/ __|
  | (_| (_) | | | | | | |  __/ (__| |_| | (_) | | | \__ \
   \___\___/|_| |_|_| |_|\___|\___|\__|_|\___/|_| |_|___/


*/
    Component.onCompleted: {
        clearTextFields();
        getQueuePallet();
    }

    //TODO: connection for updating dataview when cell is pressed
    Connections {
        target: backend
        onQueueJsonChanged: {
            getQueuePallet();
        }
        onQueueSeekChanged: {
            getQueueSeekPallet();
        }

        onQueueJsonAdded: {
            confirmShow.info_text = qsTr("Đã thêm vào hàng đợi");
            confirmShow.header_type = 4;
            statusIndicate.open();
        }
        onQueueJsonDeleted: {
            confirmShow.info_text = qsTr("Đã xóa khỏi hàng đợi");
            confirmShow.header_type = 4;
            statusIndicate.open();
        }
        onQueueJsonEdited: {
            confirmShow.info_text = qsTr("Đã lưu pallet thành công");
            confirmShow.header_type = 4;
            statusIndicate.open();
        }
        //TODO: update curent popup view when data is changed
    }

    //NOTE: Handle the action when button is pressed
    Connections {
        target: userPopup
        onPopupLoaded: {
            clearTextFields();
        }
        onAddDataRequest: {
            console.log("queue get add request");
            addQueuePallet();
        }
        onSaveDataRequest: {
            console.log("queue get save request");
            saveQueuePallet();
        }
        onDeleteDataRequest: {
            console.log("queue get remove request");
            deleteQueuePallet();
        }
    }

    /*

   _____ _     _____ __  __ _____ _   _ _____ ____
  | ____| |   | ____|  \/  | ____| \ | |_   _/ ___|
  |  _| | |   |  _| | |\/| |  _| |  \| | | | \___ \
  | |___| |___| |___| |  | | |___| |\  | | |  ___) |
  |_____|_____|_____|_|  |_|_____|_| \_| |_| |____/


*/

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        propagateComposedEvents: false
        preventStealing: true
        onClicked: {
            console.log("out: ");

            _Merchandise_.focus = false;
            _Count_.focus = false;
            _pallet_info_.focus = false;

            flickable.interactive = false;
            flickable.clip = false;
            flickable.contentY = 0;
            Qt.inputMethod.hide()
        }

        ColumnLayout {
            id: columnLayout
            anchors.left: flickable.right
            anchors.right: parent.right
            anchors.top: flickable.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: 0
            anchors.bottomMargin: 25
            Image {
                id: conveyorBelt
                visible: true
                horizontalAlignment: Image.AlignHCenter
                verticalAlignment: Image.AlignVCenter
                source: "asset/conveyor-belt.png"
                Layout.fillWidth: false
                sourceSize.height: 160
                sourceSize.width: 180
                mirror: false
                Layout.preferredWidth: parent.width * 0.8
                Layout.fillHeight: true
                Layout.topMargin: 0
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                Layout.bottomMargin: 0
                fillMode: Image.PreserveAspectFit
            }

            TextField {
                id: _Id_
                property real radius: 5
                // text: qsTr("")
                // font.pixelSize: 10 * _Merchandise_.height / 35
                // horizontalAlignment: Text.AlignHCenter
                // Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                // Layout.fillHeight: true
                // Layout.preferredWidth: parent.width * 0.5
                // Layout.maximumHeight: _Merchandise_.height

                // placeholderTextColor: Constants.textColorSecondary
                // placeholderText: qsTr("Position")
                // objectName: "_Id__"
                // property bool isBold: false
                // Layout.row: 1
                // // Layout.fillHeight: true
                // Layout.column: 0

                font.pixelSize: _pallet_type_.font.pixelSize
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                Layout.preferredHeight: _pallet_type_.height
                Layout.preferredWidth: 0.6 * _pallet_type_.width
                visible: true
                placeholderText: qsTr("Vị trí")
                placeholderTextColor: Constants.textColorSecondary
                inputMethodHints: Qt.ImhDigitsOnly
            }
        }

        Rectangle {
            id: rectangle
            height: 0.15 * parent.height
            color: Constants.secondaryColor
            radius: Constants.borderRadiusMedium
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 0
            anchors.rightMargin: 0
            Text {
                text: qsTr("Hàng đợi pallet")
                anchors.fill: parent
                font.pixelSize: parent.height * 0.3
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: "Ubuntu"
                font.bold: false
                clip: true
                Layout.row: 0
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.column: 0
            }
        }

        Flickable {
            id: flickable
            x: 6
            y: 187
            anchors.left: parent.left
            anchors.top: rectangle.bottom
            anchors.leftMargin: 6
            anchors.topMargin: 30
            interactive: false
            flickableDirection: Flickable.VerticalFlick
            bottomMargin: 0
            topMargin: 0
            rightMargin: 10
            leftMargin: 10
            width: parent_queue.width + 20
            height: Qt.inputMethod.visible ? 0.5 * parent_queue.height : parent_queue.height
            contentHeight: parent_queue.height
            contentWidth: parent_queue.width
            ScrollBar.vertical: ScrollBar {}

            GridLayout {
                id: parent_queue
                x: flickable.x
                y: 0
                width: 0.6 * grid_queue.width
                height: 0.6 * grid_queue.height
                layoutDirection: Qt.LeftToRight
                TextField {
                    id: _Merchandise_
                    objectName: "_Merchandise__"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    placeholderText: qsTr("Hàng hóa (*)")
                    placeholderTextColor: Constants.textColorSecondary
                    property bool isBold: false
                    property real radius: 5
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600
                    Layout.row: 1
                    Layout.column: 0
                    onEditingFinished: console.log("Editing finished. Final text:", text)
                    inputMethodHints: Qt.ImhPreferUppercase
                    onFocusChanged: if (focus) {
                                        flickable.interactive = true;
                                        flickable.clip = true;
                                        flickable.contentY = Math.max(0, y - 20);
                                    }
                }

                TextField {
                    id: _Count_
                    objectName: "_Count__"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    verticalAlignment: Text.AlignVCenter
                    Layout.fillWidth: true

                    placeholderText: qsTr("Số lượng (*)")
                    placeholderTextColor: Constants.textColorSecondary

                    text: qsTr("")
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600

                    property bool isBold: false
                    property real radius: 5
                    Layout.fillHeight: true
                    Layout.row: 3
                    Layout.column: 0
                    inputMethodHints: Qt.ImhFormattedNumbersOnly

                    onFocusChanged: if (focus) {
                                        flickable.interactive = true;
                                        flickable.clip = true;
                                        flickable.contentY = Math.max(0, y - 20);
                                    }
                }
                // TextField {
                //     id: _palletInfo_
                //     objectName: "_palletInfo__"
                //     font.pixelSize: 10 * _Merchandise_.height / 35
                //     verticalAlignment: Text.AlignVCenter
                //     Layout.fillWidth: true

                //     placeholderText: qsTr("Pallet Info")
                //     placeholderTextColor: Constants.textColorSecondary

                //     text: qsTr("")
                //     Layout.preferredWidth: 300 * grid_queue.width / 1000
                //     Layout.preferredHeight: 50 * grid_queue.height / 600

                //     property bool isBold: false
                //     property real radius: 5
                //     Layout.fillHeight: true
                //     Layout.row: 4
                //     Layout.column: 0

                //     /* background: Rectangle {
                //         anchors.fill: parent
                //         radius: 5
                //         border.color: "#3850ff"
                //     }*/
                // }
                TextField {
                    id: _height_
                    objectName: "_height__"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    Layout.fillWidth: true

                    placeholderText: qsTr("Chiều cao (mm)")
                    placeholderTextColor: Constants.textColorSecondary
                    text: qsTr("")
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600

                    property bool isBold: false
                    property real radius: 5
                    Layout.fillHeight: true
                    Layout.row: 1
                    Layout.column: 1

                    // readOnly: true
                    /* background: Rectangle {
                    anchors.fill: parent
                    radius: 5
                    border.color: "#3850ff"
                }*/
                }
                TextField {
                    id: _width_
                    objectName: "_width__"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    Layout.fillWidth: true

                    placeholderText: qsTr("Chiều rộng (m)")
                    placeholderTextColor: Constants.textColorSecondary
                    text: qsTr("")
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600

                    property bool isBold: false
                    property real radius: 5
                    Layout.fillHeight: true
                    Layout.row: 3
                    Layout.column: 1

                    // readOnly: true
                    /* background: Rectangle {
                    anchors.fill: parent
                    radius: 5
                    border.color: "#3850ff"
                }*/
                }
                TextField {
                    id: _length_
                    objectName: "_length__"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    Layout.fillWidth: true

                    placeholderText: qsTr("Chiều dài (m)")
                    placeholderTextColor: Constants.textColorSecondary
                    text: qsTr("")
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600

                    // readOnly: true
                    property bool isBold: false
                    property real radius: 5
                    Layout.fillHeight: true
                    Layout.row: 4
                    Layout.column: 1

                    /* background: Rectangle {
                    anchors.fill: parent
                    radius: 5
                    border.color: "#3850ff"
                }*/
                }
                TextField {
                    id: _pallet_type_
                    objectName: "_pallet_type"
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    Layout.fillWidth: true
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600
                    Layout.fillHeight: true
                    Layout.row: 5
                    Layout.column: 0

                    placeholderText: qsTr("Loại pallet (*)")
                    placeholderTextColor: Constants.textColorSecondary
                    property bool isBold: false
                    property real radius: 5

                    // Giá trị mặc định
                    text: ""

                    readOnly: true

                    onActiveFocusChanged: {
                        if (activeFocus) {
                            suggestionPopup.open()
                        }
                    }

                    // Popup chứa danh sách gợi ý
                    Popup {
                        id: suggestionPopup
                        x: 0
                        y: _pallet_type_.height
                        width: _pallet_type_.width
                        height: Math.min(4 * 30, contentHeight)

                        padding: 0

                        contentItem: ListView {
                            id: suggestionList
                            clip: true
                            implicitHeight: contentHeight
                            model: [
                                qsTr("0 (Pallet thấp)"),
                                qsTr("1 (Pallet cao)"),
                                qsTr("2 (Pallet kép)"),
                                qsTr("3 (Pallet đơn)")
                            ]

                            delegate: ItemDelegate {
                                width: parent.width
                                height: 30
                                text: modelData
                                // Đồng bộ highlighted với giá trị hiện tại của TextField
                                highlighted: _pallet_type_.text === modelData.charAt(0)

                                onClicked: {
                                    _pallet_type_.text = modelData.charAt(0)
                                    suggestionPopup.close()
                                    // Không cần đặt focus = false để giữ khả năng nhấp lại
                                }

                                background: Rectangle {
                                    color: highlighted ? "#cce5ff" : "white" // Màu xanh nhạt khi chọn
                                    border.color: "#d0d0d0" // Viền xám nhạt để ngăn cách
                                    border.width: 1
                                    radius: 3
                                }

                                contentItem: Text {
                                    text: modelData
                                    color: highlighted ? "#0078d4" : "black" // Màu chữ thay đổi khi chọn
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 8
                                }
                            }

                            ScrollBar.vertical: ScrollBar {}
                        }

                        background: Rectangle {
                            border.color: "#3850ff"
                            border.width: 1
                            radius: 5
                            color: "white"
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            _pallet_type_.forceActiveFocus()
                            suggestionPopup.open()
                            Qt.inputMethod.hide()
                        }
                    }
                }

                // TextField {
                //     id: _pallet_type_
                //     objectName: "_pallet_type"
                //     font.pixelSize: 10 * _Merchandise_.height / 35
                //     Layout.fillWidth: true

                //     placeholderText: qsTr("Loại pallet (*)")
                //     placeholderTextColor: Constants.textColorSecondary
                //     Layout.preferredWidth: 300 * grid_queue.width / 1000
                //     Layout.preferredHeight: 50 * grid_queue.height / 600

                //     // readOnly: true
                //     property bool isBold: false
                //     property real radius: 5
                //     Layout.fillHeight: true
                //     Layout.row: 5
                //     Layout.column: 0

                //     /* background: Rectangle {
                //     anchors.fill: parent
                //     radius: 5
                //     border.color: "#3850ff"
                // }*/
                // }
                RoundButton {
                    id: roundButton
                    radius: Constants.borderRadiusSmall
                    text: qsTr("Tìm kiếm")
                    font.pointSize: parent.height * 0.05
                    icon.source: "asset/search_light.svg"

                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.column: 1
                    Layout.row: 5
                    onClicked: backend.searchModel(_Merchandise_.text, _Count_.text)
                }

                TextField {
                    id: _pallet_info_
                    property real radius: 5
                    text: qsTr("")
                    font.pixelSize: 10 * _Merchandise_.height / 35
                    verticalAlignment: Text.AlignVCenter
                    placeholderTextColor: Constants.textColorSecondary
                    placeholderText: qsTr("Thông tin pallet (*)")
                    objectName: "_pallet_info__"
                    property bool isBold: false
                    Layout.row: 4
                    Layout.preferredWidth: 300 * grid_queue.width / 1000
                    Layout.preferredHeight: 50 * grid_queue.height / 600
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.column: 0
                    inputMethodHints: Qt.ImhPreferUppercase
                    onFocusChanged: if (focus) {
                                        flickable.interactive = true;
                                        flickable.clip = true;
                                        flickable.contentY = Math.max(0, y - 20);
                                    }
                }
            }
        }
    }
}
