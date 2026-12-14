cmake_minimum_required(VERSION 3.20)
project(crime_demo LANGUAGES CXX)
if(NOT WIN32)
  message(FATAL_ERROR "This demo uses Windows Winsock. Build it on Windows.")
endif()
set(MYSQL_ROOT "E:/MySQL/Server" CACHE PATH "MySQL Server C API installation")
add_executable(crime_demo src/main.cpp)
target_compile_features(crime_demo PRIVATE cxx_std_17)
target_compile_options(crime_demo PRIVATE /utf-8 /W4 /EHsc)
target_include_directories(crime_demo PRIVATE "${MYSQL_ROOT}/include")
target_link_libraries(crime_demo PRIVATE "${MYSQL_ROOT}/lib/libmysql.lib" ws2_32 bcrypt)
add_custom_command(TARGET crime_demo POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_if_different "${MYSQL_ROOT}/lib/libmysql.dll" "$<TARGET_FILE_DIR:crime_demo>"
  COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_CURRENT_SOURCE_DIR}/web" "$<TARGET_FILE_DIR:crime_demo>/web")
