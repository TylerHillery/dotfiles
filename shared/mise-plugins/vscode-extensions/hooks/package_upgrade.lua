local cmd = require("cmd")

local function extension_id(name)
    if not name:match("^[%w][%w%-]*%.[%w][%w%-%.]*$") then
        error("not a VS Code extension ID: " .. name)
    end
    return name
end

-- --update-extensions would update every extension, not just these.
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
