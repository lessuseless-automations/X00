# Project only the MCP contribution. Service and registry ownership stay local.
{ inputs ? {}, command ? null, enabled ? true }:
if !enabled then {} else
let
  lib = (import (inputs.nixpkgs + "/lib"));
  modules = inputs.vix + "/yen-modules";
  ctx = { inherit lib inputs yen; };
  yen = (import inputs.yen) // {
    helpers = (import (modules + "/helpers.nix") ctx).yen.helpers // schema.helpers;
  };
  schema = (import (modules + "/ai/schema.nix") ctx).yen;
  role = (import (modules + "/ai/gebed.nix") ctx).yen.kits.ai-gebed.roles.user;
  contributions = schema.kinds.user.sinks.ai-mcp.reduce [ { value = role.ai-mcp; } ];
  # The local command replaces the lazy package lookup before evaluation.
  server = (yen.helpers.evalAiMcp { pkgs = {}; } contributions.value).gebed;
in
assert contributions.errors == [];
assert server.type == "stdio" && server.args == [ "mcp" ];
assert builtins.isString command && lib.hasPrefix "/" command;
{ gebed = server // { inherit command; }; }
