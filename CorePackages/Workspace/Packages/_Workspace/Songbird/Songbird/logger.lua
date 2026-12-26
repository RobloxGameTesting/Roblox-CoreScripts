local Songbird = script:FindFirstAncestor("Songbird")

local Lumberyak = require(Songbird.Parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "Songbird")

local success, result = pcall(function()
	return {
		level = game:DefineFastString("DebugLuaLogLevel", ""),
		pattern = game:DefineFastString("DebugLuaLogPattern", ""),
	}
end)

if not success then
	result = {
		level = "debug",
		pattern = "",
	}
end

logger:setContext({ prefix = "[{loggerName} - {level}] - " })
logger:addSink({
	maxLevel = logger.Levels.fromString(result.level),
	log = function(_, text, _)
		if text:match(result.pattern) then
			print(text)
		end
	end,
})

return logger