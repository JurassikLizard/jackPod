cmake_minimum_required(VERSION 3.16)
project(jACK VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick)

qt_standard_project_setup()

qt_add_executable(jackPod
    src/main.cpp
    src/nav/InputController.cpp
    src/nav/NavigationController.cpp
    src/ui/ActionStub.cpp
    src/ui/MenuListModel.cpp
    src/ui/MenuTree.cpp
    include/ActionStub.h
    include/InputController.h
    include/MenuItem.h
    include/MenuListModel.h
    include/NavigationController.h
    include/platform/PlatformService.h
    include/platform/LinuxPlatformService.h
)

target_include_directories(jackPod PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

qt_add_qml_module(jackPod
    URI jackQML
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/ModelViewController.qml
        qml/MenuView.qml
        qml/Components.qml
        qml/NowPlayingView.qml
        qml/AboutView.qml
        qml/SettingsView.qml
        qml/GenericDetailView.qml
)

target_link_libraries(jackPod PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)