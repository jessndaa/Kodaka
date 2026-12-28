<p align="center">
  <img src="logo/kdkicon.png" alt="Kodaka" width="260">
</p>

<h1 align="center">Kodaka Studio</h1>

<p align="center">
  Learn to program by snapping blocks together, then turn your project into real code.
</p>

<p align="center">
  <a href="#getting-started">Getting started</a> ·
  <a href="#using-kodaka">Using Kodaka</a> ·
  <a href="#creating-exe-and-apk-files">.exe and .apk files</a> ·
  <a href="#development">Development</a> ·
  <a href="#license">License</a>
</p>

![A Kodaka project that asks for a name and an age](docs/images/editor.png)

## About

Kodaka Studio is a desktop application for people who are learning to program. Beginners build programs from visual blocks, run them immediately, and export them to JavaScript, Python or PHP to see the same logic as written code.

Kodaka was first presented at the Computer Days of the University of Kinshasa in 2017. It is built with [Qt](https://www.qt.io/) and [Google Blockly](https://developers.google.com/blockly).

## Features

- **Visual programming**: blocks for variables, functions, logic, loops, mathematics, text and lists.
- **Built-in console**: run a program and answer its questions without leaving the application.
- **Code export**: JavaScript, Python and PHP.
- **Standalone programs**: package a project as a Windows `.exe` or an Android `.apk` ([extra files required](#creating-exe-and-apk-files)).
- **Emoji blocks**: more than 50 Unicode emojis that also work in exported code.
- **Example projects**: five programs to open, run and modify.
- **Automatic saving**: the current project is saved when the application closes.

![The multiplication table example running in the console](docs/images/console.png)

## Platform support

| Platform | Status |
|---|---|
| Linux | Built and tested with Qt 6.12.1 |
| Windows | Supported by the project file, not yet tested since the move to Qt 6 |
| macOS | Not yet tested |

The interface currently mixes English and French.

## Getting started

There are no prebuilt packages yet, so Kodaka has to be built from source.

### Requirements

- Qt 6.9 or newer, with the **Qt WebEngine**, **Qt WebChannel** and **Qt Positioning** modules
- A C++17 compiler
- On Windows: the **MSVC 2022 64-bit** version of Qt, because Qt WebEngine does not support MinGW
- On Linux: a color emoji font, such as the `fonts-noto-color-emoji` package on Debian and Ubuntu

### Build with Qt Creator

Open `Studio.pro`, select a Qt 6 kit, then build and run.

### Build from the command line

```bash
git clone https://github.com/jessndaa/kodaka.git
mkdir kodaka-build
cd kodaka-build
qmake ../kodaka/Studio.pro
make
./Studio
```

On Windows, run the commands from a Visual Studio developer prompt, use `nmake release` instead of `make`, then start `release\Studio.exe`. On macOS, open `Studio.app`.

To open a project directly, pass its path to the program:

```bash
./Studio ../kodaka/exemples/table_de_multiplication.kdk
```

## Using Kodaka

1. Create a project, or choose **exemples** in the welcome window.
2. Drag blocks from the categories on the left and connect them.
3. Press the yellow **Run** button to start the program in the console.
4. Save the project as a `.kdk` file.
5. Open the menu at the top left to export the code to PHP, Python or JavaScript.

| Example | What it shows |
|---|---|
| `hello_kodaka.kdk` | A first program |
| `divers.kdk` | Questions, conditions and emojis |
| `Liste.kdk` | Lists |
| `table_de_multiplication.kdk` | Loops and calculations |
| `table_de_sinus.kdk` | Mathematical functions |

## Creating .exe and .apk files

These two features need files that are **not included in this repository**. Place them next to the Kodaka executable:

| Location | Contents | Used for |
|---|---|---|
| `platform/` | `untitled4.exe` and its libraries | `.exe` |
| `build-tools/24.0.3/` | `aapt`, `zipalign` and the template `app-debug.apk` | `.apk` |

Current limitations of the generated `.apk` files:

- They are not signed. Sign them, for example with `apksigner`, before installing them on a phone.
- They all keep the application ID of the template, so two Kodaka apps cannot be installed side by side.

## Development

### Project structure

| Path | Contents |
|---|---|
| `main.cpp`, `utily.cpp` | Startup, file access, `.exe` and `.apk` creation |
| `Window/` | Main window, console and application logic (`MainApp.js`) |
| `Material/` | Reusable QML components and icons |
| `Block/AppCore/` | Blockly page, Kodaka blocks and code generators |
| `exemples/` | Example projects |
| `tests/` | Automated tests |

[`CLAUDE.md`](CLAUDE.md) describes the architecture and coding rules in more detail (in French).

### Running the tests

```bash
mkdir kodaka-tests
cd kodaka-tests
qmake ../kodaka/tests/tests.pro
make check
```

Use `nmake check` on Windows, or `xvfb-run make check` on Linux without a display.

On Linux, two scripts can install Qt and run the whole suite for you. Qt takes about 2.5 GB in `~/.cache/kodaka`:

```bash
.claude/skills/kodaka-tester/scripts/installer-qt.sh
.claude/skills/kodaka-tester/scripts/tester.sh
```

### Packaging for Windows

`windeployqt` copies the required Qt libraries next to the executable:

```bat
windeployqt --qmldir <source folder> release\Studio.exe
```

Try the result on a computer without Qt to make sure that the package is complete.

## Contributing

Bug reports and pull requests are welcome. Before submitting a change:

- run the test suite;
- keep the existing line endings of each file (many sources use CRLF);
- never rename or remove a block type, because saved projects depend on it;
- provide JavaScript, Python and PHP generators for every new block.

## License

Kodaka Studio is licensed under the [Apache License 2.0](LICENSE). See [`NOTICE`](NOTICE) for the copyright notices.

Google Blockly, included in `Block/AppCore/`, is distributed under the same license. Qt is not part of this repository and has its own [license terms](https://www.qt.io/licensing/).

## Author

Created by Jessy Ndaya.
