{
  den.aspects.vivaldi.homeManager =
    { pkgs, ... }:
    {
      home.sessionVariables.BROWSER = "vivaldi";
      home.packages = with pkgs; [
        (vivaldi.override {
          commandLineArgs = "--password-store=gnome-libsecret"; # Relevant for kde
          enableWidevine = true;
          proprietaryCodecs = true;
          inherit widevine-cdm vivaldi-ffmpeg-codecs;
        })
      ];
    };
}
