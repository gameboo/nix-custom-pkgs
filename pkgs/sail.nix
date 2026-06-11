{ lib, pkgs, opam-nix }:
let
  version = "0.20.1";
  system = pkgs.stdenv.hostPlatform.system;
  src = builtins.fetchTarball {
    url = "https://github.com/rems-project/sail/archive/refs/tags/${version}.tar.gz";
    #sha256 = lib.fakeSha256;
    sha256 = "sha256:163l4b551sg84crxybzhbr2qmy0bsk4j7ag725w09z99sq4mfjac";
  };
  on = opam-nix.lib.${system};
  scope = on.buildOpamProject { } "sail" src {
    ocaml-base-compiler = "*";
    sail_c_backend = "*";
  };
  sail_c_backend = scope.sail_c_backend;
in
  scope.sail.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.z3 ];
    postFixup = (old.postFixup or "") + ''
      real_bin="$out/bin/sail"
      sail_dir="$out/share/libsail"
      sail_plugin_dir="$sail_dir/plugins"
      mkdir -p $sail_plugin_dir
      cp -r "${sail_c_backend}/share/libsail/plugins"/* "$sail_plugin_dir"
      wrapProgram "$real_bin" \
        --set SAIL_DIR "$sail_dir" \
        --set SAIL_PLUGIN_DIR "$sail_plugin_dir" \
        --prefix PATH : ${lib.makeBinPath [ pkgs.z3 ]}
    '';
  })
