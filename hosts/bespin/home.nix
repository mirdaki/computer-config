{ config, pkgs, ... }:

{
  imports = [ ../../modules/home-manager/common.nix ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Common modules

  cli-tools.enable = true;
  git = {
    enable = true;
    gpgKeyId = "6D73CF87592E8307";
  };

  # Orignal install version
  home.stateVersion = "24.05";
}
