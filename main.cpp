/*code from Qt template written by Jessy NDAYA */
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#include "utily.h"

int main(int argc, char *argv[])
{
    QCoreApplication::setApplicationName("Kodaka Studio");
    QCoreApplication::setApplicationVersion(KODAKA_VERSION);
    QCoreApplication::setOrganizationName("Kodaka");
    QCoreApplication::setOrganizationDomain("cd.kodaka.rdc");

    // Qt 6: the web engine must be initialized before the application object
    QtWebEngineQuick::initialize();
    QGuiApplication app(argc, argv);
    app.setWindowIcon(QIcon(":/iconekdk.png"));

    // "Utility" must outlive the engine, whose QML bindings use it
    Utily utility(QCoreApplication::applicationDirPath());
    const QStringList arguments = app.arguments();
    if (arguments.size() > 1)
        utility.loadArgFile(arguments.at(1));

    QQmlApplicationEngine engine;
    //register context in qml
    engine.rootContext()->setContextProperty("Utility", &utility);
    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;
    return app.exec();
}
