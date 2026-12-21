{
  pkgs,
  inputs,
  ...
}:
let
  csharpier = pkgs.writeShellApplication {
    name = "csharpier";
    runtimeInputs = [ pkgs.dotnet-sdk ];
    text = ''
      exec ${pkgs.csharpier}/bin/csharpier "$@"
    '';
  };
  treefmtEval = inputs.treefmt-nix.lib.evalModule pkgs {
    programs.csharpier = {
      enable = true;
      package = csharpier;
    };
  };
in
{
  home.packages = [
    treefmtEval.config.build.wrapper
    csharpier
    pkgs.editorconfig-checker
  ];
}
