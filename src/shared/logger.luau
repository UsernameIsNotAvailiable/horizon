local ReplicatedStorage = game:GetService("ReplicatedStorage")
local logger = require(ReplicatedStorage.Shared.log4rblx)

export type SimpleLogger = logger.Log

local SimpleLogger = {} :: SimpleLogger
SimpleLogger.__index = SimpleLogger

function SimpleLogger.enabled(self: SimpleLogger, metadata: logger.LogMetadata) : boolean
    return true
end

function SimpleLogger.log(self: SimpleLogger, record: logger.LogRecord)
    if not self:enabled(record:metadata()) then return end

    if record:metadata().level == logger.enum.level.ERROR then
        error(
            logger.format(
                "[{}] [{}/{}]",
                record:level_str(),
                record:metadata().source.file,
                record:metadata().source.func
            )
        )
        return
    end

    if record:metadata().level == logger.enum.level.WARN then
        warn(
            logger.format(
                "[{}] [{}/{}]",
                record:level_str(),
                record:metadata().source.file,
                record:metadata().source.func
            )
        )
        return
    end

    print(
        logger.format(
            "[{}] [{}/{}]",
            record:level_str(),
            record:metadata().source.file,
            record:metadata().source.func
        )
    )
    return
end

logger.register(SimpleLogger)

return SimpleLogger
