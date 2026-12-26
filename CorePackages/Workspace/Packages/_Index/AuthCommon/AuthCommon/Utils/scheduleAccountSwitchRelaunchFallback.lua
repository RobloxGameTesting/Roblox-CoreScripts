local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)

local GetFIntAccountSwitchRelaunchFallbackSeconds = SharedFlags.GetFIntAccountSwitchRelaunchFallbackSeconds

local function scheduleAccountSwitchRelaunchFallback(callback, options)
	local options2 = options or {}
	return (options2.delay or Promise.delay)(GetFIntAccountSwitchRelaunchFallbackSeconds()):andThen(function()
		callback()
	end)
end

return scheduleAccountSwitchRelaunchFallback