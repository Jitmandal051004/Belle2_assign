# SQLITE_TAR := sqlite-autoconf-$(SQLITE_VERSION).tar.gz
# SQLITE_URL := https://sqlite.org/2026/$(SQLITE_TAR)

# SQLITE_SRC   := $(SRC)/sqlite-autoconf-$(SQLITE_VERSION)
# SQLITE_BUILD := $(BUILD)/sqlite-$(SQLITE_VERSION)
# SQLITE_LOG   := $(LOGS)/sqlite-$(SQLITE_VERSION).log

# .PHONY: sqlite fetch-sqlite

# sqlite: $(SQLITE_BUILD)/.built

# fetch-sqlite: $(SRC)/$(SQLITE_TAR)

# $(SRC)/$(SQLITE_TAR):
# 	@echo "Fetching sqlite-$(SQLITE_VERSION)..."
# 	mkdir -p $(SRC)
# 	wget -O $@ $(SQLITE_URL)

# $(SQLITE_SRC): $(SRC)/$(SQLITE_TAR)
# 	@echo "Extracting sqlite-$(SQLITE_VERSION)..."
# 	tar -xf $< -C $(SRC)

# $(SQLITE_BUILD)/.built: $(SQLITE_SRC)
# 	@echo "Building sqlite-$(SQLITE_VERSION)..."
# 	mkdir -p $(SQLITE_BUILD)
# 	cd $(SQLITE_BUILD) && \
# 	$(SQLITE_SRC)/configure \
# 		--prefix=$(PREFIX) \
# 		--enable-shared \
# 		--enable-static \
# 		$(HOST) \
# 		> $(SQLITE_LOG) 2>&1
# 	$(MAKE) -C $(SQLITE_BUILD) -j$(JOBS) >> $(SQLITE_LOG) 2>&1
# 	$(MAKE) -C $(SQLITE_BUILD) install >> $(SQLITE_LOG) 2>&1
# 	touch $@

SQLITE_TAR := sqlite-autoconf-$(SQLITE_VERSION).tar.gz
SQLITE_URL := https://sqlite.org/2026/$(SQLITE_TAR)

SQLITE_SRC   := $(SRC)/sqlite-autoconf-$(SQLITE_VERSION)
SQLITE_BUILD := $(BUILD)/sqlite-$(SQLITE_VERSION)
SQLITE_LOG   := $(LOGS)/sqlite-$(SQLITE_VERSION).log

.PHONY: sqlite fetch-sqlite

sqlite: $(SQLITE_BUILD)/.built

fetch-sqlite: $(SRC)/$(SQLITE_TAR)

$(SRC)/$(SQLITE_TAR):
	@printf "[fetch] sqlite-%s ... " "$(SQLITE_VERSION)"
	$(Q)mkdir -p $(SRC)
	$(Q)wget -q --show-progress -O $@ $(SQLITE_URL)
	@printf "✔\n"

$(SQLITE_SRC): $(SRC)/$(SQLITE_TAR)
	$(Q)tar -xf $< -C $(SRC)

$(SQLITE_BUILD)/.built: $(SQLITE_SRC)
	@printf "[3/5] Building sqlite-%s ... " "$(SQLITE_VERSION)"
	$(Q)mkdir -p $(LOGS)
	$(Q)mkdir -p $(SQLITE_BUILD)
	@{ \
	cd $(SQLITE_BUILD) && \
	CC=$(CC) \
	CXX=$(CXX) \
	$(SQLITE_SRC)/configure \
		--prefix=$(PREFIX) \
		$(CONFIG_HOST) \
		$(CONFIG_BUILD) \
		--enable-shared \
		--enable-static \
		> $(SQLITE_LOG) 2>&1 && \
	$(MAKE) -C $(SQLITE_BUILD) -j$(JOBS) >> $(SQLITE_LOG) 2>&1 && \
	$(MAKE) -C $(SQLITE_BUILD) install >> $(SQLITE_LOG) 2>&1 ; \
	} || { \
	printf "✖ FAILED\nSee %s\n" "$(SQLITE_LOG)"; exit 1; }
	@printf "✔\n"
	$(Q)touch $@