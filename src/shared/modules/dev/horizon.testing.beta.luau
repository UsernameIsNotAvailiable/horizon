local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rbus = require(ReplicatedStorage.Shared.rbus)

return {
    name = "dev.horizon.testing.beta",

    builder = rbus.new("dev.horizon.testing.beta")
        :property("status", rbus.property("pending"))
        :signal("finished", rbus.signal())
}
