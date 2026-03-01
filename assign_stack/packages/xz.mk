# XZ_TAR := xz-$(XZ_VERSION).tar.gz
# XZ_URL := https://github.com/tukaani-project/xz/releases/download/v$(XZ_VERSION)/xz-$(XZ_VERSION).tar.gz

# XZ_SRC   := $(SRC)/xz-$(XZ_VERSION)
# XZ_BUILD := $(BUILD)/xz-$(XZ_VERSION)
# XZ_LOG   := $(LOGS)/xz-$(XZ_VERSION).log

# .PHONY: xz fetch-xz

# xz: $(XZ_BUILD)/.built

# fetch-xz: $(SRC)/$(XZ_TAR)

# $(SRC)/$(XZ_TAR):
# 	@echo "Fetching xz-$(XZ_VERSION)..."
# 	mkdir -p $(SRC)
# 	wget -O $@ $(XZ_URL)

# $(XZ_SRC): $(SRC)/$(XZ_TAR)
# 	@echo "Extracting xz-$(XZ_VERSION)..."
# 	tar -xf $< -C $(SRC)

# $(XZ_BUILD)/.built: $(XZ_SRC)
# 	@echo "Building xz-$(XZ_VERSION)..."
# 	mkdir -p $(XZ_BUILD)
# 	cd $(XZ_BUILD) && \
# 	$(XZ_SRC)/configure \
# 		--prefix=$(PREFIX) \
# 		--enable-shared \
# 		--enable-static \
# 		$(HOST) \
# 		> $(XZ_LOG) 2>&1
# 	$(MAKE) -C $(XZ_BUILD) -j$(JOBS) >> $(XZ_LOG) 2>&1
# 	$(MAKE) -C $(XZ_BUILD) install >> $(XZ_LOG) 2>&1
# 	touch $@

XZ_TAR := xz-$(XZ_VERSION).tar.gz
XZ_URL := https://github.com/tukaani-project/xz/releases/download/v$(XZ_VERSION)/$(XZ_TAR)

XZ_SRC   := $(SRC)/xz-$(XZ_VERSION)
XZ_BUILD := $(BUILD)/xz-$(XZ_VERSION)
XZ_LOG   := $(LOGS)/xz-$(XZ_VERSION).log

.PHONY: xz fetch-xz

xz: $(XZ_BUILD)/.built

fetch-xz: $(SRC)/$(XZ_TAR)

$(SRC)/$(XZ_TAR):
	@printf "[fetch] xz-%s ... " "$(XZ_VERSION)"
	$(Q)mkdir -p $(SRC)
	$(Q)wget -q --show-progress -O $@ $(XZ_URL)
	@printf "✔\n"

$(XZ_SRC): $(SRC)/$(XZ_TAR)
	$(Q)tar -xf $< -C $(SRC)

$(XZ_BUILD)/.built: $(XZ_SRC)
	@printf "[4/5] Building xz-%s ... " "$(XZ_VERSION)"
	$(Q)mkdir -p $(LOGS)
	$(Q)mkdir -p $(XZ_BUILD)
	@{ \
	cd $(XZ_BUILD) && \
	CC=$(CC) \
	CXX=$(CXX) \
	$(XZ_SRC)/configure \
		--prefix=$(PREFIX) \
		$(CONFIG_HOST) \
		$(CONFIG_BUILD) \
		--enable-shared \
		--enable-static \
		> $(XZ_LOG) 2>&1 && \
	$(MAKE) -C $(XZ_BUILD) -j$(JOBS) >> $(XZ_LOG) 2>&1 && \
	$(MAKE) -C $(XZ_BUILD) install >> $(XZ_LOG) 2>&1 ; \
	} || { \
	printf "✖ FAILED\nSee %s\n" "$(XZ_LOG)"; exit 1; }
	@printf "✔\n"
	$(Q)touch $@