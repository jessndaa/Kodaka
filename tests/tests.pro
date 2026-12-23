# Tests: qmake tests.pro && make check (on Linux without a screen: xvfb-run make check)
QT += core gui qml quick quickcontrols2 webenginequick qmltest
CONFIG += c++17 utf8_source testcase
TARGET = tst_kodaka
INCLUDEPATH += ..

SOURCES += main.cpp ../utily.cpp
HEADERS += ../utily.h
RESOURCES += ../qml.qrc
DISTFILES += tst_app.qml
DEFINES += QUICK_TEST_SOURCE_DIR=\\\"$$PWD\\\"
