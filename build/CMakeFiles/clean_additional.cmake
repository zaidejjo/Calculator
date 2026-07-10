# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "CMakeFiles/CalculatorApp_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/CalculatorApp_autogen.dir/ParseCache.txt"
  "CMakeFiles/database_lib_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/database_lib_autogen.dir/ParseCache.txt"
  "CMakeFiles/engine_lib_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/engine_lib_autogen.dir/ParseCache.txt"
  "CalculatorApp_autogen"
  "database_lib_autogen"
  "engine_lib_autogen"
  )
endif()
