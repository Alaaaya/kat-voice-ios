#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p Vendor Extension/Voice
download() {
  curl --fail --location --retry 3 "$1" -o "$2"
  echo "$3  $2" | shasum -a 256 -c -
}
download https://github.com/k2-fsa/sherpa-onnx/releases/download/xcframework/sherpa-onnx-v1.13.8-ios-static.xcframework.zip Vendor/sherpa.zip 6b8e769cb153343270fdccbe92e3b3db0d1c421d67fa0989ab01fdf5b2fcf2de
download https://github.com/csukuangfj/onnxruntime-libs/releases/download/v1.28.2/onnxruntime-ios-static-xcframework-1.28.2.xcframework.zip Vendor/ort.zip 2c2299acbb461d26d4bac4bc85985d40e7c7177ed6072703ae0846d88b0b4599
download https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/nabra-82m-arabic-int8.tar.bz2 Vendor/model.tar.bz2 a8608a504b1db4dd538b821409fe50b2d5cf37650c0a8753fa215bd6445e9964
unzip -qo Vendor/sherpa.zip -d Vendor
unzip -qo Vendor/ort.zip -d Vendor
tar xjf Vendor/model.tar.bz2 -C Vendor
cp -R Vendor/nabra-82m-arabic-int8/. Extension/Voice/
