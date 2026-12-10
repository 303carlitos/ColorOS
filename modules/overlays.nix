{ config, pkgs, inputs, ... }:

{
  nixpkgs.overlays = [
    inputs.antigravity-nix.overlays.default
    (final: prev: {
      # JDK con JavaFX integrado globalmente en pkgs
      jdk25-custom = prev.symlinkJoin {
        name = "jdk25-custom";
        paths = [ prev.jdk25 ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/java \
            --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib:${prev.lib.makeLibraryPath (with prev; [
              gtk3 glib gdk-pixbuf cairo pango freetype
              libGL libx11 libxtst libxxf86vm alsa-lib
            ])}"
        '';
      };
    })
  ];
}
