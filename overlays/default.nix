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
        dependencies = map (
          dep:
          if (dep.pname or "") == "agent-client-protocol" then
            dep.overridePythonAttrs (_: {
              version = "0.12.1";
              src = final.fetchFromGitHub {
                owner = "agentclientprotocol";
                repo = "python-sdk";
                tag = "0.12.1";
                hash = "sha256-GBMzhDHOiXGQDyHtDEBpGL4SH/I16Zh/QMePhiLHJSE=";
              };
            })
          else
            dep
        ) (old.dependencies or [ ]);
      });
  })
]
