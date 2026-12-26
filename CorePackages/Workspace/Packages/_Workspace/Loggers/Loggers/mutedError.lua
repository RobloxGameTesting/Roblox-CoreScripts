local parent = script:FindFirstAncestor("Loggers").Parent

local RobloxAppEvents = require(parent.RobloxAppEvents)
local fFlagDebugUnmuteLuaErrors = require(parent.SharedFlags).Debug.FFlagDebugUnmuteLuaErrors

local function IsRunningInStudio(): boolean -- 1 equivalent call inferred from this helper
	return game:GetService("RunService"):IsStudio()
end

return function(message: string, p)
	if type(message) ~= "string" then
		warn("mutedError: errorMessage should be a string!")

		local success = pcall(function()
			message = tostring(message)
		end)

		if not success then
			message = "mutedError"
		end
	end

	if fFlagDebugUnmuteLuaErrors or IsRunningInStudio() or _G.__TESTEZ_RUNNING_TEST__ then -- inferred equivalent call
		error(message)
	else
		if type(p) == "table" and type(p.stacks) == "table" then
			table.insert(p.stacks, debug.traceback())
		end
		RobloxAppEvents.ReportMutedError:fire(message, debug.traceback(), script, p)
	end
end