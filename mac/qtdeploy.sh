#!/bin/sh
# Copyright 2007-2008 David Johnson
# The author grants unlimited permission to
# copy, distribute and modify this script

# APPNAME=MyApp

### get system configuration ########################################

QMAKE=${QMAKE:-qmake}
if ! command -v "$QMAKE" >/dev/null 2>&1; then
    echo "ERROR: cannot find qmake. Set QMAKE to a Qt 6 qmake executable."
    exit 1
fi

QT_HOST_BINS=$("$QMAKE" -query QT_HOST_BINS)
MACDEPLOYQT=${MACDEPLOYQT:-"$QT_HOST_BINS/macdeployqt"}
if [ ! -x "$MACDEPLOYQT" ]; then
    echo "ERROR: cannot find macdeployqt at $MACDEPLOYQT"
    exit 1
fi

### get required user input #########################################

if [ -z $APPNAME ] ; then
    echo
    echo "This script prepares a Qt application bundle for deployment. It will"
    echo "copy over the required Qt frameworks and sets the installation"
    echo "identifications. Please see the \"Deploying an Application on Qt/Mac\""
    echo "page in the Qt documentation for more information."
    echo
    echo "This script assumes you have already built the application bundle."
    echo
    echo -n "What is the name of the application? "
    read userinput
    APPNAME=$userinput
fi

BUNDLE=$APPNAME.app
APPBIN="$BUNDLE/Contents/MacOS/$APPNAME"

if [ ! -d $BUNDLE ] ; then
    echo "ERROR: cannot find application bundle \"$BUNDLE\" in current directory"
    exit
fi

if [ ! -x $APPBIN ] ; then
    echo "ERROR: cannot find application in bundle. Did you forget to run make?"
    exit
fi

echo "application: $APPNAME"
echo "bundle:      $BUNDLE"

### make install ####################################################

echo "Running make install"
if [ -e Makefile.Release ] ; then
    make -f Makefile.Release install
elif [ -e Makefile ] ; then
    make install
else
    echo "ERROR: Makefile not found. This script requires the macx-g++ makespec"
fi
strip $APPBIN

### deploy Qt 6 frameworks and plugins #############################

echo "Running macdeployqt"
"$MACDEPLOYQT" "$BUNDLE" -always-overwrite

### misc cleanup ###############################################

find $BUNDLE/Contents | egrep "CVS" | xargs rm -rf

### create disk image ###############################################

echo "Creating disk image"
imagedir="/tmp/$APPNAME.$$"
mkdir $imagedir
cp -R $BUNDLE $imagedir

# TODO: copy over additional files, if any
hdiutil create -ov -srcfolder $imagedir -format UDBZ -volname "$APPNAME" "$APPNAME.dmg"
rm -rf $imagedir

echo "Done"