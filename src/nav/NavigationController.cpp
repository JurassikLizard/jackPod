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

    // Set up root menu directly (not via enterMenu, which would open a detail view).
    // Root is always shown as the base list, not as a pushed view.
    m_stack.push_back(m_root);
    m_model->setItems(&m_root->children);
    emit currentItemsChanged();
    m_currentMenuTitle = m_root->name;
    emit currentMenuTitleChanged();
    setHighlightedIndex(0);
}

MenuListModel* NavigationController::currentItems() const { return m_model; }
int NavigationController::highlightedIndex() const { return m_highlightedIndex; }
bool NavigationController::detailViewActive() const { return m_detailViewActive; }
QString NavigationController::currentActionId() const { return m_currentActionId; }
QString NavigationController::currentMenuTitle() const { return m_currentMenuTitle; }
int NavigationController::navigationDirection() const { return m_navigationDirection; }

void NavigationController::setHighlightedIndex(int index)
{
    if (index == m_highlightedIndex)
        return;
    m_highlightedIndex = index;
    emit highlightedIndexChanged();
}

void NavigationController::enterMenu(MenuItem* menu)
{
    m_stack.push_back(menu);
    m_model->setItems(&menu->children);
    emit currentItemsChanged();
    m_currentMenuTitle = menu->name;
    emit currentMenuTitleChanged();
    m_detailViewActive = true;
    m_isSubmenuView = true;
    m_currentActionId = menu->actionId;
    m_navigationDirection = 1;
    emit navigationDirectionChanged();
    emit detailViewActiveChanged();
    emit currentActionIdChanged();
    setHighlightedIndex(0);
}

void NavigationController::navigateUp()
{
    // Block all navigation when a leaf detail view (NowPlaying, About, etc.) is active.
    // Allow navigation when in a submenu view so the user can scroll the list.
    if (m_detailViewActive && !m_isSubmenuView)
        return;

    int count = m_model->rowCount();
    if (count == 0) return;
    int next = m_highlightedIndex - 1;
    if (next < 0) next = count - 1;
    setHighlightedIndex(next);
}

void NavigationController::navigateDown()
{
    // Block all navigation when a leaf detail view is active.
    // Allow navigation when in a submenu view so the user can scroll the list.
    if (m_detailViewActive && !m_isSubmenuView)
        return;

    int count = m_model->rowCount();
    if (count == 0) return;
    setHighlightedIndex((m_highlightedIndex + 1) % count);
}

void NavigationController::navigateBack()
{
    m_navigationDirection = -1;
    emit navigationDirectionChanged();

    // --- 1. Leaf detail view (NowPlaying, Settings, About, etc.) ---
    if (m_detailViewActive && !m_isSubmenuView) {
        if (m_stack.size() > 1) {
            // This leaf was opened from within a submenu — return to the submenu view.
            m_currentActionId = m_stack.back()->actionId;
            m_isSubmenuView = true;
            emit currentActionIdChanged();
        } else {
            // Leaf at root level — dismiss detail view, show root list.
            m_detailViewActive = false;
            m_currentActionId.clear();
            emit detailViewActiveChanged();
            emit currentActionIdChanged();
        }
        m_currentMenuTitle = m_stack.back()->name;
        emit currentMenuTitleChanged();
        return;
    }

    // --- 2. Submenu view — pop stack to return to parent ---
    if (m_detailViewActive && m_isSubmenuView) {
        if (m_stack.size() <= 1) {
            // Already at root — dismiss the submenu view entirely.
            m_detailViewActive = false;
            m_isSubmenuView = false;
            m_currentActionId.clear();
            emit detailViewActiveChanged();
            emit currentActionIdChanged();
            return;
        }

        m_stack.pop_back();
        MenuItem* parent = m_stack.back();
        m_model->setItems(&parent->children);
        emit currentItemsChanged();
        m_currentMenuTitle = parent->name;
        emit currentMenuTitleChanged();

        if (m_stack.size() == 1) {
            // Back to root — dismiss the submenu view, show root as list.
            m_detailViewActive = false;
            m_isSubmenuView = false;
            m_currentActionId.clear();
            emit detailViewActiveChanged();
            emit currentActionIdChanged();
        } else {
            // Still inside a submenu chain — update actionId to the parent's.
            m_currentActionId = parent->actionId;
            m_isSubmenuView = true;
            emit currentActionIdChanged();
        }
        setHighlightedIndex(0);
        return;
    }

    // --- 3. Legacy: non-detail-view back navigation (root list with detailViewActive = false) ---
    if (m_stack.size() <= 1)
        return;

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
    m_isSubmenuView = false;
    m_navigationDirection = 1;
    emit navigationDirectionChanged();
    emit currentActionIdChanged();
    emit currentMenuTitleChanged();
    emit detailViewActiveChanged();
}

void NavigationController::navigateMenu()
{
    m_navigationDirection = -1;
    emit navigationDirectionChanged();

    if (m_detailViewActive) {
        m_detailViewActive = false;
        m_isSubmenuView = false;
        m_currentActionId.clear();
        emit detailViewActiveChanged();
        emit currentActionIdChanged();
    }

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