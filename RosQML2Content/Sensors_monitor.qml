import QtQuick
import QtQuick.Controls
import RosQML2 1.0
import QtQuick.Layouts


Page {
    id: page_sensors
    Rectangle {
        id: sensors_monitor
        visible: true
        color: "#8ae234"
        radius: 10
        anchors.fill: parent
        anchors.margins: 6
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 6
        anchors.bottomMargin: 6

        RowLayout {
            id: rowLayout_header
            height: (35/480)*sensors_monitor.height
            anchors.rightMargin: (380/640)*sensors_monitor.width
            spacing: 0
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: parent.width*0.01
            }
            layoutDirection: Qt.LeftToRight


            Text {
                id: _text_monitor_sensor
                text: qsTr("Giám sát cảm biến")
                Layout.fillHeight: true
                font.pixelSize: Math.min(parent.width, parent.height) * 0.8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Layout.fillWidth: true
                font.bold: true
            }

            Image {
                id: image
                Layout.preferredHeight: (35/480)*sensors_monitor.height
                Layout.preferredWidth: (35/640)*sensors_monitor.width
                source: "images/sensor_icon.png"
                Layout.fillHeight: true
                Layout.fillWidth: true
                fillMode: Image.PreserveAspectFit
            }
        }


        RowLayout {
            id: rowLayout_data
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom
                topMargin: (50/480)*sensors_monitor.height
                bottomMargin: (20/480)*sensors_monitor.height
                leftMargin: 0
                rightMargin: 0
            }
            layoutDirection: Qt.LeftToRight

            Rectangle {
                id: rectangle_sensors
                anchors {
                    left: parent.left
                    right: parent.right
                    leftMargin: (20/640)*sensors_monitor.width
                    rightMargin: (350/640)*sensors_monitor.width
                }
                color: "#000000"
                radius: 10
                Layout.fillWidth: true
                Layout.fillHeight: true
                Text {
                    id: _text
                    x: 88
                    y: 0
                    width: 89
                    height: 25
                    color: "#16bd86"
                    text: qsTr("Cảm biến & Trạng thái I/O")
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: parent.height * 0.01
                    font.pixelSize: parent.height * 0.03
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.bold: true
                }


                Rectangle {
                    id: rectangle_value_sensor
                    y: 182
                    // y: 173
                    width: 0.5 * parent.width
                    height: 0.53 *parent.height
                    color: "#2e3436"
                    radius: 10
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 0.02 *parent.width
                    anchors.bottomMargin: 0.015 * parent.height

                    Text {
                        id: _text_header_sensor
                        color: "#ffffff"
                        text: qsTr("Cảm biến")
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 0
                        anchors.rightMargin: 0
                        anchors.topMargin: 0.015*parent.height
                        font.pixelSize: 0.045 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Text {
                        id: _text_sensor1
                        color: "#ffffff"
                        text: qsTr("Vị trí càng (đứng)")
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.leftMargin: 0.08*parent.width
                        anchors.topMargin: 0.12*parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }


                    Text {
                        id: _text_sensor2
                        color: "#ffffff"
                        text: qsTr("Vị trí càng (ngang)")
                        anchors.left: _text_sensor1.left
                        anchors.top: _text_sensor1.bottom
                        anchors.leftMargin: 0
                        anchors.topMargin: 0.03*parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }


                    Text {
                        id: _text_sesnor3
                        y: 58
                        color: "#ffffff"
                        text: qsTr("Fork angle sensor")
                        anchors.left: _text_sensor1.left
                        anchors.top: _text_sensor2.bottom
                        anchors.leftMargin: 0
                        anchors.topMargin: 0.03*parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Text {
                        id: _sensor1
                        x: 98
                        color: "#ffffff"
                        text: qsTr("412")
                        anchors.right: parent.right
                        anchors.top: _text_sensor1.top
                        anchors.rightMargin: 0.08*parent.width
                        anchors.topMargin: 0
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                    }


                    Text {
                        id: _sensor2
                        x: 109
                        color: "#ffffff"
                        text: qsTr("-120")
                        anchors.right: parent.right
                        anchors.top: _text_sensor2.top
                        anchors.rightMargin: 0.08*parent.width
                        anchors.topMargin: 0
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                    }


                    Text {
                        id: _sensor3
                        x: 115
                        y: 58
                        color: "#ffffff"
                        text: qsTr("None")
                        anchors.right: parent.right
                        anchors.top: _text_sesnor3.top
                        anchors.rightMargin: 0.08*parent.width
                        anchors.topMargin: 0
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Rectangle {
                    id: rectangle_io
                    width: (1-0.5-0.02*3)*parent.width
                    height: 0.53 *parent.height
                    color: "#000000"
                    radius: 10
                    border.color: "#16bd86"
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: 0.02 *parent.width
                    anchors.bottomMargin: 0.015 *parent.height


                    Rectangle {
                        id: rectangle_header_io
                        x: 27
                        y: -5
                        width: 0.3 * parent.width
                        height: 0.08 *parent.height
                        color: "#000000"
                        anchors.top: parent.top
                        anchors.topMargin: -0.08 *parent.height/2
                        anchors.horizontalCenterOffset: -1
                        Text {
                            id: _textIO
                            color: "#16bd86"
                            text: qsTr("I/O")
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 0.6 * parent.height
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        id: io_text1
                        color: "#ffffff"
                        text: qsTr("STOP BUTTON")
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.leftMargin: 0.1*parent.width
                        anchors.topMargin: 0.06*parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io1
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text1.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0

                    }

                    Text {
                        id: io_text2
                        color: "#ffffff"
                        text: qsTr("START BUTTON")
                        anchors.left: parent.left
                        anchors.top: io_text1.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io2
                        x: 82
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text2.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text3
                        color: "#ffffff"
                        text: qsTr("RESET BUTTON")
                        anchors.left: parent.left
                        anchors.top: io_text2.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io3
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text3.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text4
                        color: "#ffffff"
                        text: qsTr("EMG BUTTON")
                        anchors.left: parent.left
                        anchors.top: io_text3.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io4
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text4.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text5
                        color: "#ffffff"
                        text: qsTr("FORK SENSOR")
                        anchors.left: parent.left
                        anchors.top: io_text4.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io5
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text5.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text6
                        color: "#ffffff"
                        text: qsTr("PALLET SW")
                        anchors.left: parent.left
                        anchors.top: io_text5.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io6
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text6.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text7
                        color: "#ffffff"
                        text: qsTr("PALLET SENSOR")
                        anchors.left: parent.left
                        anchors.top: io_text6.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io7
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text7.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text8
                        color: "#ffffff"
                        text: qsTr("PARKING SENSOR")
                        anchors.left: parent.left
                        anchors.top: io_text7.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io8
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text8.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }

                    Text {
                        id: io_text9
                        color: "#ffffff"
                        text: qsTr("CONTROLL OLEI")
                        anchors.left: parent.left
                        anchors.top: io_text8.bottom
                        anchors.leftMargin: 0.1 * parent.width
                        anchors.topMargin: 0.04 * parent.height
                        font.pixelSize: 0.036 * parent.height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: io9
                        x: 83
                        width: parent.height * 0.05
                        height: parent.height * 0.05
                        color: "#a1a1a1"
                        radius: parent.height * 0.2 / 2
                        border.color: "#cecece"
                        anchors.verticalCenter: io_text9.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 0.15 * parent.width
                        anchors.verticalCenterOffset: 0
                    }
                }

                Rectangle {
                    id: rectangle_state
                    width: 0.9 * parent.width
                    height: 0.35 * parent.height
                    color: "#000000"
                    radius: 10
                    border.color: "#16bd86"
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.leftMargin: 0.02 *parent.width
                    anchors.topMargin: 0.08 * parent.height
                    anchors.horizontalCenter: parent.horizontalCenter

                    RowLayout {
                        id: rowLayout_state1
                        width: parent.width
                        height: parent.height * 0.3
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: 0
                        anchors.topMargin: 0.06*parent.height
                        spacing: parent.width * 0.03  // Khoảng cách giữa các hình chữ nhật

                        Item { Layout.fillWidth: true } // Giúp căn giữa các hình chữ nhật

                        // Hình chữ nhật 1
                        Rectangle {
                            id: rectangle_state1
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            width: 50
                            // height: 64
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            border.width: 1

                            Text {
                                id: _text2
                                // y: 41
                                color: "#ffffff"
                                text: qsTr("Phanh tay")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: parent.height * 0.05
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: handbrake
                                width: parent.height*0.5
                                height: parent.height*0.5
                                Layout.preferredHeight: width*0.8//(toolBar.height - 120) * 0.2
                                radius: Constants.borderRadiusSmall
                                text: qsTr("LOGOUT")
                                anchors.verticalCenter: parent.verticalCenter
                                enabled: true
                                highlighted: false
                                smooth: true
                                activeFocusOnTab: false
                                icon.cache: false
                                hoverEnabled: false
                                icon.color: "#a1a1a1"
                                anchors.horizontalCenter: parent.horizontalCenter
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
                                icon.source: "images/handbrake.png"
                                display: AbstractButton.IconOnly

                            }
                        }

                        // Hình chữ nhật 2
                        Rectangle {
                            id: rectangle_state2
                            width: 50
                            // height: 64
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Text {
                                id: _text3
                                x: -35
                                y: 35
                                color: "#ffffff"
                                text: qsTr("AUTO")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: auto_mode
                                x: -29
                                y: 10
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("LOGOUT")
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 0
                                anchors.horizontalCenterOffset: 0
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/steering.png"
                                icon.height: 500
                                icon.color: "#a1a1a1"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }

                        }

                        // Hình chữ nhật 3
                        Rectangle {
                            id: rectangle_state3
                            width: 50
                            // height: 64
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            RoundButton {
                                id: plc
                                x: -39
                                y: 10
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("LOGOUT")
                                anchors.verticalCenter: parent.verticalCenter
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/plc.png"
                                icon.height: 500
                                icon.color: "#a1a1a1"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.verticalCenterOffset: 0
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }

                            Text {
                                id: _text5
                                x: -33
                                y: 33
                                color: "#ffffff"
                                text: qsTr("PLC")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }

                        // Hình chữ nhật 4
                        Rectangle {
                            id: rectangle_state4
                            width: 50
                            // height: 64
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }
                        // Hình chữ nhật 4
                        Rectangle {
                            id: rectangle_state5
                            width: 50
                            // height: 64
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Item { Layout.fillWidth: true } // Giúp căn giữa các hình chữ nhật
                    }

                    RowLayout {
                        id: rowLayout_state2
                        x: 0
                        y: -62
                        width: parent.width
                        height: parent.height * 0.3

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: rowLayout_state1.bottom
                        anchors.leftMargin: 0
                        anchors.rightMargin: 0
                        anchors.topMargin: 0
                        spacing: parent.width * 0.03
                        Item {
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            id: rectangle_state6
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            border.width: 1
                            Text {
                                id: _text4
                                color: "#ffffff"
                                text: qsTr("Pin")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: parent.height * 0.05
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: handbrake1
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("LOGOUT")
                                anchors.verticalCenter: parent.verticalCenter
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/car_battery.png"
                                icon.height: 500
                                icon.color: "#00ff18"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Rectangle {
                            id: rectangle_state7
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                                id: _text7
                                x: -35
                                y: 35
                                color: "#ffffff"
                                text: qsTr("CỬA 1")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: door_1
                                x: -29
                                y: 10
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("CỬA 1")
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 0
                                anchors.horizontalCenterOffset: 0
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/open_door.png"
                                icon.height: 500
                                icon.color: "#ff0000"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                        }

                        Rectangle {
                            id: rectangle_state8
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                               id: _text8
                               x: -35
                               y: 35
                               color: "#ffffff"
                               text: qsTr("CỬA 2")
                               anchors.bottom: parent.bottom
                               anchors.bottomMargin: 2
                               font.pixelSize: parent.height * 0.14
                               horizontalAlignment: Text.AlignHCenter
                               verticalAlignment: Text.AlignVCenter
                               anchors.horizontalCenterOffset: 0
                               anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                               id: door_2
                               x: -29
                               y: 10
                               width: parent.height*0.5
                               height: parent.height*0.5
                               radius: Constants.borderRadiusSmall
                               text: qsTr("CỬA 2")
                               anchors.verticalCenter: parent.verticalCenter
                               anchors.verticalCenterOffset: 0
                               anchors.horizontalCenterOffset: 0
                               topInset: 0
                               spacing: 0
                               smooth: true
                               rightInset: 0
                               padding: 50 * parent.height / 1080
                               leftInset: 0
                               icon.width: 500
                               icon.source: "images/open_door.png"
                               icon.height: 500
                               icon.color: "#ff0000"
                               icon.cache: false
                               hoverEnabled: false
                               highlighted: false
                               font.weight: Font.Normal
                               font.pointSize: 5
                               font.family: "ubuntu"
                               font.bold: false
                               flat: true
                               enabled: true
                               display: AbstractButton.IconOnly
                               bottomInset: 0
                               baselineOffset: 0
                               anchors.horizontalCenter: parent.horizontalCenter
                               activeFocusOnTab: false
                               Layout.preferredHeight: width*0.8
                               Layout.fillWidth: true
                               Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                        }

                        Rectangle {
                            id: rectangle_state9
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                                id: _text9
                                x: -35
                                y: 35
                                color: "#ffffff"
                                text: qsTr("CỬA 3")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: door_3
                                x: -29
                                y: 10
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("CỬA 3")
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 0
                                anchors.horizontalCenterOffset: 0
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/open_door.png"
                                icon.height: 500
                                icon.color: "#ff0000"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                        }
                        Rectangle {
                            id: rectangle_state10
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                                id: _text10
                                x: -35
                                y: 35
                                color: "#ffffff"
                                text: qsTr("CỬA 4")
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenterOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: door_4
                                x: -29
                                y: 10
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("CỬA 4")
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 0
                                anchors.horizontalCenterOffset: 0
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/open_door.png"
                                icon.height: 500
                                icon.color: "#ff0000"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        id: rowLayout_state3
                        x: 0
                        width: parent.width
                        height: parent.height * 0.3
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: rowLayout_state2.bottom
                        anchors.leftMargin: 0
                        anchors.rightMargin: 0
                        anchors.topMargin: 0
                        spacing: parent.width * 0.03
                        Item {
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            id: rectangle_state11
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#000000"
                            border.width: 1
                            Text {
                                id: _text11
                                color: "#ffffff"
                                text: "Nhiệt độ"
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: parent.height * 0.05
                                font.pixelSize: parent.height * 0.14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RoundButton {
                                id: handbrake2
                                width: parent.height*0.5
                                height: parent.height*0.5
                                radius: Constants.borderRadiusSmall
                                text: qsTr("LOGOUT")
                                anchors.verticalCenter: parent.verticalCenter
                                topInset: 0
                                spacing: 0
                                smooth: true
                                rightInset: 0
                                padding: 50 * parent.height / 1080
                                leftInset: 0
                                icon.width: 500
                                icon.source: "images/high_temperature.png"
                                icon.height: 500
                                icon.color: "#ff7a00"
                                icon.cache: false
                                hoverEnabled: false
                                highlighted: false
                                font.weight: Font.Normal
                                font.pointSize: 5
                                font.family: "ubuntu"
                                font.bold: false
                                flat: true
                                enabled: true
                                display: AbstractButton.IconOnly
                                bottomInset: 0
                                baselineOffset: 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                activeFocusOnTab: false
                                Layout.preferredHeight: width*0.8
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignLeft | Qt.AlignTop
                            }
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Rectangle {
                            id: rectangle_state12
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Rectangle {
                            id: rectangle_state13
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Rectangle {
                            id: rectangle_state14
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }
                        Rectangle {
                            id: rectangle_state15
                            width: 50
                            color: "#000000"
                            radius: 5
                            border.color: "#16bd86"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        id: rectangle_header_state
                        width: 0.2 * parent.width
                        height: 0.11 * parent.height
                        color: "#000000"
                        anchors.top: parent.top
                        anchors.topMargin: -0.12 *parent.height/2
                        anchors.horizontalCenter: parent.horizontalCenter

                        Text {
                            id: _text13
                            color: "#16bd86"
                            text: qsTr("Thiết bị")
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 0.6 * parent.height
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }


            }

            Rectangle {
                id: rectangle_forklift
                anchors {
                    left: parent.left
                    right: parent.right
                    leftMargin: (300/640)*sensors_monitor.width
                    rightMargin: (22/640)*sensors_monitor.width
                }
                color: "#2e3436"
                radius: 10
                border.width: 2
                Layout.fillHeight: true

                // Hình ảnh xe nâng ở giữa
                Image {
                    id: image_forklift
                    width: 0.8*(160/640)*sensors_monitor.width
                    height: 0.8*(252/480)*sensors_monitor.height
                    source: "images/forklift14.png"
                    anchors.verticalCenterOffset: 0
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }

                // Safety Rear (Dưới hình xe)
                Rectangle {
                    id: rectangle_safety_rear3
                    width: image_forklift.width
                    color: "#c0c0c0"
                    radius: 0
                    border.width: 1
                    anchors.bottom: parent.bottom
                    anchors.topMargin: 0.01*parent.height
                    anchors.bottomMargin: 0.08*parent.height
                    anchors {
                        top: image_forklift.bottom
                        horizontalCenter: image_forklift.horizontalCenter
                    }

                    Rectangle {
                        id: rectangle_safety_rear2
                        y: 8
                        width: 110
                        color: "#e5e5e5"
                        border.width: 1
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 0.14*parent.width
                        anchors.topMargin: 0
                        anchors.bottomMargin: 0.28*parent.height
                        anchors.horizontalCenter: parent.horizontalCenter

                        Rectangle {
                            id: rectangle_safety_rear1
                            width: 74
                            color: "#ffffff"
                            border.width: 1
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 0.2*parent.width
                            anchors.topMargin: 0
                            anchors.bottomMargin: 0.38*parent.height
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }

                // Safety Left (Bên trái xe)
                Rectangle {
                    id: rectangle_safety_left3
                    height: image_forklift.height
                    color: "#c0c0c0"
                    radius: 0
                    border.width: 1
                    anchors.left: parent.left
                    anchors.leftMargin: 0.03*parent.width
                    anchors.rightMargin: -0.05*parent.width
                    anchors.verticalCenterOffset: 0
                    anchors {
                        right: image_forklift.left
                        verticalCenter: image_forklift.verticalCenter
                    }

                    Rectangle {
                        id: rectangle_safety_left2
                        height: 139
                        color: "#e5e5e5"
                        border.width: 1
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 0.24*parent.width
                        anchors.rightMargin: 0
                        anchors.topMargin: 0.12*parent.height

                        Rectangle {
                            id: rectangle_safety_left1
                            height: 87
                            color: "#ffffff"
                            border.color: "#000000"
                            border.width: 1
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.leftMargin: 0.32*parent.width
                            anchors.rightMargin: 0
                            anchors.topMargin: 0.16*parent.height
                        }
                    }
                }

                // Safety Right (Bên phải xe)
                Rectangle {
                    id: rectangle_safety_right3
                    height: image_forklift.height
                    color: "#c0c0c0"
                    radius: 0
                    border.width: 1
                    anchors.right: parent.right
                    anchors.leftMargin: -0.05*parent.width
                    anchors.rightMargin: 0.03*parent.width
                    anchors.verticalCenterOffset: 0
                    anchors {
                        left: image_forklift.right
                        verticalCenter: image_forklift.verticalCenter
                    }

                    Rectangle {
                        id: rectangle_safety_right2
                        height: 136
                        color: "#e5e5e5"
                        border.width: 1
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 0
                        anchors.rightMargin: 0.24*parent.width
                        anchors.topMargin: 0.12*parent.height

                        Rectangle {
                            id: rectangle_safety_right1
                            height: 90
                            color: "#ffffff"
                            border.width: 1
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.leftMargin: 0
                            anchors.rightMargin: 0.32*parent.width
                            anchors.topMargin: 0.16*parent.height
                        }
                    }
                }

                // Safety Front (Trên xe)
                Rectangle {
                    id: rectangle_safety_front3
                    width: image_forklift.width
                    color: "#c0c0c0"
                    radius: 0
                    border.width: 1
                    anchors.top: parent.top
                    anchors.topMargin: 0.08*parent.height
                    anchors.bottomMargin: 0.01*parent.height
                    anchors {
                        bottom: image_forklift.top
                        horizontalCenter: image_forklift.horizontalCenter
                    }

                    Rectangle {
                        id: rectangle_safety_front2
                        width: 93
                        color: "#e5e5e5"
                        border.width: 1
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.rightMargin: 0.14*parent.width
                        anchors.topMargin: 0.28*parent.height
                        anchors.bottomMargin: 0
                        anchors.horizontalCenter: parent.horizontalCenter

                        Rectangle {
                            id: rectangle_safety_front1
                            width: 73
                            color: "#ffffff"
                            border.width: 1
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 0.2*parent.width
                            anchors.topMargin: 0.38*parent.height
                            anchors.bottomMargin: 0
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }

                Text {
                    id: _text1
                    x: 108
                    height: 25
                    color: "#16bd86"
                    text: qsTr("Vùng an toàn")
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 0
                    anchors.rightMargin: 0
                    anchors.topMargin: 0.01*parent.height
                    font.pixelSize: 0.03*parent.width
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.bold: true
                }
            }
        }
    }
    Connections {
        target: backend
        onFrontRange1Changed: {
            console.log("Front range 1:", backend.front_range1);
            console.log("Front range 2:", backend.front_range2);
            console.log("Front range 3:", backend.front_range3);
            rectangle_safety_front1.color = backend.front_range1 ? "#ffffff" : "red";
            rectangle_safety_front2.color = backend.front_range1 ? "#e5e5e5" : "red";
            rectangle_safety_front3.color = backend.front_range1 ? "#c0c0c0" : "red";
        }
        // onFrontRange2Changed: {
        //     console.log("Front range 2:", backend.front_range2);
        //     rectangle_safety_front2.color = backend.front_range1 ? "#e5e5e5" : "red";
        // }
        // onFrontRange3Changed: {
        //     console.log("Front range 3:", backend.front_range3);
        //     rectangle_safety_front3.color = backend.front_range1 ? "#c0c0c0" : "red";
        // }
        onRightRange1Changed: {
            console.log("Right range 1:", backend.right_range1);
            console.log("Right range 2:", backend.right_range2);
            console.log("Right range 3:", backend.right_range3);
            rectangle_safety_right1.color = backend.right_range1 ? "#ffffff" : "red";
            rectangle_safety_right2.color = backend.right_range1 ? "#e5e5e5" : "red";
            rectangle_safety_right3.color = backend.right_range1 ? "#c0c0c0" : "red";
        }
        // onRightRange2Changed: {
        //     console.log("Right range 2:", backend.right_range2);
        //     rectangle_safety_right2.color = backend.right_range1 ? "#e5e5e5" : "red";
        // }
        // onRightRange3Changed: {
        //     console.log("Right range 3:", backend.right_range3);
        //     rectangle_safety_right3.color = backend.right_range1 ? "#c0c0c0" : "red";
        // }
        onRearRange1Changed: {
            console.log("Rear range 1:", backend.rear_range1);
            console.log("Rear range 2:", backend.rear_range2);
            console.log("Rear range 3:", backend.rear_range3);
            rectangle_safety_rear1.color = backend.rear_range1 ? "#ffffff" : "red";
            rectangle_safety_rear2.color = backend.rear_range1 ? "#e5e5e5" : "red";
            rectangle_safety_rear3.color = backend.rear_range1 ? "#c0c0c0" : "red";
        }
        // onRearRange2Changed: {
        //     console.log("Rear range 2:", backend.rear_range2);
        //     rectangle_safety_rear2.color = backend.rear_range1 ? "#e5e5e5" : "red";
        // }
        // onRearRange3Changed: {
        //     console.log("Rear range 3:", backend.rear_range3);
        //     rectangle_safety_rear3.color = backend.rear_range1 ? "#c0c0c0" : "red";
        // }
        onLeftRange1Changed: {
            console.log("Left range 1:", backend.left_range1);
            console.log("Left range 2:", backend.left_range2);
            console.log("Left range 3:", backend.left_range3);
            rectangle_safety_left1.color = backend.left_range1 ? "#ffffff" : "red";
            rectangle_safety_left2.color = backend.left_range1 ? "#e5e5e5" : "red";
            rectangle_safety_left3.color = backend.left_range1 ? "#c0c0c0" : "red";
        }
        // onLeftRange2Changed: {
        //     console.log("Left range 2:", backend.left_range2);
        //     rectangle_safety_left2.color = backend.left_range1 ? "#e5e5e5" : "red";
        // }
        // onLeftRange3Changed: {
        //     console.log("Left range 3:", backend.left_range3);
        //     rectangle_safety_left3.color = backend.left_range1 ? "#c0c0c0" : "red";
        // }
        onAutoManualSwChanged: {
            console.log("Auto manual switch:", backend.autoManualSw);
            auto_mode.icon.color = backend.autoManualSw ? "#00f2ff" : "#a1a1a1";
        }
        onPlcSttChanged: {
            console.log("PLC status:", backend.plcStt);
            plc.icon.color = backend.plcStt ? "#00f2ff" : "#a1a1a1";
        }
        onStopButtonChanged: {
            console.log("Stop button:", backend.stopButton);
            io1.color = backend.stopButton ? "#00ff18" : "#a1a1a1";
        }
        onStartButtonChanged: {
            console.log("Start button:", backend.startButton);
            io2.color = backend.startButton ? "#00ff18" : "#a1a1a1";
        }
        onResetButtonChanged: {
            console.log("Reset button:", backend.resetButton);
            io3.color = backend.resetButton ? "#00ff18" : "#a1a1a1";
        }
        onEmgButtonChanged: {
            console.log("EMG button:", backend.emgButton);
            io4.color = backend.emgButton ? "#00ff18" : "#a1a1a1";
        }
        onForkSensorChanged: {
            console.log("Fork sensor:", backend.forkSensor);
            io5.color = backend.forkSensor ? "#00ff18" : "#a1a1a1";
        }
        onDetectPalletSwChanged: {
            console.log("Pallet switch:", backend.detectPalletSw);
            io6.color = backend.detectPalletSw ? "#00ff18" : "#a1a1a1";
        }
        onDetectPalletSensorChanged: {
            console.log("Pallet sensor:", backend.detectPalletSensor);
            io7.color = backend.detectPalletSensor ? "#00ff18" : "#a1a1a1";
        }
        onParkingBreakSensorChanged: {
            console.log("Parking sensor:", backend.parkingBreakSensor);
            io8.color = backend.parkingBreakSensor ? "#00ff18" : "#a1a1a1";
            handbrake.icon.color = backend.parkingBreakSensor ? "#00f2ff" : "#a1a1a1";
        }
        onControlOleiLidarSensorChanged: {
            console.log("Controll olei:", backend.controlOleiLidarSensor);
            io9.color = backend.controlOleiLidarSensor ? "#00ff18" : "#a1a1a1";
        }
        onForkControlAngleSensorChanged: {
            console.log("Fork control angle:", backend.forkControlAngleSensor);
            _sensor3.text = backend.forkControlAngleSensor;
        }
        onDoor1Changed: {
            console.log("Door 1:", backend.door1);
            door_1.icon.source = backend.door1 ? "images/door_closed.png" : "images/open_door.png";
            door_1.icon.color = backend.door1 ? "#00f2ff" : "#ff0000";
        }
        onDoor2Changed: {
            console.log("Door 2:", backend.door2);
            door_2.icon.source = backend.door2 ? "images/door_closed.png" : "images/open_door.png";
            door_2.icon.color = backend.door2 ? "#00f2ff" : "#ff0000";
        }
        onDoor3Changed: {
            console.log("Door 3:", backend.door3);
            door_3.icon.source = backend.door3 ? "images/door_closed.png" : "images/open_door.png";
            door_3.icon.color = backend.door3 ? "#00f2ff" : "#ff0000";
        }
        onDoor4Changed: {
            console.log("Door 1:", backend.door4);
            door_4.icon.source = backend.door4 ? "images/door_closed.png" : "images/open_door.png";
            door_4.icon.color = backend.door4 ? "#00f2ff" : "#ff0000";
        }
    }
}
