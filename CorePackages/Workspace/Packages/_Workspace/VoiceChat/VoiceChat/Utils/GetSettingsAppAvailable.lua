local VoiceChat = script:FindFirstAncestor("VoiceChat")

local dependencies = require(VoiceChat.dependencies)

local SharedFlags = dependencies.SharedFlags

local default = dependencies.LinkingProtocol.LinkingProtocol.default
local settingsRoute = dependencies.LinkingProtocol.Enums.SettingsRoute

local FFlagEnableRetryForLinkingProtocolFetch = SharedFlags.FFlagEnableRetryForLinkingProtocolFetch
local FIntLinkingProtocolFetchRetries = SharedFlags.FIntLinkingProtocolFetchRetries
local FIntLinkingProtocolFetchTimeoutMS = SharedFlags.FIntLinkingProtocolFetchTimeoutMS

return function()
	local v = false
	local v2 = false

	if FFlagEnableRetryForLinkingProtocolFetch then
		for _ = 0, FIntLinkingProtocolFetchRetries do
			local thread = task.spawn(function()
				v, v2 = default:supportsSwitchToSettingsApp(settingsRoute.Microphone)
					:await()
			end)
			task.wait(FIntLinkingProtocolFetchTimeoutMS / 1000)
			task.cancel(thread)

			if v2 ~= nil then
				break
			end
		end
	else
		v, v2 = default:supportsSwitchToSettingsApp(settingsRoute.Microphone):await()
	end

	return v and v2 == true
end