ZLIB_TAR := zlib-$(ZLIB_VERSION).tar.gz
ZLIB_URL := https://zlib.net/$(ZLIB_TAR)

ZLIB_SRC   := $(SRC)/zlib-$(ZLIB_VERSION)
ZLIB_BUILD := $(BUILD)/zlib-$(ZLIB_VERSION)
ZLIB_LOG   := $(LOGS)/zlib-$(ZLIB_VERSION).log

.PHONY: zlib

zlib: $(ZLIB_BUILD)/.built

$(SRC)/$(ZLIB_TAR):
	@printf "[fetch] zlib-%s ... " "$(ZLIB_VERSION)"
	$(Q)mkdir -p $(SRC)
	$(Q)wget -q --show-progress -O $@ $(ZLIB_URL)
	@printf "✔\n"

$(ZLIB_SRC): $(SRC)/$(ZLIB_TAR)
	$(Q)tar -xf $< -C $(SRC)

$(ZLIB_BUILD)/.built: $(ZLIB_SRC)
	@printf "[1/5] Building zlib-%s ... " "$(ZLIB_VERSION)"
	$(Q)mkdir -p $(LOGS)
	$(Q)mkdir -p $(ZLIB_BUILD)
	@{ \
	cd $(ZLIB_SRC) && \
	CHOST=$(HOST_TRIPLET) \
	CC=$(CC) \
	./configure \
		--prefix=$(PREFIX) \
		> $(ZLIB_LOG) 2>&1 && \
	$(MAKE) -C $(ZLIB_SRC) -j$(JOBS) >> $(ZLIB_LOG) 2>&1 && \
	$(MAKE) -C $(ZLIB_SRC) install >> $(ZLIB_LOG) 2>&1 ; \
	} || { \
	printf "✖ FAILED\nSee %s\n" "$(ZLIB_LOG)"; exit 1; }
	@printf "✔\n"
	$(Q)touch $@