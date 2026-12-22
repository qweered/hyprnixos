{
  den.aspects.terminal-tools.homeManager =
    { pkgs, ... }:

    {
      # CONFIG: look and configure them all if needed
      home.packages = with pkgs; [
        btop # process viewer, over htop, mission-center
        gdu # du alternative, over dua dust dutree pdu godu ncdu duc diskus
        lazyjournal # over dmesg, journalctl
        duf # df alternative, over dysk (2 best) pydf di dfc dfrs
        rip2 # rm, trash-cli alternative
        ripgrep # grep/ack alternative
        fzf # fuzzy finder
        fd # find alternative
      ];
    };
}
