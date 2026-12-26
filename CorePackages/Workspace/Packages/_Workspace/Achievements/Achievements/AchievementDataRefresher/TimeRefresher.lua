local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local Logger = require(Achievements.Logger)
local Signal = require(parent.Signal)

local TimeRefresher = {}

function TimeRefresher.init(self, fireDataChanged, intervalInSec: number)
	self.fireDataChanged = fireDataChanged
	self.intervalInSec = intervalInSec
end

function TimeRefresher.start(self)
	self.timerId = setInterval(self.check, self.intervalInSec * 1000, self)
	self.startTime = os.time()
end

function TimeRefresher.check(self)
	if self.startTime then
		local elapsed = os.time() - self.startTime
		self.fireDataChanged(elapsed)
	else
		Logger:error("No recorded start time")
	end
end

function TimeRefresher.stop(self)
	if self.timerId then
		clearInterval(self.timerId)
		self.startTime = nil
	end
end

return TimeRefresher