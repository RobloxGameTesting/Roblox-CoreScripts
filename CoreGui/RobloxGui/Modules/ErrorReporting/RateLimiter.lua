local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")

local t = require(CorePackages.Packages.t)

local strictInterface = t.strictInterface({
	period = t.number,
	threshold = t.number,
	processInterval = t.number,
})

local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new(data)
	assert(strictInterface(data))

	return setmetatable({
		_period = data.period,
		_threshold = data.threshold,
		_processInterval = data.processInterval,
		_lastProcessed = 0,
		_counts = {},
		_lastOccurrences = {},
	}, RateLimiter)
end

function RateLimiter:increment(key, lastOccurrence)
	lastOccurrence = lastOccurrence or os.clock()
	self._lastOccurrences[key] = lastOccurrence

	if self._counts[key] == nil then
		self._counts[key] = 1
	else
		self._counts[key] += 1
	end
end

function RateLimiter:isRateLimited(key): boolean
	local count = self._counts[key]
	return count ~= nil and count > self._threshold
end

function RateLimiter:startDecrementClock()
	self._decrementConnection = RunService.Heartbeat:Connect(function()
		self:stepDecrementClock(os.clock())
	end)
end

function RateLimiter:stepDecrementClock(lastProcessed)
	if lastProcessed - self._lastProcessed > self._processInterval then
		for k, lastOccurrence in pairs(self._lastOccurrences) do
			if lastProcessed - lastOccurrence > self._period then
				self._counts[k] -= 1

				if self._counts[k] <= 0 then
					self._counts[k] = nil
					self._lastOccurrences[k] = nil
				end
			end
		end

		self._lastProcessed = lastProcessed
	end
end

return RateLimiter