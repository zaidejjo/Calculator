cmake_minimum_required(VERSION 3.22)
project(CalculatorSuite VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

# ── Qt Components ───────────────────────────────────────────────
find_package(Qt6 6.10 REQUIRED COMPONENTS 
    Core 
    Qml
    Quick 
    QuickControls2 
    QuickLayouts 
    Graphs 
    Sql
)
qt_standard_project_setup()

# ── Domain layer (pure C++) ────────────────────────────
add_library(engine_lib STATIC
    src/engine/src/Lexer.cpp
    src/engine/src/Token.cpp
    src/engine/src/Parser.cpp
    src/engine/src/ASTNode.cpp
)
target_include_directories(engine_lib PUBLIC src/engine/include)
target_link_libraries(engine_lib PUBLIC Qt6::Core)

# ── Database layer ────────────────────────────────────────
add_library(database_lib STATIC
    src/database/src/DatabaseManager.cpp
    src/database/include/database/DatabaseManager.h
)
target_include_directories(database_lib PUBLIC src/database/include)
target_link_libraries(database_lib PUBLIC Qt6::Sql)

# ── ViewModel layer (NOW THE PRIMARY QML MODULE) ──────────
add_library(viewmodels_lib STATIC)
target_include_directories(viewmodels_lib PUBLIC 
    src/viewmodels/include 
    src/viewmodels/include/viewmodels
)

qt_add_qml_module(viewmodels_lib
    URI Calculator
    VERSION 1.0
    RESOURCE_PREFIX "/qt/qml"
    SOURCES
        src/viewmodels/src/CalculatorViewModel.cpp
        src/viewmodels/include/viewmodels/CalculatorViewModel.h
        src/viewmodels/src/GraphViewModel.cpp
        src/viewmodels/include/viewmodels/GraphViewModel.h
        src/viewmodels/src/HistoryViewModel.cpp
        src/viewmodels/include/viewmodels/HistoryViewModel.h
        src/viewmodels/src/AppInfo.cpp
        src/viewmodels/include/viewmodels/AppInfo.h
    QML_FILES
        qml/Main.qml
        qml/Theme.qml
        qml/panels/CalculatorPanel.qml
        qml/panels/SolverPanel.qml
        qml/panels/GraphPanel.qml
        qml/panels/HistoryPanel.qml
        qml/components/CalcButton.qml
        qml/components/ExpressionInput.qml
        qml/components/ResultDisplay.qml
        qml/components/FunctionColorPicker.qml
        qml/components/ComplexLabel.qml
)

# Crucial fix for the warning: force the output directory to align with the URI path
set_target_properties(viewmodels_lib PROPERTIES 
    QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/Calculator"
)
set_target_properties(viewmodels_lib PROPERTIES QT_QML_MODULE_EXPORT_BACKING_FROM_DEPENDENCIES ON)


target_link_libraries(viewmodels_lib PUBLIC
    engine_lib 
    database_lib 
    Qt6::Core 
    Qt6::Qml
    Qt6::Quick
)

target_compile_definitions(viewmodels_lib PUBLIC QT_QML_CORE_IMAGE_LIB)
target_include_directories(viewmodels_lib PUBLIC "${CMAKE_CURRENT_BINARY_DIR}")

# ── Main executable ───────────────────────────────────────
qt_add_executable(CalculatorApp
    src/main.cpp
)

# نربط التطبيق بالمكتبة التي أصبحت موديول QML الآن
target_link_libraries(CalculatorApp PRIVATE
    viewmodels_lib
    Qt6::Quick 
    Qt6::QuickControls2 
    Qt6::QuickLayouts
    Qt6::Graphs 
    Qt6::Sql
)
qt_import_qml_plugins(CalculatorApp)

# ── Tests ─────────────────────────────────────────────────
# add_subdirectory(tests)

# ── Platform-specific ────────────────────────────────────
if(ANDROID)
    set_target_properties(CalculatorApp PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_SOURCE_DIR}/android"
        QT_ANDROID_PACKAGE_NAME "com.calculatorsuite.app"
        QT_ANDROID_APP_NAME "Calculator Suite"
        QT_ANDROID_TARGET_SDK_VERSION 35
        QT_ANDROID_MIN_SDK_VERSION 28
        QT_ANDROID_ABIS "arm64-v8a"
    )
endif()

if(IOS)
    set_target_properties(CalculatorApp PROPERTIES
        MACOSX_BUNDLE_INFO_PLIST "${CMAKE_SOURCE_DIR}/ios/Info.plist"
        MACOSX_BUNDLE TRUE
    )
endif()
