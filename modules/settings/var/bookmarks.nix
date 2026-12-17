{ lib, ... }: {
  options.bookmarks = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.attrs);
    default = {
      common = [
        {
          name = "Google";
          url = "https://www.google.com/";
        }
        {
          name = "YouTube";
          url = "https://www.youtube.com/";
        }
      ];

      mahiro = [
        {
          name = "ProtonDB";
          url = "https://www.protondb.com/";
        }
        {
          name = "SteamGridDB";
          url = "https://www.steamgriddb.com/";
        }
        {
          name = "Visual Novel Database";
          url = "https://vndb.org/";
        }
      ];

      mihari = [
        {
          name = "Claude";
          url = "https://claude.ai/";
        }
        {
          name = "GitHub";
          url = "https://github.com/";
        }
        {
          name = "Convert Case";
          url = "https://convertcase.net/";
        }
        {
          name = "Kavita";
          url = "https://kavita.nexuinque.de/home/";
        }
        {
          name = "Proxmox";
          url = "https://proxmox.nexuinque.de/";
        }
        {
          name = "Reddit";
          url = "https://www.reddit.com/";
        }
        {
          name = "Jellyfin";
          url = "https://jellyfin.nexuinque.de/";
        }
        {
          name = "ComfyUI";
          url = "https://comfyui.nexuinque.de/";
        }
        {
          name = "Stirling PDF";
          url = "https://stirling.nexuinque.de/";
        }
        {
          name = "MyNixOS";
          url = "https://mynixos.com/";
        }
        {
          name = "Proton Mail";
          url = "https://account.proton.me/mail/";
        }
        {
          name = "SimpleLogin";
          url = "https://app.simplelogin.io/dashboard/";
        }
        {
          name = "Media";
          bookmarks = [
            {
              name = "The Movie Database";
              url = "https://www.themoviedb.org/";
            }
            {
              name = "Mangadex";
              url = "https://mangadex.org/";
            }
            {
              name = "Civitai";
              url = "https://civitai.red/";
            }
            {
              name = "JLearn";
              url = "https://jlearn.net/";
            }
          ];
        }
      ];
    };
  };
}
