# LIBFFI_TAR := libffi-$(LIBFFI_VERSION).tar.gz
# LIBFFI_URL := https://github.com/libffi/libffi/releases/download/v$(LIBFFI_VERSION)/$(LIBFFI_TAR)

# LIBFFI_SRC := $(SRC)/libffi-$(LIBFFI_VERSION)
# LIBFFI_BUILD := $(BUILD)/libffi-$(LIBFFI_VERSION)
# LIBFFI_LOG := $(LOGS)/libffi-$(LIBFFI_VERSION).log

# .PHONY: libffi

# libffi: $(LIBFFI_BUILD)/.built

# fetch-libffi: $(SRC)/$(LIBFFI_TAR)

# $(SRC)/$(LIBFFI_TAR):
# 	@echo "Fetching libffi-$(LIBFFI_VERSION)..."
# 	$(Q)mkdir -p $(SRC)
# 	$(Q)wget -O $@ $(LIBFFI_URL)

# $(LIBFFI_SRC): $(SRC)/$(LIBFFI_TAR)
# 	@echo "Extracting libffi-$(LIBFFI_VERSION)..."
# 	$(Q)tar -xf $< -C $(SRC)

# $(LIBFFI_BUILD)/.built:
# 	@printf "[1/4] Building libffi-%s ... " "$(LIBFFI_VERSION)"
# 	$(Q)mkdir -p $(LIBFFI_BUILD)
# 	$(Q)cd $(LIBFFI_BUILD) && \
# 	$(LIBFFI_SRC)/configure \
# 		--prefix=$(PREFIX) \
# 		--enable-shared \
# 		--enable-static \
# 		> $(LIBFFI_LOG) 2>&1
# 	$(Q)$(MAKE) -C $(LIBFFI_BUILD) -j$(JOBS) >> $(LIBFFI_LOG) 2>&1
# 	$(Q)$(MAKE) -C $(LIBFFI_BUILD) install >> $(LIBFFI_LOG) 2>&1
# 	@printf "✔\n"
# 	$(Q)touch $@

LIBFFI_TAR := libffi-$(LIBFFI_VERSION).tar.gz
LIBFFI_URL := https://github.com/libffi/libffi/releases/download/v$(LIBFFI_VERSION)/$(LIBFFI_TAR)

LIBFFI_SRC   := $(SRC)/libffi-$(LIBFFI_VERSION)
LIBFFI_BUILD := $(BUILD)/libffi-$(LIBFFI_VERSION)
LIBFFI_LOG   := $(LOGS)/libffi-$(LIBFFI_VERSION).log

.PHONY: libffi fetch-libffi

libffi: $(LIBFFI_BUILD)/.built

fetch-libffi: $(SRC)/$(LIBFFI_TAR)

$(SRC)/$(LIBFFI_TAR):
	@printf "[fetch] libffi-%s ... " "$(LIBFFI_VERSION)"
	$(Q)mkdir -p $(SRC)
	$(Q)mkdir -p $(LIBFFI_BUILD)
	$(Q)wget -q --show-progress -O $@ $(LIBFFI_URL)
	@printf "✔\n"

$(LIBFFI_SRC): $(SRC)/$(LIBFFI_TAR)
	$(Q)tar -xf $< -C $(SRC)

$(LIBFFI_BUILD)/.built: $(LIBFFI_SRC)
	@printf "[2/5] Building libffi-%s ... " "$(LIBFFI_VERSION)"
	$(Q)mkdir -p $(LOGS)
	$(Q)mkdir -p $(LIBFFI_BUILD)
	@{ \
	cd $(LIBFFI_BUILD) && \
	$(LIBFFI_SRC)/configure \
		$(CONFIG_BUILD) \
		$(CONFIG_HOST) \
		--prefix=$(PREFIX) \
		--enable-shared \
		--enable-static \
		CC=$(CC) \
		CXX=$(CXX) \
		> $(LIBFFI_LOG) 2>&1 && \
	$(MAKE) -C $(LIBFFI_BUILD) -j$(JOBS) >> $(LIBFFI_LOG) 2>&1 && \
	$(MAKE) -C $(LIBFFI_BUILD) install >> $(LIBFFI_LOG) 2>&1 ; \
	} || { \
	printf "✖ FAILED\nSee %s\n" "$(LIBFFI_LOG)"; exit 1; }
	@printf "✔\n"
	$(Q)touch $@