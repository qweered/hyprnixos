{
  den.aspects.tweaks.nixos = {
    # Use kyber scheduler for nvme devices
    hardware.block.scheduler = {
      "nvme[0-9]*" = "kyber";
    };

    # Zswap caches compressed pages in RAM and can evict cold pages to disk
    # during large builds. Keep the kernel's compressor and pool defaults.
    # Disable zram to avoid recompressing pages on eviction.
    boot.kernelParams = [ "zswap.enabled=1" ];
    zramSwap.enable = false;

    # The 16 GiB swap file on hyprnix's LUKS2 volume backs zswap and S4.
    # Cached pages still use swap slots, so hibernation needs free space
    # in that file. We don't need Swapspace to allocate more files.
    services.swapspace.enable = false;
  };
}
