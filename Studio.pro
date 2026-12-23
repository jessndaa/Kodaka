# Kodaka Studio : Qt 6.9 ou plus recent (teste avec Qt 6.12)
!versionAtLeast(QT_VERSION, 6.9.0): error("Kodaka Studio needs Qt 6.9 or newer")

QT += core gui qml quick quickcontrols2 webenginequick
CONFIG += c++17 utf8_source

SOURCES += main.cpp \
    utily.cpp
HEADERS += \
    utily.h
RESOURCES += qml.qrc

VERSION = 1.1.0
DEFINES += KODAKA_VERSION=\\\"$$VERSION\\\"
DEFINES += QT_DEPRECATED_WARNINGS

win32: RC_ICONS = iconekdkdesktop.ico

# Default rules for deployment.
unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

DISTFILES += \
    iconekdkdesktop.ico
