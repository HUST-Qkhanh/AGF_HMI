#include <QQuickItem>
#include <QMouseEvent>
#include <QTouchEvent>
#include <QDebug>

class MouseTouchHandler : public QQuickItem
{
    Q_OBJECT
public:
    MouseTouchHandler(QQuickItem *parent = nullptr) : QQuickItem(parent) {
        setAcceptedMouseButtons(Qt::AllButtons); // Chấp nhận các nút chuột
        setAcceptTouchEvents(true);              // Bật xử lý sự kiện cảm ứng
    }

protected:
    // Xử lý sự kiện chuột
    void mousePressEvent(QMouseEvent *event) override {
        // qDebug() << "Mouse pressed at:" << event->position();
        emit mouseEvent("pressed", event->position().x(), event->position().y());
        QQuickItem::mousePressEvent(event);
    }

    void mouseReleaseEvent(QMouseEvent *event) override {
        // qDebug() << "Mouse released at:" << event->position();
        emit mouseEvent("released", event->position().x(), event->position().y());
        QQuickItem::mouseReleaseEvent(event);
    }

    void mouseMoveEvent(QMouseEvent *event) override {
        // qDebug() << "Mouse moved to:" << event->position();
        emit mouseEvent("moved", event->position().x(), event->position().y());
        QQuickItem::mouseMoveEvent(event);
    }

    // Xử lý sự kiện cảm ứng
    void touchEvent(QTouchEvent *event) override {
        for (const QEventPoint &point : event->points()) {
            if (point.state() == QEventPoint::Pressed) {
                // qDebug() << "Touch pressed at:" << point.position();
                emit touchEvent("pressed", point.position().x(), point.position().y());
            } else if (point.state() == QEventPoint::Released) {
                // qDebug() << "Touch released at:" << point.position();
                emit touchEvent("released", point.position().x(), point.position().y());
            } else if (point.state() == QEventPoint::Updated) {
                // qDebug() << "Touch moved to:" << point.position();
                emit touchEvent("moved", point.position().x(), point.position().y());
            }
        }
        QQuickItem::touchEvent(event);
    }

signals:
    void mouseEvent(const QString &type, qreal x, qreal y); // Emit sự kiện chuột
    void touchEvent(const QString &type, qreal x, qreal y); // Emit sự kiện cảm ứng
};
