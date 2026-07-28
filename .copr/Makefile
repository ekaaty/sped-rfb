# @file Makefile
# @brief COPR integration Makefile for SPED projects.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

.PHONY: srpm clean clean-all

outdir ?= dist

RAW_PKG := $(or $(spec),$(name),$(pkg))

# Target clean-all works globally without requiring package name
ifneq ($(MAKECMDGOALS),clean-all)
ifndef RAW_PKG
$(error Package name not provided. COPR must pass 'spec', 'name', or 'pkg')
endif
endif

PRODUCT_DIR := $(patsubst sped-%,%,$(RAW_PKG))

srpm:
	@echo "Building SRPM for package '$(RAW_PKG)' using folder '$(PRODUCT_DIR)' into '$(outdir)'..."
	@mkdir -p $(outdir)
	@cd $(PRODUCT_DIR) && cmake --workflow --preset copr --fresh
	@cp $(PRODUCT_DIR)/build/*.src.rpm $(outdir)/
	@$(MAKE) -f $(firstword $(MAKEFILE_LIST)) clean

clean:
	@echo "Cleaning install4j desktop files..."
	@rm -f $(HOME)/.local/share/applications/install4j_*

clean-all: clean
	@echo "Cleaning '$(outdir)' and all build directories..."
ifeq ($(filter $(outdir),/ . .. $(HOME)),)
	@rm -rf $(outdir)/
else
	@echo "Refusing to remove dangerous outdir: '$(outdir)'"
endif
	@rm -rf */build/
