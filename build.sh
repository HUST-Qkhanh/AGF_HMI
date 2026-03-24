#!/bin/bash
source /opt/ros/noetic/setup.bash
source /home/khan/agf_app_ws/devel/setup.bash
CMAKE=$HOME/Qt/Tools/CMake/bin/cmake
# rm -rf build
mkdir -p build && cd build &&
# $CMAKE .. -DCMAKE_PREFIX_PATH=/opt/qt6/6.9.1/lib/cmake &&
$CMAKE .. -DCMAKE_PREFIX_PATH="$HOME/Qt/6.9.3/gcc_64/lib/cmake;$CMAKE_PREFIX_PATH" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 &&
$CMAKE --build .