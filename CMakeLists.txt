cmake_minimum_required(VERSION 3.22)
project(CeramicSine VERSION 0.1.0 LANGUAGES C CXX)

include(FetchContent)
FetchContent_Declare(JUCE
    GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
    GIT_TAG 8.0.18-security
    GIT_SHALLOW TRUE)
FetchContent_MakeAvailable(JUCE)

juce_add_plugin(CeramicSine
    VERSION ${PROJECT_VERSION}
    COMPANY_NAME "Arthur Kowskii"
    BUNDLE_ID "com.arthurkowskii.ceramicsine"
    PLUGIN_MANUFACTURER_CODE Akow
    PLUGIN_CODE Csna
    PRODUCT_NAME "Ceramic Sine"
    FORMATS VST3
    IS_SYNTH FALSE
    VST3_CATEGORIES Fx
    COPY_PLUGIN_AFTER_BUILD FALSE)
target_sources(CeramicSine PRIVATE src/plugin.cpp src/engine.h src/editor.h)
target_compile_features(CeramicSine PRIVATE cxx_std_17)
target_compile_definitions(CeramicSine PUBLIC
    JUCE_WEB_BROWSER=0 JUCE_USE_CURL=0 JUCE_VST3_CAN_REPLACE_VST2=0)
target_link_libraries(CeramicSine PRIVATE juce::juce_audio_processors juce::juce_dsp)
