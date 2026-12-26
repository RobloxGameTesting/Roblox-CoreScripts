local Tracker = {}
Tracker.__index = Tracker

function Tracker.new()
	local self = { trackers = {} }
	return setmetatable(self, Tracker)
end

function Tracker:toggle(key: string)
	self[key] = not self[key]
	return self[key]
end

function Tracker:set(key: string, tracker)
	self.trackers[key] = tracker
end

function Tracker:get(key: string)
	return self.trackers[key]
end

function Tracker:reset(key: string)
	self.trackers[key] = nil
end

function Tracker:startTime(key: string)
	self.trackers[key] = DateTime.now().UnixTimestampMillis
end

function Tracker:finishTime(key: string)
	if self.trackers[key] then
		local elapsed = DateTime.now().UnixTimestampMillis - self.trackers[key]
		self.trackers[key] = 0
		return elapsed
	end
	return 0
end

return Tracker