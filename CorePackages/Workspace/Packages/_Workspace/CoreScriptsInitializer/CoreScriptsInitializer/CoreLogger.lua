local parent = script.Parent
local parent2 = parent.Parent

local Lumberyak = require(parent2.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "CoreLogger")

local defineFastString = game:DefineFastString("DebugLuaLogLevel", "")
local levels = logger.Levels.fromString(defineFastString)
local pattern = game:DefineFastString("DebugLuaLogPattern", "")

logger:setContext({ prefix = "[{loggerName}] - " })
logger:addSink({
	maxLevel = levels,
	log = function(_, text, _)
		if string.match(text, pattern) then
			print(text)
		end
	end,
})

return logger