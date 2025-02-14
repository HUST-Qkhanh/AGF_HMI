import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import RosQML2

Item {
    id: root
    clip: true

    signal addNew

    Rectangle {
        id: rectangle
        color: Constants.secondaryLightColor
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height * 0.3

        Text {
            text: qsTr("Pallet trên băng tải")
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pointSize: 0.3 * height
        }
    }

    RowLayout {
        id: rowLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: rectangle.bottom
        anchors.bottom: horizontalScrollBar.top
        anchors.margins: 10

        Button {
            id: button
            // radius: 5
            text: qsTr("Thêm")
            flat: false
            font.pointSize: height * 0.1
            display: AbstractButton.TextUnderIcon
            icon.height: height * 0.5
            icon.width: height * 0.5
            icon.source: "asset/add_square_fill.svg"
            highlighted: false
            rightInset: 0
            leftInset: 0
            bottomInset: 0
            topInset: 0
            padding: 0
            rightPadding: 0
            leftPadding: 0
            bottomPadding: 0
            topPadding: 0
            Layout.preferredWidth: height
            Layout.fillHeight: true
            onClicked: root.addNew()
            background: Rectangle {
                radius: Constants.borderRadiusSmall
                color: Constants.primaryLightColor
                border.width: 0
            }
        }

        ScrollView {
            id: scrollView
            Layout.fillWidth: true
            Layout.fillHeight: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff

            ListView {
                id: listView
                interactive: true
                spacing: 10
                flickableDirection: Flickable.HorizontalFlick
                model: backend.pQueueListModel
                orientation: ListView.Horizontal
                contentWidth: contentItem.width
                Layout.fillHeight: true
                visible: backend.pQueueListModel.length > 0
                property real savedPosition: 0
                snapMode: ListView.SnapOneItem
                pixelAligned: true
                layoutDirection: Qt.LeftToRight
                clip: true

                function saveScrollPosition() {
                    savedPosition = contentX;
                }

                function restoreScrollPosition() {
                    contentX = savedPosition;
                }

                delegate: DraggableItem {
                    Rectangle {
                        id: boxItem
                        width: height
                        height: listView.height
                        color: "#ffffff"
                        radius: Constants.borderRadiusSmall
                        clip: true

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10

                            Text {
                                text: modelData["Merchandise"]
                                horizontalAlignment: Text.AlignHCenter
                                clip: true
                                font.pointSize: 45 * listView.height / 425
                                Layout.fillWidth: true
                            }
                            Text {
                                text: modelData["queue"]
                                horizontalAlignment: Text.AlignHCenter
                                clip: true
                                font.pointSize: 45 * listView.height / 425
                                Layout.fillWidth: true
                            }
                        }

                        Component.onCompleted: {
                            // console.log("model data: " + modelData);

                            var type = modelData["pallet_type"] !== null ? +modelData["pallet_type"] : null;

                            console.log("type pallet view : " + type);

                            switch (type) {
                            case 0:
                                boxItem.color = "#ffeb3b";
                                break;
                            case 1:
                                boxItem.color = "#ff9800";
                                break;
                            case 3:
                                boxItem.color = "#2196f3";
                                break;
                            case 2:
                                boxItem.color = "#4caf50";
                                break;
                            default:
                                boxItem.color = "#EA4335";
                                break;
                            }
                        }
                    }

                    draggedItemParent: root

                    onMoveItemRequested: backend.switchDocs(from, to)
                    onItemClicked: {
                        console.log("request for:", modelData["queue"]);
                        page1.queuePalletRequest(modelData["queue"]);
                    }
                }

                onModelChanged: {
                    restoreScrollPosition();  // Restore scroll position after data changes
                }
            }
        }
    }

    ScrollBar {
        id: horizontalScrollBar
        orientation: Qt.Horizontal
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        policy: ScrollBar.AlwaysOn
        size: listView.width / listView.contentWidth
        position: listView.contentX / listView.contentWidth
        onPositionChanged: listView.contentX = position * listView.contentWidth
    }

    // Automatically reload the view when data changes
    Connections {
        target: backend
        onPQueueListModelChanged: {
            listView.saveScrollPosition();
            // listView.model = backend.pQueueListModel;
            listView.restoreScrollPosition();
            // console.log("empty view: " + backend.pQueueListModel.length);
            if (modelData && modelData.length > 0) {
                listView.visible = true;
            } else {
                ListView.visible = false;
            }
        }
    }
}
