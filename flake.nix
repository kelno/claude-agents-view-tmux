# avwrap as a Nix package: `nix run github:kelno/claude-agents-view-tmux`, or a flake input's packages.<system>.default.
{
  description = "Claude Code's agent view in a tmux split";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: {
        # tmux and claude come from the user's PATH, as they're the user's own; Python is the package's, and the tmux
        # bindings call the script with it.
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "avwrap";
          version = self.shortRev or self.dirtyShortRev or "dev";
          src = self;
          buildInputs = [ pkgs.python3 ];
          dontBuild = true;
          installPhase = ''
            install -Dm755 avwrap $out/bin/avwrap
          '';
          meta = {
            description = "Claude Code's agent view in a tmux split: the list on the left, the opened session on the right";
            license = pkgs.lib.licenses.mit;
            platforms = pkgs.lib.platforms.linux;
            mainProgram = "avwrap";
          };
        };
      });
    };
}
