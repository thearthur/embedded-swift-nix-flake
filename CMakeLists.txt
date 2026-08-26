# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Arthur Ulfeldt. Derived from swift-embedded-examples
# (esp32-led-blink-sdk); (c) 2024 Apple Inc. and the Swift project authors.
cmake_minimum_required(VERSION 3.29)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
idf_build_set_property(MINIMAL_BUILD ON)
project(main)
