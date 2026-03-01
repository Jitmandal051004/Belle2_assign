# Root directories
ARCH ?= native
PREFIX := $(CURDIR)/prefix/$(ARCH)
BUILD  := $(CURDIR)/build/$(ARCH)
LOGS   := $(CURDIR)/logs/$(ARCH)
SRC    := $(CURDIR)/sources

# Parallel build jobs
JOBS ?= $(shell nproc)

# Export - Child configure scripts
export PREFIX
export PKG_CONFIG_PATH := $(PREFIX)/lib/pkgconfig

