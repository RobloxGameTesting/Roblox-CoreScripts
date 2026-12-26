local HttpService = game:GetService("HttpService")

local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local types = require(TimeToInteractiveTracker.Stores.types)

local types2 = require(TimeToInteractiveTracker.Milestones.types)

local FFlagTTITrackerMemoryTracking = require(script.Parent.FFlagTTITrackerMemoryTracking)

local constants = require(TimeToInteractiveTracker.Milestones.constants)

local set = {}
local set2 = {}
for _, constant in constants do
	if type(constant) == "string" then
		set[constant] = true
	else
		set[constant.Name] = true
		for _, key in constant.Subphase do
			set2[key] = true
		end
	end
end

local function sanitizeIdSegment(id: string): string -- 1 equivalent call inferred from this helper
	return id:gsub("[^%w_%-]", "_"):sub(1, 40)
end

local Util = {}

function Util.findLastMilestoneIndex(list, name): number?
	for i = #list, 1, -1 do
		if list[i].name == name then
			return i
		end
	end
	return nil
end

function Util.deepCloneMilestones(p)
	local clone = table.clone(p)
	for k, v in clone do
		local clone2 = table.clone(v)
		if clone2.subphases then
			local clone3 = table.clone(clone2.subphases)
			for k2, v2 in clone3 do
				clone3[k2] = table.clone(v2)
			end
			clone2.subphases = clone3
		end
		if clone2.requests then
			local clone3 = table.clone(clone2.requests)
			for k2, v2 in clone3 do
				clone3[k2] = table.clone(v2)
			end
			clone2.requests = clone3
		end
		clone[k] = clone2
	end
	return clone
end

function Util.encodeMilestonesJSON(value)
	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	return if success then result else nil
end

function Util.milestonesToProto(items)
	local states = {}

	for _, item in items do
		local state = {
			name = item.name,
			timestamp_seconds = item.timestamp,
			delta_ms = item.deltaMs,
			total_memory_mb = item.totalMemoryMB,
			lua_heap_mb = item.luaHeapMB,
		}
		if item.id then
			state.id = item.id
		end
		if item.subphases then
			local subphases = {}
			for _, subphase in item.subphases do
				table.insert(subphases, {
					name = subphase.name,
					timestamp_seconds = subphase.timestamp,
					delta_ms = subphase.deltaMs or 0,
				})
			end
			state.subphases = subphases
		end
		if item.requests then
			local requests = {}
			for _, request in item.requests do
				table.insert(requests, {
					name = request.name,
					timestamp_seconds = request.timestamp,
					delta_ms = request.deltaMs or 0,
				})
			end
			state.requests = requests
		end
		table.insert(states, state)
	end
	return states
end

function Util.generateMilestoneStats(p: string, items)
	local milestoneStats = {}

	for _, item in items do
		local v = if item.id then item.name .. "__" .. item.id else item.name
		local eventName = p .. "_" .. v

		local milestoneStat = {
			eventName = eventName,
			deltaMs = item.deltaMs,
		}
		if FFlagTTITrackerMemoryTracking then
			milestoneStat.totalMemoryMB = item.totalMemoryMB
			milestoneStat.luaHeapMB = item.luaHeapMB
		end
		table.insert(milestoneStats, milestoneStat)

		if item.subphases then
			for _, subphase in item.subphases do
				table.insert(milestoneStats, {
					eventName = eventName .. "_sp_" .. subphase.name,
					deltaMs = subphase.deltaMs or 0,
				})
			end
		end

		if item.requests then
			for _, request in item.requests do
				table.insert(milestoneStats, {
					eventName = eventName .. "_rq_" .. request.name,
					deltaMs = request.deltaMs or 0,
				})
			end
		end
	end

	return milestoneStats
end

function Util.milestonesToPointsFields(items)
	local result = {}

	for _, item in items do
		if not set[item.name] then
			continue
		end
		local text = if item.id ~= nil and item.id ~= "" then "__" .. sanitizeIdSegment(item.id) else "" -- inferred equivalent call
		local text2 = "ms_" .. item.name .. text
		result[text2] = item.deltaMs
		if FFlagTTITrackerMemoryTracking then
			if item.totalMemoryMB then
				result[text2 .. "_total_memory_mb"] = item.totalMemoryMB
			end
			if item.luaHeapMB then
				result[text2 .. "_lua_heap_mb"] = item.luaHeapMB
			end
		end
		if item.subphases then
			for _, subphase in item.subphases do
				if set2[subphase.name] then
					result[text2 .. "_sp_" .. subphase.name] = subphase.deltaMs or 0
				end
			end
		end
	end
	return result
end

return Util