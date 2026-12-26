local AssetFavorites = script:FindFirstAncestor("AssetFavorites")

local Lumberyak = require(AssetFavorites.Parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "AssetFavorites")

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