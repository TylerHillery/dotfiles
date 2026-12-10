local cmd = require("cmd")

-- Only called by `mise bootstrap packages prune --manager vscode`, for
-- extensions mise installed and no config declares any more.
function PLUGIN:PackageUninstall(ctx)
    for _, pkg in ipairs(ctx.packages) do
        if not pkg.name:match("^[%w][%w%-]*%.[%w][%w%-%.]*$") then
            error("not a VS Code extension ID: " .. pkg.name)
        end
        cmd.exec("code --uninstall-extension " .. pkg.name)
    end
end
