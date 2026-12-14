##############################################
# CMAKE file for the FluidSynthPlugin project #
#                                             #
# Dr. Thomas Tensi, 2022-04                   #
###############################################

CMAKE_MINIMUM_REQUIRED(VERSION 3.20...4.4)

SET(CMAKE_OSX_DEPLOYMENT_TARGET "12.3" CACHE STRING "" FORCE)

PROJECT(FluidSynthPlugin
        VERSION 1.0
        LANGUAGES C CXX)

# =============================
# === program configuration ===
# =============================

INCLUDE(_UtilityFunctions.cmake)
INCLUDE(_GlobalConfiguration.cmake)
INCLUDE(_GlobalConfiguration_Plugin.cmake)

# --- compiler ---
INCLUDE(_CompilerConfiguration.cmake)
INCLUDE(_CompilerConfiguration_Plugin.cmake)
CMPCONF_initialize()

# --- LaTeX ---
FIND_PACKAGE(LATEX QUIET OPTIONAL_COMPONENTS PDFLATEX)

# --- DoxyGen ---
FIND_PACKAGE(Doxygen QUIET)

# --- JUCE ---
FIND_PACKAGE(juce QUIET)

# local configuration settings
INCLUDE(_LocalConfiguration.cmake)

# ===========================

# the name stems of all plugins to produce (currently only a single
# one)
SET(pluginNameList FluidSynthPlugin)

# the name of the file converter
SET(converterName FluidSynthFileConverter)

# the list of supported plugin formats
SET(pluginFormatList "AU" "LV2" "VST3")
# SET(pluginFormatList "AU" "VST3")
# SET(pluginFormatList "LV2")

# architectures used when building for MacOS (universal build)
SET(architecturesForMacOS "arm64" "x86_64")

# the plugin (suite) version
SET(pluginVersion       0.8.3)
SET(pluginVersionNumber 0x000803)

# ===================
# === directories ===
# ===================

# --- source directories ---
CMAKE_PATH(SET srcDirectory NORMALIZE
           ${CMAKE_CURRENT_SOURCE_DIR}/../src)
CMAKE_PATH(SET srcAudioSupportDirectory NORMALIZE
           ${srcDirectory}/Audio)
CMAKE_PATH(SET srcBaseModulesDirectory NORMALIZE
           ${srcDirectory}/BaseModules)
CMAKE_PATH(SET srcBaseTypesDirectory NORMALIZE
           ${srcDirectory}/BaseTypes)
CMAKE_PATH(SET srcContainersDirectory NORMALIZE
           ${srcBaseTypesDirectory}/Containers)
CMAKE_PATH(SET srcGenericTypesDirectory NORMALIZE
           ${srcBaseTypesDirectory}/GenericTypes)
CMAKE_PATH(SET srcPrimitivesDirectory NORMALIZE
           ${srcBaseTypesDirectory}/Primitives)
CMAKE_PATH(SET srcLibrariesDirectory NORMALIZE
           ${srcDirectory}/Libraries)
CMAKE_PATH(SET srcFluidSynthLibDirectory NORMALIZE
           ${srcDirectory}/Libraries/FluidSynth)
CMAKE_PATH(SET srcJuceFacadeDirectory NORMALIZE
           ${srcDirectory}/Libraries/JuceFacade)
CMAKE_PATH(SET srcStdCFacadeDirectory NORMALIZE
           ${srcDirectory}/Libraries/StandardCFacade)
CMAKE_PATH(SET srcMidiSupportDirectory NORMALIZE
           ${srcDirectory}/MIDI)
CMAKE_PATH(SET srcMainRootDirectory NORMALIZE
           ${srcDirectory}/Main)
CMAKE_PATH(SET srcSupportToolsDirectory NORMALIZE
           ${CMAKE_CURRENT_SOURCE_DIR}/SupportTools)

# directories for the plugins (currently only a single one) and the
# player
CMAKE_PATH(SET srcFluidSynthPluginDirectory NORMALIZE
           ${srcMainRootDirectory}/FluidSynthPlugin)
CMAKE_PATH(SET srcFluidSynthConverterDirectory NORMALIZE
           ${srcMainRootDirectory}/${converterName})

# the original location of the dynamic libraries
CMAKE_PATH(SET originalDynamicLibrariesDirectory NORMALIZE
           ${CMAKE_CURRENT_SOURCE_DIR}/../libraries/${GLOB_platformName})

IF(NOT MACOS)
    # no transformation needed: all libraries stay in their original
    # location
    CMAKE_PATH(SET effectiveDynamicLibrariesDirectory NORMALIZE
               ${originalDynamicLibrariesDirectory})
ELSE()
    # libraries must be transformed (by throwing away the absolute
    # path names of referenced libraries); define intermediate library
    # directory
    CMAKE_PATH(SET effectiveDynamicLibrariesDirectory NORMALIZE
               ${GLOB_buildDirectory}/libraries)
ENDIF()

CMAKE_PATH(SET testFileDirectory NORMALIZE
           ${CMAKE_CURRENT_SOURCE_DIR}/../test)

# --- include directories ---

SET(standardIncludeDirectoryList
    ${srcBaseModulesDirectory}
    ${srcContainersDirectory}
    ${srcGenericTypesDirectory}
    ${srcPrimitivesDirectory}
    ${srcAudioSupportDirectory}
    ${srcLibrariesDirectory}
    ${srcStdCFacadeDirectory}
    ${srcMainRootDirectory}
    ${srcMidiSupportDirectory}
    ${srcFluidSynthLibDirectory}
)

SET(additionalIncludeDirectoryList
    ${srcFluidSynthPluginDirectory}
    ${srcJuceFacadeDirectory}
)

GLOBP_appendJuceIncludeDirectories(additionalIncludeDirectoryList
                                   "${JUCE_DIR}")

# --- add dynamic linkage library for MacOS and Unix ---
IF(NOT WINDOWS)
    LINK_LIBRARIES(${CMAKE_DL_LIBS})
ENDIF(NOT WINDOWS)

# --- add include directories and libraries for Unix ---
IF(LINUX)
    FIND_PACKAGE(PkgConfig REQUIRED) 
    SET(relevantPackageList freetype2)
    PKG_CHECK_MODULES(linuxPackages ${relevantPackageList})
    SET(unixIncludeDirectoryList /usr/include/freetype2)
    SET(unixLibraryList ${linuxPackages_LINK_LIBRARIES})

    LIST(APPEND additionalIncludeDirectoryList
         ${unixIncludeDirectoryList}
    )
ENDIF(LINUX)

# --- Windows specific files ---
IF(MSVC)
    CMAKE_PATH(SET debuggerVisualizationFileDirectory
               ${CMAKE_CURRENT_SOURCE_DIR}/Windows)
    SET(debuggerVisualizationFileNameList
        ${debuggerVisualizationFileDirectory}/audio.natvis
        ${debuggerVisualizationFileDirectory}/basemodules.natvis
        ${debuggerVisualizationFileDirectory}/basetypes.natvis)
ELSE()
    SET(debuggerVisualizationFileNameList )
ENDIF()

# ====================
# === source files ===
# ====================

SET(srcAudioModulesFileList
    ${srcAudioSupportDirectory}/AudioDataPoint.cpp
    ${srcAudioSupportDirectory}/AudioDataPointFifoQueue.cpp
    ${srcAudioSupportDirectory}/AudioDataPointFifoQueueVector.cpp
    ${srcAudioSupportDirectory}/AudioDataPointList.cpp
    ${srcAudioSupportDirectory}/AudioDataPointListVector.cpp
)

SET(srcBaseModulesFileList
    ${srcBaseModulesDirectory}/Configuration.cpp
    ${srcBaseModulesDirectory}/Environment.cpp
    ${srcBaseModulesDirectory}/File.cpp
    ${srcBaseModulesDirectory}/LoggingSupport.cpp
    ${srcBaseModulesDirectory}/OperatingSystem.cpp
    ${srcBaseModulesDirectory}/StringUtil.cpp
)

SET(srcContainersFileList
    ${srcContainersDirectory}/ByteList.cpp
    ${srcContainersDirectory}/Dictionary.cpp
    ${srcContainersDirectory}/NaturalList.cpp
    ${srcContainersDirectory}/StringList.cpp
)

SET(srcPrimitivesFileList
    ${srcPrimitivesDirectory}/MyString.cpp
    ${srcPrimitivesDirectory}/Real.cpp
    ${srcPrimitivesDirectory}/TimeAndDuration.cpp
)

SET(srcFluidSynthMidiSupportFileList
    ${srcMidiSupportDirectory}/MidiEvent.cpp
    ${srcMidiSupportDirectory}/MidiEventList.cpp
    ${srcMidiSupportDirectory}/MidiEventConverter.cpp
    ${srcMidiSupportDirectory}/MidiPresetIdentification.cpp
)

SET(srcFluidSynthLibraryFileList
    ${srcLibrariesDirectory}/DynamicLibrary.cpp
    ${srcFluidSynthLibDirectory}/FluidSynth.cpp
    ${srcFluidSynthLibDirectory}/FluidSynthSettings.cpp
    ${srcFluidSynthLibDirectory}/FluidSynthSoundFont.cpp
    ${srcFluidSynthLibDirectory}/FluidSynthSynthesizer.cpp
)

SET(commonSrcFileList
    ${srcAudioModulesFileList}
    ${srcBaseModulesFileList}
    ${srcContainersFileList}
    ${srcPrimitivesFileList}
    ${srcFluidSynthMidiSupportFileList}
    ${srcFluidSynthLibraryFileList}
)

LIST(APPEND allSrcFileList ${commonSrcFileList})

#---------------------------------------------------------------------
# --- construct XXXFileList_YYY as the file name list for the      ---
# --- library for all effects XXX and plugin formats YYY           ---
# --------------------------------------------------------------------

FOREACH(pluginName ${pluginNameList})
    CMAKE_PATH(SET effectDirectory NORMALIZE
               ${src${pluginName}Directory})

    SET(standardPluginFileList
        ${srcMainRootDirectory}/BuildInformation.cpp
        ${effectDirectory}/${pluginName}_Editor.cpp
        ${effectDirectory}/${pluginName}_EditorSupport.cpp
        ${effectDirectory}/${pluginName}_EventProcessor.cpp
    )

    SET(facadeFilePrefix "${srcJuceFacadeDirectory}/JucePlugin")

    GLOBP_setupFileNameLists_plugin_ALL(${pluginName}
                                        "${pluginFormatList}"
                                        "${standardPluginFileList}"
                                        ${facadeFilePrefix})
ENDFOREACH(pluginName)

# -------------------------------------------------------------------
# --- the list of dynamic libraries per platform                  ---
# -------------------------------------------------------------------

IF(WINDOWS)
    SET(dynamicLibraryNameList
        libfluidsynth-3.dll libgcc_s_sjlj-1.dll libglib-2.0-0.dll
        libgobject-2.0-0.dll libgomp-1.dll libgthread-2.0-0.dll
        libinstpatch-2.dll libintl-8.dll sdl3.dll sndfile.dll
        libstdc++-6.dll libwinpthread-1.dll
    )
ELSEIF(MACOS)
    SET(dynamicLibraryNameList
        libFLAC.14.dylib libfluidsynth.3.dylib libglib-2.0.0.dylib
        libgthread-2.0.0.dylib libiconv.2.dylib libintl.8.dylib
        libmp3lame.0.dylib libmpg123.0.dylib libncurses.6.dylib
        libogg.0.dylib libopus.0.dylib libpcre2-8.0.dylib
        libreadline.8.dylib libSDL2-2.0.0.dylib libsndfile.1.dylib
        libvorbis.0.dylib libvorbisenc.2.dylib
    )
ELSEIF(LINUX)
    # no dynamic libraries used => for Linux FluidSynth must be
    # installed
    SET(dynamicLibraryNameList )
ENDIF()
 
SET(dynamicLibraryList ${dynamicLibraryNameList})
LIST(TRANSFORM dynamicLibraryList
     PREPEND ${effectiveDynamicLibrariesDirectory}/)

# --- regression test sources ---
SET(testFileName makeTestFiles.${GLOB_batchFileExtension})

IF(WINDOWS)
    SET(regressionTestFileList
        ${testFileDirectory}/${testFileName}
    )
ELSE()
    CONFIGURE_FILE(${testFileDirectory}/makeTestFiles.sh.in
                   ${GLOB_buildDirectory}/${testFileName}
                   @ONLY)
    SET(regressionTestFileList
        ${GLOB_buildDirectory}/${testFileName}
    )
ENDIF()

LIST(APPEND regressionTestFileList
     ${testFileDirectory}/test_bass.mid
     ${testFileDirectory}/test_drums.mid
     ${testFileDirectory}/test_keyboard.mid
     ${testFileDirectory}/SimpleTestSoundfont.sf2
)

IF(AU IN_LIST pluginFormatList AND MACOS)
    LIST(APPEND regressionTestFileList
         ${testFileDirectory}/testFluidSynth-48000-singleVoice-AU.rpp
    )
ENDIF()

IF(LV2 IN_LIST pluginFormatList)
    LIST(APPEND regressionTestFileList
         ${testFileDirectory}/testFluidSynth-48000-singleVoice-LV2.rpp
    )
ENDIF()

IF(VST3 IN_LIST pluginFormatList)
    LIST(APPEND regressionTestFileList
         ${testFileDirectory}/testFluidSynth-44100-VST3.rpp
         ${testFileDirectory}/testFluidSynth-48000-VST3.rpp
         ${testFileDirectory}/testFluidSynth-48000-singleVoice-VST3.rpp
    )
ENDIF()

###########
# TARGETS #
###########

INCLUDE_DIRECTORIES(${standardIncludeDirectoryList})
SET(CMAKE_OSX_ARCHITECTURES ${architecturesForMacOS})

# ==================================
# === intermediate library files ===
# ==================================

# --- common services library (primitives containers and common audio) ---
GLOB_makeTarget_commonProjectLibrary("${commonSrcFileList}")

# --- additional JUCE settings ---
CMAKE_PATH(SET jucePrefix NORMALIZE
           ${srcJuceFacadeDirectory}/include_juce)

# --- juce library with classes from JUCE ---
GLOBP_makeTarget_juceFramework(${jucePrefix})

ADD_CUSTOM_TARGET(SupportLibraries ALL)
ADD_DEPENDENCIES(SupportLibraries JuceFramework)

# ================================================
# === support tools e.g. for generating module ===
# === information for VST3 and LV2             ===
# ================================================

SET(supportToolsTargetNamePrefix "PluginSupportTools")

GLOBP_makeTarget_pluginSupportTools(${supportToolsTargetNamePrefix}
                                    "${pluginFormatList}"
                                    ${srcSupportToolsDirectory}
                                    ${JUCE_DIR}
                                    "CommonProjectLibrary")

# ==============================
# === effective target files ===
# ==============================

ADD_CUSTOM_TARGET(FluidSynthPlugins ALL)

# -----------------------------------------------------------------
# --- adapt library files on MacOS                              ---
# -----------------------------------------------------------------

IF(MACOS)
    GLOB_adaptLibraryFileLinkage(${originalDynamicLibrariesDirectory}
                                 ${effectiveDynamicLibrariesDirectory}
                                 "${dynamicLibraryNameList}"
    )
ENDIF()

# -----------------------------------------------------------------
# --- build command-line fluidsynth file converter              ---
# -----------------------------------------------------------------

SET(targetName ${converterName})
SET(fluidSynthConverterFileList
    ${srcBaseModulesDirectory}/CommandLineArguments.cpp
    ${srcMainRootDirectory}/BuildInformation.cpp
    ${srcMidiSupportDirectory}/MidiFile.cpp
    ${srcAudioSupportDirectory}/WaveFile.cpp
    ${srcFluidSynthConverterDirectory}/FluidSynthFileConverter.cpp
    ${srcFluidSynthConverterDirectory}/MainStub.cpp
    ${debuggerVisualizationFileNameList}
)

ADD_EXECUTABLE(${targetName} ${fluidSynthConverterFileList})
CMPCONF_addCompilerFlags(${targetName} TRUE)
TARGET_LINK_LIBRARIES(${targetName} CommonProjectLibrary)

# -----------------------------------------------------------------
# --- build a dynamic library for each effect with Juce GUI and ---
# --- format specific client plus that plugin                   ---
# -----------------------------------------------------------------

FOREACH(pluginName ${pluginNameList})
    SET(parentTargetList "FluidSynthPlugins")
    SET(libraryList
        CommonProjectLibrary JuceFramework ${unixLibraryList})
    SET(definitionList
        JucePlugin_Version=${pluginVersion}
        JucePlugin_VersionCode=${pluginVersionNumber}
        JucePlugin_VersionString="${pluginVersion}"

        JucePlugin_IsMidiEffect=0
        JucePlugin_IsSynth=1
        JucePlugin_ProducesMidiOutput=0
        JucePlugin_WantsMidiInput=1
    )

    # define the specific data for each plugin format
    SET(lv2PluginClass "InstrumentPlugin")
    SET(vst3Category   "Instrument/Synth")

    GLOBP_collectPluginFormatData(${pluginName} ${pluginName}
                                  "aumu" 0x61756d75 "Flui"
                                  "" ${lv2PluginClass}
                                  TRUE ${vst3Category})

    GLOBP_makeTarget_plugin(${parentTargetList}
                            ${supportToolsTargetNamePrefix}
                            ${pluginName}
                            ${pluginName}
                            "${pluginFormatList}"
                            "${definitionList}"
                            "${additionalIncludeDirectoryList}"
                            "${libraryList}"
                            "formatDataList"
    )
ENDFOREACH(pluginName)

# ---------------------------
# --- documentation ---
# ---------------------------

GLOB_makeTarget_documentation("documentation" "${allSrcFileList}")

# ====================
# === INSTALLATION ===
# ====================

IF(CMPCONF_compilerIsMSVC)
    # make installation part of build in MSVC
    SET(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
ENDIF()

# --- install the documentation ---
GLOB_install_documentationPDF()

# --- install the regression test files ---
GLOB_install_testFiles("${regressionTestFileList}")

# --- install the Fluidsynth File Converter to platform directory ---
CMAKE_PATH(SET targetConverterDirectory NORMALIZE
           ${GLOB_platformTargetSubdirectory}/${converterName})
FILE(REMOVE_RECURSE ${targetConverterDirectory})
INSTALL(TARGETS ${converterName}
        DESTINATION ${targetConverterDirectory})
INSTALL(FILES ${dynamicLibraryList}
        DESTINATION ${targetConverterDirectory})

# --- install the effect plugins for all the plugin formats to
# --- platform directory
FOREACH(pluginName ${pluginNameList})
    GLOBP_install_plugin_ALL(${pluginName}
                             "${pluginFormatList}"
                             "${dynamicLibraryList}")
ENDFOREACH(pluginName)
