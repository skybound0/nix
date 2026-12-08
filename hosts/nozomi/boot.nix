{ ... }:

{
  boot = {
    # smol because esp is shared with windows
    lanzaboote.configurationLimit = 3;

    loader.timeout = 0;
  };
}
