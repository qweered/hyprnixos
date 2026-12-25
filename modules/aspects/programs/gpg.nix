{
  den.aspects.gpg.homeManager =
    { lib, pkgs, ... }:
    let
      # The bundled nettle-sys 2.3.1 fails its layout checks with this toolchain.
      chameleon = pkgs.sequoia-chameleon-gnupg.overrideAttrs {
        cargoBuildNoDefaultFeatures = true;
        cargoBuildFeatures = [ "crypto-openssl" ];
      };
    in
    {
      # Home Manager builds pubring.kbx and trustdb.gpg with GnuPG and starts
      # its agent. Chameleon uses those files and the same agent at runtime.
      home.packages = [ (lib.hiPrio chameleon) ];
      programs.git.signing.signer = lib.getExe' chameleon "gpg";

      programs.gpg = {
        enable = true;
        mutableKeys = false;
        mutableTrust = false;
        settings = {
          default-key = "CACB28BA93CE71A2";
        };
      };

      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;
        # Share GCR's system prompter with oo7.
        pinentry.package = pkgs.pinentry-gnome3;
      };
    };
}
