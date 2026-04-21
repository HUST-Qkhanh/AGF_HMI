#!/bin/bash

mkdir -p build && cd build &&
cmake .. -DCMAKE_PREFIX_PATH=/opt/qt6/6.9.1/lib/cmake &&
# cmake .. -DCMAKE_PREFIX_PATH=$HOME/Qt/6.10.1/gcc_64/lib/cmake &&
cmake --build .