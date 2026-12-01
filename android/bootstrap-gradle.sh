#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -f gradle/wrapper/gradle-wrapper.jar || ! -f gradlew ]]; then
  template="$(mktemp -d)"
  trap 'rm -rf "$template"' EXIT
  flutter create --platforms=android --project-name gradle_template --no-pub "$template"
  cp "$template/android/gradlew" "$template/android/gradlew.bat" .
  mkdir -p gradle/wrapper
  cp "$template/android/gradle/wrapper/gradle-wrapper.jar" gradle/wrapper/
  cat > gradle/wrapper/gradle-wrapper.properties <<'PROPERTIES'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.14-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
PROPERTIES
fi
