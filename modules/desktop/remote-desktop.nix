{ pkgs, ... }:

# rdp clients
{
  environment.systemPackages = with pkgs; [
    moonlight-qt
    gnome-connections
  ];
}
