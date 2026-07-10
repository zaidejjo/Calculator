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
  "CMakeFiles/viewmodels_lib_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/viewmodels_lib_autogen.dir/ParseCache.txt"
  "CMakeFiles/viewmodels_libplugin_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/viewmodels_libplugin_autogen.dir/ParseCache.txt"
  "CMakeFiles/viewmodels_libplugin_init_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/viewmodels_libplugin_init_autogen.dir/ParseCache.txt"
  "CalculatorApp_autogen"
  "database_lib_autogen"
  "engine_lib_autogen"
  "viewmodels_lib_autogen"
  "viewmodels_libplugin_autogen"
  "viewmodels_libplugin_init_autogen"
  )
endif()
