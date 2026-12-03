{
  description = "wifnix - unified NixOS wifi pentesting platform (inspired by wiflux)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    # This box.
    nixosConfigurations.wifnix = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [ ./hosts/wifnix ];
    };

    # The reusable platform. Other hardware can
    #   imports = [ wifnix.nixosModules.wifnix ];
    # and set its own `wifnix.*` option values.
    nixosModules.wifnix = import ./modules/wifnix;
  };
}
