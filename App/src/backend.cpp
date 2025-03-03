#include "backend.h"

#include <asyncTasks.h>
#include <dbManager.h>
#include <std_stamped_msgs/EmptyStamped.h>
#include <threadPoolManager.h>
#include <unistd.h>
#include <QDebug>
#include <QQmlComponent>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <nlohmann/json.hpp>
// #include <jsoncpp/json/json.h>
#include <regex>
#include <sstream>
#include <string>

using json = nlohmann::json;
Backend::Backend(QObject *parent)
    : QObject(parent), nh()
{
    // Initialize the subscriber in the constructor
    // TODO:
    dbClient_->initialize(uri);

    battery_percent_sub = nh.subscribe("/arduino_driver/float_param/battery_percent", 1, &Backend::batteryPercentCallback, this);
    battery_voltage_sub = nh.subscribe("/arduino_driver/float_param/battery_voltage", 1, &Backend::batteryVoltageCallback, this);
    battery_current_sub = nh.subscribe("/arduino_driver/float_param/battery_ampe", 1, &Backend::batteryCurrentCallback, this);
    robot_mode_sub = nh.subscribe("/robot_mode", 1, &Backend::robotModeCallback, this);
    robot_status_sub = nh.subscribe("/robot_status", 1, &Backend::robotStatusCallback, this);
    fastech_input_sub = nh.subscribe("/fastech_input", 1, &Backend::fastechInputCallBack, this);
    fastech_output_sub = nh.subscribe("/fastech_output", 1, &Backend::fastechOutputCallBack, this);
    velocity_sub = nh.subscribe("/final_cmd_vel_mux/output", 1, &Backend::cmdVelCallBack, this);
    pallet_status_sub = nh.subscribe("/empty_topic", 1, &Backend::palletStatusCallback, this);
    system_status_sub = nh.subscribe("/current_triggered_mission", 1, &Backend::systemStatusCallback, this);

    lidar_front_sub = nh.subscribe("/data_safety_4", 1, &Backend::LidarFrontCallback, this);
    lidar_right_sub = nh.subscribe("/data_safety_2", 1, &Backend::LidarRightCallback, this);
    lidar_rear_sub = nh.subscribe("/data_safety_1", 1, &Backend::LidarRearCallback, this);
    lidar_left_sub = nh.subscribe("/data_safety_3", 1, &Backend::LidarLeftCallback, this);
    standart_io_sub = nh.subscribe("/standard_io", 5, &Backend::standartIoCallback, this);
    door_io_sub = nh.subscribe("/safety_canon_door_sensors", 5, &Backend::doorCallBack, this);
    check_errors_sub = nh.subscribe("/robot_errors", 5, &Backend::processErrorData, this);
    wifi_status_pub = nh.subscribe("/wifi_status", 5, &Backend::wifiStatusCallback, this);

    request_run_stop_pub = nh.advertise<std_stamped_msgs::StringStamped>("/request_run_stop", 1);
    reset_error_pub = nh.advertise<std_stamped_msgs::EmptyStamped>("/reset_error", 1);
    robot_mode_pub = nh.advertise<std_stamped_msgs::StringStamped>("/request_mode", 1);
    robot_control_pub = nh.advertise<std_stamped_msgs::StringStamped>("/request_working_stt", 1);

    robot_stop_pub = nh.advertise<std_stamped_msgs::StringStamped>("/request_start_mission", 1);

    // Service

    pop_last_pallet = nh.advertiseService("/conveyor_buffer/pop_buffer_last", &Backend::servicePopPalletCallback, this);
    append_head_pallet = nh.advertiseService("/conveyor_buffer/append_buffer_head", &Backend::serviceAppendPalletCallback, this);
    get_last_pallet = nh.advertiseService("/conveyor_buffer/get_buffer_last", &Backend::serviceLookupPalletCallback, this);
    stop_error_agf = nh.serviceClient<std_stamped_msgs::StringService>("/stop_trigger_manager");
    reset_error_agf = nh.serviceClient<std_stamped_msgs::StringService>("/reset_trigger_manager");
    bug_manual_mode = true;
    index = 0;
    max_index = 0;
    _queue = "_queue";
    zone_ = "zone_";
    // QTranslator *translator = new QTranslator();
    // m_translator.load(QStringLiteral(":/simplequick.qm"));
    // qApp->installTranslator(&m_translator);
    // qApp->removeTranslator(&m_translator);

    // std::cout << 9.87654321f << '\n';
    std::string name = "";
    m_currentLanguage = "vi";
    // try {
    //     YAML::Node config = YAML::LoadFile("/home/mkac/robot_config/robot_define.yaml");

    //     // The outer element is an array
    //     if (config["agv_name"] && config["agv_name"].IsScalar()) {
    //         std::string name = config["agv_name"].as<std::string>();
    //         // std::string ip_server = config["server_address"].as<std::string>();
    //         std::string ip_server = "_";
    //         server_address = QString::fromStdString(ip_server);

    //         agv_name = QString::fromStdString(name);
    //     }

    // }
    // catch (const YAML::BadFile& e) {
    //     ROS_WARN("Cannot get AGV name");
    // }
    // catch (const YAML::ParserException& e) {
    //     ROS_WARN("Cannot get AGV name");
    // }
    // // updateMerchandiseList();
    // std::vector<std::string> collectionList = {collection_queue, collection};
    // TrackDBChanges *trackDbchanges = new TrackDBChanges(dbClient_, collectionList);
    // std::lock_guard<std::mutex> lock(mutex_);
    // threadManager.executeTask(trackDbchanges);
    // updateFetchedList();
}

std::vector<std::string> Backend::splitString(std::string str, char delimiter)
{
    std::vector<std::string> result;
    std::stringstream ss(str);
    std::string item;

    while (std::getline(ss, item, delimiter))
    {
        result.push_back(item);
    }

    return result;
}

void Backend::batteryPercentCallback(const std_stamped_msgs::Float32Stamped &msg)
{
    batteryPercentageStr = double(msg.data);
    if (batteryPercentageStr >= 99)
        batteryPercentageStr = 100;
    emit batteryPercentageChanged();
}

void Backend::batteryVoltageCallback(const std_stamped_msgs::Float32Stamped &msg)
{
    batteryVoltageStr = double(msg.data);
    emit batteryVoltageChanged();
}

void Backend::batteryCurrentCallback(const std_stamped_msgs::Float32Stamped &msg)
{
    batteryCurrentStr = double(msg.data);
    emit batteryCurrentChanged();
}

void Backend::robotModeCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg)
{
    // robot_mode = std::string(msg ->data);
    robotModeStr = QString::fromStdString(msg->data);
    emit robotModeChanged();
}

void Backend::robotStatusCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg)
{
    std::string data = msg->data;
    try
    {
        json jsondata = json::parse(data);
        statusValue = jsondata["status"];
        detailValue = jsondata["detail"];
        robot_mode = jsondata["mode"];
        errorValue = jsondata["error_code"];
    }
    catch (...)
    {
        ROS_WARN("Loi chuyen doi json callback /robot_status");
    }
    getControlStr = QString::fromStdString(statusValue);
    emit getControlChanged();

    if (robot_mode == "AUTO")
    {
        bug_manual_mode = true;
    }
    robotStatusStr = QString::fromStdString(statusValue);
    emit robotStatusChanged();

    robotDetailStr = QString::fromStdString(detailValue);
    emit robotDetailChanged();

    robotErrorStr = QString::fromStdString(errorValue);
    emit robotErrorChanged();

    // robotModeStr = QString::fromStdString(modeValue);
    // emit robotModeChanged();
}

// trigger mission topic
void Backend::systemStatusCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg)
{
    std::string data = msg->data;
    try
    {
        json jsondata = json::parse(data);
        stateValueSystem = jsondata["state"];
        statusValueSystem = jsondata["status"];
    }
    catch (...)
    {
        ROS_WARN("Loi chuyen doi json callback /current_triggered_mission");
    }
    stateValueSystemStr = QString::fromStdString(stateValueSystem);

    statusValueSystemStr = QString::fromStdString(statusValueSystem);
    emit systemStatusChanged();
}
QString Backend::getStateSystem()
{
    return stateValueSystemStr;
}

void Backend::fastechInputCallBack(const std_msgs::Int16MultiArray::ConstPtr &msg)
{
    std::vector<int16_t> data_ = msg->data;
    fastechData.clear();
    fastechData.reserve(data_.size());
    for (int i = 0; i < data_.size(); i++)
    {
        fastechData.push_back(static_cast<int>(data_[i]));
    }
    emit getFastechInputChanged();
}

void Backend::fastechOutputCallBack(const std_msgs::Int16MultiArray::ConstPtr &msg)
{
    // fastechDataOutput.clear();
    // fastechDataOutput.reserve(msg->data.size());
    // for (int value : msg->data) {
    //     fastechDataOutput.push_back(static_cast<int>(value));
    // }
    std::vector<int16_t> data_ = msg->data;
    fastechDataOutput.clear();
    fastechDataOutput.reserve(data_.size());
    for (int i = 0; i < data_.size(); i++)
    {
        fastechDataOutput.push_back(static_cast<int>(data_[i]));
    }

    emit getFastechOutputChanged();
}

void Backend::cmdVelCallBack(const geometry_msgs::Twist &msg)
{
    vel_linear = double(msg.linear.x);
    vel_angular = double(msg.angular.z);

    emit velChanged();
}

void Backend::LidarFrontCallback(const agf_msgs::SafetyStt &msg)
{
    ROS_WARN("Callback /lidar_front");
    front_range1_ = static_cast<bool>(msg.Range_1);
    front_range2_ = static_cast<bool>(msg.Range_2);
    front_range3_ = static_cast<bool>(msg.Range_3);
    emit frontRange1Changed();
    emit frontRange2Changed();
    emit frontRange3Changed();
}

void Backend::LidarRightCallback(const agf_msgs::SafetyStt &msg)
{
    ROS_WARN("Callback /lidar_right");
    right_range1_ = static_cast<bool>(msg.Range_1);
    right_range2_ = static_cast<bool>(msg.Range_2);
    right_range3_ = static_cast<bool>(msg.Range_3);
    emit rightRange1Changed();
    emit rightRange2Changed();
    emit rightRange3Changed();
}

void Backend::LidarRearCallback(const agf_msgs::SafetyStt &msg)
{
    ROS_WARN("Callback /lidar_rear");
    rear_range1_ = static_cast<bool>(msg.Range_1);
    rear_range2_ = static_cast<bool>(msg.Range_2);
    rear_range3_ = static_cast<bool>(msg.Range_3);
    emit rearRange1Changed();
    emit rearRange2Changed();
    emit rearRange3Changed();
}

void Backend::LidarLeftCallback(const agf_msgs::SafetyStt &msg)
{
    ROS_WARN("Callback /lidar_left");
    left_range1_ = static_cast<bool>(msg.Range_1);
    left_range2_ = static_cast<bool>(msg.Range_2);
    left_range3_ = static_cast<bool>(msg.Range_3);
    emit leftRange1Changed();
    emit leftRange2Changed();
    emit leftRange3Changed();
}

void Backend::standartIoCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg)
{
    ROS_WARN("Callback /standard_io");
    std::string data = msg->data;
    ROS_WARN("Received JSON: %s", data.c_str());
    try
    {
        json jsondata = json::parse(data);

        autoManualSw_ = jsondata["auto_manual_sw"].get<int>() == 1;
        plcStt_ = jsondata["plc_stt"].get<int>() == 1;
        stopButton_ = jsondata["stop_1_button"].get<int>() == 1;
        startButton_ = jsondata["start_1_button"].get<int>() == 1;
        resetButton_ = jsondata["reset_button"].get<int>() == 1;
        emgButton_ = jsondata["emg_button"].get<int>() == 1;
        forkSensor_ = jsondata["fork_sensor"].get<int>() == 1;
        detectPalletSw_ = jsondata["detect_pallet_sw"].get<int>() == 1;
        detectPalletSensor_ = jsondata["detect_pallet_sensor"].get<int>() == 1;
        forkControlAngleSensor_ = jsondata["fork_control_angle_sensor"].get<int>();
        parkingBreakSensor_ = jsondata["parking_break_sensor"].get<int>() == 1;
        controlOleiLidarSensor_ = jsondata["control_olei_lidar_sensor"].get<int>() == 1;
    }
    catch (const std::exception &e)
    {
        ROS_WARN("Loi chuyen doi json callback /standard_io: %s", e.what());
    }

    emit autoManualSwChanged();
    emit plcSttChanged();
    emit stopButtonChanged();
    emit startButtonChanged();
    emit resetButtonChanged();
    emit emgButtonChanged();
    emit forkSensorChanged();
    emit detectPalletSwChanged();
    emit detectPalletSensorChanged();
    emit forkControlAngleSensorChanged();
    emit parkingBreakSensorChanged();
    emit controlOleiLidarSensorChanged();
}

void Backend::doorCallBack(const std_msgs::Int32MultiArray::ConstPtr &msg)
{
    ROS_WARN("Callback door: ");

    if (msg->data.size() < 4) {
        ROS_ERROR("Received door data array is too short!");
        return;
    }

    door1_ = msg->data[0] == 1;
    door2_ = msg->data[1] == 1;
    door3_ = msg->data[2] == 1;
    door4_ = msg->data[3] == 1;

    emit door1Changed();
    emit door2Changed();
    emit door3Changed();
    emit door4Changed();
}

void Backend::wifiStatusCallback(const std_msgs::Bool &msg)
{
    bool new_status = msg.data;
    
    // Kiểm tra nếu trạng thái thay đổi
    if (new_status != wifi_status_) {
        wifi_status_ = new_status;
        if (wifi_status_) {
            emit wifiConnected();
            refreshWifiList();
            qDebug() << "Wi-Fi connected, emitted wifiConnected signal";
        } else {
            emit wifiDisconnected();
            refreshWifiList();
            qDebug() << "Wi-Fi disconnected, emitted wifiDisconnected signal";
        }
    }
}

int Backend::getFastechRear(int index)
{
    return fastechData[int(index) - 1];
}

int Backend::getFastechFront(int index)
{
    return fastechDataOutput[int(index) - 1];
}

bool Backend::front_range1() const
{
    return front_range1_;
}
bool Backend::front_range2() const
{
    return front_range2_;
}
bool Backend::front_range3() const
{
    return front_range3_;
}

bool Backend::right_range1() const
{
    return right_range1_;
}
bool Backend::right_range2() const
{
    return right_range2_;
}
bool Backend::right_range3() const
{
    return right_range3_;
}

bool Backend::rear_range1() const
{
    return rear_range1_;
}
bool Backend::rear_range2() const
{
    return rear_range2_;
}
bool Backend::rear_range3() const
{
    return rear_range3_;
}

bool Backend::left_range1() const
{
    return left_range1_;
}
bool Backend::left_range2() const
{
    return left_range2_;
}
bool Backend::left_range3() const
{
    return left_range3_;
}

bool Backend::autoManualSw() const
{
    return autoManualSw_;
}
bool Backend::plcStt() const
{
    return plcStt_;
}
bool Backend::stopButton() const
{
    return stopButton_;
}
bool Backend::startButton() const
{
    return startButton_;
}
bool Backend::resetButton() const
{
    return resetButton_;
}
bool Backend::emgButton() const
{
    return emgButton_;
}
bool Backend::forkSensor() const
{
    return forkSensor_;
}
bool Backend::detectPalletSw() const
{
    return detectPalletSw_;
}
bool Backend::detectPalletSensor() const
{
    return detectPalletSensor_;
}
int Backend::forkControlAngleSensor() const
{
    return forkControlAngleSensor_;
}
bool Backend::parkingBreakSensor() const
{
    return parkingBreakSensor_;
}
bool Backend::controlOleiLidarSensor() const
{
    return controlOleiLidarSensor_;
}

bool Backend::door1() const
{
    return door1_;
}
bool Backend::door2() const
{
    return door2_;
}
bool Backend::door3() const
{
    return door3_;
}
bool Backend::door4() const
{
    return door4_;
}

void Backend::processErrorData(const std_msgs::String &jsonData) {
    json root;
    QVariantList errors;
    QVariantList subErrors;

    std::string jsonDataStr = jsonData.data; // Convert to std::string
    ROS_INFO_STREAM("Errors: " << jsonDataStr);

    // Replace single quotes with double quotes
    std::replace(jsonDataStr.begin(), jsonDataStr.end(), '\'', '\"');

    try {
        root = json::parse(jsonDataStr);

        for (const auto &error : root) {
            QVariantMap errorMap;
            errorMap["idError"] = error["id_error"].get<int>();
            errorMap["errorText"] = QString::fromStdString("⚠ " + error["name_error"].get<std::string>());
            errors.append(errorMap);

            // Process the warnings
            if (error.contains("warnings") && error["warnings"].is_array()) {
                for (const auto &subError : error["warnings"]) {
                    QVariantMap subErrorMap;
                    subErrorMap["parentId"] = error["id_error"].get<int>();
                    subErrorMap["subErrorText"] = QString::fromStdString(subError.get<std::string>());
                    subErrors.append(subErrorMap);
                }
            } else {
                ROS_WARN_STREAM("No warnings found or warnings is not an array");
            }
        }

        // Custom logging to print errors and subErrors
        std::string errorsStr = "Errors: ";
        for (const auto &error : errors) {
            errorsStr += "idError: " + error.toMap()["idError"].toString().toStdString() +
                         ", errorText: " + error.toMap()["errorText"].toString().toStdString() + "; ";
        }
        ROS_INFO_STREAM(errorsStr);

        std::string subErrorsStr = "SubErrors: ";
        for (const auto &subError : subErrors) {
            subErrorsStr += "parentId: " + subError.toMap()["parentId"].toString().toStdString() +
                            ", subErrorText: " + subError.toMap()["subErrorText"].toString().toStdString() + "; ";
        }
        ROS_INFO_STREAM(subErrorsStr);

        emit updateErrorList(errors, subErrors);

    } catch (json::parse_error &e) {
        ROS_ERROR_STREAM("Failed to parse JSON: " << e.what());
    }
}

bool Backend::wifi_status() const
{
    return wifi_status_;
}

void Backend::scanWifi() {
    QProcess *process = new QProcess(this);
    connect(process, &QProcess::finished, process, &QProcess::deleteLater);
    process->setProcessChannelMode(QProcess::MergedChannels);

    // Quét danh sách Wi-Fi
    process->start("nmcli", QStringList() << "dev" << "wifi" << "list");

    if (!process->waitForStarted(2000)) {
        qWarning() << "Failed to start nmcli process!";
        setConnectionStatus("Error: Failed to start Wi-Fi scan");
        emit scanFinished();
        return;
    }

    if (!process->waitForFinished(15000)) {
        qWarning() << "Wi-Fi scan timeout!";
        process->terminate();
        setConnectionStatus("Error: Wi-Fi scan timeout");
        emit scanFinished();
        return;
    }

    QByteArray output = process->readAll();
    QStringList networks;
    QStringList lines = QString(output).split("\n", Qt::SkipEmptyParts);

    // Kiểm tra SSID đang kết nối
    QProcess *activeProcess = new QProcess(this);
    activeProcess->start("nmcli", QStringList() << "-t" << "-f" << "ACTIVE,SSID" << "dev" << "wifi" << "list");
    activeProcess->waitForFinished(2000);
    QByteArray activeOutput = activeProcess->readAll();
    QString activeSSID;
    QStringList activeLines = QString(activeOutput).split("\n", Qt::SkipEmptyParts);
    for (const QString &line : activeLines) {
        QStringList parts = line.split(":", Qt::SkipEmptyParts);
        if (parts.size() >= 2 && parts[0] == "yes") {
            activeSSID = parts[1];
            setConnectionStatus("Connected to " + activeSSID);
            break;
        }
    }
    if (activeSSID.isEmpty()) {
        setConnectionStatus(""); // Không có Wi-Fi nào đang kết nối
    }
    delete activeProcess;

    // Xử lý danh sách Wi-Fi quét được
    for (const QString &line : lines.mid(1)) {
        QString trimmedLine = line.trimmed();
        if (trimmedLine.isEmpty()) continue;

        QStringList parts = trimmedLine.split(QRegularExpression("\\s+"), Qt::SkipEmptyParts);
        if (parts.size() < 4) continue;

        int ssidIndex = (parts[0] == "*") ? 2 : 1;
        QString ssid;
        for (int i = ssidIndex; i < parts.size(); ++i) {
            if (parts[i] == "Infra") break;
            if (i > ssidIndex) ssid += " ";
            ssid += parts[i];
        }

        if (!ssid.isEmpty() && ssid != "--" && !networks.contains(ssid)) {
            networks.append(ssid);
        }
    }

    qDebug() << "Parsed networks:" << networks;
    setWifiList(networks);
    emit scanFinished();
}

void Backend::connectToWifi(const QString &ssid, const QString &password) {
    QProcess *process = new QProcess(this);
    connect(process, &QProcess::finished, process, &QProcess::deleteLater);

    // Tạo lệnh nmcli
    QString cmd = QString("nmcli dev wifi connect \"%1\" password \"%2\"").arg(ssid, password);
    qDebug() << "Executing command:" << cmd;

    // Chạy lệnh qua bash
    process->start("bash", QStringList() << "-c" << cmd);

    if (!process->waitForStarted(2000)) {
        qWarning() << "Failed to start connection process for" << ssid;
        setConnectionStatus("Error: Failed to start connection to " + ssid);
        return;
    }

    if (!process->waitForFinished(10000)) { // Timeout 10 giây
        qWarning() << "Connection timeout for" << ssid;
        process->terminate();
        setConnectionStatus("Error: Connection timeout for " + ssid);
        return;
    }

    int exitCode = process->exitCode();
    QString output = QString(process->readAllStandardOutput()).trimmed();
    QString error = QString(process->readAllStandardError()).trimmed();

    qDebug() << "Exit code:" << exitCode;
    qDebug() << "Output:" << output;
    qDebug() << "Error:" << error;

    if (exitCode == 0) {
        setConnectionStatus("Connected to " + ssid);
        emit wifiConnected();
    } else {
        QString errorMsg = error.isEmpty() ? "Unknown error" : error;
        setConnectionStatus("Failed to connect to " + ssid + ": " + errorMsg);
        // emit wifiDisconnected();
    }
}

QStringList Backend::wifiList() const {
    return m_wifiList;
}

QString Backend::connectionStatus() const {
    return m_connectionStatus;
}

void Backend::setWifiList(const QStringList &list) {
    if (m_wifiList != list) {
        m_wifiList = list;
        emit wifiListChanged(); // Chỉ phát khi danh sách thay đổi
    }
}

void Backend::setConnectionStatus(const QString &status) {
    if (m_connectionStatus != status) {
        m_connectionStatus = status;
        emit connectionStatusChanged(status);
    }
}

void Backend::disconnectWifi(const QString &ssid) {
    QProcess *process = new QProcess(this);
    connect(process, &QProcess::finished, process, &QProcess::deleteLater);
    process->setProcessChannelMode(QProcess::MergedChannels);

    qDebug() << "Attempting to disconnect from" << ssid;
    process->start("nmcli", QStringList() << "connection" << "down" << ssid);

    if (!process->waitForStarted(2000)) {
        qWarning() << "Failed to start disconnect process";
        setConnectionStatus("Error: Failed to disconnect from " + ssid);
        return;
    }

    if (!process->waitForFinished(10000)) {
        qWarning() << "Disconnect timeout";
        process->terminate();
        setConnectionStatus("Error: Disconnect timeout for " + ssid);
        return;
    }

    int exitCode = process->exitCode();
    QString result = QString(process->readAll()).trimmed();
    qDebug() << "Exit code:" << exitCode << "Result:" << result;

    if (exitCode == 0) {
        setConnectionStatus("Disconnected from " + ssid);
        emit wifiDisconnected();
    } else {
        setConnectionStatus("Failed to disconnect from " + ssid + ": " + (result.isEmpty() ? "Unknown error" : result));
    }
}


double Backend::batteryPercentage() const
{
    return batteryPercentageStr;
}

double Backend::batteryVoltage() const
{
    return batteryVoltageStr;
}

double Backend::batteryCurrent() const
{
    return batteryCurrentStr;
}

QString Backend::robotMode() const
{
    return robotModeStr;
}

QString Backend::robotStatus() const
{
    return robotStatusStr;
}

QString Backend::robotDetail() const
{
    if (bug_manual_mode == 0)
    {
        return QString::fromStdString("Please change AGV mode to AUTO");
    }
    return robotDetailStr;
}

QString Backend::robotError() const
{
    return robotErrorStr;
}

QString Backend::getControl() const
{
    return getControlStr;
}

QString Backend::getNameAGV()
{
    return agv_name;
}

double Backend::getLinear() const
{
    return vel_linear;
}

double Backend::getAngular() const
{
    return vel_angular;
}

QString Backend::systemStatus() const
{
    return statusValueSystemStr;
}

QString Backend::updateStatus() const
{
    return updateStatusStr;
}

QString Backend::getQueueJson() const
{
    return QString::fromStdString(fetchedQueueStr);
}

QString Backend::getQueueSeekModel() const
{
    return QString::fromStdString(queueSeekModelJson);
}
QString Backend::getBufferJson() const
{
    return QString::fromStdString(fetchedBufferStr);
}

QString Backend::getModelJson() const
{
    return QString::fromStdString(fetchedModelStr);
}

void Backend::resetError()
{
    std_stamped_msgs::EmptyStamped msg;
    if (robotModeStr.toStdString() == "AUTO")
    {
        reset_error_pub.publish(msg);
    }
    else
    {
        bug_manual_mode = false;
        // ROS_INFO_STREAM(robotModeStr.toStdString());
    }
}

void Backend::requestMode(const QString &str)
{
    std_stamped_msgs::StringStamped request_mode_msg;
    request_mode_msg.stamp = ros::Time::now();
    request_mode_msg.data = str.toStdString();
    robot_mode_pub.publish(request_mode_msg);
}

void Backend::requestControl(const QString &str)
{
    std_stamped_msgs::StringStamped request_control_msg;
    request_control_msg.stamp = ros::Time::now();
    if (robotModeStr.toStdString() == "AUTO")
    {
        if (str.toStdString() == "STOP")
        {
            request_control_msg.data = "STOP";
            request_run_stop_pub.publish(request_control_msg);
        }
        else
        {
            request_control_msg.data = "RUN";
            request_run_stop_pub.publish(request_control_msg);
        }
    }
    else
    {
        bug_manual_mode = false;
        // ROS_INFO_STREAM(robotModeStr.toStdString());
    }
}

int Backend::getVolume()
{
    std::string result = exec("amixer -D pulse sget Master");

    int volumePercentage = getVolumePercentage(result);

    return volumePercentage;
}

int Backend::setVolume(int percent)
{
    std::string command = "amixer -D pulse sset Master " + std::to_string(percent) + "%";
    system(command.c_str());
    return percent;
}

void Backend::shutdown(int state)
{
    if (state == 1)
    {
        std::string command = " ";
    }
}

void Backend::getVolume_on_off(int i)
{
    if (i == 0)
    {
        std::string result = exec("pactl set-sink-mute @DEFAULT_SINK@ true");
    }
    else
        std::string result = exec("pactl set-sink-mute @DEFAULT_SINK@ false");
}

void Backend::change_to_japan()
{
    // qApp ->installTranslator(&m_translator);
}

void Backend::change_to_eng()
{
    // qApp->removeTranslator(&m_translator);
}

QString Backend::getIP()
{
    std::string ip = " ";
    FILE *pipe = popen("ip -4 addr show dev enp3s0", "r");
    if (!pipe)
    {
        return QString::fromStdString(ip);
    }

    char buffer[128];
    std::string result = "";
    while (fgets(buffer, sizeof(buffer), pipe) != nullptr)
    {
        result += buffer;
    }

    // Close the pipe
    pclose(pipe);

    // Use regular expression to find the IP address
    std::regex ipRegex(R"((\d{1,3}\.){3}\d{1,3})");
    std::smatch ipMatch;
    if (std::regex_search(result, ipMatch, ipRegex))
    {
        return QString::fromStdString(ipMatch.str());
    }
    return QString::fromStdString(ip);
}

QString Backend::getIPServer()
{
    return server_address;
}

bool Backend::check_account(const QString &username, const QString &password)
{
    return dbClient_->validateLogin(username, password);
}
void Backend::clearAllPallets() {
    dbClient_->deleteAllDocuments(database, collection_queue);
}       

QString Backend::fixInvalidJson(const QString &jsonStr)
{
    std::string jsonStdStr = jsonStr.toStdString();  // Chuyển đổi QString sang std::string
    std::regex invalidCommaPattern(R"(\b(\d+),(\d+)\b)");  // Tìm số có dấu `,`
    std::string fixedJson = std::regex_replace(jsonStdStr, invalidCommaPattern, "$1.$2");  // Thay `,` thành `.`
    return QString::fromStdString(fixedJson);  // Chuyển đổi std::string sang QString
}

// QString Backend::fixInvalidJson1(const QString &jsonStr)
// {
//     std::string jsonStdStr = jsonStr.toStdString();  // Chuyển đổi QString sang std::string
//     std::regex invalidCommaPattern(R"(\b(\d+),(\d+)\b)");  // Tìm số có dấu `,`
//     std::string fixedJson = std::regex_replace(jsonStdStr, invalidCommaPattern, "$1.$2");  // Thay `,` thành `.`
    
//     return QString::fromStdString(fixedJson);  // Trả về QString (không phải tham chiếu)
// }



// void Backend::setLanguage(const QString &languageCode) {
//     // in debug
//     ROS_INFO_STREAM(languageCode.toStdString());    
//     // Xóa translator cũ (nếu có)
//     qApp->removeTranslator(&m_translator);

//     // Load file ngôn ngữ
//     QString languageFile = ":/translations/app_" + languageCode + ".qm";
//     if (m_translator.load(languageFile)) {
//         ROS_INFO_STREAM("Load language file: " << languageFile.toStdString());
//         qApp->installTranslator(&m_translator);
//     }
//     ROS_INFO_STREAM("Load language file failed");
// }

void Backend::setLanguage(const QString &languageCode) {
    ROS_INFO_STREAM("Set language :"<< languageCode.toStdString());   
    qApp->removeTranslator(&m_translator);
    if (m_translator.load(":/translations/app_" + languageCode + ".qm")) {
        ROS_INFO_STREAM("Set :"<< languageCode.toStdString());
        qApp->installTranslator(&m_translator);
        if(m_currentLanguage != languageCode)
        {
            emit languageChanged();
            m_currentLanguage = languageCode;
        }
        // emit languageChanged();
        // m_currentLanguage = languageCode;
    }
}

QString Backend::currentLanguage() const {
    return m_currentLanguage;
}




/*

    ____    _    _     _     ____    _    ____ _  ______
   / ___|  / \  | |   | |   | __ )  / \  / ___| |/ / ___|
  | |     / _ \ | |   | |   |  _ \ / _ \| |   | ' /\___ \
  | |___ / ___ \| |___| |___| |_) / ___ \ |___| . \ ___) |
   \____/_/   \_\_____|_____|____/_/   \_\____|_|\_\____/


*/

void Backend::palletStatusCallback(const std_msgs::Empty &msg)
{
    // updateFetchedList();
}

// Hàm chuyển đổi số thực thành chuỗi với độ chính xác mong muốn
// std::string Backend::toStringWithPrecision(float value, int precision) {
//     std::ostringstream out;
//     out << std::fixed << std::setprecision(precision) << value;
//     return out.str();
// }
json Backend::lookupPalletModel(std::string model, std::string count)
{
    json object_pallet;
    json filter;
    filter[keys.merchandise] = model;
    filter[keys.count] = count;

    std::string result;
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_model, filter.dump(), result);

    if (!result.empty())
    {
        object_pallet = json::parse(result);
        return object_pallet;
    }
    else
    {
        // ROS_ERROR("Can't find Merchandise2");
        return object_pallet;
    }
}
bool Backend::servicePopPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res)
{
    json empty = {};
    json filter;
    filter[keys.queueIndex] = 1;
    std::string result = "";
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_queue, filter.dump(), result);

    if (result.empty())
    {
        res.respond = empty.dump();
        return 1;
    }
    // Chuyển đổi tài liệu thành JSON
    json object_ = json::parse(result);
    object_.erase("_id");
    object_.erase(keys.queueIndex);

    // Update collection_model
    std::string model_pallet = object_[keys.merchandise];
    std::string count_pallet = object_[keys.count];

    json filter_pallet;
    std::string result_pallet;

    filter_pallet[keys.merchandise] = model_pallet;
    filter_pallet[keys.count] = count_pallet;

    dbClient_->fetchFromCollection(database, collection_model, filter_pallet.dump(), result_pallet);
    if (result_pallet.empty())
    {
        res.respond = empty.dump();
        return 1;
    }
    json object_pallet = json::parse(result_pallet);
    // Kiểm tra và in ra kết quả
    object_pallet.erase("_id");
    object_.merge_patch(object_pallet);

    ResponseFormat respData(object_);

    res.respond = respData.getDoc();

    try
    {
        dbClient_->removeMidleCollection(database, collection_queue, filter.dump());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        res.respond = empty.dump();
        return 1;
    }

    return 1;
}
bool Backend::serviceLookupPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res)
{
    arrangeQueue();
    json empty = {};
    json filter;
    filter[keys.queueIndex] = 1;
    std::string result = "";
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_queue, filter.dump(), result);

    if (result.empty())
    {
        res.respond = empty.dump();
        return 1;
    }
    // Chuyển đổi tài liệu thành JSON
    json object_ = json::parse(result);
    object_.erase("_id");
    object_.erase(keys.queueIndex);

    // Update collection_model
    std::string model_pallet = object_[keys.merchandise];
    std::string count_pallet = object_[keys.count];

    json filter_pallet;
    std::string result_pallet;

    filter_pallet[keys.merchandise] = model_pallet;
    filter_pallet[keys.count] = count_pallet;

    dbClient_->fetchFromCollection(database, collection_model, filter_pallet.dump(), result_pallet);
    if (result_pallet.empty())
    {
        res.respond = empty.dump();
        return 1;
    }
    json object_pallet = json::parse(result_pallet);
    // Kiểm tra và in ra kết quả
    object_pallet.erase("_id");
    object_.merge_patch(object_pallet);

    ResponseFormat respData(object_);

    res.respond = respData.getDoc();

    return 1;
}
bool Backend::serviceAppendPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res)
{

    // Chèn vào MongoDB
    try
    {
        ROS_INFO_STREAM("call service append success");
        json data_obj = json::parse(req.request);
        std::lock_guard<std::mutex> lock(mutex_);
        data_obj["queue"] = dbClient_->getCollectionSize(database, collection_queue) + 1;

        ModelQueue model_queue(data_obj);
        dbClient_->writeToCollection(database, collection_queue, model_queue.getDoc());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        return false;
    }

    // updateFetchedList();
    res.respond = "service success";
    return true;
}

void Backend::arrangeQueue()
{
    // // Lấy tất cả các document từ collection và sắp xếp theo trường keys.queueIndex
    // auto cursor = collection_queue.find(
    //     bsoncxx::builder::stream::document{} << bsoncxx::builder::stream::finalize,
    //     mongocxx::options::find{}.sort(bsoncxx::builder::stream::document{} << keys.queueIndex << 1 << bsoncxx::builder::stream::finalize));

    // std::vector<bsoncxx::document::value> documents;
    // for (auto &&doc : cursor) {
    //     documents.push_back(bsoncxx::document::value(doc));
    // }

    // // Cập nhật lại các giá trị queue
    // int new_queue_value = 1;
    // for (auto &doc : documents) {
    //     auto id = doc["_id"].get_oid().value;
    //     auto filter = bsoncxx::builder::stream::document{} << "_id" << id << bsoncxx::builder::stream::finalize;
    //     auto update = bsoncxx::builder::stream::document{} << "$set" << bsoncxx::builder::stream::open_document
    //                                                        << keys.queueIndex << new_queue_value++
    //                                                        << bsoncxx::builder::stream::close_document << bsoncxx::builder::stream::finalize;
    //     collection_queue.update_one(filter.view(), update.view());
    // }
}
std::string Backend::switchColorType(int type)
{
    if (type == 0)
    {
        return "#ffeb3b";
    }
    else if (type == 1)
    {
        return "#ff9800";
    }
    else if (type == 3)
    {
        return "#2196f3";
    }
    else if (type == 4)
    {
        return "#4caf50";
    }
    return "#CFD8DC";
}
void Backend::colorPalletQueue(const std::vector<std::string> &result)
{
    // // qDebug() << "Now color pallet queue: " << result.size() << "\n";
    // std::string color = "";
    // rootObject = engine->rootObjects().first();

    // int index = 1; // start from cell 1

    // for (auto &&doc : result)
    // {
    //     json palletJson = json::parse(doc);
    //     if (!(palletJson.contains(keys.palletType) && palletJson[keys.palletType].is_string()))
    //     {
    //         // qDebug() << "Queue cell has invalid data. \n";
    //         ++index;
    //         continue;
    //     }

    //     int type = std::stoi(palletJson[keys.palletType].get<std::string>());

    //     // Switch color base on pallet_type
    //     color = switchColorType(type);

    //     // create object name
    //     std::string obj_ = "zone_" + std::to_string(index) + "_queue";

    //     QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(obj_));
    //     if (!item)
    //     {
    //         // qDebug() << "Can't find cell object_name: " << obj_ << "\n";
    //         ++index;
    //         continue;
    //     }
    //     // qDebug() << "found " << obj_ << "\n";
    //     item->setProperty("color", QColor(QString::fromStdString(color)));
    //     ++index;
    // }
    // // set color for the rest of cell
    // int queueCells = 14;
    // for (size_t i = index; i < queueCells + 1; i++)
    // {
    //     std::string obj_ = "zone_" + std::to_string(i) + "_queue";
    //     QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(obj_));
    //     if (!item)
    //     {
    //         // qDebug() << "Can't find empty cell object_name: " << obj_ << "\n";
    //         continue;
    //     }
    //     item->setProperty("color", QColor(QString::fromStdString("#CFD8DC")));
    // }
}

void Backend::colorPalletBuffer(const std::vector<std::string> &result)
{
    // std::string color = "";
    // rootObject = engine->rootObjects().first();

    // int index = 1; // start from cell 1

    // for (auto &&doc : result)
    // {
    //     json palletJson = json::parse(doc);
    //     if (!(palletJson.contains("type") && palletJson["type"].is_number_integer()))
    //     {
    //         qDebug() << "Buffer cell has invalid data. \n";
    //         ++index;
    //         continue;
    //     }

    //     int type = palletJson["type"].get<int>();

    //     // Switch color base on pallet_type
    //     color = switchColorType(type);

    //     // create object name
    //     std::string obj_ = "zone_" + std::to_string(index);

    //     QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(obj_));
    //     if (!item)
    //     {
    //         // qDebug() << "Can't find cell object_name: " << obj_ << "\n";
    //         ++index;
    //         continue;
    //     }
    //     // qDebug() << "found " << obj_ << "\n";
    //     item->setProperty("color", QColor(QString::fromStdString(color)));
    //     ++index;
    // }
}

/**
 * @brief color all pallet cells
 *
 */
void Backend::updateFetchedList()
{
    // std::cout << " update init\n";
    connect(&threadManager, &ThreadPoolManager::getAllQueueCompleted, this, &Backend::initQueueListModel, Qt::UniqueConnection);
    connect(&threadManager, &ThreadPoolManager::getAllBufferCompleted, this, &Backend::initBufferListModel, Qt::UniqueConnection);
    std::lock_guard<std::mutex> lock(mutex_);
    std::vector<std::string> collectionList = {collection_queue, collection};
    GetCellsProperties *getAllQueue = new GetCellsProperties(dbClient_, collectionList);
    threadManager.executeTask(getAllQueue);
}

/*

                                 ____  ____    _                     _ _
    __ _ _   _  ___ _   _  ___  |  _ \| __ )  | |__   __ _ _ __   __| | | ___ _ __ ___
   / _` | | | |/ _ \ | | |/ _ \ | | | |  _ \  | '_ \ / _` | '_ \ / _` | |/ _ \ '__/ __|
  | (_| | |_| |  __/ |_| |  __/ | |_| | |_) | | | | | (_| | | | | (_| | |  __/ |  \__ \
   \__, |\__,_|\___|\__,_|\___| |____/|____/  |_| |_|\__,_|_| |_|\__,_|_|\___|_|  |___/
      |_|

*/

void Backend::getDataQueue(const int &id)
{
    ROS_ERROR_STREAM("set QUEUE for " << id);
    json filter;
    filter[keys.queueIndex] = id;
    std::string fetchedQueue = "";

    // std::cout << "FILTER: " << filter.dump() << "\n";
    dbClient_->fetchFromCollection(database, collection_queue, filter.dump(),
                                   fetchedQueue);
    // std::cout << "FETCHED JSON: " << fetchedStr << "\n";

    if (fetchedQueue == "")
    {
        qDebug() << "GetQueueTask Task failed.";
        return;
    }
    json fetchedQueueJson;
    try
    {
        fetchedQueueJson = json::parse(fetchedQueue);
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        return;
    }

    // search model to get dimensions and type
    std::string merchandise, count;
    merchandise = fetchedQueueJson.at(keys.merchandise).get<std::string>();
    count = fetchedQueueJson.at(keys.count).get<std::string>();
    json filterModel;
    if (merchandise == "" || count == "")
    {
        return;
    }
    filterModel[keys.merchandise] = merchandise;
    filterModel[keys.count] = count;
    std::string fetchedModel = "";
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_model, filterModel.dump(),
                                   fetchedModel);

    if (fetchedModel == "")
    {
        // std::cerr << "Can not find model\n";
        emit queueJsonFetched(QString::fromStdString(fetchedQueueJson.dump())); // leave unknown fields empty
        return;
    }
    json fetchedModelJson;
    try
    {
        fetchedModelJson = json::parse(fetchedModel);
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        emit queueJsonFetched(QString::fromStdString(fetchedQueueJson.dump()));
        return;
    }

    // add missing data to queue view
    fetchedQueueJson[keys.height] = fetchedModelJson.at(keys.height);
    fetchedQueueJson[keys.width] = fetchedModelJson.at(keys.width);
    fetchedQueueJson[keys.length] = fetchedModelJson.at(keys.length);
    fetchedQueueJson[keys.palletType] = fetchedModelJson.at(keys.palletType);

    // show the data to queue view
    emit queueJsonFetched(QString::fromStdString(fetchedQueueJson.dump()));
}
void Backend::addDataQueue(const QString &jsonStr)
{
    ROS_ERROR_STREAM("add new doc toQUEUE");
    // qDebug() << "AddQueueTask started on thread:" << QThread::currentThread();

    json editQueueData;
    try
    {
        editQueueData = json::parse(jsonStr.toStdString());
        std::cout << "request save:" << editQueueData.dump() << "\n";
    }
    catch (const std::exception &e)
    {
        qDebug() << e.what() << '\n';
        emit queueJsonAddFailed("AddQueueTask failed.");
        return;
    }

    if (!(editQueueData.contains(keys.merchandise) &&
          editQueueData.contains(keys.count) &&
          editQueueData.contains(keys.queueIndex) &&
          editQueueData.contains(keys.palletInfo)))
    {
        qDebug() << "No input merchandise and count to add";
        emit queueJsonAddFailed("AddQueueTask failed.");
        return;
    }
    // Check position availability
    json queueFilter;
    std::string queueStr = ""; // fetched queue
    if (false)
    {
        queueFilter[keys.queueIndex] = editQueueData[keys.queueIndex];
        try
        {
            std::lock_guard<std::mutex> lock(mutex_);
            dbClient_->fetchFromCollection(database, collection_queue, queueFilter.dump(), queueStr);
        }
        catch (const std::exception &e)
        {
            // Error when fetching queue
            emit queueJsonAddFailed("AddQueueTask failed.");
            return;
        }
        // if (queueStr != "")
        // {
        //     // Already have a queue at this position
        //     emit queueJsonAddFailed("Already have a queue at this position.");
        //     return;
        // }
    }

    // check for model
    json modelFilter;
    std::string modelStr = ""; // fetched model
    if (false)
    {
        modelFilter[keys.merchandise] = editQueueData[keys.merchandise];
        modelFilter[keys.count] = editQueueData[keys.count];
        try
        {
            std::lock_guard<std::mutex> lock(mutex_);
            dbClient_->fetchFromCollection(database, collection_model, modelFilter.dump(), modelStr);
        }
        catch (const std::exception &e)
        {
            // Error when fetching model
            emit queueJsonAddFailed("AddQueueTask failed.");
            return;
        }

        json modelJson = json::parse(modelStr);
    }

    // TODO: when add to queue -> check the size of collection -> insert new doc to collection -> increase the queue of doc which queue > inserted doc's queue
    queueFilter[keys.queueIndex] = editQueueData[keys.queueIndex].is_number() ? editQueueData[keys.queueIndex].get<int>() : std::stoi(editQueueData[keys.queueIndex].get<std::string>());

    try
    {
        dbClient_->addMidleCollection(database, collection_queue, queueFilter.dump(), editQueueData.dump());
    }
    catch (const std::exception &e)
    {
        qDebug() << e.what() << '\n';
        emit queueJsonAddFailed("AddQueueTask failed.");
        return;
    }
    emit queueJsonAdded();
}

void Backend::saveDataQueue(const QString &jsonstr)
{
    json modelFilter;
    std::string modelStr = ""; // fetched model
    json jsonToFilter;
    json jsonToSave;
    json filter;
    json modelJson;

    json editQueueData;
    try
    {
        std::string palletStr = jsonstr.toStdString();
        editQueueData = json::parse(palletStr);
    }
    catch (const std::exception &e)
    {
        // qDebug() << e.what() << '\n';
        emit queueJsonEditFailed("Save data failed.");
        return;
    }

    if (!(editQueueData.contains(keys.merchandise) &&
          editQueueData.contains(keys.count)))
    {
        emit queueJsonEditFailed("Save data failed.");
        return;
    }
    // TODO: Look for model of request edit
    modelFilter[keys.merchandise] = editQueueData[keys.merchandise];
    modelFilter[keys.count] = editQueueData[keys.count];
    // Search for model
    if (false)
    {
        try
        {
            std::lock_guard<std::mutex> lock(mutex_);
            dbClient_->fetchFromCollection(database, collection_model, modelFilter.dump(), modelStr);
        }
        catch (const std::exception &e)
        {
            // qDebug() << e.what() << '\n';
            emit queueJsonEditFailed("Save data failed.");
            return;
        }
        if (modelStr == "")
        {
            // qDebug() << "MODEL IS NOT IN DataBase" << '\n';
            emit queueJsonEditFailed("Save data failed: Model not found.");
            return;
        }
        modelJson = json::parse(modelStr);
    }

    // TODO: concat request save json and model json to make a json which will be saved
    jsonToSave["$set"] = {
        {keys.merchandise, editQueueData[keys.merchandise]},
        {keys.count, editQueueData[keys.count]},
        {keys.palletInfo, editQueueData[keys.palletInfo]}};

    filter[keys.queueIndex] = std::stoi(editQueueData[keys.queueIndex].get<std::string>());
    try
    {
        std::lock_guard<std::mutex> lock(mutex_);
        dbClient_->editInCollection(database, collection_queue, filter.dump(),
                                    jsonToSave.dump());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        // qDebug() << "task failed";
        emit queueJsonEditFailed("Save data failed.");
    }
    QString result = "OK";
    // qDebug() << "EditQueueTask finishe                                                                                                                                                                                                               d.";
    emit queueJsonEdited();
}

void Backend::deleteDataQueue(const int &id)
{
    ROS_ERROR_STREAM("delete QUEUE for " << id);
    std::lock_guard<std::mutex> lock(mutex_);
    json filter;
    filter[keys.queueIndex] = id;

    try
    {
        dbClient_->removeMidleCollection(database, collection_queue, filter.dump());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        // qDebug() << "task failed";
        emit queueJsonDeleteFailed("Delete data failed.");
    }
    emit queueJsonDeleted();
    emit pQueueListModelChanged();
}

/**
 * @brief Getter for QVariantList
 *
 * @return QVariantList
 */
QVariantList Backend::getQueueListModel() const
{
    qDebug() << "pQueueListModel_: " << pQueueListModel_.size() << "\n";
    return pQueueListModel_;
}

/**
 * @brief Update the QVariantList base on the result
 *
 * @param result
 */
void Backend::initQueueListModel(const std::vector<std::string> &result)
{
    // std::cout << "updateQueueModel\n";
    pQueueListModel_.clear();
    // std::cout << "updateQueueModel: " << pQueueListModel_.size() << "\n";
    if (result.empty())
    {
        emit pQueueListModelChanged();
        return;
    }
    for (const auto &jsonString : result)
    {
        json fetchedQueueJson;
        try
        {
            fetchedQueueJson = json::parse(jsonString);
        }
        catch (const std::exception &e)
        {
            std::cerr << e.what() << '\n';
            return;
        }

        // search model to get dimensions and type
        std::string merchandise, count;
        merchandise = fetchedQueueJson.at(keys.merchandise).get<std::string>();
        count = fetchedQueueJson.at(keys.count).get<std::string>();
        json filterModel;
        if (merchandise == "" || count == "")
        {
            continue;
        }
        filterModel[keys.merchandise] = merchandise;
        filterModel[keys.count] = count;
        std::string fetchedModel = "";
        std::lock_guard<std::mutex> lock(mutex_);
        dbClient_->fetchFromCollection(database, collection_model, filterModel.dump(),
                                       fetchedModel);

        if (fetchedModel == "")
        {
            // std::cerr << "Can not find model\n";
            // add the data to queue view model
            QJsonDocument doc = QJsonDocument::fromJson(QByteArray::fromStdString(fetchedQueueJson.dump()));
            if (doc.isObject())
            {
                pQueueListModel_.append(doc.object().toVariantMap());
            }
            continue;
        }
        json fetchedModelJson;
        try
        {
            fetchedModelJson = json::parse(fetchedModel);
        }
        catch (const std::exception &e)
        {
            std::cerr << e.what() << '\n';
            // add the data to queue view model
            QJsonDocument doc = QJsonDocument::fromJson(QByteArray::fromStdString(fetchedQueueJson.dump()));
            if (doc.isObject())
            {
                pQueueListModel_.append(doc.object().toVariantMap());
            }
            continue;
        }

        // add missing data to queue view
        fetchedQueueJson[keys.height] = fetchedModelJson.at(keys.height).is_number() ? fetchedModelJson.at(keys.height).get<double>() : std::stod(fetchedModelJson.at(keys.height).get<std::string>());
        fetchedQueueJson[keys.width] = fetchedModelJson.at(keys.width).is_number() ? fetchedModelJson.at(keys.width).get<double>() : std::stod(fetchedModelJson.at(keys.width).get<std::string>());
        fetchedQueueJson[keys.length] = fetchedModelJson.at(keys.length).is_number() ? fetchedModelJson.at(keys.length).get<double>() : std::stod(fetchedModelJson.at(keys.length).get<std::string>());
        fetchedQueueJson[keys.palletType] = fetchedModelJson.at(keys.palletType).is_number() ? fetchedModelJson.at(keys.palletType).get<int>() : std::stoi(fetchedModelJson.at(keys.palletType).get<std::string>());

        // add the data to queue view model
        QJsonDocument doc = QJsonDocument::fromJson(QByteArray::fromStdString(fetchedQueueJson.dump()));
        if (doc.isObject())
        {
            pQueueListModel_.append(doc.object().toVariantMap());
        }
    }
    // qDebug() << "pQueueListModel_2: " << pQueueListModel_.size() << "\n";
    emit pQueueListModelChanged();
}

void Backend::addDataModel(QString jsonstring)
{
    // TODO: check fields
    json fetchedQueueJson;
    try
    {
        fetchedQueueJson = json::parse(jsonstring.toStdString());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        emit modelJsonAddFailed(QString::fromStdString(e.what()));
        return;
    }
    std::string merchandise, count;
    merchandise = fetchedQueueJson.at(keys.merchandise).get<std::string>();
    count = fetchedQueueJson.at(keys.count).get<std::string>();
    json filterModel;
    if (merchandise == "" || count == "")
    {
        emit modelJsonAddFailed(QString::fromStdString("Filter error"));
    }
    filterModel[keys.merchandise] = merchandise;
    filterModel[keys.count] = count;
    std::string fetchedModel = "";
    std::lock_guard<std::mutex> lock(mutex_);
    std::cout << "fetch: " << merchandise << " - " << count << "\n";
    dbClient_->fetchFromCollection(database, collection_model, filterModel.dump(),
                                   fetchedModel);

    // TODO: Do not add if model and count is existed
    if (fetchedModel != "")
    {
        emit modelJsonAddFailed(QString::fromStdString("Model is already existed"));
        return;
    }

    try
    {
        json modelJson = json::parse(jsonstring.toStdString());
        ModelPallet modelPallet(modelJson);
        dbClient_->writeToCollection(database, collection_model, modelPallet.getDoc());
    }
    catch (const std::exception &e)
    {
        // std::cerr << e.what() << '\n';
        emit modelJsonAddFailed(QString::fromStdString(e.what()));
        return;
    }
    emit modelJsonAdded();
}
void Backend::saveDataModel(QString jsonstring)
{
    // TODO: check fields
    json fetchedQueueJson;
    try
    {
        fetchedQueueJson = json::parse(jsonstring.toStdString());
    }
    catch (const std::exception &e)
    {
        std::cerr << e.what() << '\n';
        emit modelJsonEditFailed(QString::fromStdString(e.what()));
        return;
    }
    std::string merchandise, count;
    merchandise = fetchedQueueJson.at(keys.merchandise).get<std::string>();
    count = fetchedQueueJson.at(keys.count).get<std::string>();
    json filterModel;
    if (merchandise == "" || count == "")
    {
        emit modelJsonEditFailed(QString::fromStdString("Filter error"));
    }
    filterModel[keys.merchandise] = merchandise;
    filterModel[keys.count] = count;
    std::string fetchedModel = "";
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_model, filterModel.dump(),
                                   fetchedModel);

    // TODO: Do not save if model and count is not existed
    if (fetchedModel == "")
    {
        emit modelJsonEditFailed(QString::fromStdString("No saved model"));
        return;
    }
    try
    {
        json filter, jsonToSave;
        json editBufferData = json::parse(jsonstring.toStdString());

        filter[keys.merchandise] = editBufferData[keys.merchandise].get<std::string>();
        filter[keys.count] = editBufferData[keys.count].is_number() ? std::to_string(editBufferData[keys.count].get<int>()) : editBufferData[keys.count].get<std::string>();
        std::cout << "filter" << filter.dump() << "\n";
        jsonToSave["$set"] = {
            {keys.merchandise, editBufferData[keys.merchandise]},
            {keys.count, editBufferData[keys.count]},
            {keys.palletType, editBufferData[keys.palletType]},
            {keys.height, editBufferData[keys.height]},
            {keys.width, editBufferData[keys.width]},
            {keys.length, editBufferData[keys.length]}};

        dbClient_->editInCollection(database, collection_model, filter.dump(), jsonToSave.dump());
    }
    catch (const std::exception &e)
    {
        // std::cerr << e.what() << '\n';
        emit modelJsonEditFailed(QString::fromStdString(e.what()));
        return;
    }
    emit modelJsonEdited();
}
void Backend::deleteDataModel(QString jsonstring)
{
    try
    {
        std::cout << "filter: " << jsonstring.toStdString() << "\n";
        std::lock_guard<std::mutex> lock(mutex_);
        dbClient_->eraseFromCollection(database, collection_model, jsonstring.toStdString());
    }
    catch (const std::exception &e)
    {
        // std::cerr << e.what() << '\n';
        // // qDebug() << "task failed";
        emit modelJsonDeleteFailed(QString::fromStdString(e.what()));
        return;
    }
    emit modelJsonDeleted();
}

/**
 * @brief Search model base on Merchandise and count
 *
 * @param merchandise
 * @param count
 */
void Backend::searchModel(const QString &merchandise, const QString &count)
{
    std::cout << "search: " << merchandise.toStdString() << "&&" << count.toStdString() << "\n";
    json filter;
    if (merchandise == "" || count == "")
    {
        return;
    }
    filter[keys.merchandise] = merchandise.toStdString();
    filter[keys.count] = count.toStdString();
    std::string fetchedStr = "";
    std::lock_guard<std::mutex> lock(mutex_);
    dbClient_->fetchFromCollection(database, collection_model, filter.dump(),
                                   fetchedStr);
    json fetchedJson;
    if (fetchedStr == "")
    {
        std::cerr << "Can not find model\n";
        queueSeekModelDone(QString::fromStdString(fetchedJson.dump()));
        modelJsonFetched(QString::fromStdString(fetchedJson.dump()));
        return;
    }
    // set the position index to max
    fetchedJson = json::parse(fetchedStr);
    auto queueSize = dbClient_->getCollectionSize(database, collection_queue);

    // TODO: keep the current queue being displayed
    std::string obj_ = "_Id__";
    QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(obj_));
    if (item)
    {
        QVariant current_queue = item->property("text");
        fetchedJson[keys.queueIndex] = current_queue.isValid() ? current_queue.toInt() : (queueSize + 1);
    }
    // Output a string to be update on screen
    queueSeekModelDone(QString::fromStdString(fetchedJson.dump()));
    modelJsonFetched(QString::fromStdString(fetchedJson.dump()));
}

/**
 * @brief Increase size of queue collection
 *
 */
void Backend::expandQueue()
{
    auto queueSize = dbClient_->getCollectionSize(database, collection_queue);
    json fetchedJson;
    fetchedJson[keys.queueIndex] = queueSize + 1;
    emit queueJsonFetched(QString::fromStdString(fetchedJson.dump()));
}

/**
 * @brief Change index of 2 documents for switching their position in Listview
 *
 * @param from
 * @param to
 */
void Backend::switchDocs(int from, int to)
{
    std::string currentDoc, destDoc;
    json filter, update;

    // Fetch doc at queue number
    filter = json::object();
    filter[keys.queueIndex] = from + 1;
    dbClient_->fetchFromCollection(database, collection_queue, filter.dump(), currentDoc);

    filter = json::object();
    filter[keys.queueIndex] = to + 1;
    dbClient_->fetchFromCollection(database, collection_queue, filter.dump(), destDoc);

    if (currentDoc == "" && destDoc == "")
    {
        std::cerr << "Fetch empty doc" << "\n";
        return;
    }

    json currentDoc_json = json::parse(currentDoc);
    json destDoc_json = json::parse(destDoc);

    std::cout << "currentDoc_json: " << currentDoc_json << "\n";
    std::cout << "destDoc_json: " << destDoc_json << "\n";

    // Switch queue number of destination doc and current doc
    currentDoc_json[keys.queueIndex] = to + 1;
    destDoc_json[keys.queueIndex] = from + 1;

    filter = json::object();
    filter["_id"]["$oid"] = currentDoc_json["_id"]["$oid"].get<std::string>();
    std::cout << "currentDoc_json OID: " << filter.dump() << "\n";
    dbClient_->editInCollection(database, collection_queue, filter.dump(), currentDoc_json.dump());

    filter = json::object();
    filter["_id"]["$oid"] = destDoc_json["_id"]["$oid"].get<std::string>();
    dbClient_->editInCollection(database, collection_queue, filter.dump(), destDoc_json.dump());

    // Trigger update view
    emit pQueueListModelChanged();
}

/*

   _            __  __             ____  ____    _                     _ _
  | |__  _   _ / _|/ _| ___ _ __  |  _ \| __ )  | |__   __ _ _ __   __| | | ___ _ __ ___
  | '_ \| | | | |_| |_ / _ \ '__| | | | |  _ \  | '_ \ / _` | '_ \ / _` | |/ _ \ '__/ __|
  | |_) | |_| |  _|  _|  __/ |    | |_| | |_) | | | | | (_| | | | | (_| | |  __/ |  \__ \
  |_.__/ \__,_|_| |_|  \___|_|    |____/|____/  |_| |_|\__,_|_| |_|\__,_|_|\___|_|  |___/


*/

void Backend::getDataBuffer(const int &id)
{
    ROS_ERROR_STREAM("set BUFFER for " << id);
    std::lock_guard<std::mutex> lock(mutex_);
    // qDebug() << "GetBufferTask started on thread:" << QThread::currentThread();
    json filter;
    filter["stt"] = id;
    std::string fetchedStr = "";

    dbClient_->fetchFromCollection(database, collection, filter.dump(),
                                   fetchedStr);
    if (fetchedStr != "")
    {
        QString result = QString::fromStdString(fetchedStr);
        emit bufferJsonFetched(result);
    }
}

/**
 * @brief Add new data to buffer collection
 *
 * @param id
 * @param jsonStr
 */
void Backend::addDataBuffer(const QString &jsonStr)
{
    // // List of required keys for each JSON object
    // std::vector<std::string> modelJsonKeys = {keys.merchandise, keys.count};
    // std::vector<std::string> addBufferKeys = {
    //     keys.height, keys.width, keys.length, keys.palletType,
    //     keys.zoneId, keys.columnId, keys.locationId, keys.palletInfo};

    // json modelFilter;
    // std::string modelStr = "";  // fetched model
    // json jsonToSave;
    // json bufferFilter;

    // // qDebug() << "request save: " << editStr_ << "\n";
    // json addBufferData = json::parse(jsonStr);

    // // Check for model keys first
    // if (keys.hasRequiredKeys(addBufferData, modelJsonKeys)) {
    //     // Search for model
    //     modelFilter[keys.merchandise] = addBufferData[keys.merchandise];
    //     modelFilter[keys.count] = addBufferData[keys.count];
    //     try {
    //         std::lock_guard<std::mutex> lock(mutex_);
    //         dbClient_->fetchFromCollection(database, collection_model, modelFilter.dump(), modelStr);
    //     } catch (const std::exception &e) {
    //         // qDebug() << e.what() << '\n';
    //         emit bufferJsonAddFail(QString::fromStdString(e.what()));
    //         return;
    //     }
    //     if (modelStr == "") {
    //         // qDebug() << "MODEL IS NOT IN DataBase" << '\n';
    //         emit bufferJsonAddFail(QString::fromStdString("MODEL IS NOT IN DATABASE"));
    //         return;
    //     }
    //     json modelJson = json::parse(modelStr);

    //     // Check for keys availability in final docs which will be add to collection
    //     if (keys.hasRequiredKeys(addBufferData, addBufferKeys)) {
    //         // Data from text fields
    //         jsonToSave[keys.merchandise] = addBufferData[keys.merchandise];
    //         jsonToSave[keys.count] = addBufferData[keys.count];
    //         jsonToSave["stt"] = addBufferData["stt"].get<int>();
    //         jsonToSave[keys.zoneId] = addBufferData[keys.zoneId];
    //         jsonToSave[keys.columnId] = addBufferData[keys.columnId];
    //         jsonToSave[keys.locationId] = addBufferData[keys.locationId];
    //         jsonToSave[keys.palletInfo] = addBufferData[keys.palletInfo];
    //         // Data from model collection
    //         jsonToSave[keys.height] = modelJson[keys.height];
    //         jsonToSave[keys.width] = modelJson[keys.width];
    //         jsonToSave[keys.length] = modelJson[keys.length];
    //         jsonToSave[keys.palletType] = modelJson[keys.palletType];
    //     } else {
    //         emit bufferJsonAddFail(QString::fromStdString("Missing input param"));
    //         return;
    //     }

    //     // TODO: when add to queue -> check the size of collection -> insert new doc to collection -> increase the queue of doc which queue > inserted doc's queue
    //     bufferFilter["stt"] = addBufferData["stt"].get<int>();

    //     try {
    //         std::lock_guard<std::mutex> lock(mutex_);
    //         dbClient_->addMidleCollection(database, collection_queue, bufferFilter.dump(), jsonToSave.dump());
    //     } catch (const std::exception &e) {
    //         // qDebug() << e.what() << '\n';
    //         emit bufferJsonAddFail(QString::fromStdString(e.what()));
    //         return;
    //     }
    //     // qDebug() << "AddQueueTask finished.";
    //     emit bufferJsonAdded();
}
void Backend::saveDataBuffer(const QString &jsonstring)
{
    json modelFilter;
    std::string modelStr = ""; // fetched model
    json jsonToSave;
    json filter;
    
    ROS_INFO_STREAM("JSON RAW :" << jsonstring.toStdString());

    json editBufferData = json::parse(jsonstring.toStdString());

    ROS_INFO_STREAM("JSON EDIT :" << editBufferData);
    // Search for buffer id
    modelFilter[keys.bufferIndex] = editBufferData[keys.bufferIndex];
    try
    {   
        
        dbClient_->fetchFromCollection(database, collection, modelFilter.dump(), modelStr);
        ROS_INFO_STREAM("Model filter :" << modelFilter);
    }
    catch (const std::exception &e)
    {
        // qDebug() << e.what() << '\n';
        
        emit bufferJsonEditFailed(QString::fromStdString(e.what()));
        ROS_INFO_STREAM("Catch fetchFromCollection :" << e.what());
        return;
    }
    if (modelStr == "")
    {
        
        // qDebug() << "MODEL IS NOT IN DataBase" << '\n';
        emit bufferJsonEditFailed(QString::fromStdString("THIS BUFFER IS NOT IN DATABASE"));
        ROS_INFO_STREAM("MODEL IS NOT IN DataBase");
        return;
    }

    ROS_INFO_STREAM("Model STR :" << modelStr);
    std::string jsonStdStr = modelStr;  // Chuyển đổi QString sang std::string
    std::regex invalidCommaPattern(R"(\b(\d+),(\d+)\b)");  // Tìm số có dấu `,`
    std::string fixedJson = std::regex_replace(jsonStdStr, invalidCommaPattern, "$1.$2");  // Thay `,` thành `.`

    ROS_INFO_STREAM("Fixed JSON :" << fixedJson);
    // json modelJson = json::parse(modelStr);
    json modelJson;
    try
    {
        modelJson = json::parse(fixedJson);
    }
    catch (const std::exception &e)
    {
        ROS_INFO_STREAM("JSON parse error: " << e.what());
        emit bufferJsonEditFailed(QString::fromStdString("JSON parse error: " + std::string(e.what())));
        return;
    }

    ROS_INFO_STREAM("Model JSON :" << modelJson);


    json jsonToSaveSet = {
        {keys.bufferMerchandise, editBufferData[keys.bufferMerchandise]},
        {keys.bufferStatus, editBufferData[keys.bufferStatus]},
        {keys.count, editBufferData[keys.count]},
        {keys.zoneId, std::stoi(editBufferData.at(keys.zoneId).get<std::string>())},
        {keys.locationId, std::stoi(editBufferData.at(keys.locationId).get<std::string>())},
        {keys.columnId, std::stoi(editBufferData.at(keys.columnId).get<std::string>())},
        {keys.bufferType, std::stoi(editBufferData.at(keys.bufferType).get<std::string>())},
        {keys.height, std::stod(editBufferData.at(keys.height).get<std::string>())},
        {keys.width, std::stod(editBufferData.at(keys.width).get<std::string>())},
        {keys.length, std::stod(editBufferData.at(keys.length).get<std::string>())}};
    
    ROS_INFO_STREAM("JSON TO SAVE SET :" << jsonToSaveSet);
    jsonToSave["$set"] = jsonToSaveSet;

    filter[keys.bufferIndex] = editBufferData[keys.bufferIndex];
    try
    {
        std::lock_guard<std::mutex> lock(mutex_);
        dbClient_->editInCollection(database, collection, filter.dump(),
                                    jsonToSave.dump());
        ROS_INFO_STREAM("Edit buffer success");
    }
    catch (const std::exception &e)
    {
        // std::cerr << e.what() << '\n';
        emit bufferJsonEditFailed(QString::fromStdString(e.what()));
        ROS_INFO_STREAM("Catch editInCollection :" << e.what());
        return;
    }
    emit bufferJsonEdited();
    ROS_INFO_STREAM("Edit END");
}
void Backend::deleteDataBuffer(const QString &id)
{
    // qDebug() << "EraseQueueTask started on thread:" << QThread::currentThread();
    // Clear the data from doc

    json filter, jsonToSave;
    jsonToSave["$set"] = {
        {keys.bufferMerchandise, "free"},
        {keys.bufferStatus, "free"},
        {keys.bufferType, -1},
        {keys.zoneId, 1},
        {keys.locationId, 1},
        {keys.columnId, 1},
        {keys.bufferType, -1},
        {keys.height, 0},
        {keys.width, 0},
        {keys.length, 0}};
    filter[keys.bufferIndex] = id.toStdString();
    try
    {
        std::lock_guard<std::mutex> lock(mutex_);
        dbClient_->editInCollection(database, collection, filter.dump(),
                                    jsonToSave.dump());
    }
    catch (const std::exception &e)
    {
        // std::cerr << e.what() << '\n';
        // // qDebug() << "task failed";
        emit bufferJsonDeleteFailed(QString::fromStdString(e.what()));
    }
    emit bufferJsonDeleted();
}
/**
 * @brief Getter for QVariantList
 *
 * @return QVariantList
 */
QVariantList Backend::getBufferListModel() const
{
    // qDebug() << "pQueueListModel_: " << pQueueListModel_ << "\n";
    return pBufferListModel_;
}

/**
 * @brief Update the QVariantList base on the result
 *
 * @param result
 */
void Backend::initBufferListModel(const std::vector<std::string> &result)
{
    pBufferListModel_.clear();

    for (const auto &jsonString : result)
    {
        QJsonDocument doc = QJsonDocument::fromJson(QByteArray::fromStdString(jsonString));
        if (doc.isObject())
        {
            pBufferListModel_.append(doc.object().toVariantMap());
        }
    }
    // qDebug() << "pBufferListModel_: " << pBufferListModel_ << "\n";
    emit pBufferListModelChanged();
}

/*

                       _      _   ____  ____    _                     _ _
   _ __ ___   ___   __| | ___| | |  _ \| __ )  | |__   __ _ _ __   __| | | ___ _ __ ___
  | '_ ` _ \ / _ \ / _` |/ _ \ | | | | |  _ \  | '_ \ / _` | '_ \ / _` | |/ _ \ '__/ __|
  | | | | | | (_) | (_| |  __/ | | |_| | |_) | | | | | (_| | | | | (_| | |  __/ |  \__ \
  |_| |_| |_|\___/ \__,_|\___|_| |____/|____/  |_| |_|\__,_|_| |_|\__,_|_|\___|_|  |___/


*/

// void Backend::setModelBuffer(const int &id) {
//     ROS_ERROR_STREAM("set BUFFER for " << id);
//     // ThreadPoolManager threadManager;
//     connect(&threadManager, &ThreadPoolManager::getBufferTaskCompleted, this, &Backend::bufferJsonFetched, Qt::UniqueConnection);

//     json palletJson;

//     GetBufferTask *getBufferPallet = new GetBufferTask(dbClient_, id);
//     threadManager.executeTask(getBufferPallet);

//     //updateFetchedList();
// }
// void Backend::addModelBuffer(const int &id, const QString &jsonStr){
//     connect(&threadManager, &ThreadPoolManager::addBufferTaskCompleted, this, &Backend::BufferDbAdded, Qt::UniqueConnection);

//     std::string palletStr = QString::toStdString(jsonStr);

//     AddBufferTask *addBufferPallet = new AddBufferTask(dbClient_, id, palletStr);
//     threadManager.executeTask(addBufferPallet);
// }
// void Backend::saveModelBuffer(QString jsonstring) {
//     // nlohmann::json jsonObj = nlohmann::json::parse(jsonstring.toStdString());
//     // jsonObj["Buffer"] = std::stoi(jsonObj["Buffer"].get<std::string>());
//     // mongocxx::cursor cursor = collection_Buffer.find({});

//     // std::string id_ = jsonObj["_id"].get<std::string>();
//     // bsoncxx::oid id(id_);  // Thay bằng _id thực tế của bạn
//     // bsoncxx::builder::stream::document filter_builder;
//     // filter_builder << "_id" << id;

//     // ModelBuffer modelupdate(jsonObj, jsonObj["Buffer"]);
//     // modelupdate.update(collection_Buffer, filter_builder.view());
//     //updateFetchedList();
// }
// void Backend::deleteModelBuffer(QString jsonstring) {
//     // nlohmann::json jsonObj = nlohmann::json::parse(jsonstring.toStdString());
//     // jsonObj["Buffer"] = std::stoi(jsonObj["Buffer"].get<std::string>());
//     // mongocxx::cursor cursor = collection_Buffer.find({});

//     // std::string id_ = jsonObj["_id"].get<std::string>();
//     // bsoncxx::oid id(id_);  // Thay bằng _id thực tế của bạn
//     // bsoncxx::builder::stream::document filter_builder;
//     // filter_builder << "_id" << id;

//     // ModelBuffer modelupdate(jsonObj, jsonObj["Buffer"]);
//     // modelupdate.update(collection_Buffer, filter_builder.view());
//     //updateFetchedList();
// }

void Backend::switchColorBuffer(mongocxx::collection coll, std::string old_id)
{
}

void Backend::switchColorQueue(mongocxx::collection coll, std::string old_id, std::string update_id)
{
    std::string obj__ = "zone_" + old_id + "_queue";
    QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(obj__));

    if (item)
    {
        item->setProperty("color", QColor(QString::fromStdString("#CFD8DC")));
    }
    std::string obj_ = "zone_" + update_id + "_queue";
    // std::cout << obj_ << std::endl;
    QObject *itemz = rootObject->findChild<QObject *>(QString::fromStdString(obj_));

    if (itemz)
    {
        itemz->setProperty("color", QColor(QString::fromStdString("#EF5350")));
    }
}

void Backend::requestStop(const QString &str)
{
    std_stamped_msgs::StringStamped request_stop_msg;
    request_stop_msg.stamp = ros::Time::now();
    std::string data_ = "STOP";
    request_stop_msg.data = data_;
    robot_stop_pub.publish(request_stop_msg);

    std_stamped_msgs::StringService::Request req;
    std_stamped_msgs::StringService::Response res;
    std_stamped_msgs::StringService srv;
    req.request = "Hello, this is a request stop_trigger_manager ";

    // Đợi tối đa 2 giây để service sẵn sàng
    if (ros::service::waitForService("/stop_trigger_manager", ros::Duration(2)))
    {
        if (stop_error_agf.call(req, res))
        {
            ROS_INFO("Response: %s", res.respond.c_str());
        }
        else
        {
            ROS_ERROR("Failed to call service string_service");
        }
    }
    else
    {
        ROS_ERROR("Service /stop_trigger_manager not available after timeout.");
        emit serviceTimeout();
    }
}

void Backend::requestReset(const QString &str)
{
    std_stamped_msgs::StringService::Request req;
    std_stamped_msgs::StringService::Response res;

    req.request = "";

    // Đợi tối đa 2 giây để service sẵn sàng
    if (ros::service::waitForService("/reset_trigger_manager", ros::Duration(2)))
    {
        if (reset_error_agf.call(req, res))
        {
            ROS_INFO("Response: %s", res.respond.c_str());
        }
        else
        {
            ROS_ERROR("Failed to call service string_service");
        }
    }
    else
    {
        ROS_ERROR("Service /reset_error_agf not available after timeout.");
        emit serviceTimeout();
    }
}

void Backend::updateMerchandiseList()
{
    qDebug() << "updapteMerchandiseList\n";
    // Look for all unique merchandise in pallet_model collection
    std::vector<std::string> merchandiseList;
    dbClient_->getUniqueList(database, collection_model, keys.merchandise, merchandiseList);
    // convert std::string to QString
    for (const auto &item : merchandiseList)
    {
        modelMerchandiseList_ << QString::fromStdString(item);
    }
}
void Backend::updateCountList()
{
    // Look for all unique count in pallet_model collection
    std::vector<std::string> countList;
    dbClient_->getUniqueList(database, collection_model, keys.count, countList);
    // convert std::string to QString
    for (const auto &item : countList)
    {
        modelCountList_ << QString::fromStdString(item);
    }
}

QStringList Backend::getMerchandiseList()
{
    return modelMerchandiseList_;
}
QStringList Backend::getCountList()
{
    return modelCountList_;
}
void Backend::updateComboBox(QString model, QString count)
{
    // std::string model_string = model.toStdString();
    // std::string count_string = count.toStdString();
    // json model_data = lookupPalletModel(model_string, count_string);
    // // std::cout << model_string << std::endl;
    // if (!model_data.empty()) {
    //     // model_data.erase("_id");

    //     model_data.erase(keys.merchandise);
    //     model_data.erase(keys.count);

    //     for (auto it = model_data.begin(); it != model_data.end(); ++it) {
    //         std::string key = "_" + it.key() + "__";  // Lấy tên key
    //         auto value = it.value();                  // Lấy giá trị
    //         rootObject = engine->rootObjects().first();
    //         if (key == "__id__") {
    //             bsoncxx::builder::stream::document filter_model_pallet;
    //             filter_model_pallet << "$and" << bsoncxx::builder::stream::open_array
    //                                 << bsoncxx::builder::stream::open_document
    //                                 << keys.merchandise << model_string  // Điều kiện 1
    //                                 << bsoncxx::builder::stream::close_document
    //                                 << bsoncxx::builder::stream::open_document
    //                                 << keys.count << count_string  // Điều kiện 2
    //                                 << bsoncxx::builder::stream::close_document
    //                                 << bsoncxx::builder::stream::close_array;

    //             // Thực hiện tìm kiếm một tài liệu
    //             auto result_pallet = collection_model.find_one(filter_model_pallet.view());
    //             if (result_pallet) {
    //                 bsoncxx::document::view view_pallet = result_pallet->view();
    //                 QObject *itempp = rootObject->findChild<QObject *>(QString::fromStdString("__id__"));
    //                 if (itempp) {
    //                     itempp->setProperty("text", QString::fromStdString(view_pallet["_id"].get_oid().value.to_string()));
    //                 }
    //             }
    //         } else {
    //             QObject *item = rootObject->findChild<QObject *>(QString::fromStdString(key));
    //             if (item) {
    //                 QString propertyValue = QString::fromStdString(value.get<std::string>());

    //                 item->setProperty("text", propertyValue);
    //             }
    //         }
    //     }
    // }
    // std::cout << model_string << std::endl;
    // //updateFetchedList();
}
void Backend::deleteModelImport()
{
    dbClient_->eraseFromCollection(database, collection_model, "{}");
    emit modelDbClear();
}
QString Backend::openFileDialog()
{
    std::string status = "";
    updateStatusStr = QString::fromStdString(status);
    QString fileName = QFileDialog::getOpenFileName(nullptr, "Chọn file", "", "All Files (*)");
    if (!fileName.isEmpty())
    {
        int result = dbClient_->eraseFromCollection(database, collection_model, "{}");
        if (result)
        {
            std::ostringstream oss;
            oss << "Đã xóa " << result << " model. \n";
            status = oss.str();
        }
        else
        {
            status = "Không có model nào được xóa. \n";
        }
        updateStatusStr = QString::fromStdString(status);
        emit updateStatusChanged();

        // update model tu file

        // Mở file CSV
        std::ifstream file(fileName.toStdString());
        if (!file.is_open())
        {
            status = "Không thể mở file \n";
            updateStatusStr = QString::fromStdString(status);
            emit updateStatusChanged();
            return fileName;
        }

        // Đọc file dòng theo dòng
        std::vector<std::string> current_line;
        std::vector<std::string> pre_line;
        std::vector<std::string> next_line;

        std::string line;
        int line_count = 0;
        while (std::getline(file, line))
        {
            line_count++;
            // std::cout << line << std::endl;
            json row_json;
            int pallet_type;

            // Tách các giá trị theo dấu phẩy
            std::stringstream ss(line);
            std::string value;
            std::vector<std::string> row;

            while (std::getline(ss, value, ','))
            {
                // Thêm giá trị vào vector
                row.push_back(value);
            }
            if (line_count >= 3)
            {
                pre_line = current_line;
                current_line = next_line;
                next_line = row;
            }
            else if (line_count == 2)
            {
                current_line = next_line;
                next_line = row;
                continue;
            }
            else if (line_count == 1)
            {
                next_line = row;
                continue;
            }
            row_json[keys.merchandise] = current_line[1];
            row_json[keys.count] = current_line[8];
            row_json[keys.palletType] = std::to_string(check_line(current_line, pre_line, next_line));
            row_json[keys.length] = current_line[5];
            row_json[keys.width] = current_line[6];
            row_json[keys.height] = std::to_string(stringToFloat(current_line[7]) * 1000);

            ModelPallet modelPallet(row_json);
            int result = dbClient_->writeToCollection(database, collection_model, modelPallet.getDoc());

            if (result == 0)
            {
                std::ostringstream oss;
                oss << " import success - " << line_count << " - " << current_line[1] << "\n";
                status = oss.str();
                updateStatusStr = QString::fromStdString(status);
                emit updateStatusChanged();
            }
            else
            {
                std::ostringstream oss;
                oss << " import false - " << line_count << " - " << current_line[1] << "\n";
                status = oss.str();
                updateStatusStr = QString::fromStdString(status);
                emit updateStatusChanged();
            }
        }
        json row_j;
        row_j[keys.merchandise] = next_line[1];
        row_j[keys.count] = next_line[8];
        row_j[keys.palletType] = std::to_string(check_line(next_line, pre_line, pre_line));
        row_j[keys.length] = next_line[5];
        row_j[keys.width] = next_line[6];
        row_j[keys.height] = std::to_string(stringToFloat(next_line[7]) * 1000);

        ModelPallet modelPallet(row_j);
        int result1 = dbClient_->writeToCollection(database, collection_model, modelPallet.getDoc());

        if (result1 == 0)
        {
            status = " import success - " + next_line[1] + "\n";

            updateStatusStr = QString::fromStdString(status);
            emit updateStatusChanged();
        }
        else
        {
            status = " import false - " + next_line[1];
            updateStatusStr = QString::fromStdString(status);
            emit updateStatusChanged();
        }

        // Đóng file Excel
        file.close();
    }

    return fileName;
}

int Backend::check_line(std::vector<std::string> &current_line, std::vector<std::string> &pre_line, std::vector<std::string> &next_line)
{
    if (current_line[1] == pre_line[1])
    {
        if (stringToFloat(current_line[8]) > stringToFloat(pre_line[8]))
        {
            return 1;
        }
        else
            return 0;
    }
    else if (current_line[1] == next_line[1])
    {
        if (stringToFloat(current_line[8]) > stringToFloat(next_line[8]))
        {
            return 1;
        }
        else
            return 0;
    }
    else
        return 3;
}

