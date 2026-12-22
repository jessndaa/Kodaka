#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QTemporaryDir>
#include <QtQuickTest>
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#include "utily.h"

// Runs the QML tests on the real application, with a fake installation folder
class Setup : public QObject
{
    Q_OBJECT
public slots:
    void applicationAvailable()
    {
        QStandardPaths::setTestModeEnabled(true);
        QCoreApplication::setOrganizationName("Kodaka");
        QCoreApplication::setApplicationName("tst_kodaka");
        QDir(_dir.path()).mkpath("platform");
        write("platform/untitled4.exe", "runtime");
        write("platform/runtime.dll", "dll");
        // written by the versions of Kodaka based on Qt 5
        write("latin1.kdk", "caf\xe9\nligne 2");
#ifndef Q_OS_WIN
        // "aapt add" stores the asset in the package, zipalign makes the result
        QDir(_dir.path()).mkpath("build-tools/24.0.3");
        write("build-tools/24.0.3/app-debug.apk", "model:");
        tool("aapt", "[ $1 = remove ] && exit 1; cat $3 >> $2");
        tool("zipalign", "cp $3 \"$4\"");
#endif
    }
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        _utility = new Utily(_dir.path(), this);
        engine->rootContext()->setContextProperty("Utility", _utility);
        engine->rootContext()->setContextProperty("workDir", QUrl::fromLocalFile(_dir.path()).toString());
        engine->rootContext()->setContextProperty("testSetup", this);
    }
    bool makeFolder(const QString &name) { return QDir(_dir.path()).mkpath(name); }
    bool resourceExists(const QString &name) { return QFile::exists(":/" + name); }

private:
    void write(const QString &name, const QByteArray &data)
    {
        QFile file(_dir.filePath(name));
        if (!file.open(QIODevice::WriteOnly) || file.write(data) != data.size())
            qFatal("cannot write %s", qPrintable(name));
    }
    void tool(const QString &name, const QByteArray &body)
    {
        const QString path = "build-tools/24.0.3/" + name;
        write(path, "#!/bin/sh\n" + body + "\n");
        QFile::setPermissions(_dir.filePath(path), QFile::ReadOwner | QFile::WriteOwner | QFile::ExeOwner);
    }
    QTemporaryDir _dir;
    Utily *_utility = nullptr;
};

int main(int argc, char **argv)
{
    QtWebEngineQuick::initialize();
    Setup setup;
    return quick_test_main_with_setup(argc, argv, "kodaka", QUICK_TEST_SOURCE_DIR, &setup);
}

#include "main.moc"
