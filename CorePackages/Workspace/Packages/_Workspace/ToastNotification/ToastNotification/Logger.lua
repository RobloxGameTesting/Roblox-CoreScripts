local parent = script.Parent

local dependencies = require(parent.dependencies)

local Lumberyak = dependencies.Lumberyak
local logger = Lumberyak.Logger

local maxLevel = game:DefineFastString("ToastNotificationEventLoggingLevel", Lumberyak.Logger.Levels.Warning)

local object = logger.new(nil, "ToastNotification")

object:setContext({ prefix = "[ToastNotification] - " })
object:addSink({
	maxLevel = maxLevel,
	log = function(_, p, _)
		print(p)
	end,
})

return object