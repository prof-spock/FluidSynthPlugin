# -*- coding: utf-8 -*-
#
# Global Constants and functions in CMAKE for DrTT plugins

# #################
# ### CONSTANTS ###
# #################

IF(WINDOWS)
    SET(GLOBP_juceFileExtension cpp)
    SET(GLOBP_libraryNameExtension ".dll")
    SET(GLOBP_pluginPlatformName "x86_64-win")
ELSEIF(LINUX)
    SET(GLOBP_juceFileExtension cpp)
    SET(GLOBP_libraryNameExtension ".so")
    SET(GLOBP_pluginPlatformName "x86_64-linux")
ELSE()
    SET(GLOBP_juceFileExtension mm)
    SET(GLOBP_libraryNameExtension ".so")
    SET(GLOBP_pluginPlatformName "MacOS")
ENDIF()

SET(GLOBP_juceLV2UriPrefix "https://github.com/prof-spock")

# -----------------------------
# --- Apple framework files ---
# -----------------------------

IF(NOT MACOS)
    SET(GLOBP__macOSFrameworkNameList )
ELSE()
    # included frameworks
    LIST(APPEND GLOBP__macOSFrameworkNameList
         Accelerate AppKit AudioToolbox AudioUnit Carbon
         Cocoa CoreAudio CoreAudioKit CoreMIDI
         DiscRecording Foundation IOKit Metal MetalKit
         QuartzCore Security WebKit
    )
ENDIF()

# ##########################
# ### ALL PLUGIN FORMATS ###
# ##########################

#====================
#= Common Functions =
#====================

FUNCTION(GLOBP_FMT_XXX_installPlugin
         pluginName pluginFormat dynamicLibraryList)
    # install plugin given by <pluginName> with format <pluginFormat>
    # together with dynamic libraries in <dynamicLibraryList>

    GLOBP__setFormatFlagVariables(${pluginFormat})

    GLOBP_FMT_XXX__setDependentVariables(${pluginFormat}
                                         bundleSuffix
                                         formatSubDirectory
                                         relativeLibraryPath
                                         libraryNameSuffix)

    SET(targetName ${pluginName}_${pluginFormat})
    CMAKE_PATH(SET pluginRootDirectory NORMALIZE
               ${GLOB_platformTargetSubdirectory}/${formatSubDirectory})
    CMAKE_PATH(SET targetPluginPath NORMALIZE
               ${pluginRootDirectory}/${pluginName}${bundleSuffix})
    CMAKE_PATH(SET targetPathForLibraries NORMALIZE ${targetPluginPath})

    IF("${relativeLibraryPath}" STRGREATER "")
        CMAKE_PATH(APPEND targetPathForLibraries
                   ${relativeLibraryPath})
    ENDIF()

    UTIL_Install_removeDirectory(${targetPluginPath})
    UTIL_Install_makeDirectory(${targetPathForLibraries})
  
    # ensure that the static effect library is not part of the bundle
    INSTALL(TARGETS ${targetName}
            RUNTIME DESTINATION ${targetPathForLibraries}
            LIBRARY DESTINATION ${targetPathForLibraries})

    INSTALL(FILES ${dynamicLibraryList}
            DESTINATION ${targetPathForLibraries})

    SET(helperTarget
        "${supportToolsTargetNamePrefix}_${pluginFormat}")

    IF(isLV2Format)
        GLOBP_FMT_LV2__postprocessInstalledPlugin(${targetPluginPath}
                                                  ${targetPathForLibraries}
                                                  ${pluginName}
                                                  ${helperTarget})
    ELSEIF(isVST3Format)
        GLOBP_FMT_VST3__postprocessInstalledPlugin(${targetPluginPath}
                                                   ${helperTarget})
    ENDIF()
ENDFUNCTION(GLOBP_FMT_XXX_installPlugin)

#--------------------

FUNCTION(GLOBP_FMT_XXX__makePluginTarget
         targetName pluginName pluginFormat
         sourceFileList includeDirectoryList libraryList
         formatDataList
         supportToolsTargetNamePrefix)
    # makes an effect plugin target named <targetName> with the
    # wrapper classes for <pluginFormat> combined with the static
    # library for given effect named <pluginName>; <sourceFileList>
    # tells the list of sources needed, <includeDirectoryList> the
    # list of additional include directories and <libraryList> the
    # list of statically linked libraries

    GLOBP__setFormatFlagVariables(${pluginFormat})

    GLOBP_FMT_XXX__setDependentVariables(${pluginFormat}
                                         bundleSuffixVariable
                                         formatSubDirectory
                                         relativeLibraryPath
                                         libraryNameSuffix)

    # on Apple platform a VST3/LV2 plugin is a library bundle,
    # elsewhere a VST3 OR LV2 plugin is a dynamic library
    UTIL_String_setConditionally(libraryMode MACOS MODULE SHARED)

    ADD_LIBRARY(${targetName} ${libraryMode} EXCLUDE_FROM_ALL
                ${debuggerVisualizationFileNameList}
                ${sourceFileList})
    CMPCONF_addCompilerFlags(${targetName} TRUE)

    # --- definitions
    IF(isLV2Format)
        LIST(GET formatDataList 0 lv2URI)
        LIST(GET formatDataList 1 lv2PluginClass)
        LIST(APPEND definitionList
             JucePlugin_LV2URI="${lv2URI}"
             JucePlugin_LV2PluginClass=${lv2PluginClass})
    ELSEIF(isVST3Format)
        LIST(GET formatDataList 0 vst3Category)
        LIST(GET formatDataList 1 vst3NumMidiInputs)
        LIST(GET formatDataList 2 vst3NumMidiOutputs)
        LIST(APPEND definitionList
             JucePlugin_Vst3Category="${vst3Category}"
             JucePlugin_VSTNumMidiInputs=${vst3NumMidiInputs}
             JucePlugin_VSTNumMidiOutputs=${vst3NumMidiOutputs})
    ENDIF()

    TARGET_COMPILE_DEFINITIONS(${targetName} PUBLIC ${definitionList})

    # --- includes
    TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC ${includeDirectoryList})

    # --- libraries
    TARGET_LINK_LIBRARIES(${targetName} ${libraryList})

    IF(MACOS)
        GLOBP__addMacOSFrameworks(${targetName})
    ENDIF()

    IF(LINUX)
        TARGET_LINK_LIBRARIES(${targetName} dl pthread rt)
    ENDIF()

    # put library into a bundle structure regardless of operating
    # system
    SET(outputDirectory "$<CONFIG>/${pluginFormat}")
    SET_TARGET_PROPERTIES(${targetName} PROPERTIES
                          ARCHIVE_OUTPUT_DIRECTORY ${outputDirectory}
                          LIBRARY_OUTPUT_DIRECTORY ${outputDirectory}
                          OUTPUT_NAME ${pluginName}
                          PREFIX ""
                          RUNTIME_OUTPUT_DIRECTORY ${outputDirectory}
                          SUFFIX "${libraryNameSuffix}")
ENDFUNCTION(GLOBP_FMT_XXX__makePluginTarget)

#--------------------

MACRO(GLOBP_FMT_XXX__setDependentVariables
      pluginFormat
      bundleSuffixVariable formatSubDirectoryVariable
      relativeLibraryPathVariable libraryNameSuffixVariable)
    # calculates dependent variables for <pluginFormat>:
    # <bundleSuffixVariable>, <formatSubDirectoryVariable>,
    # <relativeLibraryPathVariable> and <libraryNameSuffixVariable>

    GLOBP__setFormatFlagVariables(${pluginFormat})
    
    IF(isLV2Format)
        SET(${bundleSuffixVariable}         ".lv2")
        SET(${formatSubDirectoryVariable}   "LV2")
        SET(${relativeLibraryPathVariable}  "")
    ELSEIF(isVST3Format)
        SET(${bundleSuffixVariable}         ".vst3")
        SET(${formatSubDirectoryVariable}   "VST3")
        SET(${relativeLibraryPathVariable}
            "Contents/${GLOBP_pluginPlatformName}")
    ENDIF()

    SET(${libraryNameSuffixVariable} ${GLOBP_libraryNameExtension})

    IF(isVST3Format)
        IF(WINDOWS)
            SET(${libraryNameSuffixVariable}  ".vst3")
        ELSEIF(MACOS)
            SET(${libraryNameSuffixVariable}  "")
        ENDIF()
    ENDIF()
ENDMACRO(GLOBP_FMT_XXX__setDependentVariables)

#=============
#= AU Format =
#=============

FUNCTION(GLOBP_FMT_AU__addPluginNibFile targetName resourcePath)
    # adds a NIB file into resource folder <resourcePath> for target
    # <targetName> representing an audio unit library

    CMAKE_PATH(SET targetNibFileName NORMALIZE
               ${resourcePath}/${GLOB_nibFileName})
    ADD_CUSTOM_COMMAND(TARGET ${targetName} POST_BUILD
                       COMMAND ibtool
                               --strip ${targetNibFileName}
                               --output-format human-readable-text
                               ${GLOB_nibFileSourcePath})
ENDFUNCTION(GLOBP_FMT_AU__addPluginNibFile)

#--------------------

FUNCTION(GLOBP_FMT_AU_installPlugin pluginName dynamicLibraryList)
    # install AU plugin given by <pluginName> together with dynamic
    # libraries in <dynamicLibraryList>

    IF(MACOS)
        CMAKE_PATH(SET targetAUDirectory NORMALIZE
                   ${GLOB_platformTargetSubdirectory}/AU)
        SET(targetContentsAUDirectory )
        CMAKE_PATH(APPEND targetAUContentsDirectory
                   ${targetAUDirectory}
                   ${pluginName}.component
                   "Contents"
                   "MacOS"
        )

        UTIL_Install_removeDirectory( ${targetAUDirectory})
        SET(targetName ${pluginName}_AU)
        INSTALL(TARGETS ${targetName}
                DESTINATION ${targetAUDirectory})
        INSTALL(FILES ${dynamicLibraryList}
                DESTINATION ${targetAUContentsDirectory})
    ENDIF()
ENDFUNCTION(GLOBP_FMT_AU_installPlugin)

#--------------------

FUNCTION(GLOBP_FMT_AU__makePluginTarget
         targetName pluginName
         sourceFileList
         includeDirectoryList
         libraryList
         formatDataList
)
    # makes a target for an AU plugin named <targetName> with the AU
    # wrapper classes combined with the static library for given
    # effect named <pluginName>; <sourceFileList> tells the list of
    # sources needed, <includeDirectoryList> the list of additional
    # include directories and <libraryList> the list of statically
    # linked libraries; <formatDataList> gives AU plugin name, AU long
    # plugin name and AU main type and AU sub type codes for the
    # plugin

    IF(MACOS)
        SET(plistFileName ${pluginName}_AppleInfo.plist)
        SET(principalClassName "NSApplication")

        ADD_LIBRARY(${targetName} MODULE ${sourceFileList})

        CMPCONF_addCompilerFlags(${targetName} TRUE)

        # --- definitions
        # make the specific PLIST file using data from
        # <formatDataList>
        LIST(GET formatDataList 0 auPluginName)
        LIST(GET formatDataList 1 auLongPluginName)
        LIST(GET formatDataList 2 auMainType)
        LIST(GET formatDataList 3 auMainTypeCode)
        LIST(GET formatDataList 4 auSubType)

        SET(JUCE_manufacturerName "DrTT")
        SET(JUCE_auPluginName     "${auPluginName}")
        SET(JUCE_auMainType       "${auMainType}")
        SET(JUCE_auSubType        "${auSubType}")
        SET(JUCE_bundlePrefix     "${GLOB_bundlePrefix}")
        SET(JUCE_pluginVersion    "${pluginVersion}")
        SET(JUCE_description
            "${JUCE_manufacturerName}: ${auLongPluginName}")
        CONFIGURE_FILE(${GLOB_plistFileTemplate} ${plistFileName})

        TARGET_COMPILE_DEFINITIONS(${targetName} PUBLIC
                                   JucePlugin_AUMainType=${auMainTypeCode})

        # --- includes
        TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC
                                   ${includeDirectoryList})

        # --- libraries
        TARGET_LINK_LIBRARIES(${targetName}
                              ${libraryList})
        GLOBP__addMacOSFrameworks(${targetName})

        SET_TARGET_PROPERTIES(${targetName} PROPERTIES
            BUNDLE_EXTENSION component
            BUNDLE TRUE
            XCODE_ATTRIBUTE_WRAPPER_EXTENSION component
            XCODE_ATTRIBUTE_LIBRARY_STYLE Bundle
            XCODE_ATTRIBUTE_GENERATE_PKGINFO_FILE YES
            MACOSX_BUNDLE_BUNDLE_NAME ${pluginName}
            MACOSX_BUNDLE_GUI_IDENTIFIER ${GLOB_bundlePrefix}.${pluginName}
            MACOSX_BUNDLE_INFO_PLIST ${plistFileName}
            OUTPUT_NAME ${pluginName}
        )

        # add resources for audio unit library
        CMAKE_PATH(SET resourcePath NORMALIZE
                   ${pluginName}.component/Contents/Resources)
        ADD_CUSTOM_COMMAND(TARGET ${targetName} POST_BUILD
                           COMMAND mkdir -p ${resourcePath})
        GLOBP_FMT_AU__addPluginNibFile(${targetName} ${resourcePath})
    ENDIF()
ENDFUNCTION(GLOBP_FMT_AU__makePluginTarget)

#==============
#= LV2 Format =
#==============

FUNCTION(GLOBP_FMT_LV2_installPlugin pluginName dynamicLibraryList)
    # install LV2 plugin given by <pluginName> together with dynamic
    # libraries in <dynamicLibraryList>

    GLOBP_FMT_XXX_installPlugin(${pluginName}
                                "LV2"
                                "${dynamicLibraryList}")
ENDFUNCTION(GLOBP_FMT_LV2_installPlugin)

#--------------------

FUNCTION(GLOBP_FMT_LV2__makePluginTarget
         targetName pluginName
         sourceFileList
         includeDirectoryList
         libraryList
         formatDataList
         supportToolsTargetNamePrefix
)
    # makes a target for a LV2 plugin named <targetName> with the LV2
    # wrapper classes combined with the static library for given
    # effect named <pluginName>; <sourceFileList> tells the list of
    # sources needed, <includeDirectoryList> the list of additional
    # include directories and <libraryList> the list of statically
    # linked libraries; <formatDataList> gives LV2 URI and the LV2
    # plugin class; <supportToolsTargetNamePrefix> gives the target
    # name prefix for the support tools

    GLOBP_FMT_XXX__makePluginTarget(
        ${targetName} ${pluginName} "LV2"
        "${sourceFileList}"
        "${additionalIncludeDirectoryList}"
        "${libraryList}"
        "${formatDataList}"
        ${supportToolsTargetNamePrefix}
    )
ENDFUNCTION(GLOBP_FMT_LV2__makePluginTarget)

#--------------------

FUNCTION(GLOBP_FMT_LV2__makeSupportToolsTarget
         targetName
         supportToolsDirectory
         juceDirectory
         commonLibraryTargetName)
    # makes the supports tools target named <targetName> for LV2
    # using SDK classes from the JUCE modules directory within
    # <juceDirectory> and with the source code in
    # <supportToolsDirectory>; the <commonLibraryTargetName> is used
    # for linking

    GLOBP_appendJuceIncludeDirectories(includeDirectoryList
                                       ${juceDirectory})
    SET(sourceFileList
        ${supportToolsDirectory}/lv2_moduleinfotool.cpp)

    ADD_EXECUTABLE(${targetName} EXCLUDE_FROM_ALL
                   ${sourceFileList})

    # no checking for the support tools
    CMPCONF_addCompilerFlags(${targetName} FALSE)

    TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC
                               ${includeDirectoryList})
    TARGET_LINK_LIBRARIES(${targetName} ${commonLibraryTargetName})

    IF(MACOS)
        GLOBP__addMacOSFrameworks(${targetName})
    ENDIF()
ENDFUNCTION(GLOBP_FMT_LV2__makeSupportToolsTarget)

#--------------------

FUNCTION(GLOBP_FMT_LV2__postprocessInstalledPlugin
         bundleDirectory libraryDirectory pluginName helperTarget)
    # adds ttl description files to bundle in <bundleDirectory> and
    # library named <pluginName> referencing support tool built as
    # <helperTarget>
    
    SET(helperCommand "$<TARGET_FILE:${helperTarget}>")

    IF(WINDOWS)
        # use the bundle directory
        SET(libraryPath
            ${bundleDirectory}/${pluginName}${GLOBP_pluginNameExtension})
    ELSE()
        # use the effective dynamic library
        SET(libraryPath
            ${libraryDirectory}/${pluginName}${GLOBP_libraryNameExtension})
    ENDIF()

    SET(message "Updating TTL Files: ${libraryPath}")
    SET(command "${helperCommand} ${libraryPath}")
    UTIL_Install_executeCommandWithMessage(${command} "${message}")
ENDFUNCTION(GLOBP_FMT_LV2__postprocessInstalledPlugin)

#===============
#= VST3 Format =
#===============

FUNCTION(GLOBP_FMT_VST3_installPlugin pluginName dynamicLibraryList)
    # install VST3 plugin given by <pluginName> together with dynamic
    # libraries in <dynamicLibraryList>

    GLOBP_FMT_XXX_installPlugin(${pluginName}
                                "VST3"
                                "${dynamicLibraryList}")
ENDFUNCTION(GLOBP_FMT_VST3_installPlugin)

#--------------------

FUNCTION(GLOBP_FMT_VST3__makePluginTarget
         targetName pluginName
         sourceFileList
         includeDirectoryList
         libraryList
         formatDataList
         supportToolsTargetNamePrefix
)
    # makes a target for a VST3 plugin named <targetName> with the VST3
    # wrapper classes combined with the static library for given
    # effect named <pluginName>; <sourceFileList> tells the list of
    # sources needed, <includeDirectoryList> the list of additional
    # include directories and <libraryList> the list of statically
    # linked libraries; <formatDataList> gives VST category, the VST
    # number of MIDI inputs and output for the plugin;
    # <supportToolsTargetNamePrefix> gives the target name prefix for
    # the support tools

    GLOBP_FMT_XXX__makePluginTarget(
        ${targetName} ${pluginName} "VST3"
        "${sourceFileList}"
        "${additionalIncludeDirectoryList}"
        "${libraryList}"
        "${formatDataList}"
        ${supportToolsTargetNamePrefix}
    )
ENDFUNCTION(GLOBP_FMT_VST3__makePluginTarget)

#--------------------

FUNCTION(GLOBP_FMT_VST3__makeSupportToolsTarget
         targetName
         supportToolsDirectory
         juceDirectory
         commonLibraryTargetName)
    # makes the supports tools target named <targetName> for VST3
    # using SDK classes from the JUCE modules directory within
    # <juceDirectory> and with the source code in
    # <supportToolsDirectory>; the <commonLibraryTargetName> is used
    # for linking

    SET(vst3SDKDirectory ${juceModulesDirectory})
    CMAKE_PATH(APPEND vst3SDKDirectory
               "juce_audio_processors_headless/format_types/VST3_SDK")
    SET(vst3SDKSourceDirectory
        ${vst3SDKDirectory}/public.sdk/source)

    IF(WINDOWS)
        SET(moduleSourceFile "module_win32.cpp")
    ELSEIF(MACOS)
        SET(moduleSourceFile "module_mac.mm")
    ELSEIF(LINUX)
        SET(moduleSourceFile "module_linux.cpp")
    ENDIF()

    SET(sourceFileList
        ${vst3SDKDirectory}/pluginterfaces/base/coreiids.cpp
        ${vst3SDKSourceDirectory}/common/commonstringconvert.cpp
        ${vst3SDKSourceDirectory}/vst/hosting/${moduleSourceFile}
        ${vst3SDKSourceDirectory}/vst/hosting/module.cpp
        ${vst3SDKSourceDirectory}/vst/utility/stringconvert.cpp
        ${vst3SDKSourceDirectory}/vst/moduleinfo/moduleinfocreator.cpp
        ${supportToolsDirectory}/vst3_moduleinfotool.cpp)            

    SET(includeDirectoryList
        ${vst3SDKDirectory}
        ${vst3SDKSourceDirectory}/vst/moduleinfo)

    ADD_EXECUTABLE(${targetName} EXCLUDE_FROM_ALL
                   ${sourceFileList})
    TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC
                               ${includeDirectoryList})
    TARGET_LINK_LIBRARIES(${targetName} ${commonLibraryTargetName})

    # revert to C++17 because VST3-SDK cannot handle C++2X
    SET_PROPERTY(TARGET ${targetName} PROPERTY CXX_STANDARD 17)

    IF(MACOS)
        # enable reference counting in ObjC
        TARGET_COMPILE_OPTIONS(${targetName} PUBLIC -fobjc-arc)
        GLOBP__addMacOSFrameworks(${targetName})
    ENDIF()
ENDFUNCTION(GLOBP_FMT_VST3__makeSupportToolsTarget)

#--------------------

FUNCTION(GLOBP_FMT_VST3__postprocessInstalledPlugin
         bundleDirectory helperTarget)
    # adds moduleinfo.json to bundle in <bundleDirectory> referencing
    # support tool built as <helperTarget>
    
    SET(helperCommand "$<TARGET_FILE:${helperTarget}>")
    SET(message "Generating Module Info: ${bundleDirectory}")
    SET(command "${helperCommand} ${bundleDirectory}")
    UTIL_Install_executeCommandWithMessage(${command} "${message}")
ENDFUNCTION(GLOBP_FMT_VST3__postprocessInstalledPlugin)

# #########################
# ### PRIVATE FUNCTIONS ###
# #########################

#=========
#= BUILD =
#=========

FUNCTION(GLOBP__addMacOSFrameworks targetName)
    # add Apple frameworks to library list of <targetName>

    FOREACH(frameworkName ${GLOBP__macOSFrameworkNameList})
      TARGET_LINK_LIBRARIES(${targetName}
                            "-framework ${frameworkName}")
    ENDFOREACH(frameworkName)
ENDFUNCTION(GLOBP__addMacOSFrameworks)

#--------------------

MACRO(GLOBP__setFormatFlagVariables pluginFormat)
    # sets boolean flag variables <isAUFormat>, <isLV2Format> and
    # <isVST3Format> based on value of <pluginFormat>
    
    UTIL_Bool_setWhenStringEqual(isAUFormat  "${pluginFormat}" "AU")
    UTIL_Bool_setWhenStringEqual(isLV2Format "${pluginFormat}" "LV2")
    UTIL_Bool_setWhenStringEqual(isVST3Format "${pluginFormat}" "VST3")
ENDMACRO(GLOBP__setFormatFlagVariables)

# ##########################
# ### EXPORTED FUNCTIONS ###
# ##########################

#=========
#= BUILD =
#=========

MACRO(GLOBP_appendJuceIncludeDirectories
      resultListVariableName juceDirectory)
    # appends list of JUCE include directories rooted at
    # <juceModulesDirectory> to list variable named
    # <resultListVariableName>

    CMAKE_PATH(SET juceModulesDirectory NORMALIZE
               ${juceDirectory}/modules)

    SET(audioProcessorsSubdirectory juce_audio_processors_headless)
    SET(juceAudioPluginClientDirectory
        ${juceModulesDirectory}/juce_audio_plugin_client)
    SET(juceFormatTypesDirectory
        ${juceModulesDirectory}/${audioProcessorsSubdirectory}/format_types)
    SET(lv2JuceFormatTypesDirectory
        ${juceFormatTypesDirectory}/LV2_SDK)
    SET(vst3JuceFormatTypesDirectory
        ${juceFormatTypesDirectory}/VST3_SDK)

    LIST(APPEND ${resultListVariableName}
         ${juceModulesDirectory}
         ${juceAudioPluginClientDirectory}/AU
         ${juceAudioPluginClientDirectory}/LV2
         ${lv2JuceFormatTypesDirectory}
         ${lv2JuceFormatTypesDirectory}/lv2
         ${lv2JuceFormatTypesDirectory}/serd
         ${lv2JuceFormatTypesDirectory}/sord
         ${lv2JuceFormatTypesDirectory}/sord/src
         ${lv2JuceFormatTypesDirectory}/sratom
         ${lv2JuceFormatTypesDirectory}/lilv
         ${lv2JuceFormatTypesDirectory}/lilv/src
         ${vst3JuceFormatTypesDirectory}
    )
ENDMACRO(GLOBP_appendJuceIncludeDirectories)

#--------------------

MACRO(GLOBP_collectPluginFormatData
      pluginName longPluginName
      auMainType auMainTypeCode auSubType
      lv2RelativeUri lv2PluginClass
      vst3IsMidiProcessor vst3Category)
    # fills plugin format specific data lists for AU, LV2 and VST3

    #--- AU ---
    SET(formatDataList_AU
        ${pluginName} ${longPluginName}
        ${auMainType} ${auMainTypeCode} ${auSubType})

    #--- LV2 ---
    SET(lv2URI
        "${GLOBP_juceLV2UriPrefix}${lv2RelativeUri}/${pluginName}.lv2")
    SET(formatDataList_LV2 "${lv2URI}" "${lv2PluginClass}")

    #--- VST3 ---
    UTIL_String_setConditionally(vst3NumMidiInputs  vst3IsMidiProcessor 16 0)
    UTIL_String_setConditionally(vst3NumMidiOutputs vst3IsMidiProcessor 16 0)
    SET(formatDataList_VST3
        ${vst3Category} ${vst3NumMidiInputs} ${vst3NumMidiOutputs})
ENDMACRO(GLOBP_collectPluginFormatData)

#--------------------

FUNCTION(GLOBP_makeTarget_juceFramework
         jucePrefix)
    # makes a JUCE static library target named <JuceFramework> with
    # classes from the JUCE modules directory

    # --- the file name list of facade files for JUCE; those files ---
    # --- reference real implementations in JUCE; note that on     ---
    # --- Apple platforms the Objective-C++ (.mm) files are used   ---
    # --- instead of the standard C++ (.cpp) files                 ---
    SET(srcJuceFacadeFileList )

    SET(juceLibraryNameStemList
        audio_basics audio_devices audio_formats audio_processors
        audio_processors_headless audio_utils core data_structures
        events graphics gui_basics gui_basics_2 gui_basics_3
        gui_basics_4 gui_basics_5 gui_extra
    )

    UTIL_List_appendOtherTransformed(srcJuceFacadeFileList
                                     juceLibraryNameStemList
                                     "${jucePrefix}_"
                                     ".${GLOBP_juceFileExtension}")

    IF(JUCE_VERSION GREATER_EQUAL 9)
        SET(juceLibraryNameStemList
            core_zlib graphics_libjpg_1 graphics_libjpg_2
            graphics_libjpg_3 graphics_libpng graphics_libwebp_dec
            graphics_libwebp_dsp_dec_avx2 graphics_libwebp_dsp_dec
            graphics_libwebp_dsp_dec_sse41
            graphics_libwebp_dsp_enc_avx2 graphics_libwebp_dsp_enc
            graphics_libwebp_dsp_enc_sse41 graphics_libwebp_enc
            graphics_libwebp_sharpyuv graphics_libwebp_utils
            graphics_lunasvg
        )

        UTIL_List_appendOtherTransformed(srcJuceFacadeFileList
                                         juceLibraryNameStemList
                                         "${jucePrefix}_"
                                         ".c")
    ENDIF()

    IF(JUCE_VERSION GREATER_EQUAL 8)
        LIST(APPEND srcJuceFacadeFileList
             ${jucePrefix}_core_compilationtime.cpp
             ${jucePrefix}_graphics_harfbuzz.cpp
             ${jucePrefix}_graphics_sheenbidi.c)
    ENDIF()

    IF(MACOS)
        SET(juceAusdkLibraryNameStemList
            base buffer bufferallocator componentbase effectbase
            inputelement midibase midieffectbase musicdevicebase
            outputelement plugindispatch scopeelement
        )

        UTIL_List_appendOtherTransformed(srcJuceFacadeFileList
                                         juceAusdkLibraryNameStemList
                                         "${jucePrefix}_audio_ausdk_"
                                         ".cpp")            
    ENDIF()

    SET(targetName JuceFramework)

    ADD_LIBRARY(${targetName} STATIC EXCLUDE_FROM_ALL
                ${srcJuceFacadeFileList})

    TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC
                               ${additionalIncludeDirectoryList})

    # do not check the JUCE library functions at all
    CMPCONF_addCompilerFlags(${targetName} FALSE)

    SET_TARGET_PROPERTIES(${targetName} PROPERTIES
                          POSITION_INDEPENDENT_CODE TRUE
                          INTERFACE_POSITION_INDEPENDENT_CODE TRUE)
ENDFUNCTION(GLOBP_makeTarget_juceFramework)

#--------------------

MACRO(GLOBP_makeTarget_plugin
      parentTargetList
      supportToolsTargetNamePrefix
      shortPluginName
      pluginName
      pluginFormatList
      additionalDefinitionList
      additionalIncludeDirectoryList
      additionalLibraryList
      formatDataVariablePrefix
)
    # makes effect targets for plugin with short name given by
    # <shortPluginName> for all plugin formats in <pluginFormatList>
    # using <pluginName> as the name of the resulting library;
    # <additionalDefinitionList> is a format independent list of
    # compiler definitions to add; <additionalIncludeDirectoryList>
    # gives the plugin specific include directories,
    # <additionalLibraryList> the libraries to include statically;
    # <formatDataVariablePrefix> tells the prefix of the variables
    # mapping the plugin format to format specific data; finally those
    # targets are linked as dependents to all targets in
    # <parentTargetList> and depend on support tools given by
    # <supportToolsTargetNamePrefix>

    FOREACH(pluginFormat ${pluginFormatList})
        GLOBP__setFormatFlagVariables(${pluginFormat})

        IF(isAUFormat AND NOT MACOS)
            CONTINUE()
        ENDIF()

        SET(targetName ${pluginName}_${pluginFormat})
        SET(sourceFileList ${src${shortPluginName}FileList_${pluginFormat}})
        SET(formatDataVariableName ${formatDataVariablePrefix}_${pluginFormat})
        SET(formatDataList ${${formatDataVariableName}})

        IF(isAUFormat)
            GLOBP_FMT_AU__makePluginTarget(
                ${targetName} ${pluginName}
                "${sourceFileList}"
                "${additionalIncludeDirectoryList}"
                "${libraryList}"
                "${formatDataList}"
            )
        ELSEIF(isLV2Format)
            GLOBP_FMT_LV2__makePluginTarget(
                ${targetName} ${pluginName}
                "${sourceFileList}"
                "${additionalIncludeDirectoryList}"
                "${libraryList}"
                "${formatDataList}"
                ${supportToolsTargetNamePrefix}
            )
        ELSEIF(isVST3Format)
            GLOBP_FMT_VST3__makePluginTarget(
                ${targetName} ${pluginName}
                "${sourceFileList}"
                "${additionalIncludeDirectoryList}"
                "${libraryList}"
                "${formatDataList}"
                ${supportToolsTargetNamePrefix}
            )
        ENDIF()

        TARGET_COMPILE_DEFINITIONS(${targetName} PUBLIC
                                   ${additionalDefinitionList})

        FOREACH(parentTarget ${parentTargetList})
            ADD_DEPENDENCIES(${parentTarget} ${targetName})
        ENDFOREACH(parentTarget)

        SET(supportToolsTargetName
            "${supportToolsTargetNamePrefix}_${pluginFormat}")
        ADD_DEPENDENCIES(${targetName} ${supportToolsTargetName})
        UTIL_Target_setFolder(${targetName} ${pluginName})
    ENDFOREACH(pluginFormat)
ENDMACRO(GLOBP_makeTarget_plugin)

#--------------------

FUNCTION(GLOBP_makeTarget_pluginStaticLib
         targetName pluginDirectory fileList)
    # makes a static library target named <targetName> with the engine
    # classes for given plugin in <pluginDirectory> consisting of
    # files in <fileList>

    ADD_LIBRARY(${targetName} STATIC ${fileList})
    CMPCONF_addCompilerFlags(${targetName} TRUE)
    TARGET_INCLUDE_DIRECTORIES(${targetName} PUBLIC ${pluginDirectory})

    SET_TARGET_PROPERTIES(${targetName} PROPERTIES
                          POSITION_INDEPENDENT_CODE TRUE
                          INTERFACE_POSITION_INDEPENDENT_CODE TRUE)
ENDFUNCTION(GLOBP_makeTarget_pluginStaticLib)

#--------------------

FUNCTION(GLOBP_makeTarget_pluginSupportTools
         targetNamePrefix
         pluginFormatList
         supportToolsDirectory
         juceDirectory
         commonLibraryTargetName)
    # makes the supports tools target for all formats in
    # <pluginFormatList> using SDK classes from the JUCE modules
    # directory within <juceDirectory> and with the source code in
    # <supportToolsDirectory>; the <commonLibraryTargetName> is used
    # for linking; the prefix of all those generated targets is
    # <targetNamePrefix>

    FOREACH(pluginFormat ${pluginFormatList})
        GLOBP__setFormatFlagVariables(${pluginFormat})

        CMAKE_PATH(SET juceModulesDirectory NORMALIZE
                   "${juceDirectory}/modules")
        SET(targetName "${targetNamePrefix}_${pluginFormat}")

        IF(isAUFormat)
            # add an empty target
            ADD_CUSTOM_TARGET(${targetName})
        ELSEIF(isLV2Format)
            GLOBP_FMT_LV2__makeSupportToolsTarget(${targetName}
                                                  ${supportToolsDirectory}
                                                  ${juceDirectory}
                                                  ${commonLibraryTargetName})
            TARGET_COMPILE_DEFINITIONS(${targetName} PUBLIC
                                       "LOGGING_IS_ACTIVE")
        ELSEIF(isVST3Format)
            GLOBP_FMT_VST3__makeSupportToolsTarget(${targetName}
                                                   ${supportToolsDirectory}
                                                   ${juceDirectory}
                                                   ${commonLibraryTargetName})
            TARGET_COMPILE_DEFINITIONS(${targetName} PUBLIC
                                       "LOGGING_IS_ACTIVE")
        ENDIF()

        UTIL_Target_setFolder(${targetName} ${targetNamePrefix})
    ENDFOREACH()    
ENDFUNCTION(GLOBP_makeTarget_pluginSupportTools)

#--------------------

MACRO(GLOBP_setupFileNameLists_plugin_ALL
      shortPluginName
      pluginFormatList
      formatIndependentFileList
      facadeFilePrefix)
    # sets up file lists for plugin with short name <shortPluginName>
    # and plugin format given by <pluginFormat> variables for the main
    # programs for all plugin formats given by in <pluginFormatList>;
    # adds the sources in <formatIndependentFileList> and collects
    # format specific files by using the <facadeFilePrefix>

    FOREACH(pluginFormat ${pluginFormatList})
        GLOBP__setFormatFlagVariables(${pluginFormat})
        
        IF(isAUFormat AND NOT MACOS)
            CONTINUE()
        ENDIF()

        SET(fileListName src${shortPluginName}FileList_${pluginFormat})
        SET(${fileListName} ${formatIndependentFileList})

        IF(isAUFormat)
            LIST(APPEND ${fileListName}
                 ${facadeFilePrefix}-util.cpp
                 ${facadeFilePrefix}-AU_1.mm
                 ${facadeFilePrefix}-AU_2.mm
                 ${facadeFilePrefix}-Standalone.cpp)
        ELSEIF(isLV2Format)
            LIST(APPEND ${fileListName}
                 ${facadeFilePrefix}-LV2.${GLOBP_juceFileExtension})
        ELSEIF(isVST3Format)
            LIST(APPEND ${fileListName}
                 ${facadeFilePrefix}-VST3.${GLOBP_juceFileExtension})
        ENDIF()
    
        IF(WINDOWS)
            LIST(APPEND ${fileListName}
                 ${effectDirectory}/resources.rc
            )
        ENDIF(WINDOWS)

        LIST(APPEND allSrcFileList ${${fileListName}})
    ENDFOREACH(pluginFormat)
ENDMACRO(GLOBP_setupFileNameLists_plugin_ALL)

#================
#= INSTALLATION =
#================

FUNCTION(GLOBP_install_plugin_ALL
         pluginName pluginFormatList dynamicLibraryList)
    # install plugins given by <pluginName> for all formats in
    # pluginFormatList together with dynamic libraries in
    # <dynamicLibraryList>

    FOREACH(pluginFormat ${pluginFormatList})
        GLOBP__setFormatFlagVariables(${pluginFormat})

        IF(isAUFormat AND NOT MACOS)
            CONTINUE()
        ENDIF()

        IF(isAUFormat)
            GLOBP_FMT_AU_installPlugin(${pluginName}
                                       "${dynamicLibraryList}")
        ELSEIF(isLV2Format)
            GLOBP_FMT_LV2_installPlugin(${pluginName}
                                        "${dynamicLibraryList}")
        ELSEIF(isVST3Format)
            GLOBP_FMT_VST3_installPlugin(${pluginName}
                                         "${dynamicLibraryList}")
        ENDIF()
    ENDFOREACH(pluginFormat)
ENDFUNCTION(GLOBP_install_plugin_ALL)    
