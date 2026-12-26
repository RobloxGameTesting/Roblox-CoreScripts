local ScriptProfilerService = game:GetService("ScriptProfilerService")

local FFlagCoreScriptsProfilerGuardMissingNodes = require(script.Parent.Flags.FFlagCoreScriptsProfilerGuardMissingNodes)

local ProfilerDataParser = {}
ProfilerDataParser.__index = ProfilerDataParser

function ProfilerDataParser.new(p: string)
	local self = setmetatable({ _data = nil }, ProfilerDataParser)

	local success, result = pcall(function()
		return ScriptProfilerService:DeserializeJSON(p)
	end)

	if success then
		self._data = result
	else
		warn("[ProfilerDataParser] Failed to deserialize JSON:", result)
	end

	return self
end

function ProfilerDataParser:getFunctionById(key: number)
	if not self._data then
		return nil
	end
	return self._data.Functions[key]
end

function ProfilerDataParser:getNodeById(key: number)
	local data = self._data
	if not data then
		return nil
	end
	return data.Nodes[key]
end

function ProfilerDataParser:getSessionDuration()
	local data = self._data
	if not data then
		return nil
	end
	local sessionStartTime = data.SessionStartTime
	local sessionEndTime = data.SessionEndTime
	if sessionStartTime and sessionEndTime then
		return sessionEndTime - sessionStartTime
	end
	return nil
end

function ProfilerDataParser:getTotalFunctions()
	if not self._data then
		return 0
	end
	return #self._data.Functions
end

function ProfilerDataParser:getTotalNodes()
	local data = self._data
	if not data then
		return 0
	end
	return #data.Nodes
end

function ProfilerDataParser.parsePackageName(source: string?)
	if not source or source == "" then
		return "Unknown"
	end

	local result = string.match(source, "^CorePackages%.Packages%._Index%.([^%.%-]+)")
	if result then
		return result
	end

	local result2 = string.match(source, "^CorePackages%.Workspace%.Packages%._Workspace%.([^%.]+)")
	if result2 then
		return result2
	end

	if string.match(source, "^CoreGui%.RobloxGui") then
		return source:match("^CoreGui%.RobloxGui%.(.*)")
	end

	if string.match(source, "^Players%.") then
		if string.match(source, "CameraModule") then
			return "CameraModule"
		elseif string.match(source, "ControlModule") then
			return "ControlModule"
		end
		return "Players"
	end

	return "Unknown"
end

function ProfilerDataParser:getPackageStatistics()
	if not self._data then
		return {}
	end

	local result = {}
	for _, category in self._data.Categories do
		local node = self._data.Nodes[category.NodeId]
		if FFlagCoreScriptsProfilerGuardMissingNodes and (node == nil or node.Children == nil) then
			continue
		end
		for _, child in node.Children do
			local node2 = self._data.Nodes[child]

			if FFlagCoreScriptsProfilerGuardMissingNodes and (node2 == nil or node2.Children == nil) then
				continue
			end
			for k, _ in node2.Children do
				local key = tonumber(k)
				if not key then
					break
				end
				local entry = self._data.Functions[key]
				if not entry then
					break
				end
				local packageName = ProfilerDataParser.parsePackageName(entry.Source)
				if not packageName then
					break
				end
				if not result[packageName] then
					result[packageName] = { count = 0, totalDuration = 0 }
				end
				result[packageName].count += 1
				result[packageName].totalDuration += node2.TotalDuration
				break
			end
		end
	end

	return result
end

return ProfilerDataParser