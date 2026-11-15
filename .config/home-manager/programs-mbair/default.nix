let
  more = { pkgs, pkgs-unstable, ... }: {

    home.packages = with pkgs; [
      pkgs-unstable.colima  # container engine for docker
    ];
  };
in [
  more
]
