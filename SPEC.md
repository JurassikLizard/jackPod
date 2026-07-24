# SPEC

## MenuItem

```cpp
struct MenuItem {
    QString name;
    QString actionId;
    MenuItem* parent;
    std::vector<std::unique_ptr<MenuItem>> children;

    bool hasChildren() const;
    MenuItem* addChild(const QString& childName, const QString& childActionId = QString());
};

std::unique_ptr<MenuItem> buildMenuTree();
```

## ActionStub

```cpp
class ActionStub {
public:
    virtual ~ActionStub() = default;
    virtual void invoke(const QString& actionId) = 0;
};

class ConsoleActionStub : public ActionStub {
public:
    void invoke(const QString& actionId) override;
};
```

## MenuListModel

```cpp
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
    const std::vector<std::unique_ptr<MenuItem>>* m_items;
};
```

## InputController

```cpp
class InputController : public QObject {
    Q_OBJECT
public:
    explicit InputController(QObject* parent = nullptr);

public slots:
    void triggerUp();
    void triggerDown();
    void triggerBack();
    void triggerSelect();
    void triggerMenu();

signals:
    void up();
    void down();
    void back();
    void select();
    void menu();
};
```

## NavigationController

```cpp
class NavigationController : public QObject {
    Q_OBJECT
    Q_PROPERTY(MenuListModel* currentItems READ currentItems NOTIFY currentItemsChanged)
    Q_PROPERTY(int highlightedIndex READ highlightedIndex WRITE setHighlightedIndex NOTIFY highlightedIndexChanged)

public:
    NavigationController(MenuItem* root, ActionStub* actionStub, InputController* input, QObject* parent = nullptr);

    MenuListModel* currentItems() const;
    int highlightedIndex() const;
    void setHighlightedIndex(int index);

public slots:
    void navigateUp();
    void navigateDown();
    void navigateBack();
    void navigateSelect();
    void navigateMenu();

signals:
    void currentItemsChanged();
    void highlightedIndexChanged();

private:
    void enterMenu(MenuItem* menu);

    MenuItem* m_root;
    ActionStub* m_actionStub;
    std::vector<MenuItem*> m_stack;
    MenuListModel* m_model;
    int m_highlightedIndex;
};
```
