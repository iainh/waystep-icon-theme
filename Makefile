# Builds the WayStep icon theme.
#
#   make            build the theme into build/WayStep
#   make install    copy it to ~/.icons/WayStep
#                   (or $(DESTDIR)$(PREFIX)/share/icons/WayStep with PREFIX set)
#   make preview    draw preview.png of its folder and file icons

BUILD := build
THEME := $(BUILD)/WayStep
PYTHON ?= python3

PREFIX ?=
ifeq ($(PREFIX),)
INSTALL_DIR := $(HOME)/.icons/WayStep
else
INSTALL_DIR := $(DESTDIR)$(PREFIX)/share/icons/WayStep
endif

.PHONY: all install uninstall preview clean

all: $(THEME)/index.theme

$(THEME)/index.theme: scripts/build.sh $(shell find vendor emblems extras -type f)
	FOLDER_COLOURS="$(FOLDER_COLOURS)" sh scripts/build.sh $(THEME)

install: all
	rm -rf $(INSTALL_DIR)
	mkdir -p $(dir $(INSTALL_DIR))
	cp -a $(THEME) $(INSTALL_DIR)

uninstall:
	rm -rf $(INSTALL_DIR)

preview: all
	$(PYTHON) scripts/preview.py $(THEME) preview.png

clean:
	rm -rf $(BUILD)
