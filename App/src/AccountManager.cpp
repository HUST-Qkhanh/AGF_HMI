#include "AccountManager.h"
#include <mongocxx/client.hpp>
#include <mongocxx/instance.hpp>
#include <mongocxx/uri.hpp>
#include <bsoncxx/json.hpp>
#include <bsoncxx/builder/stream/document.hpp>
#include <bsoncxx/builder/stream/helpers.hpp>
#include <QDebug>

using namespace mongocxx;
using bsoncxx::builder::stream::document;
using bsoncxx::builder::stream::finalize;

AccountManager::AccountManager(QObject *parent) : QObject(parent) {
    connectToMongoDB();
}

void AccountManager::connectToMongoDB() {
    try {
        static instance inst{}; // Initialize MongoDB driver instance once
        client conn{uri{"mongodb://localhost:27017"}}; // MongoDB URI
        isConnected = true;
        qDebug() << "Connected to MongoDB successfully!";
    } catch (const std::exception &e) {
        qDebug() << "Failed to connect to MongoDB: " << e.what();
    }
}

bool AccountManager::validateLogin(const QString &username, const QString &password) {
    if (!isConnected) {
        qDebug() << "Not connected to MongoDB";
        return false;
    }

    try {
        client conn{uri{"mongodb://localhost:27017"}};
        auto db = conn["admin"]; // Replace "admin" with your database name
        auto collection = db["account"]; // Replace "account" with your collection name

        auto filter = document{} << "username" << username.toStdString() 
                                 << "password" << password.toStdString() << finalize;
        auto result = collection.find_one(filter.view());

        if (result) {
            qDebug() << "Login successful for user:" << username;
            return true;
        } else {
            qDebug() << "Invalid username or password for user:" << username;
            return false;
        }
    } catch (const std::exception &e) {
        qDebug() << "Error during login validation: " << e.what();
        return false;
    }
}
