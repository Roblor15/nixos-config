{
  pkgs,
  inputs,
  variants,
  osConfig,
  ...
}:
{
  programs.opencode = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode;

    settings = {
      model = "strata/strata";
      provider.strata = {
        npm = "@ai-sdk/openai-compatible";
        name = "Strata";
        options = {
          baseURL = "http://${
            if (variants.hostName == "roblor-desktop") then "127.0.0.1" else "roblor-desktop"
          }:47831/v1";
          apiKey = "{file:${osConfig.age.secrets.ai_key.path}}";
        };
        models.strata = {
          name = "Qwen4 35B A3B";
          limit = {
            context = 131072;
          };
        };
      };
    };
  };
}
