local cmd = require("cmd")

local function extension_id(name)
    if not name:match("^[%w][%w%-]*%.[%w][%w%-%.]*$") then
        error("not a VS Code extension ID: " .. name)
    end
    return name
end

-- `code --update-extensions` would update every extension, so reinstall each
-- requested one with --force, which moves it to the latest version.
function PLUGIN:PackageUpgrade(ctx)
    for _, pkg in ipairs(ctx.packages) do
        local id = extension_id(pkg.name)
        if ctx.dry_run then
            print("would upgrade " .. id)
        else
            cmd.exec("code --install-extension " .. id .. " --force")
        end
    end
end
