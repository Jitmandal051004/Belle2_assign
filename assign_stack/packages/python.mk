PYTHON_TAR := Python-$(PYTHON_VERSION).tgz
PYTHON_URL := https://www.python.org/ftp/python/$(PYTHON_VERSION)/$(PYTHON_TAR)

PYTHON_SRC   := $(SRC)/Python-$(PYTHON_VERSION)
PYTHON_BUILD := $(BUILD)/python-$(PYTHON_VERSION)
PYTHON_LOG   := $(LOGS)/python-$(PYTHON_VERSION).log

.PHONY: python fetch-python

python: zlib libffi sqlite xz $(PYTHON_BUILD)/.built

fetch-python: $(SRC)/$(PYTHON_TAR)

$(SRC)/$(PYTHON_TAR):
	@printf "[fetch] Python-%s ... " "$(PYTHON_VERSION)"
	$(Q)mkdir -p $(SRC)
	$(Q)wget -q --show-progress -O $@ $(PYTHON_URL)
	@printf "✔\n"

$(PYTHON_SRC): $(SRC)/$(PYTHON_TAR)
	$(Q)tar -xf $< -C $(SRC)

$(PYTHON_BUILD)/.built: $(PYTHON_SRC)
	@printf "[5/5] Building Python-%s ... " "$(PYTHON_VERSION)"
	$(Q)mkdir -p $(LOGS)
	$(Q)mkdir -p $(PYTHON_BUILD)
	@{ \
	cd $(PYTHON_BUILD) && \
	env -i \
	PATH=/usr/bin:/bin \
	CONFIG_SITE=$(CURDIR)/config.site \
	CC=$(CC) \
	CXX=$(CXX) \
	$(if $(filter arm64,$(ARCH)),PKG_CONFIG=false,PKG_CONFIG_PATH=$(PREFIX)/lib/pkgconfig) \
	CPPFLAGS="-I$(PREFIX)/include" \
	LDFLAGS="-L$(PREFIX)/lib -Wl,-rpath,$(PREFIX)/lib" \
	$(PYTHON_SRC)/configure \
		$(CONFIG_BUILD) \
		$(CONFIG_HOST) \
		$(BUILD_PYTHON) \
		--prefix=$(PREFIX) \
		--without-ensurepip \
		--disable-ipv6 \
		> $(PYTHON_LOG) 2>&1 && \
	$(MAKE) -C $(PYTHON_BUILD) -j$(JOBS) >> $(PYTHON_LOG) 2>&1 && \
	$(MAKE) -C $(PYTHON_BUILD) install >> $(PYTHON_LOG) 2>&1 ; \
	} || { \
	printf "✖ FAILED\nSee %s\n" "$(PYTHON_LOG)"; exit 1; }
	@printf "✔\n"
	$(Q)touch $@