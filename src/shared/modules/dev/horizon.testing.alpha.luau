local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rbus = require(ReplicatedStorage.Shared.rbus)

return {
    name = "dev.horizon.testing.alpha",

    builder = rbus.new("dev.horizon.testing.alpha")
        :property("status", rbus.property("pending"))
        :signal("finished", rbus.signal())
}
