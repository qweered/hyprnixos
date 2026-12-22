{
  den.aspects.tlp.nixos =
    {
      config,
      lib,
      ...
    }:
    # Only worth running where there is a battery to optimise for.
    lib.mkIf config.hardware.facter.detected.chassis.laptop {
      # power management daemon with battery optimization (over power-profiles-daemon, auto-cpufreq)
      services = {
        tlp = {
          enable = true;
          pd.enable = true;
          settings = {
            WIFI_PWR_ON_BAT = "on";
            PCIE_ASPM_ON_BAT = "powersupersave";
            RUNTIME_PM_ON_BAT = "auto";
            RUNTIME_PM_DRIVER_DENYLIST = "mei_me nouveau radeon"; # excludes xhci_hcd from default list
          };
        };
        power-profiles-daemon.enable = false;
      };
    };
}
