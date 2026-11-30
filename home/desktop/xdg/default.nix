{ config, lib, pkgs, ... }:

{
  xdg = {
    enable = true;
    mime.enable = true;
    mimeApps = rec {
      enable = true;
      defaultApplications = {
        "inode/directory" = "org.kde.dolphin.desktop";

        "text/html" = "zen-twilight.desktop";
        "application/xhtml+xml" = "zen-twilight.desktop";
        "x-scheme-handler/http" = "zen-twilight.desktop";
        "x-scheme-handler/https" = "zen-twilight.desktop";

        # Images
        "image/avif" = "org.kde.gwenview.desktop";
        "image/bmp" = "org.kde.gwenview.desktop";
        "image/gif" = "org.kde.gwenview.desktop";
        "image/heic" = "org.kde.gwenview.desktop";
        "image/heif" = "org.kde.gwenview.desktop";
        "image/jpeg" = "org.kde.gwenview.desktop";
        "image/png" = "org.kde.gwenview.desktop";
        "image/svg+xml" = "org.kde.gwenview.desktop";
        "image/tiff" = "org.kde.gwenview.desktop";
        "image/webp" = "org.kde.gwenview.desktop";

        # Camera RAW formats
        "image/x-adobe-dng" = "org.darktable.darktable.desktop";
        "image/x-canon-cr2" = "org.darktable.darktable.desktop";
        "image/x-canon-cr3" = "org.darktable.darktable.desktop";
        "image/x-epson-erf" = "org.darktable.darktable.desktop";
        "image/x-fuji-raf" = "org.darktable.darktable.desktop";
        "image/x-kodak-dcr" = "org.darktable.darktable.desktop";
        "image/x-nikon-nef" = "org.darktable.darktable.desktop";
        "image/x-olympus-orf" = "org.darktable.darktable.desktop";
        "image/x-panasonic-rw2" = "org.darktable.darktable.desktop";
        "image/x-pentax-pef" = "org.darktable.darktable.desktop";
        "image/x-raw" = "org.darktable.darktable.desktop";
        "image/x-sigma-x3f" = "org.darktable.darktable.desktop";
        "image/x-sony-arw" = "org.darktable.darktable.desktop";

        # Documents and ebooks
        "application/pdf" = "okularApplication_pdf.desktop";
        "application/epub+zip" = "okularApplication_epub.desktop";
        "application/postscript" = "okularApplication_ghostview.desktop";
        "application/vnd.ms-xpsdocument" = "okularApplication_xps.desktop";
        "image/vnd.djvu" = "okularApplication_djvu.desktop";
        "image/vnd.djvu+multipage" = "okularApplication_djvu.desktop";

        # Plain text and developer files
        "application/json" = "org.kde.kate.desktop";
        "application/toml" = "org.kde.kate.desktop";
        "application/xml" = "org.kde.kate.desktop";
        "application/x-shellscript" = "org.kde.kate.desktop";
        "text/css" = "org.kde.kate.desktop";
        "text/csv" = "org.kde.kate.desktop";
        "text/markdown" = "org.kde.kate.desktop";
        "text/plain" = "org.kde.kate.desktop";
        "text/x-c++src" = "org.kde.kate.desktop";
        "text/x-csrc" = "org.kde.kate.desktop";
        "text/x-python" = "org.kde.kate.desktop";
        "text/x-yaml" = "org.kde.kate.desktop";

        # Media
        "audio/flac" = "mpv.desktop";
        "audio/mpeg" = "mpv.desktop";
        "audio/ogg" = "mpv.desktop";
        "audio/opus" = "mpv.desktop";
        "audio/wav" = "mpv.desktop";
        "video/mp4" = "mpv.desktop";
        "video/mpeg" = "mpv.desktop";
        "video/ogg" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";

        # Archives and disk images
        "application/zip" = "org.kde.ark.desktop";
        "application/gzip" = "org.kde.ark.desktop";
        "application/x-7z-compressed" = "org.kde.ark.desktop";
        "application/x-bzip2" = "org.kde.ark.desktop";
        "application/x-bzip-compressed-tar" = "org.kde.ark.desktop";
        "application/x-compressed-tar" = "org.kde.ark.desktop";
        "application/x-iso9660-image" = "org.kde.ark.desktop";
        "application/x-rar" = "org.kde.ark.desktop";
        "application/x-tar" = "org.kde.ark.desktop";
        "application/x-xz" = "org.kde.ark.desktop";
      };
      associations.added = lib.mapAttrs (_: application: [ application ]) defaultApplications;
    };
  };

  # Refresh the application caches after Home Manager updates the MIME associations.
  home.activation.updateDesktopDatabase = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    $DRY_RUN_CMD ${pkgs.desktop-file-utils}/bin/update-desktop-database \
      ${config.home.homeDirectory}/.local/share/applications
  '';

  home.activation.updateKdeServiceCache = lib.hm.dag.entryAfter [ "updateDesktopDatabase" ] ''
    $DRY_RUN_CMD ${pkgs.kdePackages.kservice}/bin/kbuildsycoca6 --noincremental
  '';
}
