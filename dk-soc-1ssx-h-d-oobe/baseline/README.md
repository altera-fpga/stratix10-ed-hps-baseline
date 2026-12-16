# HPS Baseline System Example Design for Stratix 10 SX SoC Development Kit (OOBE / SD/MMC)

HPS Baseline System Example Design for the Stratix 10 SX SoC Development Kit (H-Tile) with the Out of Box Experience (OOBE) daughter card. This design boots from SD/MMC.

## Description

This design is a Baseline Hardware Reference Design for Altera Stratix 10 System On Chip (SoC) FPGA.
This design is part of the Baseline System Example Design, which provides a complete solution, including exercising soft IP in the fabric, booting to U-Boot, then Linux, and running sample Linux applications.
Refer to the [HPS Baseline System Example Design User Guide: Stratix 10 SoC Development Kit](https://altera-fpga.github.io/latest/embedded-designs/stratix-10/sx/soc/gsrd/ug-gsrd-s10sx-soc/) for more information.

## Project Details

- **Family**: Stratix 10
- **Quartus Version**: 26.3
- **Development Kit**: Stratix 10 SX SoC Development Kit (H-Tile)
- **Device Part**: 1SX280HU2F50E1VGAS
- **Category**: HPS
- **Source**: Quartus Prime Pro
- **URL**: https://github.com/altera-fpga/stratix10-ed-hps-baseline
- **Design Package**: dk-soc-1ssx-h-d-oobe-baseline.zip
- **Documentations**: https://altera-fpga.github.io/latest/embedded-designs/stratix-10/sx/soc/gsrd/ug-gsrd-s10sx-soc/

## Documentations

- **Title**: HPS Baseline System Example Design User Guide: Stratix 10 SoC Development Kit
- **URL**: https://altera-fpga.github.io/latest/embedded-designs/stratix-10/sx/soc/gsrd/ug-gsrd-s10sx-soc/

## Hardware build

From the repository root, compile the design with Quartus on `PATH`:

```bash
make dk-soc-1ssx-h-d-oobe-baseline-build
```

From **this design directory**:

```bash
make build
```

Alternatively, open `ghrd_1sx280hu2f50e1vgas.qpf` in Quartus Prime and run a full compilation. The bitstream is written to `output_files/` when the build completes.

## Software build

From this design directory, after the hardware SOF/RBF exists:

```bash
make software-yocto_linux_sd-build-sw
make software-yocto_linux_qspi-build-sw
```

Optional mainline targets:

```bash
make software-yocto_linux_mainline_sd-build-sw
make software-yocto_linux_mainline_qspi-build-sw
```

## Design overview

### Hard Processor System (HPS)

The HPS configuration matches the board schematic. Refer to [Stratix 10 Hard Processor System Technical Reference Manual](https://docs.altera.com/r/docs/683222/current) for more information on HPS configuration.

### HPS External Memory Interfaces (EMIF)

The HPS EMIF configuration matches the board schematic. Refer to [External Memory Interfaces Stratix 10 FPGA IP User Guide](https://docs.altera.com/r/docs/683741/current) for more information on HPS EMIF configuration.

### HPS-to-FPGA Address Map

The MPU region provides windows of 4 GB into the FPGA slave address space. The lower 1.5 GB of this space is mapped to two separate addresses - firstly from 0x8000_0000 to 0xDFFF_FFFF and secondly from 0x20_0000_0000 to 0x20_5FFF_FFFF.

Refer to [Stratix 10 Hard Processor System Address Map and Register Definitions](https://docs.altera.com/v/u/resources/r102597/stratix-10-hps-register-map) for details.

| Peripheral | Address Offset | Size (bytes) | Attribute |
| :-- | :-- | :-- | :-- |
| ocm | 0x0 | 256K | On-chip RAM as scratch pad |

### System peripherals

The memory map of system peripherals in the FPGA portion of the SoC as viewed by the MPU (Cortex-A53) starts at the lightweight HPS-to-FPGA base address of 0xF900_0000.

All interrupt sources are also connected to an interrupt latency counter (ILC) module in the system, which enables System Console to be aware of the interrupt status of each peripheral in the FPGA portion of the SoC.

| Peripheral | Address Offset | Size (bytes) | Attribute | Interrupt Num |
| :-- | :-- | :-- | :-- | :-- |
| sysid | 0x0000_0000 | 8 | Unique system ID | None |
| led_pio | 0x0000_1080 | 16 | 4 x LED outputs | None |
| button_pio | 0x0000_1060 | 16 | 4 x Push button inputs | 1 |
| dipsw_pio | 0x0000_1070 | 16 | 4 x DIP switch inputs | 0 |
| ILC | 0x0000_1100 | 256 | Interrupt latency counter | None |

Only the lower three bits of LED outputs are available for software to control. The most significant bit of the LED is used in the design top module as heartbeat LED. This LED blinks when the FPGA design is loaded. Users are not able to control this LED with HPS software, for example U-Boot or Linux.

### JTAG master interfaces

The design JTAG master interfaces allow you to access peripherals in the FPGA with System Console, through the JTAG master module. This access does not rely on HPS software drivers.

Refer to this [Guide](https://docs.altera.com/r/docs/683819/26.1/quartus-prime-pro-edition-user-guide-debug-tools/analyzing-and-debugging-designs-with-system-console) for information about System Console.

### Interrupt Num

The Interrupt Num values in this readme are FPGA IRQs. They have an offset of 17 when mapped to the Generic Interrupt Controller (GIC) in the device tree structure (dts). Refer to F2H FPGA Interrupt[0] in [GIC Interrupt Map for the SoC HPS](https://docs.altera.com/r/docs/683222/25.3.1/stratix-10-hard-processor-system-technical-reference-manual/gic-interrupt-map-for-the-soc-hps). Number 49 is shown for F2H FPGA Interrupt[0] as the first 32 IRQs are reserved (49 - 32 = 17).

## Software projects

| Project | Description |
|---------|-------------|
| [HPS debug](software/hps_debug/README.md) | HPS content wipe utility for debug |
| [Yocto Linux](software/yocto_linux/README.md) | GSRD Yocto Linux images for SD and QSPI |
| [Yocto Linux mainline](software/yocto_linux_mainline/README.md) | Mainline Yocto Linux images for SD and QSPI |

## Binaries location

After build, the design files (sof and rbf) can be found in the `output_files` folder.
