# QBrew Installation

These instructions build and install QBrew from source.

QBrew 0.5.0 requires Qt 6.2 or newer and a C++17 compiler. Qt 6 must include
the Widgets and Print Support modules.

## Linux Build

### Debian and Ubuntu

Install the build tools and Qt 6 development packages:

```bash
sudo apt update
sudo apt install build-essential qt6-base-dev qt6-tools-dev-tools
```

From the source directory, use the provided configure script:

```bash
./configure --prefix=/usr
make -j"$(nproc)"
sudo make install
```

To override the Qt tool locations, set `QMAKE` and `LRELEASE`:

```bash
export QMAKE=/path/to/Qt/6/bin/qmake
export LRELEASE=/path/to/Qt/6/bin/lrelease
./configure --prefix=/usr
```

If you have changed Qt installations or regenerated the project with a
different qmake, clean stale objects before rebuilding:

```bash
make clean
rm -rf build
./configure --prefix=/usr
make -j"$(nproc)"
```

Do not mix a Qt 6 build directory or object files with libraries and headers
from another Qt 6 installation. Use the same `QMAKE` and `LRELEASE` paths
consistently for `./configure` and `make`.

The configure script accepts the following package-path options:

- `--prefix=PATH` - installation prefix; default `/usr/local`
- `--bindir=PATH` - executable directory
- `--datadir=PATH` - runtime data directory
- `--docdir=PATH` - documentation directory
- `--qtdir=PATH` - Qt installation directory
- `--spec=SPEC` - qmake platform specification
- `--debug` - create a debug build

Run `./configure --help` for the complete option summary.

For a system-wide installation, the executable is installed in `/usr/bin` and
its runtime data, translations, and documentation are installed under
`/usr/share/qbrew` and `/usr/share/doc/qbrew`.

The configure script creates an in-source build. Run `./qbrew` from the source
directory to use the source assets for a development build.

## macOS Build

Install Qt 6 for macOS and make sure `qmake` and `macdeployqt` are in `PATH`.
Then build from the source directory:

```bash
mkdir -p build
cd build
qmake ../qbrew.pro
make -j"$(sysctl -n hw.ncpu)"
make install
```

`make install` creates `qbrew.app`. Afterward, deploy the Qt frameworks and
plugins with the provided deployment script:

```bash
cd build
../mac/qtdeploy.sh
```

Set `APPNAME=qbrew` in the environment if you do not want to enter the
application name interactively. Set `QMAKE` or `MACDEPLOYQT` if the Qt 6 tools
are not found automatically.

## Windows Build

Install Qt 6 for MSVC or MinGW, open a Qt Developer Command Prompt, and make
sure the Qt `bin` directory contains `qmake`, `lrelease`, and `windeployqt`.

Build with MSVC or MinGW:

```cmd
mkdir build
cd build
qmake ..\qbrew.pro
nmake
```

For a MinGW toolchain, use `mingw32-make` instead of `nmake`.

Run `windeployqt` to copy the required Qt runtime libraries and plugins beside
`qbrew.exe`:

```cmd
windeployqt qbrew.exe
```

Copy the following into the final distribution directory with `qbrew.exe`:

- `qbrewdata`
- `splash.png`
- `translations\`
- `doc\`

`win/qbrew.nsi` is an NSIS installer script; it packages a pre-built release
directory. Build and deploy the application first, then update `RELEASE_DIR`
if it does not point to that directory.
