# -*- coding: utf-8 -*-
#
# utitilty functions in CMAKE for booleans, lists etc.

#################
### FUNCTIONS ###
#################

#--------------------
# Booleans
#--------------------

MACRO(UTIL_Bool_setToInverse
      resultVariableName value)
    # sets <resultVariableName> to boolean inverse of <value>

    IF(${value})
        SET(${resultVariableName} FALSE)
    ELSE()
        SET(${resultVariableName} TRUE)
    ENDIF()
ENDMACRO(UTIL_Bool_setToInverse)

#--------------------

MACRO(UTIL_Bool_setToZeroOrOne
      resultVariableName value)
    # sets variable named <resultVariableName> to 1 if <value> is true
    # else to 0

    IF(${value})
        SET(${resultVariableName} 1)
    ELSE()
        SET(${resultVariableName} 0)
    ENDIF()
ENDMACRO(UTIL_Bool_setToZeroOrOne)

#--------------------

MACRO(UTIL_Bool_setWhenStringEqual
      resultVariableName valueA valueB)
    # sets variable named <resultVariableName> to 1 if <valueA> is
    # equal to <valueB> as strings, else to 0

    IF("${valueA}" STREQUAL "${valueB}")
        SET(${resultVariableName} 1)
    ELSE()
        SET(${resultVariableName} 0)
    ENDIF()
ENDMACRO(UTIL_Bool_setWhenStringEqual)

#--------------------
# Debugging Support
#--------------------

MACRO(UTIL_Debug_appendRelevantVariableNames )
    # appends all variable names given as ARGV to
    # <relevantVariableNameList>

    LIST(APPEND relevantVariableNameList ${ARGV})
ENDMACRO(UTIL_Debug_appendRelevantVariableNames)

#--------------------
# Lists
#--------------------

MACRO(UTIL_List_appendConditionally
      resultVariableName conditionVariableName st)
    # appends string <st> to variable named <resultVariableName> when
    # variable named <conditionVariableName> is set

    IF(DEFINED ${conditionVariableName})
        IF(${${conditionVariableName}})
            LIST(APPEND ${resultVariableName} ${st})
        ENDIF()
    ENDIF()
ENDMACRO(UTIL_List_appendConditionally)

#--------------------

MACRO(UTIL_List_appendOtherTransformed
      resultVariableName listVariable prefix suffix)
    # sets variable named <resultVariableName> to list constructed by
    # iterating over <listVariable> adding <prefix> and <suffix> to
    # each entry

    FOREACH(element ${${listVariable}})
        LIST(APPEND ${resultVariableName} ${prefix}${element}${suffix})
    ENDFOREACH()         
ENDMACRO(UTIL_List_appendOtherTransformed)

#--------------------

MACRO(UTIL_List_constructFromOther
      resultVariableName listVariable prefix suffix)
    # sets variable named <resultVariableName> to list constructed by
    # iterating over <listVariable> adding <prefix> and <suffix> to
    # each entry

    SET(${resultVariableName})
    UTIL_List_appendOtherTransformed(${resultVariableName}
                                     ${listVariable}
                                     "${prefix}" "${suffix}")
ENDMACRO(UTIL_List_constructFromOther)

#--------------------

MACRO(UTIL_List_contains
      listVariableName value resultVariableName)
    # tells whether <value> occurs in list named <listVariableName>
    # and returns result in <resultVariableName>

    LIST(FIND ${listVariableName} ${value} position)

    IF(${position} LESS 0})
        SET(${resultVariableName} 0)
    ELSE()
        SET(${resultVariableName} 1)
    ENDIF()
ENDMACRO(UTIL_List_contains)

#--------------------

FUNCTION(UTIL_List_showContents
         variableNameList)
    # shows contents of variables with names in <variableNameList>

    SET(CMAKE_MESSAGE_INDENT "[variables] ")

    FOREACH(variableName ${variableNameList})
        IF(NOT DEFINED ${variableName})
            SET(value "---")
        ELSE()
            SET(value ${${variableName}})
        ENDIF()

        MESSAGE(STATUS "${variableName}: ${value}")
    ENDFOREACH()
ENDFUNCTION(UTIL_List_showContents)

#--------------------
# Strings
#--------------------

MACRO(UTIL_String_setConditionally
      resultVariableName conditionVariable trueValue falseValue)
    # sets variable named <resultVariableName> to either <trueValue>
    # or <falseValue> depending on <conditionVariable>

    IF(${conditionVariable})
        SET(${resultVariableName} ${trueValue})
    ELSE()
        SET(${resultVariableName} ${falseValue})
    ENDIF()
ENDMACRO(UTIL_String_setConditionally)

##############################
### PHASE RELATED SERVICES ###
##############################

#--------------------
# Installation
#--------------------

MACRO(UTIL_Install_copyFile
      sourceFile destinationFile)
    # copies <sourceFile> to <destinationFile> in install phase

    SET(message "-- copy '${sourceFile}' to '${destinationFile}'")
    SET(copyCommand "CMAKE -E copy \"${sourceFile}\" \"${destinationFile}\"")
    UTIL_Install_executeCommandWithMessage("${copyCommand}" "${message}")
ENDMACRO(UTIL_Install_copyFile)

#--------------------

MACRO(UTIL_Install_executeCommand
      command)
    # executes <command> in install phase

    INSTALL(CODE "EXECUTE_PROCESS(COMMAND ${command})")
ENDMACRO(UTIL_Install_executeCommand)

#--------------------

MACRO(UTIL_Install_executeCommandWithMessage
      command message)
    # executes <command> in install phase showing <message>

    SET(messageCommand "CMAKE -E echo \"${message}\"")
    INSTALL(CODE
            "EXECUTE_PROCESS(COMMAND ${command} COMMAND ${messageCommand})")
ENDMACRO(UTIL_Install_executeCommand)

#--------------------

MACRO(UTIL_Install_makeDirectory
      directory)
    # makes <directory> in install phase including intermediate
    # directories

    SET(message "-- make '${directory}'")
    SET(makeDirectoryCommand "CMAKE -E make_directory \"${directory}\"")
    UTIL_Install_executeCommand("${makeDirectoryCommand}" "${message}")
ENDMACRO(UTIL_Install_makeDirectory)

#--------------------

MACRO(UTIL_Install_removeDirectory
      directory)
    # removes <directory> recursively in install phase

    SET(message "-- remove '${directory}'")
    SET(removalCommand "CMAKE -E rm -r \"${directory}\"")
    UTIL_Install_executeCommand("${removalCommand}" "${message}")
ENDMACRO(UTIL_Install_removeDirectory)

#--------------------

MACRO(UTIL_Install_showMessage
      message)
    # shows <message> in install phase

    INSTALL(CODE "MESSAGE(\"${message}\")")
ENDMACRO(UTIL_Install_showMessage)

#--------------------
# Targets
#--------------------

MACRO(UTIL_Target_setFolder
      targetName folderName)
    # sets folder of <targetName> to <folderName>

    SET_TARGET_PROPERTIES(${targetName} PROPERTIES FOLDER "${folderName}")
ENDMACRO(UTIL_Target_setFolder)
