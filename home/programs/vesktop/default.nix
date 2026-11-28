{ pkgs-unstable, ... }:

{
  programs.vesktop = {
    enable = true;
    # Vesktop 1.6.9 includes the updated Linux screen-sharing implementation.
    package = pkgs-unstable.vesktop;
  };
}
