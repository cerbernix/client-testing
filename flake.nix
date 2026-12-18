{
  description = "NixOS and nix-darwin modules for cerbernix binary cache upload service";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }: let
    release = builtins.fromJSON (builtins.readFile ./release.json);
    inherit (release) version;
    tag = builtins.replaceStrings ["+"] ["%2B"] "v${version}";
    sources = {
      x86_64-linux = "cerbernix-x86_64-unknown-linux-musl.tar.gz";
      aarch64-darwin = "cerbernix-aarch64-apple-darwin.tar.gz";
    };

    mkPackage = system: let
      pkgs = nixpkgs.legacyPackages.${system};
      src = sources.${system} or (throw "cerbernix: unsupported system ${system}");
    in pkgs.stdenv.mkDerivation {
      pname = "cerbernix";
      inherit version;

      src = pkgs.fetchurl {
        url = "https://github.com/cerbernix/client-testing/releases/download/${tag}/${src}";
        sha256 = release.${system};
      };

      sourceRoot = ".";

      dontConfigure = true;
      dontBuild = true;

      installPhase = ''
        install -Dm755 cerbernix $out/bin/cerbernix
      '';

      meta = {
        description = "Cerbernix binary cache upload client";
        mainProgram = "cerbernix";
        platforms = builtins.attrNames sources;
      };
    };

    supportedSystems = builtins.attrNames sources;

  in {
    packages = builtins.listToAttrs (map (system: {
      name = system;
      value = {
        cerbernix = mkPackage system;
        default = mkPackage system;
      };
    }) supportedSystems);

    nixosModules.cerbernix = import ./modules/nixos.nix { inherit self; };
    nixosModules.default = self.nixosModules.cerbernix;

    darwinModules.cerbernix = import ./modules/darwin.nix { inherit self; };
    darwinModules.default = self.darwinModules.cerbernix;
  };
}
