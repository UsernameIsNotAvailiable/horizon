local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rbus = require(ReplicatedStorage.Shared.rbus)

return {
    name = "org.rbus.peer",

    builder = rbus.new("org.rbus.peer")
        :property("running", rbus.property(true))
        :method("conn_test",function()
            return true
        end)
}
