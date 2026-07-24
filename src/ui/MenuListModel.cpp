#include "MenuListModel.h"

MenuListModel::MenuListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int MenuListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid() || !m_items)
        return 0;
    return static_cast<int>(m_items->size());
}

QVariant MenuListModel::data(const QModelIndex& index, int role) const
{
    if (!m_items || !index.isValid())
        return {};
    if (index.row() < 0 || static_cast<size_t>(index.row()) >= m_items->size())
        return {};

    const auto& item = (*m_items)[index.row()];
    switch (role) {
    case NameRole:        return item->name;
    case HasChildrenRole: return item->hasChildren();
    case ActionIdRole:    return item->actionId;
    default:              return {};
    }
}

QHash<int, QByteArray> MenuListModel::roleNames() const
{
    return {
        { NameRole, "name" },
        { HasChildrenRole, "hasChildren" },
        { ActionIdRole, "actionId" }
    };
}

void MenuListModel::setItems(const std::vector<std::unique_ptr<MenuItem>>* items)
{
    beginResetModel();
    m_items = items;
    endResetModel();
}

MenuItem* MenuListModel::itemAt(int row) const
{
    if (!m_items || row < 0 || static_cast<size_t>(row) >= m_items->size())
        return nullptr;
    return (*m_items)[row].get();
}