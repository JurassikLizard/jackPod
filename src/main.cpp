#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "MenuItem.h"
#include "ActionStub.h"
#include "InputController.h"
#include "NavigationController.h"
#include "platform/LinuxPlatformService.h"

int main(int argc, char* argv[])
{
    QGuiApplication app(argc, argv);

    std::unique_ptr<MenuItem> menuRoot = buildMenuTree();
    ConsoleActionStub actionStub;
    InputController inputController;
    NavigationController navigationController(menuRoot.get(), &actionStub, &inputController);
    LinuxPlatformService platformService;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("inputController", &inputController);
    engine.rootContext()->setContextProperty("navigationController", &navigationController);
    engine.rootContext()->setContextProperty("platformService", &platformService);

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                      &app, []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);

    engine.loadFromModule("jackQML", "Main");

    return app.exec();
}