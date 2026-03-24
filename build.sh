#!/bin/bash
# rm -rf build
CMAKE=/home/khan/qt_hmi/.venv/bin/cmake
mkdir -p build && cd build &&
# $CMAKE .. -DCMAKE_PREFIX_PATH=/opt/qt6/6.9.1/lib/cmake &&
$CMAKE .. -DCMAKE_PREFIX_PATH=$HOME/Qt/6.9.3/gcc_64/lib/cmake &&
$CMAKE --build .