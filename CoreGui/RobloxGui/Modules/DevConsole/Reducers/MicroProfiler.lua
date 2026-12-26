local Immutable = require(script.Parent.Parent.Immutable)

local AppendRecentDumpPath = require(script.Parent.Parent.Actions.AppendRecentDumpPath)
local SetRCCProfilerState = require(script.Parent.Parent.Actions.SetRCCProfilerState)

return function(p, data)
	local v = p or {
		waitingForRecording = false,
		lastFileOutputLocation = "",
		recentDumpPaths = {},
	}

	if data.type == SetRCCProfilerState.name then
		local v2 = {
			waitingForRecording = data.waitingForRecording,
			lastFileOutputLocation = data.lastFileOutputLocation,
			recentDumpPaths = v.recentDumpPaths,
		}
		return (Immutable.JoinDictionaries(v, v2))
	elseif data.type == AppendRecentDumpPath.name then
		local v2 = {
			waitingForRecording = v.waitingForRecording,
			lastFileOutputLocation = v.lastFileOutputLocation,
			recentDumpPaths = Immutable.Append(v.recentDumpPaths, data.dumpPath),
		}
		return (Immutable.JoinDictionaries(v, v2))
	end

	return v
end