{ pkgs, sources }:
pkgs.writeShellApplication {
  name = "install-aerospace";
  runtimeEnv = {
    AEROSPACE_ZIP = sources.aerospace.src;
    AEROSPACE_REV = sources.aerospace.version;
  };
  text = builtins.readFile ./install.sh;
}
