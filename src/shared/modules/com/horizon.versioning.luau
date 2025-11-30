local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rbus = require(ReplicatedStorage.Shared.rbus)

local VERSION = "v0.0.1"

return {
    name = "com.horizon.versioning",

    builder = rbus.new("com.horizon.versioning")
        :method("version", function()
            return VERSION
        end)
        :method("roblox-version", function()
            return version()
        end)
        :method("publish", function()
            return game.PlaceVersion
        end)
}
