#include "wifi_manager.h"
#include <QDebug>

WifiManager::WifiManager(QObject *parent) : QObject(parent) {}

void WifiManager::scanWifi() {
    QProcess process;
    process.start("nmcli dev wifi list");
    process.waitForFinished();
    QString output = process.readAllStandardOutput();

    QStringList networks;
    QStringList lines = output.split("\n");

    for (const QString &line : lines.mid(1)) {
        if (!line.trimmed().isEmpty()) {
            QStringList parts = line.split(QRegExp("\\s+"), Qt::SkipEmptyParts);
            if (!parts.isEmpty()) {
                networks.append(parts[0]); // SSID là phần tử đầu tiên
            }
        }
    }

    setWifiList(networks);
}

void WifiManager::connectToWifi(const QString &ssid, const QString &password) {
    QProcess process;
    QString cmd = QString("nmcli dev wifi connect \"%1\" password \"%2\"").arg(ssid, password);
    process.start(cmd);
    process.waitForFinished();

    if (process.exitCode() == 0) {
        setConnectionStatus("Connected to " + ssid);
    } else {
        setConnectionStatus("Failed to connect to " + ssid);
    }
}

QStringList WifiManager::wifiList() const {
    return m_wifiList;
}

QString WifiManager::connectionStatus() const {
    return m_connectionStatus;
}

void WifiManager::setWifiList(const QStringList &list) {
    if (m_wifiList != list) {
        m_wifiList = list;
        emit wifiListChanged();
    }
}

void WifiManager::setConnectionStatus(const QString &status) {
    if (m_connectionStatus != status) {
        m_connectionStatus = status;
        emit connectionStatusChanged(status);
    }
}
