local parent = script.Parent
local parent2 = parent.Parent
local Lumberyak = require(parent2.Lumberyak)

local Logger = Lumberyak.Logger
local Info = Logger.Levels.Info

local uibloxSink = {
	maxLevel = Info,
	log = function(_, message, p)
		if p.level == Logger.Levels.Error or p.level == Logger.Levels.Warning then
			warn(message)
		else
			print(message)
		end
	end,
}

local function fn(p) -- 1 equivalent call inferred from this helper
	local logger = Lumberyak.Logger.new(nil, p)
	logger:setContext({ prefix = "[{loggerName} - {level}] - " })
	logger:addSink(uibloxSink)
	return logger
end

local Logger2 = {
	uibloxSink = uibloxSink,
	setLogLevel = function(self, maxLevel: string)
		self.uibloxSink.maxLevel = maxLevel
		self:addSink(self.uibloxSink)
	end,
	enableTraceLog = function(self)
		self:setLogLevel(Logger.Levels.Trace)
	end,
}

setmetatable(Logger2, { __index = fn("UIBlox") }) -- inferred equivalent call

return Logger2