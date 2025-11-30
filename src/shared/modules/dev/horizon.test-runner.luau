local ReplicatedStorage = game:GetService("ReplicatedStorage")
local log4rblx = require(ReplicatedStorage.Shared.log4rblx)
local rbus = require(ReplicatedStorage.Shared.rbus)

local info, trace, warn, debug, error, format = log4rblx.info, log4rblx.trace, log4rblx.warn, log4rblx.debug, log4rblx.error, log4rblx.format

local finished = rbus.signal()
local status = rbus.property("none")

local function test_runner(_,expected: any, name: string, func: () -> any)
    info("running a test, name='"..name.."'")

    local ok, ret = pcall(function()
        return func()
    end)

    if not ok then
        warn(format("test '{}' : failed! - error in function, return={}",name,ret))

        status:set("ERROR")
        finished:fire(ret,status)
        return
    end

    if ret ~= expected then
        warn(format("test '{}' : failed! expected '{}', got '{}'",name,expected,ret))

        status:set("FAILED")
        finished:fire(ret,status)
    end

    info(format("test '{}' : passed! - {}",name,ret))

    status:set("PASSED")
    finished:fire(ret,status)
end

return {
    name = "dev.horizon.test-runner",

    builder = rbus.new("dev.horizon.test-runner")
        :property("status", status)
        :signal("finished", finished)
        :method("run", test_runner)
}
