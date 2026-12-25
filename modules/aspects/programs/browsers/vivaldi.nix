{
  den.aspects.vivaldi.homeManager =
    { pkgs, ... }:
    {
      home.sessionVariables.BROWSER = "vivaldi";
      home.packages = with pkgs; [
        (vivaldi.override {
          # Chromium's name for the Secret Service client used with oo7.
          commandLineArgs = "--password-store=gnome-libsecret";
          enableWidevine = true;
          proprietaryCodecs = true;
          inherit widevine-cdm vivaldi-ffmpeg-codecs;
        })
      ];
    };
}
