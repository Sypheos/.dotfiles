{ self, ... }:
{
  imports = [ self.inputs.albedo.homeModules.default ];

  programs.albedo = {
    enable = true;
    desktop.enable = true;
  };
  services.albedo.enable = true;
}
