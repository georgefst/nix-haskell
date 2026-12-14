# Makes HLS always load the whole project ("multi: whole-project"), rather
# than only the components needed for the open files. With many components,
# as in obelisk projects, this works far better in editors; it also avoids
# per-file loads *building* dependency components, which can run arbitrary
# Setup hooks (e.g. a cross-compiled frontend build). That matters most for
# clients that send HLS no settings at all, such as the sandboxed agent setup
# at https://code.obsidian.systems/src/omp-config, which would otherwise get
# per-file loading with no way to configure it.
#
# The client's `componentsLoading` setting is IGNORED, not just defaulted:
# clients such as vscode-haskell always send their own declared default
# ("multi: needed-only"), so a changed server default would never reach them.
# Whole-project loading is expected to become HLS's default eventually, at
# which point this patch can go.
{ drivers ? null }: { lib, ... }: with lib;
let
  toolModules = spec:
    if isString spec then [{ version = spec; }]
    else if isList spec then spec
    else [ spec ];
in
{
  overlays = mkIf (drivers == null || elem "haskell-nix" drivers) (mkAfter [
    (final: prev:
      let tools = prev.haskell-nix.options.shell.tools; in
      optionalAttrs (tools ? haskell-language-server) {
        haskell-nix.options.shell.tools.haskell-language-server =
          toolModules tools.haskell-language-server
          ++ [{ modules = [{ packages.hls-plugin-api.patches = [ ./hls-plugin-api.patch ]; }]; }];
      })
  ]);
}
