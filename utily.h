#ifndef UTILY_H
#define UTILY_H

#include <QObject>
#include <QString>
#include <QUrl>

// File and compilation services offered to QML under the name "Utility".
// Functions that can fail return false (or an empty string) and describe the
// problem in errorString.
class Utily : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QUrl argFile READ argFile NOTIFY argFileChanged)
    Q_PROPERTY(QUrl autosaveFile READ autosaveFile CONSTANT)
    Q_PROPERTY(QString errorString READ errorString NOTIFY errorStringChanged)

public:
    explicit Utily(const QString &appDir, QObject *parent = nullptr);

    Q_INVOKABLE QString readFile(const QUrl &file);
    Q_INVOKABLE bool saveFile(const QUrl &file, const QString &data);
    // creates a Windows program that runs the given JavaScript code
    Q_INVOKABLE bool compileApp(const QUrl &exe, const QString &script);
    // creates an Android package that runs the given JavaScript code
    Q_INVOKABLE bool toAndroidApk(const QUrl &apk, const QString &script);
    // opens the folder that contains the file in the system's file explorer
    Q_INVOKABLE bool showInFolder(const QUrl &file);
    Q_INVOKABLE QUrl exampleFile(const QString &name) const;

    // file given on the command line (double click on a .kdk file)
    void loadArgFile(const QString &file);
    QUrl argFile() const { return _argFile; }
    QUrl autosaveFile() const;
    QString errorString() const { return _errorString; }

signals:
    void argFileChanged();
    void errorStringChanged();

private:
    static QString localPath(const QUrl &url);
    bool writeFile(const QString &path, const QString &data);
    bool replaceWithCopy(const QString &source, const QString &target);
    bool runTool(const QString &program, const QStringList &arguments, const QString &workingDir);
    bool fail(const QString &message);

    QString _appDir;
    QUrl _argFile;
    QString _errorString;
};

#endif // UTILY_H
