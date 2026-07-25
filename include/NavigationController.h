#pragma once
#include <QObject>
#include <QString>
#include <vector>
#include "MenuItem.h"
#include "MenuListModel.h"
#include "ActionStub.h"

class InputController;

// Owns the current position in the menu tree and the back-stack.
// The UI only ever reads currentItems / highlightedIndex — it never
// touches MenuItem or the stack directly.
class NavigationController : public QObject {
    Q_OBJECT
    Q_PROPERTY(MenuListModel* currentItems READ currentItems NOTIFY currentItemsChanged)
    Q_PROPERTY(int highlightedIndex READ highlightedIndex WRITE setHighlightedIndex NOTIFY highlightedIndexChanged)
    Q_PROPERTY(bool detailViewActive READ detailViewActive NOTIFY detailViewActiveChanged)
    Q_PROPERTY(QString currentActionId READ currentActionId NOTIFY currentActionIdChanged)
    Q_PROPERTY(QString currentMenuTitle READ currentMenuTitle NOTIFY currentMenuTitleChanged)
    Q_PROPERTY(int navigationDirection READ navigationDirection NOTIFY navigationDirectionChanged)

public:
    NavigationController(MenuItem* root, ActionStub* actionStub, InputController* input, QObject* parent = nullptr);

    MenuListModel* currentItems() const;
    int highlightedIndex() const;
    void setHighlightedIndex(int index);
    bool detailViewActive() const;
    QString currentActionId() const;
    QString currentMenuTitle() const;
    int navigationDirection() const;

public slots:
    void navigateUp();
    void navigateDown();
    void navigateBack();
    void navigateSelect();
    void navigateMenu();
    void navigatePlayPause();

signals:
    void currentItemsChanged();
    void highlightedIndexChanged();
    void detailViewActiveChanged();
    void currentActionIdChanged();
    void currentMenuTitleChanged();
    void navigationDirectionChanged();

private:
    void enterMenu(MenuItem* menu);

    MenuItem* m_root = nullptr;
    ActionStub* m_actionStub = nullptr;
    std::vector<MenuItem*> m_stack;
    MenuListModel* m_model = nullptr;
    int m_highlightedIndex = 0;
    bool m_detailViewActive = false;
    bool m_isSubmenuView = false;
    QString m_currentActionId;
    QString m_currentMenuTitle = QStringLiteral("Main Menu");
    int m_navigationDirection = 1;
};