{ inputs, ... }:
{
  den.aspects.spotify =
    { host }:
    let
      spicetifyPkgs = inputs.spicetify.legacyPackages.${host.system};
    in
    {
      homeManager = {
        imports = [ inputs.spicetify.homeManagerModules.default ];
        programs.spicetify = {
          enable = true;
          theme = spicetifyPkgs.themes.defaultDynamic;
          colorScheme = "Dark-Base";
          #    enabledCustomApps = with spicetifyPkgs.apps; [
          #      marketplace
          #    ];
          enabledExtensions = with spicetifyPkgs.extensions; [
            adblock
            shuffle # shuffle+ (special characters are sanitized out of extension names)
            groupSession
            fullAlbumDate
            wikify
            songStats
            beautifulLyrics
            # lastfm - broken upstream
            # betterGenres
            # keyboardShortcut
            # popupLyrics
            # seekSong
            # skipStats
            # playlistIntersection
            # listPlaylistsWithSong
          ];
        };
      };
    };
}
