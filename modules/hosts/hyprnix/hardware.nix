{
  host.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # HP 887A, BIOS F.35. Mirror the firmware's XS3 package without
      # replacing its DSDT or embedding boot-specific ACPI addresses.
      s3Table =
        pkgs.runCommand "hp-887a-s3.cpio"
          {
            nativeBuildInputs = [
              pkgs.acpica-tools
              pkgs.cpio
            ];
          }
          ''
            mkdir -p kernel/firmware/acpi
            cat > hp-s3.asl <<'ASL'
            DefinitionBlock ("", "SSDT", 2, "S3TEST", "HP887AS3", 1)
            {
                Name (\_S3, Package (4) { 0x03, Zero, Zero, Zero })
            }
            ASL
            iasl -ve -p kernel/firmware/acpi/hp-s3 hp-s3.asl
            touch -d @1 kernel/firmware/acpi/hp-s3.aml
            echo kernel/firmware/acpi/hp-s3.aml | cpio --quiet --reproducible -o -H newc --owner=0:0 > "$out"
          '';
      swapPath = "/var/lib/hp-s4/swapfile";
      swap = lib.findFirst (s: s.device == swapPath) null config.swapDevices;
    in
    {
      hardware = {
        enableRedistributableFirmware = false;
        # amdgpu, onboard Realtek wifi + bluetooth, NIC microcode, nothing else
        firmware = with pkgs; [ linux-firmware ];
      };

      # The root filesystem is LUKS2-backed XFS. The systemd initrd gets the
      # device and file offset from HibernateLocation on each hibernation.
      swapDevices = [
        {
          device = swapPath;
          size = 16 * 1024;
          priority = 1;
        }
      ];
      systemd.services."mkswap-${swap.deviceName}".serviceConfig = {
        StateDirectory = "hp-s4";
        StateDirectoryMode = "0700";
      };
      services.upower.criticalPowerAction = "Hibernate";

      boot = {
        # LUKS needs i8042 and atkbd for the built-in keyboard before root is mounted.
        initrd.includeDefaultModules = true;
        initrd.prepend = lib.mkOrder 0 [ "${s3Table}" ];
        kernelParams = [
          # BIOS declares unsupported, but works
          "pcie_aspm=force"
          "mem_sleep_default=deep"
        ];

        # This board's ACPI Time and Alarm Device is broken (`ACPI Error: No handler
        # for Region [VRTC] (SystemCMOS)`, reads return EIO) yet still races rtc_cmos
        # for the rtc0 slot that CONFIG_RTC_{HCTOSYS,SYSTOHC}_DEVICE hardcode. On the
        # boots it won, `timedatectl` failed outright and the kernel wrote the synced
        # time into the broken device -- so the real CMOS clock went unmaintained for
        # weeks and still held a 2021 date whenever rtc_cmos did win the race. A clock
        # that stale invalidates every TLS cert, killing strict DoT -> DNS -> NTP: the
        # boot deadlock services/timesyncd.nix documents, whose rtc0 udev match is only
        # correct because of this line. Nothing else uses acpi_tad (refcount 0).
        blacklistedKernelModules = [ "acpi_tad" ];
      };
    };
}
