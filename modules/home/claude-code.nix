# Claude Code et ses serveurs MCP (déclaratifs).
{ pkgs, ... }:
{
  programs.claude-code = {
    enable = true;
    mcpServers = {
      # Recherche dans nixpkgs, options NixOS / Home Manager, etc.
      nixos = {
        type = "stdio";
        command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
      };
    };
  };
}
