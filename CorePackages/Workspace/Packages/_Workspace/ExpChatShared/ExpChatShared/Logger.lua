local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "ExpChat")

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

logger:setContext({ prefix = "[{loggerName} ({level})] - " })
logger:addSink({
	maxLevel = logger.Levels.fromString(result.level),
	log = function(_, text, _)
		if string.match(text, result.pattern) then
			print(text)
		end
	end,
})

return logger