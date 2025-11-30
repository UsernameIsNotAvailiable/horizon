local ReplicatedStorage = game:GetService("ReplicatedStorage")
local logger = require(ReplicatedStorage.Shared.log4rblx)
local enum = logger.enum

type Logger = logger.Log

local Logger = {} :: Logger
Logger.__index = Logger

function Logger.enabled(self: Logger, metadata: logger.LogMetadata) : boolean
    return true
end

local function padRight(str: string, len: number): string
    local needed = len - #str
    if needed > 0 then
        return str .. string.rep(" ", needed)
    end
    return str
end

function Logger.log(self: Logger, record: logger.LogRecord)
    if not self:enabled(record:metadata()) then return end
    
    local msg = record.message
    local func = record:metadata().source.func
    local level = record:metadata().level
    local level_str = padRight(record:level_str(), 5)
    
    local format = logger.format(
        "[{}] {}: {}",
        level_str,
        func,
        msg
    )

    if level == enum.level.WARN then
        warn(format)
    end
    if level == enum.level.ERROR then
        warn(format)
    end
    if level == enum.level.DEBUG
        or enum.level.TRACE
        or enum.level.INFO
    then
        print(format)
    end
end

return Logger
