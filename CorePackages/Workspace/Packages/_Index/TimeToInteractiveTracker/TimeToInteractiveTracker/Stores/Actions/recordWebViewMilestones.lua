local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local result = require(TimeToInteractiveTracker.Logger):new(script.Name)
local FFlagDebugTimeToInteractiveTracker = require(TimeToInteractiveTracker.Utils.FFlagDebugTimeToInteractiveTracker)

local types = require(script.Parent.Parent.types)
local types2 = require(TimeToInteractiveTracker.Milestones.types)
local constants = require(TimeToInteractiveTracker.Milestones.constants)

return function(callback, callback2)
	return function(key: string, list)
		if #list == 0 then
			return
		end

		local entry = callback(false)[key]
		if FFlagDebugTimeToInteractiveTracker and (not entry or not entry.startTime) then
			result:warning(`called before trackStart for eventName={key}`)
		end
		if not entry or not entry.startTime then
			return
		end

		local startTime = entry.startTime
		local subphase = constants.DataProcessingCompleted.Subphase

		local function materializeSubphases(subphases)
			if subphases == nil then
				return nil
			end
			local result = {}
			for _, subphase2 in subphases do
				local timestamp = startTime + subphase2.deltaMs / 1000
				local v
				if
					subphase2.name == subphase.Decode
					or subphase2.name == subphase.DataUpdate
					or subphase2.name == subphase.TreeBuild
				then
					v = {
						name = subphase2.name,
						timestamp = timestamp,
						deltaMs = subphase2.deltaMs,
					}
				else
					v = {
						name = subphase2.name,
						timestamp = timestamp,
						deltaMs = subphase2.deltaMs,
					}
				end
				table.insert(result, v)
			end
			return result
		end

		local list2 = {}
		for _, item in list do
			table.insert(list2, {
				name = item.name,
				id = item.id,
				timestamp = startTime + item.deltaMs / 1000,
				deltaMs = item.deltaMs,
				subphases = materializeSubphases(item.subphases),
			})
		end

		callback2(function(dict)
			local entry = dict[key]
			if not entry then
				return dict
			end

			local clone = table.clone(dict)
			local clone2 = table.clone(entry)
			local clone3 = if clone2.milestones then table.clone(clone2.milestones) else {}
			for _, item in list2 do
				table.insert(clone3, item)
			end
			clone2.milestones = clone3
			clone[key] = clone2
			return clone
		end)
	end
end