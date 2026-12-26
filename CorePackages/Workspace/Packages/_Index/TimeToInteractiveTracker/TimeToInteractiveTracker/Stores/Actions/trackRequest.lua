local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local result = require(TimeToInteractiveTracker.Logger):new(script.Name)
local FFlagDebugTimeToInteractiveTracker = require(TimeToInteractiveTracker.Utils.FFlagDebugTimeToInteractiveTracker)

local FFlagTimeToInteractiveTrackerWarningsRequireDebug = require(TimeToInteractiveTracker.Utils.FFlagTimeToInteractiveTrackerWarningsRequireDebug)

local types = require(script.Parent.Parent.types)

local now = require(TimeToInteractiveTracker.Utils.now)
local Util = require(TimeToInteractiveTracker.Utils.Util)

return function(callback, callback2)
	return function(key: string, p, name: string)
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

		local v = {
			name = name,
			timestamp = timestamp,
			deltaMs = (timestamp - entry.startTime) * 1000,
		}

		callback2(function(dict)
			local entry = dict[key]
			if not entry or not entry.milestones then
				return dict
			end

			local lastMilestoneIndex = Util.findLastMilestoneIndex(entry.milestones, p)
			if not lastMilestoneIndex then
				if FFlagTimeToInteractiveTrackerWarningsRequireDebug then
					if FFlagDebugTimeToInteractiveTracker then
						result:warning(`no milestone "{p}" found for eventName={key}`)
					end
				else
					result:warning(`no milestone "{p}" found for eventName={key}`)
				end
				return dict
			end

			local clone = table.clone(dict)
			local clone2 = table.clone(entry)
			local clone3 = table.clone(entry.milestones)
			local clone4 = table.clone(clone3[lastMilestoneIndex])

			local clone5 = if clone4.requests then table.clone(clone4.requests) else {}
			table.insert(clone5, v)
			clone4.requests = clone5

			clone3[lastMilestoneIndex] = clone4
			clone2.milestones = clone3
			clone[key] = clone2
			return clone
		end)
	end
end