# ÜBERSAW — JP-8000 Supersaw for Daisy Patch Init
# ================================================

# Project Name
TARGET = uebersaw

# Sources
CPP_SOURCES = \
	src/main.cpp \
	src/supersaw.cpp

# Library Locations
LIBDAISY_DIR = libDaisy
DAISYSP_DIR = DaisySP

# Additional include paths for our own headers
C_INCLUDES += -Isrc

# Optimize for performance (important for 7-oscillator DSP at 96kHz)
OPT = -O2

# Core location, and generic Makefile
# This pulls in the entire Daisy build system: compiler flags, linker scripts,
# flash targets, include paths for libDaisy, DaisySP, STM32 HAL, and CMSIS.
SYSTEM_FILES_DIR = $(LIBDAISY_DIR)/core
include $(SYSTEM_FILES_DIR)/Makefile

# Scope debug build: adds -DSCOPE_DEBUG for CPU profiling + test signals
.PHONY: scope-debug
scope-debug: C_DEFS += -DSCOPE_DEBUG
scope-debug: all

# Our own control board: adds -DUBERSAW_BOARD (pin mapping, FINE, WIDTH, stereo)
.PHONY: ubersaw-board
ubersaw-board: C_DEFS += -DUBERSAW_BOARD
ubersaw-board: all

# CPU load of the control board firmware, measured on a patch.Init()
.PHONY: scope-board
scope-board: C_DEFS += -DSCOPE_DEBUG -DUBERSAW_BOARD
scope-board: all
