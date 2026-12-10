local cmd = require("cmd")

-- Extension IDs are spliced into the command (sh -c on Unix, cmd /C on
-- Windows, which quote differently), so only allow publisher.name characters.
local function extension_id(name)
    if not name:match("^[%w][%w%-]*%.[%w][%w%-%.]*$") then
        error("not a VS Code extension ID: " .. name)
    end
    return name
end

function PLUGIN:PackageInstall(ctx)
    for _, pkg in ipairs(ctx.packages) do
        local id = extension_id(pkg.name)
        if ctx.dry_run then
            print("would install " .. id)
        else
            cmd.exec("code --install-extension " .. id)
        end
    end
end
