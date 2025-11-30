local ReplicatedStorage = game:GetService("ReplicatedStorage")
local rbus = require(ReplicatedStorage.Shared.rbus)
local registry = require(ReplicatedStorage.Shared.rbus.registry)

return {
    name = "org.rbus.registry",

    builder = rbus.new("org.rbus.registry")
        :method("get", function(_,name: string)
            return registry.get(name)
        end)
        :method("get_all", function(_)
            return registry.get_all()
        end)
        :method("register", function(_,f)
            return registry.register(f)
        end)
        :method("pretty-print", function(_)
            return registry.pretty_print()
        end)
}
