# PYTHON_TAR := Python-$(PYTHON_VERSION).tgz
# PYTHON_URL := https://www.python.org/ftp/python/$(PYTHON_VERSION)/$(PYTHON_TAR)

# PYTHON_SRC   := $(SRC)/Python-$(PYTHON_VERSION)
# PYTHON_BUILD := $(BUILD)/python-$(PYTHON_VERSION)
# PYTHON_LOG   := $(LOGS)/python-$(PYTHON_VERSION).log

# .PHONY: python fetch-python

# python: libffi sqlite xz $(PYTHON_BUILD)/.built

# fetch-python: $(SRC)/$(PYTHON_TAR)

# $(SRC)/$(PYTHON_TAR):
# 	@echo "Fetching Python $(PYTHON_VERSION)..."
# 	mkdir -p $(SRC)
# 	wget -O $@ $(PYTHON_URL)

# $(PYTHON_SRC): $(SRC)/$(PYTHON_TAR)
# 	@echo "Extracting Python..."
# 	tar -xf $< -C $(SRC)

# $(PYTHON_BUILD)/.built: $(PYTHON_SRC)
# 	@echo "Building Python in clean environment..."
# 	mkdir -p $(PYTHON_BUILD)
# 	cd $(PYTHON_BUILD) && \
# 	env -i \
# 	PATH=/usr/bin:/bin \
# 	CC=$(CC) \
# 	CXX=$(CXX) \
# 	PKG_CONFIG_PATH=$(PREFIX)/lib/pkgconfig \
# 	CPPFLAGS="-I$(PREFIX)/include" \
# 	LDFLAGS="-L$(PREFIX)/lib -Wl,-rpath,$(PREFIX)/lib" \
# 	$(PYTHON_SRC)/configure \
# 		--prefix=$(PREFIX) \
# 		$(HOST) \
# 		> $(PYTHON_LOG) 2>&1
# 	$(MAKE) -C $(PYTHON_BUILD) -j$(JOBS) >> $(PYTHON_LOG) 2>&1
# 	$(MAKE) -C $(PYTHON_BUILD) install >> $(PYTHON_LOG) 2>&1
# 	touch $@

PYTHON_TAR := Python-$(PYTHON_VERSION).tgz
PYTHON_URL := https://www.python.org/ftp/python/$(PYTHON_VERSION)/$(PYTHON_TAR)

PYTHON_SRC   := $(SRC)/Python-$(PYTHON_VERSION)
PYTHON_BUILD := $(BUILD)/python-$(PYTHON_VERSION)
PYTHON_LOG   := $(LOGS)/python-$(PYTHON_VERSION).log

.PHONY: python fetch-python

python: zlib libffi sqlite xz $(PYTHON_BUILD)/.built

fetch-python: $(SRC)/$(PYTHON_TAR)

# ifeq ($(ARCH),arm64)
# 	PRE_CONFIG_HOOK = \
# 		echo "*disabled*" > $(PYTHON_SRC)/Modules/Setup.local && \
# 		echo "nis" >> $(PYTHON_SRC)/Modules/Setup.local &&
# else
# 	PRE_CONFIG_HOOK =
# endif

# ifeq ($(ARCH),arm64)
# 	ARM_CACHE_VARS = \
# 	ac_cv_lib_nsl_yp_get_default_domain=no \
# 	ac_cv_lib_tirpc_clnt_create=no
# else
# 	ARM_CACHE_VARS =
# endif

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
	PKG_CONFIG=false \
	CPPFLAGS="-I$(PREFIX)/include" \
	LDFLAGS="-L$(PREFIX)/lib -Wl,-rpath,$(PREFIX)/lib" \
	$(PYTHON_SRC)/configure \
		ac_cv_lib_nsl_yp_get_default_domain=no \
		ac_cv_lib_tirpc_clnt_create=no \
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