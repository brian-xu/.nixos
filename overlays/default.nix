{ inputs }:
[
  (final: prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (prev.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };

    cosmic-ext-alternative-startup = final.callPackage ../pkgs/cosmic-ext-alternative-startup.nix { };


    mistral-vibe =
      let
        vibe = inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system}.mistral-vibe;
      in
      vibe.overridePythonAttrs (old: {
        pythonImportsCheck = (old.pythonImportsCheck or [ ]) ++ [
          "vibe.app_server._agents_md_hooks"
        ];
      });
  })
]
