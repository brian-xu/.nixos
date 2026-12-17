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
        llmPython = inputs.llm-agents.inputs.nixpkgs.legacyPackages.${prev.stdenv.hostPlatform.system}.python3;
        harnessPlatforms = {
          x86_64-linux = {
            url = "https://files.pythonhosted.org/packages/17/c8/3b329b2eb1b6ae0eaeea658917c0a9740409cfc86ea427a35bac66bcd7db/mistralai_vibe_harness-0.1.44-cp312-abi3-manylinux_2_28_x86_64.whl";
            hash = "sha256-jCRwcX2yXvoWxyTtUZyzcv3eNGuEJWQ2g+WqOCSLeAE=";
          };
          aarch64-linux = {
            url = "https://files.pythonhosted.org/packages/ec/82/f0c7ce0b20ad17bac7ae36b4f2f6939c14e5d5afae502d9a70bf7988612b/mistralai_vibe_harness-0.1.44-cp312-abi3-manylinux_2_28_aarch64.whl";
            hash = "sha256-ZZd9cHcaROMqE80hKWdPG/cGUeAgDaV1JdSXfGearJs=";
          };
        };
      in
      vibe.overridePythonAttrs (
        old:
        let
          py = llmPython.pkgs;
          oldDeps = old.dependencies or [ ];
          depByPname =
            pname:
            let
              matches = builtins.filter (d: (d.pname or "") == pname) oldDeps;
            in
            if matches != [ ] then builtins.head matches else py.${pname};
          mistralai-vibe-harness = py.buildPythonPackage  {
            pname = "mistralai-vibe-harness";
            version = "0.1.44";
            format = "wheel";
            src = final.fetchurl harnessPlatforms.${prev.stdenv.hostPlatform.system};
            dependencies =
              map depByPname [
                "httpx"
                "jsonpatch"
                "mcp"
                "mistralai"
                "pydantic"
                "pyyaml"
              ]
              ++ [
                py.structlog
                py.tenacity
              ];
            pythonImportsCheck = [ "mistralai.vibe.harness._project_instructions" ];
          };
        in
        {
          pythonImportsCheck = (old.pythonImportsCheck or [ ]) ++ [
            "vibe.app_server._agents_md_hooks"
          ];
          dependencies =
            map (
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
            ) (old.dependencies or [ ])
            ++ [ mistralai-vibe-harness ];
        }
      );
  })
]
