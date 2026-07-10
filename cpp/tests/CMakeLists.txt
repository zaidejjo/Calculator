# ── Test configuration ──────────────────────────────────────────
find_package(Qt6 6.10 REQUIRED COMPONENTS Test Quick) # أضفنا Quick لأن الـ ViewModels تحتاجها

enable_testing()

# إضافة مسارات التضمين بشكل شامل لكل التيستات لتفادي أي fatal error مستقبلاً
include_directories(
    ${CMAKE_SOURCE_DIR}/src/engine/include
    ${CMAKE_SOURCE_DIR}/src/database/include
    ${CMAKE_SOURCE_DIR}/src/viewmodels/include
)

# ── Test: Lexer ────────────────────────────────────────────────
add_executable(test_lexer
    test_lexer.cpp
)
target_link_libraries(test_lexer PRIVATE
    engine_lib
    Qt6::Test
)
add_test(NAME test_lexer COMMAND test_lexer)

# ── Test: Parser ───────────────────────────────────────────────
add_executable(test_parser
    test_parser.cpp
)
target_link_libraries(test_parser PRIVATE
    engine_lib
    Qt6::Test
)
add_test(NAME test_parser COMMAND test_parser)

# ── Test: AST ───────────────────────────────────────────────────
add_executable(test_ast
    test_ast.cpp
)
target_link_libraries(test_ast PRIVATE
    engine_lib
    Qt6::Test
)
add_test(NAME test_ast COMMAND test_ast)

# ── Test: Evaluation ────────────────────────────────────────────
add_executable(test_eval
    test_eval.cpp
)
target_link_libraries(test_eval PRIVATE
    engine_lib
    Qt6::Test
)
add_test(NAME test_eval COMMAND test_eval)

# ── Test: CalculatorViewModel ────────────────────────────────────
# هنا نقوم ببناء الـ ViewModels داخل التيست مباشرة بدلاً من المكتبة المحذوفة
add_executable(test_calculatorviewmodel
    test_calculatorviewmodel.cpp
)
target_link_libraries(test_calculatorviewmodel PRIVATE
    viewmodels_lib
    Qt6::Test
    Qt6::Quick
)
add_test(NAME test_calculatorviewmodel COMMAND test_calculatorviewmodel)

# ── Test: History ───────────────────────────────────────────────
add_executable(test_history
    test_history.cpp
)
target_link_libraries(test_history PRIVATE
    viewmodels_lib
    Qt6::Test
    Qt6::Quick
)
add_test(NAME test_history COMMAND test_history)
