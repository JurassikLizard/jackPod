/****************************************************************************
** Meta object code from reading C++ file 'InputController.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.10.2)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../../include/InputController.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'InputController.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 69
#error "This file was generated using the moc from 6.10.2. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

#ifndef Q_CONSTINIT
#define Q_CONSTINIT
#endif

QT_WARNING_PUSH
QT_WARNING_DISABLE_DEPRECATED
QT_WARNING_DISABLE_GCC("-Wuseless-cast")
namespace {
struct qt_meta_tag_ZN15InputControllerE_t {};
} // unnamed namespace

template <> constexpr inline auto InputController::qt_create_metaobjectdata<qt_meta_tag_ZN15InputControllerE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "InputController",
        "rotateClockwise",
        "",
        "rotateCounterClockwise",
        "menuButton",
        "forwardButton",
        "backwardButton",
        "playPauseButton",
        "select",
        "triggerRotateClockwise",
        "triggerRotateCounterClockwise",
        "triggerMenuButton",
        "triggerForwardButton",
        "triggerBackwardButton",
        "triggerPlayPauseButton",
        "triggerSelect"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'rotateClockwise'
        QtMocHelpers::SignalData<void()>(1, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'rotateCounterClockwise'
        QtMocHelpers::SignalData<void()>(3, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'menuButton'
        QtMocHelpers::SignalData<void()>(4, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'forwardButton'
        QtMocHelpers::SignalData<void()>(5, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'backwardButton'
        QtMocHelpers::SignalData<void()>(6, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'playPauseButton'
        QtMocHelpers::SignalData<void()>(7, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'select'
        QtMocHelpers::SignalData<void()>(8, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerRotateClockwise'
        QtMocHelpers::SlotData<void()>(9, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerRotateCounterClockwise'
        QtMocHelpers::SlotData<void()>(10, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerMenuButton'
        QtMocHelpers::SlotData<void()>(11, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerForwardButton'
        QtMocHelpers::SlotData<void()>(12, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerBackwardButton'
        QtMocHelpers::SlotData<void()>(13, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerPlayPauseButton'
        QtMocHelpers::SlotData<void()>(14, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'triggerSelect'
        QtMocHelpers::SlotData<void()>(15, 2, QMC::AccessPublic, QMetaType::Void),
    };
    QtMocHelpers::UintData qt_properties {
    };
    QtMocHelpers::UintData qt_enums {
    };
    return QtMocHelpers::metaObjectData<InputController, qt_meta_tag_ZN15InputControllerE_t>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums);
}
Q_CONSTINIT const QMetaObject InputController::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN15InputControllerE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN15InputControllerE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN15InputControllerE_t>.metaTypes,
    nullptr
} };

void InputController::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<InputController *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->rotateClockwise(); break;
        case 1: _t->rotateCounterClockwise(); break;
        case 2: _t->menuButton(); break;
        case 3: _t->forwardButton(); break;
        case 4: _t->backwardButton(); break;
        case 5: _t->playPauseButton(); break;
        case 6: _t->select(); break;
        case 7: _t->triggerRotateClockwise(); break;
        case 8: _t->triggerRotateCounterClockwise(); break;
        case 9: _t->triggerMenuButton(); break;
        case 10: _t->triggerForwardButton(); break;
        case 11: _t->triggerBackwardButton(); break;
        case 12: _t->triggerPlayPauseButton(); break;
        case 13: _t->triggerSelect(); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::rotateClockwise, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::rotateCounterClockwise, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::menuButton, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::forwardButton, 3))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::backwardButton, 4))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::playPauseButton, 5))
            return;
        if (QtMocHelpers::indexOfMethod<void (InputController::*)()>(_a, &InputController::select, 6))
            return;
    }
}

const QMetaObject *InputController::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *InputController::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN15InputControllerE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int InputController::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 14)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 14;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 14)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 14;
    }
    return _id;
}

// SIGNAL 0
void InputController::rotateClockwise()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void InputController::rotateCounterClockwise()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void InputController::menuButton()
{
    QMetaObject::activate(this, &staticMetaObject, 2, nullptr);
}

// SIGNAL 3
void InputController::forwardButton()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}

// SIGNAL 4
void InputController::backwardButton()
{
    QMetaObject::activate(this, &staticMetaObject, 4, nullptr);
}

// SIGNAL 5
void InputController::playPauseButton()
{
    QMetaObject::activate(this, &staticMetaObject, 5, nullptr);
}

// SIGNAL 6
void InputController::select()
{
    QMetaObject::activate(this, &staticMetaObject, 6, nullptr);
}
QT_WARNING_POP
