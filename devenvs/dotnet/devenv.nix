{ pkgs, ... }:
{
  languages.dotnet = {
    enable = true;
    lsp.enable = false;

    package = with pkgs.dotnetCorePackages;
      combinePackages [ sdk_8_0 sdk_10_0 sdk_11_0 ];
  };
}
