#include "utily.h"
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QTemporaryDir>

namespace {
const QLatin1String runtimeExe("untitled4.exe");
const QLatin1String runtimeScript("jscompile.js");
}

Utily::Utily(const QString &appDir, QObject *parent)
    : QObject(parent), _appDir(appDir)
{
}

bool Utily::fail(const QString &message)
{
    _errorString = message;
    emit errorStringChanged();
    return false;
}

QString Utily::localPath(const QUrl &url)
{
    if (url.scheme() == QLatin1String("qrc"))
        return QLatin1Char(':') + url.path();
    return url.toLocalFile();
}

QString Utily::readFile(const QUrl &file)
{
    QFile source(localPath(file));
    if (!source.open(QIODevice::ReadOnly | QIODevice::Text)) {
        fail(tr("Impossible de lire %1 : %2").arg(source.fileName(), source.errorString()));
        return QString();
    }
    const QByteArray data = source.readAll();
    QStringDecoder utf8(QStringDecoder::Utf8);
    const QString text = utf8(data);
    // the Qt 5 versions wrote files in the Windows code page instead of UTF-8
    return utf8.hasError() ? QString::fromLatin1(data) : text;
}

bool Utily::writeFile(const QString &path, const QString &data)
{
    // QSaveFile leaves the previous version untouched if the writing fails
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly | QIODevice::Text)
            || target.write(data.toUtf8()) < 0 || !target.commit())
        return fail(tr("Impossible d'enregistrer %1 : %2").arg(path, target.errorString()));
    return true;
}

bool Utily::saveFile(const QUrl &file, const QString &data)
{
    return writeFile(localPath(file), data);
}

bool Utily::replaceWithCopy(const QString &source, const QString &target)
{
    if (QFile::exists(target) && !QFile::remove(target))
        return fail(tr("Impossible de remplacer %1").arg(target));
    if (!QFile::copy(source, target))
        return fail(tr("Impossible de copier %1 vers %2").arg(source, target));
    return true;
}

bool Utily::compileApp(const QUrl &exe, const QString &script)
{
    const QFileInfo target(localPath(exe));
    const QDir targetDir = target.absoluteDir();
    const QDir platform(_appDir + "/platform");
    if (!platform.exists(runtimeExe))
        return fail(tr("Compilation impossible : %1 est introuvable.")
                    .arg(QDir::toNativeSeparators(platform.filePath(runtimeExe))));

    const auto files = platform.entryInfoList(QDir::Files);
    for (const QFileInfo &file : files) {
        if (file.fileName() == runtimeScript || file.fileName() == runtimeExe)
            continue;
        // libraries shared with a program that was compiled earlier in this folder
        if (targetDir.exists(file.fileName()))
            continue;
        if (!replaceWithCopy(file.absoluteFilePath(), targetDir.filePath(file.fileName())))
            return false;
    }
    return writeFile(targetDir.filePath(runtimeScript), script)
            && replaceWithCopy(platform.filePath(runtimeExe), target.absoluteFilePath());
}

bool Utily::runTool(const QString &program, const QStringList &arguments, const QString &workingDir)
{
    QProcess process;
    process.setWorkingDirectory(workingDir);
    process.setProcessChannelMode(QProcess::MergedChannels);
    process.start(program, arguments);
    if (!process.waitForStarted())
        return fail(tr("Impossible de lancer %1 : %2").arg(program, process.errorString()));
    process.waitForFinished(-1);
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
        return fail(tr("%1 a échoué : %2").arg(QFileInfo(program).fileName(),
                                               QString::fromLocal8Bit(process.readAll()).trimmed()));
    return true;
}

bool Utily::toAndroidApk(const QUrl &apk, const QString &script)
{
#ifdef Q_OS_WIN
    const QString suffix = QStringLiteral(".exe");
#else
    const QString suffix;
#endif
    const QDir tools(_appDir + "/build-tools/24.0.3");
    const QString aapt = tools.filePath("aapt" + suffix);
    const QString zipalign = tools.filePath("zipalign" + suffix);
    const QString model = tools.filePath("app-debug.apk");
    for (const QString &needed : { aapt, zipalign, model }) {
        if (!QFile::exists(needed))
            return fail(tr("Compilation impossible : %1 est introuvable.")
                        .arg(QDir::toNativeSeparators(needed)));
    }

    // work on a copy: the installation folder is often read-only
    QTemporaryDir work;
    if (!work.isValid())
        return fail(work.errorString());
    const QString copy = work.filePath("app.apk");
    const QString asset = QStringLiteral("assets/compile.js");
    if (!replaceWithCopy(model, copy) || !QDir(work.path()).mkdir("assets")
            || !writeFile(work.filePath(asset), script))
        return false;
    QFile::setPermissions(copy, QFile::permissions(copy) | QFile::WriteOwner);

    // the model may not contain the asset yet, so a failure is normal here
    QProcess remove;
    remove.setWorkingDirectory(work.path());
    remove.start(aapt, { "remove", copy, asset });
    remove.waitForFinished(-1);

    return runTool(aapt, { "add", copy, asset }, work.path())
            && runTool(zipalign, { "-f", "4", copy, localPath(apk) }, work.path());
}

bool Utily::showInFolder(const QUrl &file)
{
    const QString folder = QFileInfo(localPath(file)).absolutePath();
    return QDesktopServices::openUrl(QUrl::fromLocalFile(folder));
}

QUrl Utily::exampleFile(const QString &name) const
{
    // examples installed next to the program win over the built-in ones
    const QString installed = _appDir + "/exemples/" + name;
    if (QFile::exists(installed))
        return QUrl::fromLocalFile(installed);
    return QUrl("qrc:/exemples/" + name);
}

QUrl Utily::autosaveFile() const
{
    const QString folder = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(folder);
    return QUrl::fromLocalFile(folder + "/enregistrement_automatique.kdk");
}

void Utily::loadArgFile(const QString &file)
{
    _argFile = QUrl::fromUserInput(file, QDir::currentPath(), QUrl::AssumeLocalFile);
    emit argFileChanged();
}
