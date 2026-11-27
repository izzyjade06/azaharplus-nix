{
  description = "AzaharPlus emulators and tools (AzaharPlus, CitraPlus, ShadPs4Plus PKG Extractor) for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      overlays.default = final: prev: {
        azaharplus = final.callPackage ./azaharplus.nix { };
        citraplus = final.callPackage ./citraplus.nix { };
        shadps4plus-pkg-extractor = final.callPackage ./shadps4plus-pkg-extractor.nix { };
      };

      packages.${system} = {
        azaharplus = pkgs.callPackage ./azaharplus.nix { };
        citraplus = pkgs.callPackage ./citraplus.nix { };
        shadps4plus-pkg-extractor = pkgs.callPackage ./shadps4plus-pkg-extractor.nix { };
        default = self.packages.${system}.azaharplus;
      };
    };
}
