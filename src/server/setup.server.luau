local ReplicatedStorage = game:GetService("ReplicatedStorage")
local log4rblx = require(ReplicatedStorage.Shared.log4rblx)
local logger = require(ReplicatedStorage.Shared.logger)
local loader = require(ReplicatedStorage.Shared.loader)
local rbus = require(ReplicatedStorage.Shared.rbus)

log4rblx.register(logger)
        .set_max_log_level(log4rblx.enum.level.TRACE)

local info, trace, warn, debug, error = log4rblx.info, log4rblx.trace, log4rblx.warn, log4rblx.debug, log4rblx.error

local function server_startup()
    info("calling loader()")
    loader(ReplicatedStorage.Shared.modules)
end

trace("calling server_startup()")
server_startup()

print(rbus.registry.get_all())

task.wait(1)

local function test()
    rbus.get_wrapper("org.rbus.registry")
        :call("pretty-print")
end

test()
