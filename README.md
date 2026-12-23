![image](logo/kdkicon.png)

# KODAKA STUDIO

KODAKA is software for learning computer programming through a block language.

![image](logo/kodaka.PNG)
## About KODAKA

First unveiled at the Computer Days of the University of Kinshasa in 2017, KODAKA provides a programming interface and a language in the national language based on Google Blockly.

## Building

KODAKA needs **Qt 6.9 or newer** (tested with Qt 6.12) with the **Qt WebEngine** module, which also asks for Qt WebChannel and Qt Positioning in the Qt installer. On Windows, use the MSVC 2022 64-bit version of Qt: Qt WebEngine does not support MinGW.

Open `Studio.pro` in Qt Creator, or build from the command line:

```
qmake Studio.pro
nmake        (make on Linux and macOS)
```

To distribute the program on Windows, `windeployqt` copies the Qt libraries next to the executable:

```
windeployqt --qmldir <folder of the sources> Studio.exe
```

### Files needed to compile .exe and .apk programs

These files are not part of this repository. They must be placed next to the KODAKA executable:

- `platform/`: the Windows runtime (`untitled4.exe` and its libraries);
- `build-tools/24.0.3/`: `aapt`, `zipalign` and the model `app-debug.apk`.

The .apk has to be signed (for example with `apksigner`) before it can be installed on a phone.

## Testing

```
cd tests
qmake tests.pro
nmake check  (make check on Linux and macOS, xvfb-run make check without a screen)
```

## Emojis

The emoji blocks are Unicode characters, defined in `Block/AppCore/Addons.js`. The system draws them with its own font, so they look slightly different on Windows, Android, macOS and Linux. On Linux, install a color emoji font such as `fonts-noto-color-emoji`.

## Distribution

To make sure that a distribution is complete, try it on a computer without Qt.
