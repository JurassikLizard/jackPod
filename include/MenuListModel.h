#pragma once
#include <QAbstractListModel>
#include <QVariant>
#include <vector>
#include "MenuItem.h"

// Exposes the children of whatever menu node is currently active.
// Does not own the items — NavigationController repoints it as the
// user navigates.
class MenuListModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        HasChildrenRole,
        ActionIdRole
    };

    explicit MenuListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setItems(const std::vector<std::unique_ptr<MenuItem>>* items);
    MenuItem* itemAt(int row) const;

private:
    const std::vector<std::unique_ptr<MenuItem>>* m_items = nullptr;
};