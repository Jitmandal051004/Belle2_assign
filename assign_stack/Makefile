.DEFAULT_GOAL := all

.PHONY: all help clean distclean
Q := @

include config.mk
include versions.mk
include toolchain.mk

include packages/libffi.mk
include packages/xz.mk
include packages/sqlite.mk
include packages/zlib.mk
include packages/python.mk

# Dependency graph
python: zlib libffi sqlite xz $(PYTHON_BUILD)/.built

all: python test

help:
	@echo "Targets:"
	@echo "  make all        - Build full stack"
	@echo "  make clean      - Remove build directory"
	@echo "  make distclean  - Remove build + prefix"

clean:
	rm -rf $(BUILD)

distclean:
	rm -rf $(BUILD) $(PREFIX) $(LOGS) $(SRC)

.PHONY: test-native test-arm

test-native:
	$(MAKE) ARCH=native test

test-arm:
	$(MAKE) ARCH=arm64 test

test:
ifeq ($(ARCH),native)
	@printf "Running post-build verification...\n"
	@$(PREFIX)/bin/python3 -c "import sqlite3; print(sqlite3.sqlite_version)" \
		|| { echo "sqlite3 test failed"; exit 1; }
	@$(PREFIX)/bin/python3 -c "import ctypes; print('ctypes OK')" \
		|| { echo "ctypes test failed"; exit 1; }
	@$(PREFIX)/bin/python3 -c "import lzma; print('lzma OK')" \
		|| { echo "lzma test failed"; exit 1; }

	@printf "Checking dynamic linking isolation...\n"
	@ldd $(PREFIX)/lib/python3.12/lib-dynload/_sqlite3*.so | grep $(PREFIX) > /dev/null \
		|| { echo "sqlite not linked to prefix"; exit 1; }
	@ldd $(PREFIX)/lib/python3.12/lib-dynload/_ctypes*.so | grep $(PREFIX) > /dev/null \
		|| { echo "libffi not linked to prefix"; exit 1; }
	@ldd $(PREFIX)/lib/python3.12/lib-dynload/_lzma*.so | grep $(PREFIX) > /dev/null \
		|| { echo "lzma not linked to prefix"; exit 1; }

	@printf "Native build ✔\n"

else
	@printf "Cross build detected (ARCH=$(ARCH))\n"

	@file -L $(PREFIX)/bin/python3 | grep -q "ARM aarch64" \
		|| { echo "ARM binary invalid"; exit 1; }

	@aarch64-linux-gnu-readelf -d $(PREFIX)/bin/python3 | grep -q "$(PREFIX)" \
		|| { echo "RPATH missing prefix"; exit 1; }

	@printf "ARM binary verified ✔\n"
endif

	@printf "All tests passed ✔\n"