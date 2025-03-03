#ifndef BACKEND_H
#define BACKEND_H

#include <dbManager.h>
#include <geometry_msgs/Twist.h>
#include <ros/ros.h>
#include <std_msgs/Empty.h>
#include <std_msgs/Int16.h>
#include <std_msgs/Int16MultiArray.h>
#include <std_msgs/Int8.h>
#include <std_msgs/String.h>
#include <std_msgs/UInt32.h>
#include <std_msgs/Bool.h>
#include <agf_msgs/SafetyStt.h>
#include <std_srvs/Empty.h>
#include <std_stamped_msgs/EmptyStamped.h>
#include <std_stamped_msgs/Float32Stamped.h>
#include <std_stamped_msgs/StringService.h>
#include <std_stamped_msgs/StringStamped.h>
#include <std_msgs/Int32MultiArray.h>
#include <threadPoolManager.h>
#include <yaml-cpp/yaml.h>

#include <QColor>
#include <QFileDialog>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QObject>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickItem>
#include <QString>
#include <QStringList>
#include <QProcess>
#include <QVariant>
#include <QVariantList>
#include <bsoncxx/builder/stream/document.hpp>
#include <bsoncxx/json.hpp>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <memory>
#include <mongocxx/client.hpp>
#include <mongocxx/collection.hpp>
#include <mongocxx/database.hpp>
#include <mongocxx/exception/exception.hpp>
#include <mongocxx/instance.hpp>
#include <mongocxx/result/update.hpp>
#include <mongocxx/stdx.hpp>
#include <mongocxx/uri.hpp>
#include <nlohmann/json.hpp>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#include "model_buffer.h"
#include "model_pallet.h"
#include "model_queue.h"
#include "responseFormat.h"

#include <ultis.h>

#include <QTranslator>
// #include <OpenXLSX.hpp>

using json = nlohmann::json;
class Backend : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString currentLanguage READ currentLanguage NOTIFY languageChanged)

    Q_PROPERTY(double batteryPercentage READ batteryPercentage NOTIFY batteryPercentageChanged)
    Q_PROPERTY(double batteryVoltage READ batteryVoltage NOTIFY batteryVoltageChanged)
    Q_PROPERTY(double batteryCurrent READ batteryCurrent NOTIFY batteryCurrentChanged)
    Q_PROPERTY(QString robotStatus READ robotStatus NOTIFY robotStatusChanged)
    Q_PROPERTY(QString robotDetail READ robotDetail NOTIFY robotDetailChanged)
    Q_PROPERTY(QString robotError READ robotError NOTIFY robotErrorChanged)
    Q_PROPERTY(QString getControl READ getControl NOTIFY getControlChanged)
    Q_PROPERTY(QString robotMode READ robotMode NOTIFY robotModeChanged)
    Q_PROPERTY(double getLinear READ getLinear NOTIFY velChanged)
    Q_PROPERTY(double getAngular READ getAngular NOTIFY velChanged)
    Q_PROPERTY(QString systemStatus READ systemStatus NOTIFY systemStatusChanged)
    Q_PROPERTY(QString updateStatus READ updateStatus NOTIFY updateStatusChanged)
    
    // Safety Lidar
    Q_PROPERTY(bool front_range1 READ front_range1 NOTIFY frontRange1Changed)
    Q_PROPERTY(bool front_range2 READ front_range2 NOTIFY frontRange2Changed)
    Q_PROPERTY(bool front_range3 READ front_range3 NOTIFY frontRange3Changed)
    Q_PROPERTY(bool right_range1 READ right_range1 NOTIFY rightRange1Changed)
    Q_PROPERTY(bool right_range2 READ right_range2 NOTIFY rightRange2Changed)
    Q_PROPERTY(bool right_range3 READ right_range3 NOTIFY rightRange3Changed)
    Q_PROPERTY(bool rear_range1 READ rear_range1 NOTIFY rearRange1Changed)
    Q_PROPERTY(bool rear_range2 READ rear_range2 NOTIFY rearRange2Changed)
    Q_PROPERTY(bool rear_range3 READ rear_range3 NOTIFY rearRange3Changed)
    Q_PROPERTY(bool left_range1 READ left_range1 NOTIFY leftRange1Changed)
    Q_PROPERTY(bool left_range2 READ left_range2 NOTIFY leftRange2Changed)
    Q_PROPERTY(bool left_range3 READ left_range3 NOTIFY leftRange3Changed)
    // IO SENSORS
    Q_PROPERTY(bool autoManualSw READ autoManualSw NOTIFY autoManualSwChanged)
    Q_PROPERTY(bool plcStt READ plcStt NOTIFY plcSttChanged)
    Q_PROPERTY(bool stopButton READ stopButton NOTIFY stopButtonChanged)
    Q_PROPERTY(bool startButton READ startButton NOTIFY startButtonChanged)
    Q_PROPERTY(bool resetButton READ resetButton NOTIFY resetButtonChanged)
    Q_PROPERTY(bool emgButton READ emgButton NOTIFY emgButtonChanged)
    Q_PROPERTY(bool forkSensor READ forkSensor NOTIFY forkSensorChanged)
    Q_PROPERTY(bool detectPalletSw READ detectPalletSw NOTIFY detectPalletSwChanged)
    Q_PROPERTY(bool detectPalletSensor READ detectPalletSensor NOTIFY detectPalletSensorChanged)
    Q_PROPERTY(int forkControlAngleSensor READ forkControlAngleSensor NOTIFY forkControlAngleSensorChanged)
    Q_PROPERTY(bool parkingBreakSensor READ parkingBreakSensor NOTIFY parkingBreakSensorChanged)
    Q_PROPERTY(bool controlOleiLidarSensor READ controlOleiLidarSensor NOTIFY controlOleiLidarSensorChanged)
    Q_PROPERTY(bool door1 READ door1 NOTIFY door1Changed)
    Q_PROPERTY(bool door2 READ door2 NOTIFY door2Changed)
    Q_PROPERTY(bool door3 READ door3 NOTIFY door3Changed)
    Q_PROPERTY(bool door4 READ door4 NOTIFY door4Changed)
    // WIFI
    Q_PROPERTY(bool wifi_status READ wifi_status NOTIFY wifiStatusChanged)

    Q_PROPERTY(QString fetchedBufferJson READ getBufferJson NOTIFY bufferJsonChanged)

    Q_PROPERTY(QString fetchedQueueJson READ getQueueJson NOTIFY queueJsonChanged)
    Q_PROPERTY(QString queueSeekModel READ getQueueSeekModel NOTIFY queueSeekChanged)
    Q_PROPERTY(QString fetchedModelJson READ getModelJson NOTIFY modelJsonChanged)

    Q_PROPERTY(QVariantList pQueueListModel READ getQueueListModel NOTIFY pQueueListModelChanged)
    Q_PROPERTY(QVariantList pBufferListModel READ getBufferListModel NOTIFY pBufferListModelChanged)

    Q_PROPERTY(QStringList pModelMerchandiseList READ getMerchandiseList NOTIFY pModelMerchandiseListChanged)
    Q_PROPERTY(QStringList pModelCountList READ getCountList NOTIFY pModelCountListChanged)

    Q_PROPERTY(QStringList wifiList READ wifiList NOTIFY wifiListChanged)
    Q_PROPERTY(QString connectionStatus READ connectionStatus NOTIFY connectionStatusChanged)

    // Q_PROPERTY(bool isQueueListModelLoaded READ isQueueListModelLoaded NOTIFY isQueueListModelLoadedChanged)

public slots:
    // QUEUE
    void queueJsonFetched(const QString &result)
    {
        fetchedQueueStr = result.toStdString();
        std::cout << "queueJsonFetched: " << fetchedQueueStr << "\n";
        emit queueJsonChanged();
    };
    void queueSeekModelDone(const QString &result)
    {
        queueSeekModelJson = result.toStdString();
        emit queueSeekChanged();
    };
    void queueDbAdded(const QString &result)
    {
        fetchedQueueStr = result.toStdString();
        emit queueJsonAdded();
    };
    void queueDbDeleted(const QString &result)
    {
        emit queueJsonDeleted();
    };
    void queueDbSaved(const QString &result)
    {
        emit queueJsonEdited();
    };
    // BUFFER
    void bufferJsonFetched(const QString &result)
    {
        ROS_ERROR("bufferJsonFetched");
        fetchedBufferStr = result.toStdString();
        emit bufferJsonChanged();
    };
    void bufferDbAdded(const QString &result)
    {
        fetchedQueueStr = result.toStdString();
        emit bufferJsonAdded();
    };
    void bufferDbDeleted(const QString &result)
    {
        emit bufferJsonDeleted();
    };
    void bufferDbSaved(const QString &result)
    {
        emit bufferJsonEdited();
    };
    // MODEL
    void modelJsonFetched(const QString &result)
    {
        // ROS_ERROR("modelJsonFetched");
        fetchedModelStr = result.toStdString();
        emit modelJsonChanged();
    };
    void modelDbAdded(const QString &result)
    {
        fetchedQueueStr = result.toStdString();
        emit modelJsonAdded();
    };
    void modelDbDeleted(const QString &result)
    {
        emit modelJsonDeleted();
    };
    void modelDbSaved(const QString &result)
    {
        emit modelJsonEdited();
    };
    void colorPalletQueue(const std::vector<std::string> &result);
    void colorPalletBuffer(const std::vector<std::string> &result);

    void scanWifi();
    void connectToWifi(const QString &ssid, const QString &password);
    void setWifiList(const QStringList &list);
    void setConnectionStatus(const QString &status);
    void disconnectWifi(const QString &ssid); // Thêm hàm ngắt kết nối

signals:

    void languageChanged();

    void frontRange1Changed();
    void frontRange2Changed();
    void frontRange3Changed();

    void rightRange1Changed();
    void rightRange2Changed();
    void rightRange3Changed();

    void rearRange1Changed();
    void rearRange2Changed();
    void rearRange3Changed();

    void leftRange1Changed();
    void leftRange2Changed();
    void leftRange3Changed();

    void autoManualSwChanged();
    void plcSttChanged();
    void stopButtonChanged();
    void startButtonChanged();
    void resetButtonChanged();
    void emgButtonChanged();
    void forkSensorChanged();
    void detectPalletSwChanged();
    void detectPalletSensorChanged();
    void forkControlAngleSensorChanged();
    void parkingBreakSensorChanged();
    void controlOleiLidarSensorChanged();

    void door1Changed();
    void door2Changed();
    void door3Changed();
    void door4Changed();
    void updateErrorList(QVariantList errors, QVariantList subErrors);

    void wifiListChanged();
    void connectionStatusChanged(const QString &status);
    void scanFinished(); // Thêm tín hiệu mới để báo scan hoàn tất
    void wifiConnected();
    void wifiDisconnected();
    void wifiConnectionFailed();
    void wifiStatusChanged();
    void refreshWifiList();
    

    void batteryPercentageChanged();
    void batteryVoltageChanged();
    void batteryCurrentChanged();
    void robotModeChanged();
    void robotStatusChanged();
    void robotDetailChanged();
    void robotErrorChanged();
    void getNameChanged();
    void getIPChanged();
    void getControlChanged();
    void getFastechInputChanged();
    void getFastechOutputChanged();
    void velChanged();
    void volumePercentageChanged();
    void systemStatusChanged();
    void updateStatusChanged();

    // QUEUE
    void queueJsonChanged();
    void queueSeekChanged();
    void queueJsonAdded();
    void queueJsonAddFailed(const QString &error);
    void queueJsonEdited();
    void queueJsonEditFailed(const QString &error);
    void queueJsonDeleted();
    void queueJsonDeleteFailed(const QString &error);
    void isQueueListModelLoadedChanged();
    void pQueueListModelChanged();
    // BUFFER
    void bufferJsonChanged();
    void bufferJsonAdded();
    void bufferJsonAddFailed(const QString &error);
    void bufferJsonEdited();
    void bufferJsonEditFailed(const QString &error);
    void bufferJsonDeleted();
    void bufferJsonDeleteFailed(const QString &error);
    void pBufferListModelChanged();
    // MODEL
    void modelJsonChanged();
    void modelJsonAdded();
    void modelJsonAddFailed(const QString &error);
    void modelJsonEdited();
    void modelJsonEditFailed(const QString &error);
    void modelJsonDeleted();
    void modelJsonDeleteFailed(const QString &error);

    void pModelMerchandiseListChanged();
    void pModelCountListChanged();

    void modelDbClear();

    // TODO: create a Tableview of pallet_model collection
    //  void pListModelChanged();

    void serviceTimeout();

private:
    QTranslator m_translator;
    QString m_currentLanguage;

    ros::NodeHandle nh;
    QQmlApplicationEngine *engine = nullptr;
    QObject *rootObject;
    ros::Subscriber battery_percent_sub;
    ros::Subscriber battery_voltage_sub;
    ros::Subscriber battery_current_sub;
    ros::Subscriber robot_mode_sub;
    ros::Subscriber robot_status_sub;
    ros::Subscriber standard_io_sub;
    ros::Subscriber fastech_input_sub;
    ros::Subscriber fastech_output_sub;
    ros::Subscriber velocity_sub;
    // ros::Subscriber run_pause_sub;
    ros::Subscriber pallet_status_sub;
    ros::Subscriber system_status_sub;
    ros::Subscriber lidar_front_sub;
    ros::Subscriber lidar_right_sub;
    ros::Subscriber lidar_rear_sub;
    ros::Subscriber lidar_left_sub;
    ros::Subscriber standart_io_sub;
    ros::Subscriber door_io_sub;
    ros::Subscriber check_errors_sub;
    ros::Subscriber wifi_status_pub;

    ros::Publisher robot_mode_pub;
    ros::Publisher request_run_stop_pub;
    ros::Publisher request_working_stt_pub;
    ros::Publisher reset_error_pub;
    ros::Publisher robot_control_pub;
    ros::Publisher robot_stop_pub;

    ros::ServiceServer pop_last_pallet;
    bool servicePopPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res);

    ros::ServiceServer append_head_pallet;
    bool serviceAppendPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res);

    ros::ServiceClient reset_error_agf;
    ros::ServiceClient stop_error_agf;
    ros::ServiceServer get_last_pallet;
    bool serviceLookupPalletCallback(std_stamped_msgs::StringService::Request &req, std_stamped_msgs::StringService::Response &res);

    // QString formatJsonString(const QString& rawJson);
    // json toJson(const char* jsonString);
    std::vector<std::string> splitString(std::string str, char delimiter);

    void batteryPercentCallback(const std_stamped_msgs::Float32Stamped &msg);
    void batteryVoltageCallback(const std_stamped_msgs::Float32Stamped &msg);
    void batteryCurrentCallback(const std_stamped_msgs::Float32Stamped &msg);
    void robotModeCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg);
    void palletStatusCallback(const std_msgs::Empty &msg);
    void robotStatusCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg);
    void fastechInputCallBack(const std_msgs::Int16MultiArray::ConstPtr &msg);
    void fastechOutputCallBack(const std_msgs::Int16MultiArray::ConstPtr &msg);
    void cmdVelCallBack(const geometry_msgs::Twist &msg);
    void systemStatusCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg);
    
    void LidarFrontCallback(const agf_msgs::SafetyStt &msg);
    void LidarRightCallback(const agf_msgs::SafetyStt &msg);
    void LidarRearCallback(const agf_msgs::SafetyStt &msg);
    void LidarLeftCallback(const agf_msgs::SafetyStt &msg);
    void standartIoCallback(const std_stamped_msgs::StringStamped::ConstPtr &msg);
    void doorCallBack(const std_msgs::Int32MultiArray::ConstPtr &msg);
    void checkErrorsCallback(const std_msgs::String &msg);
    void wifiStatusCallback(const std_msgs::Bool &msg);

    MongoDBClient *dbClient_ = MongoDBClient::getInstance();
    std::mutex mutex_;

    bool front_range1_;
    bool front_range2_;
    bool front_range3_;

    bool right_range1_;
    bool right_range2_;
    bool right_range3_;

    bool rear_range1_;
    bool rear_range2_;
    bool rear_range3_;

    bool left_range1_;
    bool left_range2_;
    bool left_range3_;

    bool autoManualSw_;
    bool plcStt_;
    bool stopButton_;
    bool startButton_;
    bool resetButton_;
    bool emgButton_;
    bool forkSensor_;
    bool detectPalletSw_;
    bool detectPalletSensor_;
    int forkControlAngleSensor_;
    bool parkingBreakSensor_;
    bool controlOleiLidarSensor_;

    bool door1_;
    bool door2_;
    bool door3_;
    bool door4_;

    bool wifi_status_;
    // wifi
    QStringList m_wifiList;
    QString m_connectionStatus;
    

    double batteryVoltageStr;
    double batteryPercentageStr;
    double batteryCurrentStr;
    QString robotModeStr;
    QString qRosHostname;
    QString robotStatusStr;
    QString robotDetailStr;
    QString robotErrorStr;
    QString getControlStr;
    QString agv_name;
    QString server_address;
    QColor randomColor;
    QString statusValueSystemStr;
    QString stateValueSystemStr;
    // std::string uri = "mongodb://localhost:27017";
    std::string uri = "mongodb://localhost:27017/?maxPoolSize=3&minPoolSize=3";
    std::string database = "admin";
    std::string collection = "pallet_buffer";
    std::string collection_queue = "pallet_queue";
    std::string collection_model = "pallet_model";

    ThreadPoolManager threadManager;

    std::vector<int> fastechData;
    std::vector<int> fastechDataOutput;
    QString updateStatusStr;
    std::string statusValue;
    std::string robot_mode;
    std::string detailValue;
    std::string errorValue;
    std::string stateValueSystem;
    std::string statusValueSystem;
    std::string _queue;
    std::string zone_;
    std::string fetchedQueueStr, queueSeekModelJson;
    std::string fetchedBufferStr;
    std::string fetchedModelStr;
    bool bug_manual_mode;
    int index;
    int max_index;

    QStringList *models = new QStringList();
    QStringList *counts = new QStringList();

    double start_time = ros::Time::now().toSec();
    double vel_linear;
    double vel_angular;
    // json deleteObjQueue(int queue);
    void arrangeQueue();
    void delayFunction(int milliseconds)
    {
        std::this_thread::sleep_for(std::chrono::milliseconds(milliseconds));
    }
    void switchColorBuffer(mongocxx::collection coll, std::string old_id);
    void switchColorQueue(mongocxx::collection coll, std::string old_id, std::string update_id);
    json lookupPalletModel(std::string model, std::string count);

    std::string exec(const char *cmd)
    {
        std::array<char, 128> buffer;
        std::string result;
        std::shared_ptr<FILE> pipe(popen(cmd, "r"), pclose);
        if (!pipe)
            throw std::runtime_error("popen() failed!");
        while (!feof(pipe.get()))
        {
            if (fgets(buffer.data(), 128, pipe.get()) != nullptr)
                result += buffer.data();
        }
        return result;
    }

    int getVolumePercentage(const std::string &mixerOutput)
    {
        std::istringstream ss(mixerOutput);
        std::string line;
        while (std::getline(ss, line))
        {
            size_t pos = line.find("[");
            if (pos != std::string::npos && line.find("%]") != std::string::npos)
            {
                std::string percentage = line.substr(pos + 1, line.find("%") - pos - 1);
                // ROS_INFO_STREAM(std::stoi(percentage));
                return std::stoi(percentage);
            }
        }
        return -1; // return -1 if not found
    }
    // std::string getStringWithPrecision(float value, int precision) ;
    float stringToFloat(const std::string &str)
    {
        std::stringstream ss(str);
        float result;
        ss >> result;
        return result;
    }
    double stringToDouble(const std::string &str)
    {
        std::stringstream ss(str);
        double result;
        ss >> result;
        return result;
    }

    int check_line(std::vector<std::string> &current_line, std::vector<std::string> &pre_line, std::vector<std::string> &next_line);
    std::string switchColorType(int type);

    QVariantList pBufferListModel_;
    QVariantList pQueueListModel_;

    QStringList modelCountList_;
    QStringList modelMerchandiseList_;
    // bool m_isQueueListModelLoaded;
    JsonKeys keys;

public:
    explicit Backend(QObject *parent = nullptr);
    
    void setEngine(QQmlApplicationEngine *eng)
    {
        engine = eng;
        arrangeQueue();
        while (engine->rootObjects().isEmpty())
        {
        };
        rootObject = engine->rootObjects().first();
        // colorPallet(collection, "zone_", "zone_id", "");
        // colorPalletQueue(collection_queue, "zone_", "queue", "_queue");
    }
    // SUBCRIBER
    double batteryPercentage() const;
    double batteryVoltage() const;
    double batteryCurrent() const;
    QString robotMode() const;
    QString robotStatus() const;
    QString robotDetail() const;
    QString robotError() const;
    QString getControl() const;
    QString systemStatus() const;
    QString updateStatus() const;
    QString getQueueJson() const;
    QString getQueueSeekModel() const;
    QString getModelJson() const;
    QString getBufferJson() const;
    double getLinear() const;
    double getAngular() const;

    bool front_range1() const;
    bool front_range2() const;
    bool front_range3() const;

    bool right_range1() const;
    bool right_range2() const;
    bool right_range3() const;

    bool rear_range1() const;
    bool rear_range2() const;
    bool rear_range3() const;

    bool left_range1() const;
    bool left_range2() const;
    bool left_range3() const;

    bool autoManualSw() const;
    bool plcStt() const;
    bool stopButton() const;
    bool startButton() const;
    bool resetButton() const;
    bool emgButton() const;
    bool forkSensor() const;
    bool detectPalletSw() const;
    bool detectPalletSensor() const;
    int forkControlAngleSensor() const;
    bool parkingBreakSensor() const;
    bool controlOleiLidarSensor() const;

    bool door1() const;
    bool door2() const;
    bool door3() const;
    bool door4() const;
    
    bool wifi_status() const;

    void processErrorData(const std_msgs::String &jsonData);

    QString currentLanguage() const;

    QStringList wifiList() const;
    QString connectionStatus() const;

    QVariantList getQueueListModel() const;
    QVariantList getBufferListModel() const;

    // bool isQueueListModelLoaded() const { return m_isQueueListModelLoaded; }

    // int getFastechRear(int index) const;

    // PUBLISHER
    Q_INVOKABLE int getFastechRear(int index);
    Q_INVOKABLE int getFastechFront(int index);
    Q_INVOKABLE void resetError();
    Q_INVOKABLE void requestMode(const QString &str);
    Q_INVOKABLE void requestControl(const QString &str);
    Q_INVOKABLE int setVolume(int percent);
    Q_INVOKABLE int getVolume();
    Q_INVOKABLE void shutdown(int state);
    Q_INVOKABLE void getVolume_on_off(int i);

    Q_INVOKABLE bool check_account(const QString &username, const QString &password);
    Q_INVOKABLE QString fixInvalidJson(const QString &jsonStr);
    Q_INVOKABLE void setLanguage(const QString &languageCode);
    // Hàm xóa tất cả pallet
    Q_INVOKABLE void clearAllPallets();

    Q_INVOKABLE void requestStop(const QString &str);
    Q_INVOKABLE void requestReset(const QString &str);

    Q_INVOKABLE void change_to_japan();
    Q_INVOKABLE void change_to_eng();
    Q_INVOKABLE QString getNameAGV();
    Q_INVOKABLE QString getIP();
    Q_INVOKABLE QString getIPServer();
    Q_INVOKABLE void updateFetchedList();

    Q_INVOKABLE void getDataBuffer(const int &id);
    Q_INVOKABLE void saveDataBuffer(const QString &jsonstring);
    Q_INVOKABLE void addDataBuffer(const QString &jsonStr);
    Q_INVOKABLE void deleteDataBuffer(const QString &id);

    Q_INVOKABLE void getDataQueue(const int &id);
    Q_INVOKABLE void expandQueue();
    Q_INVOKABLE void addDataQueue(const QString &jsonStr);
    Q_INVOKABLE void saveDataQueue(const QString &jsonstr);
    Q_INVOKABLE void deleteDataQueue(const int &id);

    Q_INVOKABLE void addDataModel(QString jsonstring);
    Q_INVOKABLE void saveDataModel(QString jsonstring);
    Q_INVOKABLE void deleteDataModel(QString jsonstring);

    Q_INVOKABLE QString getStateSystem();
    Q_INVOKABLE void updateMerchandiseList(); // Merchandise list
    Q_INVOKABLE void updateCountList();       // Count list
    Q_INVOKABLE QStringList getMerchandiseList();
    Q_INVOKABLE QStringList getCountList();
    Q_INVOKABLE void updateComboBox(QString model, QString count);
    Q_INVOKABLE QStringList getListModel()
    {
        return *models;
    }
    Q_INVOKABLE QStringList getListCount()
    {
        return *counts;
    }
    Q_INVOKABLE void set_color()
    {
        updateFetchedList();
    }
    Q_INVOKABLE QString openFileDialog();
    Q_INVOKABLE void deleteModelImport();
    Q_INVOKABLE void initQueueListModel(const std::vector<std::string> &result);
    Q_INVOKABLE void searchModel(const QString &merchandise, const QString &count);
    Q_INVOKABLE void initBufferListModel(const std::vector<std::string> &result);
    // Q_INVOKABLE void initBufferListModel(const std::vector<std::string> &result);

    /**
     * @brief swich position number of 2 docs
     *
     * @param from
     * @param to
     * @return Q_INVOKABLE
     */
    Q_INVOKABLE void switchDocs(int from, int to);
};

#endif // BACKEND_H
