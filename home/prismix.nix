{ pkgs, ... }:
{
  programs.prismlauncher = {
    enable = true;
    instances = { };
    config = {
      language = "en_US";
      java.path = "${pkgs.jdk25}/bin/java";   # this is already the default
      java.mem = { min = 4096; max = 16384; };
    };
  };
}