local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local result = require(TimeToInteractiveTracker.Logger):new(script.Name)
local FFlagDebugTimeToInteractiveTracker = require(TimeToInteractiveTracker.Utils.FFlagDebugTimeToInteractiveTracker)

local FFlagTimeToInteractiveTrackerWarningsRequireDebug = require(TimeToInteractiveTracker.Utils.FFlagTimeToInteractiveTrackerWarningsRequireDebug)

local types = require(script.Parent.Parent.types)

local now = require(TimeToInteractiveTracker.Utils.now)
local getMemoryMb = require(TimeToInteractiveTracker.Utils.getMemoryMb)
local FFlagTTITrackerMemoryTracking = require(TimeToInteractiveTracker.Utils.FFlagTTITrackerMemoryTracking)

return function(callback, callback2)
	return function(key: string, name, p)
		local timestamp = now()
		local entry = callback(false)[key]

		if not entry or not entry.startTime then
			if FFlagTimeToInteractiveTrackerWarningsRequireDebug then
				if FFlagDebugTimeToInteractiveTracker then
					result:warning(`called before trackStart for eventName={key}`)
				end
			else
				result:warning(`called before trackStart for eventName={key}`)
			end
			return
		end

		local deltaMs = (timestamp - entry.startTime) * 1000

		local memoryMb = if FFlagTTITrackerMemoryTracking then getMemoryMb() else nil

		local v = {
			name = name,
			id = if p then p.id else nil,
			timestamp = timestamp,
			deltaMs = deltaMs,
			totalMemoryMB = if memoryMb then memoryMb.totalMemoryMB else nil,
			luaHeapMB = if memoryMb then memoryMb.luaHeapMB else nil,
		}

		callback2(function(dict)
			local entry = dict[key]
			if not entry then
				return dict
			end

			local clone = table.clone(dict)
			local clone2 = table.clone(entry)
			local clone3 = if clone2.milestones then table.clone(clone2.milestones) else {}
			table.insert(clone3, v)
			clone2.milestones = clone3

			clone[key] = clone2
			return clone
		end)
	end
end