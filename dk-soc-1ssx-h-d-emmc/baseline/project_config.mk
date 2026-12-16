PROJECT_NAME := top

REVISION_NAMES := \
	baseline

# Define the base revision
BASE_REVISION := $(firstword $(REVISION_NAMES))

# Disable strict validation of README.md: Quartus does not yet list the
# Stratix 10 SX SoC Development Kit among its known development kits.
NO_ENFORCE_README_VALIDATION := 1

###############################################################################
# SW build-sw / install-sw FPGA deps.
define create_sw_build_install_targets
.PHONY: software-$(1)-build-sw
software-$(1)-build-sw: $(if $(filter $(1),ryo_linux_sd baremetal_qspi),,output_files/$(strip $(2)).sof output_files/$(strip $(2)).core.rbf)
	$$(MAKE) --no-print-directory -f software/$(1).mk \
		REVISION=$(strip $(2)) \
		INSTALL_ROOT_BINARIES=$$(INSTALL_ROOT_BINARIES) \
		INSTALL_ROOT_ARTIFACTS=$$(INSTALL_ROOT_ARTIFACTS) \
		RESTORE_INSTALL=$$(RESTORE_INSTALL) \
		build-sw

.PHONY: software-$(1)-install-sw
software-$(1)-install-sw: $(if $(filter $(1),ryo_linux_sd baremetal_qspi),,output_files/$(strip $(2)).sof output_files/$(strip $(2)).core.rbf) | $$(INSTALL_ROOT_BINARIES) $$(INSTALL_ROOT_ARTIFACTS)
	$$(MAKE) --no-print-directory -f software/$(1).mk \
		REVISION=$(strip $(2)) \
		INSTALL_ROOT_BINARIES=$$(INSTALL_ROOT_BINARIES) \
		INSTALL_ROOT_ARTIFACTS=$$(INSTALL_ROOT_ARTIFACTS) \
		RESTORE_INSTALL=$$(RESTORE_INSTALL) \
		install-sw
endef
