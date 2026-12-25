{
  den.aspects.telegram.homeManager =
    { lib, pkgs, ... }:
    let
      # Only global preferences belong here. Keep account IDs, cloud theme
      # metadata and shadowBanIds in the writable profile.
      settings = {
        # General
        appIcon = "default";
        crashReporting = true;
        disableAds = true;
        disableNotificationsDelay = false;
        disableOpenLinkWarning = false;
        increaseWebviewHeight = false;
        increaseWebviewWidth = false;
        localPremium = false;
        showPeerId = 2;
        spoofWebviewAsAndroid = false;
        streamerMode = false;
        translationProvider = "telegram";

        # Appearance
        adaptiveCoverColor = true;
        avatarCorners = 23;
        disableCustomBackgrounds = false;
        materialSwitches = true;
        messageBubbleRadius = 16;
        monoFont = "";
        removeMessageTail = false;
        replaceBottomInfoWithIcons = true;
        showMessageSeconds = false;
        simpleQuotesAndReplies = false;
        singleCornerRadius = false;
        wideMultiplier = 1.0;

        # Chats and message history
        channelBottomButton = 2;
        collapseSimilarChannels = true;
        deletedMark = "🧹";
        disableGreetingSticker = false;
        disableStories = false;
        editedMark = "edited";
        filterZalgo = false;
        filtersEnabled = false;
        filtersEnabledInChats = false;
        hideAllChatsFolder = false;
        hideFastShare = false;
        hideFromBlocked = false;
        hideNotificationBadge = false;
        hideNotificationCounters = false;
        hidePremiumStatuses = false;
        hideSimilarChannels = false;
        improveLinkPreviews = false;
        quickAdminShortcuts = true;
        saveDeletedMessages = true;
        saveForBots = false;
        saveMessagesHistory = true;
        semiTransparentDeletedMessages = false;
        showChannelReactions = true;
        showGroupReactions = true;
        showPrivateChatReactions = true;

        # Ghost mode uses "0" for global preferences.
        useGlobalGhostMode = true;
        ghostModeSettings."0" = {
          markReadAfterAction = true;
          sendOfflinePacketAfterOnline = false;
          sendOfflinePacketAfterOnlineLocked = false;
          sendOnlinePackets = true;
          sendOnlinePacketsLocked = false;
          sendReadMessages = true;
          sendReadMessagesLocked = false;
          sendReadStories = true;
          sendReadStoriesLocked = false;
          sendUploadProgress = true;
          sendUploadProgressLocked = false;
          sendWithoutSound = 0;
          suggestGhostModeBeforeViewingStory = true;
          useScheduledMessages = false;
        };

        # Message field
        gifConfirmation = false;
        roundConfirmation = false;
        showAiEditorButtonInMessageField = true;
        showAttachButtonInMessageField = true;
        showAttachPopup = true;
        showAutoDeleteButtonInMessageField = true;
        showCommandsButtonInMessageField = true;
        showEmojiButtonInMessageField = true;
        showEmojiPopup = true;
        showGiftButtonInMessageField = true;
        showMicrophoneButtonInMessageField = true;
        showOnlyAddedEmojisAndStickers = false;
        stickerConfirmation = false;
        unlimitedRecentStickers = false;
        voiceConfirmation = false;

        # Drawer and tray
        showBotsInDrawer = true;
        showCallsInDrawer = true;
        showContactsInDrawer = true;
        showGhostToggleInDrawer = true;
        showGhostToggleInTray = true;
        showLReadToggleInDrawer = false;
        showMyProfileInDrawer = true;
        showNewChannelInDrawer = true;
        showNewGroupInDrawer = true;
        showNightModeToggleInDrawer = true;
        showSReadToggleInDrawer = true;
        showSavedMessagesInDrawer = true;
        showStreamerToggleInDrawer = false;
        showStreamerToggleInTray = false;

        # Context menu and message screenshots
        showAddFilterInContextMenu = 1;
        showHideMessageInContextMenu = 0;
        showMessageDetailsInContextMenu = 2;
        showMessageShot = true;
        showReactionsPanelInContextMenu = 1;
        showRepeatMessageInContextMenu = 0;
        showUserMessagesInContextMenu = 2;
        showViewsPanelInContextMenu = 1;
        messageShotSettings = {
          embeddedThemeAccentColor = 0;
          embeddedThemeType = -1;
          revealSpoilers = true;
          showBackground = true;
          showColorfulReplies = true;
          showDate = false;
          showHeaderDecorations = true;
          showReactions = false;
        };
      };

      preferences = pkgs.writeText "ayu-settings.json" (builtins.toJSON settings);
    in
    {
      home.packages = [ pkgs.ayugram-desktop ];

      home.activation.ayugramSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        (
          [[ ! -v DRY_RUN ]] || exit 0
          dir="''${XDG_DATA_HOME:-$HOME/.local/share}/AyuGramDesktop/tdata"
          file="$dir/ayu_settings.json"
          umask 077
          mkdir -p "$dir"
          if [[ -L "$file" || ( -e "$file" && ! -f "$file" ) ]]; then
            echo "Skipping AyuGram settings because $file is not a regular file." >&2
            exit 0
          fi

          tmp=$(mktemp "$dir/.ayu_settings.XXXXXXXX")
          trap 'rm -f "$tmp"' EXIT
          if [[ -f "$file" ]]; then
            # Merge nested preferences without dropping unknown or account-specific keys.
            if ! ${lib.getExe pkgs.jq} -s '
              if length != 2 or any(.[]; type != "object") then error("Expected two JSON objects")
              else (.[0] * .[1]) as $merged | select(.[0] != $merged) | $merged end
            ' "$file" ${preferences} > "$tmp"; then
              echo "Could not merge AyuGram settings. Leaving $file unchanged." >&2
              exit 0
            fi
            [[ -s "$tmp" ]] || exit 0
          else
            cat ${preferences} > "$tmp"
          fi

          mv -T "$tmp" "$file"
        )
      '';
    };
}
