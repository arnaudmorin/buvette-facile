#!/bin/sh
# Builds the signed release APK in Docker.
#
# RUN_NUMBER sets the versionCode and the version 1.0.<RUN_NUMBER>. CI uses the
# GitHub run number; a local build only installs over an app with the same or a
# lower number, so pass the number of the latest release if you mix the two:
#   RUN_NUMBER=42 ./build.sh
set -e
cd "$(dirname "$0")"

RUN_NUMBER=${RUN_NUMBER:-${GITHUB_RUN_NUMBER:-1}}
VERSION=1.0.$RUN_NUMBER
IMAGE=gradle:8.11.1-jdk17
NAME=buvette-facile-build

docker rm -f "$NAME" > /dev/null 2>&1 || true
docker run --name "$NAME" -u root \
  -e GITHUB_RUN_NUMBER="$RUN_NUMBER" \
  -v buvette-facile-sdk:/opt/android-sdk \
  -v buvette-facile-gradle:/home/gradle/.gradle \
  -v "$PWD":/src:ro \
  "$IMAGE" sh /src/docker/build-in-container.sh

mkdir -p out
docker cp "$NAME":/project/app/build/outputs/apk/release/buvette-facile-$VERSION-release.apk out/buvette-facile-$VERSION.apk
docker rm "$NAME" > /dev/null
echo "APK: $PWD/out/buvette-facile-$VERSION.apk"
