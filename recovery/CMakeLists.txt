cmake_minimum_required(VERSION 3.16)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(quietos_recovery)

set(PARTITION_TABLE_CUSTOM_FILENAME "../partitions.csv")
set(PARTITION_TABLE_FILENAME "custom")
