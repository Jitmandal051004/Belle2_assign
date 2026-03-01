#Architecture selected for the toolchain
ARCH ?= native

ifeq ($(ARCH),arm64)
    HOST_TRIPLET := aarch64-linux-gnu
    BUILD_TRIPLET := $(shell gcc -dumpmachine)

    CONFIG_HOST  := --host=$(HOST_TRIPLET)
    CONFIG_BUILD := --build=$(BUILD_TRIPLET)

    CC  := aarch64-linux-gnu-gcc
    CXX := aarch64-linux-gnu-g++

	BUILD_PYTHON := --with-build-python=$(CURDIR)/prefix/native/bin/python3
else
    CONFIG_HOST  :=
    CONFIG_BUILD :=
	BUILD_PYTHON :=
    CC  := gcc
    CXX := g++
endif

export CC
export CXX
export HOST
export BUILD_PYTHON