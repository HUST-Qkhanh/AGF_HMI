#ifndef ACCOUNTMANAGER_H
#define ACCOUNTMANAGER_H

#include <QObject>
#include <QString>

class AccountManager : public QObject {
    Q_OBJECT
public:
    explicit AccountManager(QObject *parent = nullptr);

    Q_INVOKABLE bool validateLogin(const QString &username, const QString &password);

private:
    void connectToMongoDB();
    bool isConnected = false;
};

#endif // ACCOUNTMANAGER_H
