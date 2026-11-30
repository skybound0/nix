{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # rocm build
    pkgsRocm.blender

    krita
    kdePackages.kdenlive
  ];
}
