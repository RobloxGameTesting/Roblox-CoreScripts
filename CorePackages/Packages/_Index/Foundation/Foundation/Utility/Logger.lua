local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Lumberyak = require(parent.Lumberyak)

local Logger = Lumberyak.Logger
local Info = Logger.Levels.Info

local foundationSink = {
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
	logger:addSink(foundationSink)
	return logger
end

local Logger2 = {
	foundationSink = foundationSink,
	setLogLevel = function(self, maxLevel: string)
		self.foundationSink.maxLevel = maxLevel
		self:addSink(self.foundationSink)
	end,
	enableTraceLog = function(self)
		self:setLogLevel(Logger.Levels.Trace)
	end,
}

setmetatable(Logger2, { __index = fn("Foundation") }) -- inferred equivalent call

return Logger2