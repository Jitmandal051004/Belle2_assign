# Root directories
ARCH ?= native
PREFIX := $(CURDIR)/prefix/$(ARCH)
BUILD  := $(CURDIR)/build/$(ARCH)
LOGS   := $(CURDIR)/logs/$(ARCH)
SRC    := $(CURDIR)/sources

# Parallel build jobs
JOBS ?= $(shell nproc)

# Default pkg-config path for native builds.
# Note: python.mk overrides this with PKG_CONFIG=false during cross builds
# to prevent pkg-config from re-enabling system libraries (e.g. libnsl).
export PREFIX
export PKG_CONFIG_PATH := $(PREFIX)/lib/pkgconfig

