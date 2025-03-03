#ifndef WIFIMANAGER_H
#define WIFIMANAGER_H

#include <QObject>
#include <QStringList>
#include <QProcess>

class WifiManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList wifiList READ wifiList NOTIFY wifiListChanged)
    Q_PROPERTY(QString connectionStatus READ connectionStatus NOTIFY connectionStatusChanged)

public:
    explicit WifiManager(QObject *parent = nullptr);

    Q_INVOKABLE void scanWifi();
    Q_INVOKABLE void connectToWifi(const QString &ssid, const QString &password);

    QStringList wifiList() const;
    QString connectionStatus() const;

signals:
    void wifiListChanged();
    void connectionStatusChanged(const QString &status);

private:
    QStringList m_wifiList;
    QString m_connectionStatus;

    void setWifiList(const QStringList &list);
    void setConnectionStatus(const QString &status);
};

#endif // WIFIMANAGER_H
