#pragma once
#include <QString>
#include <vector>
#include <memory>

// Plain data structure describing one node in the menu tree.
// Built once in code (see MenuTree.cpp) rather than generated at runtime.
struct MenuItem {
    QString name;
    QString actionId; // empty for non-leaf items
    MenuItem* parent = nullptr;
    std::vector<std::unique_ptr<MenuItem>> children;

    bool hasChildren() const { return !children.empty(); }

    MenuItem* addChild(const QString& childName, const QString& childActionId = QString())
    {
        auto child = std::make_unique<MenuItem>();
        child->name = childName;
        child->actionId = childActionId;
        child->parent = this;
        MenuItem* raw = child.get();
        children.push_back(std::move(child));
        return raw;
    }
};

std::unique_ptr<MenuItem> buildMenuTree();