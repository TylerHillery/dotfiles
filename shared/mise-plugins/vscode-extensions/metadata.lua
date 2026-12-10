-- mise package manager plugin for VS Code extensions, so they show up in
-- `mise bootstrap packages status` and install with `mise bootstrap` like
-- other packages. Declared in mise.toml as "vscode:<publisher.name>".
-- Based on https://mise.jdx.dev/package-plugin-development.html.
PLUGIN = {
    name = "vscode-extensions",
    version = "0.1.0",
    description = "Manage VS Code extensions with the code command",
}
