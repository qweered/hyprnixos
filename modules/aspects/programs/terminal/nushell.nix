{
  den.aspects.nushell.homeManager =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      cadeEnabled = osConfig.programs.cade.enable or false;
      cadeHook = pkgs.runCommand "cade-nushell-hook.nu" { } ''
        ${lib.getExe osConfig.programs.cade.package} hook nushell > $out
      '';
    in
    {
      home.sessionVariables.RIP_GRAVEYARD = "/tmp/graveyard"; # TODO: unneeded with imprermamence

      programs.nushell = {
        enable = true;
        loadSessionVariables = true;
        settings = {
          show_banner = false;
          completions.algorithm = "fuzzy";
        };
        extraConfig = ''
          def which-real [cmd: string] {
            ^readlink -f (which -a $cmd | where type == external | get path.0)
          }

          # Eval locally, build remotely. Order of args matters
          def --wrapped rom-build-jon [...args] {
            ^rom build ...$args -- -f . --store ssh-ng://jon-server --eval-store auto
          }

          # Remind when a command has a shorter alias (zsh-you-should-use equivalent)
          $env.config.hooks.pre_execution = ($env.config.hooks.pre_execution? | default [] | append {||
            let cmd = (commandline | str trim)
            if ($cmd | is-empty) { return }
            for m in (scope aliases | where {|a| $cmd == $a.expansion or ($cmd | str starts-with $"($a.expansion) ") }) {
              print -e $"(ansi yellow)Found alias for \"($m.expansion)\": use \"($m.name)\"(ansi reset)"
            }
          })
        ''
        + lib.optionalString cadeEnabled ''
          source ${cadeHook}
        '';
        shellAliases = {
          nh-clean = "nh clean all --optimise --keep 3 --keep-one --cross-filesystems";

          ll = "ls -l";
          la = "ls -a";
          lla = "ls -la";

          ".." = "cd ..";
          "..." = "cd ../..";
          "...." = "cd ../../..";
          "....." = "cd ../../../..";

          ssh = "ghostty +ssh --";
          ff = "fastfetch";
          cat = "bat --style=plain --paging=never";
          cp = "cp -iv"; # ask and show progress
          mv = "mv -iv";
          df = "duf";
          top = "btop";
          htop = "btop";
          rm = "rip";
          terraform = "tofu";
          svi = "sudo nvim";
          codex = "codex --dangerously-bypass-hook-trust";
          nix-env = "echo 'Do not use nix-env ever, use nix shell or nix run instead'";
        };
      };
    };
}
