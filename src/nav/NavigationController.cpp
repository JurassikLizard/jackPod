#include "NavigationController.h"
#include "InputController.h"

NavigationController::NavigationController(MenuItem* root, ActionStub* actionStub, InputController* input, QObject* parent)
    : QObject(parent)
    , m_root(root)
    , m_actionStub(actionStub)
    , m_model(new MenuListModel(this))
{
    connect(input, &InputController::rotateClockwise,      this, &NavigationController::navigateDown);
    connect(input, &InputController::rotateCounterClockwise, this, &NavigationController::navigateUp);
    connect(input, &InputController::menuButton,            this, &NavigationController::navigateBack);
    //connect(input, &InputController::forwardButton,         this, &NavigationController::navigateDown);
    //connect(input, &InputController::backwardButton,        this, &NavigationController::navigateUp);
    connect(input, &InputController::playPauseButton,       this, &NavigationController::navigatePlayPause);
    connect(input, &InputController::select,                this, &NavigationController::navigateSelect);

    enterMenu(m_root);
}

MenuListModel* NavigationController::currentItems() const { return m_model; }
int NavigationController::highlightedIndex() const { return m_highlightedIndex; }
bool NavigationController::detailViewActive() const { return m_detailViewActive; }
bool NavigationController::menuTransitionActive() const { return m_menuTransitionActive; }
bool NavigationController::menuTransitionReverse() const { return m_menuTransitionReverse; }
QString NavigationController::currentActionId() const { return m_currentActionId; }
QString NavigationController::currentMenuTitle() const { return m_currentMenuTitle; }

void NavigationController::setHighlightedIndex(int index)
{
    if (index == m_highlightedIndex)
        return;
    m_highlightedIndex = index;
    emit highlightedIndexChanged();
}

void NavigationController::beginMenuTransition(bool reverse)
{
    if (m_menuTransitionActive == false || m_menuTransitionReverse != reverse) {
        m_menuTransitionActive = true;
        m_menuTransitionReverse = reverse;
        emit menuTransitionActiveChanged();
        emit menuTransitionReverseChanged();
    }
}

void NavigationController::finishMenuTransition()
{
    if (!m_menuTransitionActive)
        return;

    m_menuTransitionActive = false;
    emit menuTransitionActiveChanged();
}

void NavigationController::enterMenu(MenuItem* menu)
{
    if (!m_stack.empty())
        beginMenuTransition(false);

    m_stack.push_back(menu);
    m_model->setItems(&menu->children);
    emit currentItemsChanged();
    m_currentMenuTitle = menu->name;
    emit currentMenuTitleChanged();
    m_detailViewActive = false;
    m_currentActionId.clear();
    emit detailViewActiveChanged();
    emit currentActionIdChanged();
    setHighlightedIndex(0);
}

void NavigationController::navigateUp()
{
    if (m_detailViewActive)
        return;

    int count = m_model->rowCount();
    if (count == 0) return;
    int next = m_highlightedIndex - 1;
    if (next < 0) next = count - 1;
    setHighlightedIndex(next);
}

void NavigationController::navigateDown()
{
    if (m_detailViewActive)
        return;

    int count = m_model->rowCount();
    if (count == 0) return;
    setHighlightedIndex((m_highlightedIndex + 1) % count);
}

void NavigationController::navigateBack()
{
    if (m_detailViewActive) {
        m_detailViewActive = false;
        m_currentActionId.clear();
        emit detailViewActiveChanged();
        emit currentActionIdChanged();
        m_currentMenuTitle = m_stack.back()->name;
        emit currentMenuTitleChanged();
        return;
    }

    if (m_stack.size() <= 1)
        return; // already at root

    beginMenuTransition(true);

    MenuItem* current = m_stack.back();
    m_stack.pop_back();
    MenuItem* parent = m_stack.back();

    m_model->setItems(&parent->children);
    emit currentItemsChanged();
    m_currentMenuTitle = parent->name;
    emit currentMenuTitleChanged();

    int restoreIndex = 0;
    for (size_t i = 0; i < parent->children.size(); ++i) {
        if (parent->children[i].get() == current) {
            restoreIndex = static_cast<int>(i);
            break;
        }
    }
    m_highlightedIndex = -1; // force the change signal below to fire
    setHighlightedIndex(restoreIndex);
}

void NavigationController::navigateSelect()
{
    MenuItem* selected = m_model->itemAt(m_highlightedIndex);
    if (!selected)
        return;

    if (selected->hasChildren()) {
        enterMenu(selected);
        return;
    }

    m_actionStub->invoke(selected->actionId);
    m_currentActionId = selected->actionId;
    m_currentMenuTitle = selected->name;
    m_detailViewActive = true;
    emit currentActionIdChanged();
    emit currentMenuTitleChanged();
    emit detailViewActiveChanged();
}

void NavigationController::navigateMenu()
{
    if (m_detailViewActive) {
        m_detailViewActive = false;
        m_currentActionId.clear();
        emit detailViewActiveChanged();
        emit currentActionIdChanged();
    }

    if (m_stack.size() > 1)
        beginMenuTransition(true);

    while (m_stack.size() > 1)
        m_stack.pop_back();
    m_model->setItems(&m_stack.back()->children);
    emit currentItemsChanged();
    m_currentMenuTitle = m_stack.back()->name;
    emit currentMenuTitleChanged();
    setHighlightedIndex(0);
}

void NavigationController::navigatePlayPause()
{
    // Play/pause is a dedicated clickwheel button, but this controller
    // currently does not expose playback state. Keep a stub here so the
    // event can be wired later without breaking the clickwheel mapping.
}