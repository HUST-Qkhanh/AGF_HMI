#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include <ros/ros.h>
#include "backend.h"
#include <std_stamped_msgs/StringStamped.h>
#include <QDebug>
#include <QDir>
#include "config_manager.h"
#include <QApplication>
#include "autogen/environment.h"
#include <QTranslator>
#include "AccountManager.h"
#include "MouseTouchHandler.h"
#include "wifi_manager.h"

class hmiApp : public QObject {
    Q_OBJECT
private:
    ros::NodeHandle nh;
    
    QApplication app;
    

    QQmlApplicationEngine engine;
    Backend backend;
    ConfigManager configManager;

    // // Create an instance of AccountManager
    // AccountManager accountManager;

    ros::Publisher hmi_status_pub;
    std_stamped_msgs::StringStamped hmi_msg;

public:

    void init_ros_timer() {
        QTimer* rosTimer = new QTimer(this);
        connect(rosTimer, &QTimer::timeout, this, [this]() {
            hmi_msg.stamp = ros::Time::now();
            hmi_status_pub.publish(hmi_msg);
            backend.updateFetchedList();
            ros::spinOnce();
            });
        rosTimer->start(800); // Adjust the interval as needed
    }

    hmiApp(int argc, char** argv);
    
    int _exit();
};

hmiApp::hmiApp(int argc, char** argv)
    : app(argc, argv), nh() // Correct initialization of QGuiApplication
{

    // QTranslator* translator = new QTranslator();
    // translator->load(QStringLiteral(":/simplequick.qm"));
    // app.installTranslator(translator);

    // ROS_INFO_STREAM(status_);
    // app.installTranslator(&translator);
    set_qt_environment();
    
    // QTranslator translator;
    // QString langFile = ":/translations/app_en.qm";

    // if (!translator.load(langFile)) {
    //     qDebug() << "❌ Load language file failed: " << langFile;
    // } else {
    //     qDebug() << "✅ Language file loaded successfully: " << langFile;
    //     app.installTranslator(&translator);
    // }
    // QFile file(langFile);
    // if (!file.exists()) {
    //     qDebug() << "⚠️ Translation file does not exist: " << langFile;
    // } else {
    //     qDebug() << "🟢 Translation file exists, attempting to load...";
    // }


    QTranslator translator;
    translator.load(":/translations/app_vi.qm");
    app.installTranslator(&translator);
    
    hmi_status_pub = nh.advertise<std_stamped_msgs::StringStamped>("/hmi_status", 1);
    const QUrl url(mainQmlFile);
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject* obj, const QUrl& objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);

    qmlRegisterType<Backend>("backendqt", 1, 0, "Backend");
    engine.rootContext()->setContextProperty("configManager", &configManager);
    engine.rootContext()->setContextProperty("backend", &backend);
    
        // Đăng ký lớp C++ vào QML
    qmlRegisterType<MouseTouchHandler>("CustomControls", 1, 0, "MouseTouchHandler");


    // qmlRegisterType<AccountManager>("com.example.account", 1, 0, "AccountManager");
    // // Expose it to QML
    // engine.rootContext()->setContextProperty("AccountManager", &accountManager);
    // engine.load(QUrl(QStringLiteral("qrc:/RosQML2Content/LoginPopup.qml")));

    // engine.addImportPath(QCoreApplication::applicationDirPath() + "/qml");
    engine.addImportPath(":/");
    engine.load(url);
    QInputMethod *inputMethod = QGuiApplication::inputMethod();
    inputMethod->show();
    backend.setEngine(&engine);
    // backend.updateFetchedList();
    
    // Initialize ROS timer to process callbacks
    init_ros_timer();
}

int hmiApp::_exit() {
    if (engine.rootObjects().isEmpty()) {
        return -1;
    }
    return app.exec();
}

int main(int argc, char** argv) {
    ros::init(argc, argv, "hmi_agf_node");
    qputenv("QML2_IMPORT_PATH", QString("/home/mkac/Qt/6.8.0/gcc_64/qml").toLatin1());
    qputenv("QT_IM_MODULE", QByteArray("qtvirtualkeyboard"));
    hmiApp hmi(argc, argv);
    // hmi.init_ros_timer();

    ROS_INFO("Application started");

    return hmi._exit();
}

#include "main.moc"
