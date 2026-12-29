{
  description = "A PSP game written in Blood";

  inputs.blood-nix.url = "github:polyvariant/blood-nix";
  inputs.nixpkgs.follows = "blood-nix/nixpkgs";

  outputs = { nixpkgs, blood-nix, ... }:
    let
      system = "aarch64-darwin";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ blood-nix.overlays.default ];
      };
      pspdev = pkgs.callPackage ./nix/pspdev.nix { };
      ppsspp = pkgs.callPackage ./nix/ppsspp.nix { };
      psplink = pkgs.callPackage ./nix/psplink.nix { inherit pspdev; };
      hemo = pkgs.callPackage ./nix/hemo.nix { inherit pspdev; };
      # Keeps the emulator's settings in ./build instead of the home directory.
      play = pkgs.writeShellScriptBin "play" ''
        # PPSSPP looks up `PSP/GAME` paths on its own memory stick, so install the game there.
        eboot=$PWD/build/memstick/PSP/GAME/HEMO/EBOOT.PBP
        ${pkgs.coreutils}/bin/install -Dm644 ${hemo}/PSP/GAME/HEMO/EBOOT.PBP "$eboot"
        exec ${ppsspp}/bin/ppsspp --memstick="$PWD/build/memstick" --windowed "$eboot"
      '';
    in
    {
      packages.${system} = { default = hemo; inherit hemo pspdev ppsspp play psplink; inherit (pkgs) blood; };

      apps.${system}.default = { type = "app"; program = "${play}/bin/play"; };

      devShells.${system}.default = pkgs.mkShellNoCC {
        # `psplink` comes before `pspdev`, which has older copies of its host tools.
        packages = [ psplink pkgs.blood pkgs.wabt pspdev ppsspp ];
        PSPDEV = pspdev;
      };
    };
}
