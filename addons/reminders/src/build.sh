#!/bin/bash
# Builds ../reminders.aar from this folder. Only needed after changing the Java
# code. Needs a JDK, and downloads Android's classes from Maven once.
set -euo pipefail
cd "$(dirname "$0")"
WORK="${WORK:-/tmp/reminders-build}"
JAR="${WORK}/android.jar"
mkdir -p "${WORK}"
[ -f "${JAR}" ] || curl -sfL -o "${JAR}" \
  https://repo1.maven.org/maven2/org/robolectric/android-all/14-robolectric-10818077/android-all-14-robolectric-10818077.jar
rm -rf "${WORK}/classes" "${WORK}/aar"
mkdir -p "${WORK}/classes" "${WORK}/aar"
javac -source 8 -target 8 -Xlint:-options -cp "${JAR}" -d "${WORK}/classes" $(find java -name '*.java')
jar cf "${WORK}/aar/classes.jar" -C "${WORK}/classes" .
cp -r AndroidManifest.xml res "${WORK}/aar/"
echo "int drawable dead_acres_reminder 0x0" > "${WORK}/aar/R.txt"
rm -f ../reminders.aar
(cd "${WORK}/aar" && jar cfM out.aar AndroidManifest.xml classes.jar R.txt res)
mv "${WORK}/aar/out.aar" ../reminders.aar
unzip -l ../reminders.aar
