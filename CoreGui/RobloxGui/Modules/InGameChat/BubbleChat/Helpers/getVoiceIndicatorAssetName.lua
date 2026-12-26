local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local getFFlagEnableShimmeringIconLegacyChatService = require(Modules.Flags.getFFlagEnableShimmeringIconLegacyChatService)

return function(kind, p: number, p2: string): string
	if getFFlagEnableShimmeringIconLegacyChatService() and kind == "Connecting" then
		return "icons/controls/voice/" .. p2 .. "_0_dark"
	end

	if kind == "Muted" or kind == "LOCAL_MUTED" then
		return "icons/controls/voice/" .. p2 .. "_off_light"
	elseif kind == "Inactive" or kind == "Connecting" then
		return "icons/controls/voice/" .. p2 .. "_0_light"
	elseif kind == "Talking" then
		return "icons/controls/voice/" .. p2 .. "_" .. tostring(math.floor(p * 5 + 0.5) * 20) .. "_light"
	end
	return "icons/controls/voice/" .. p2 .. "_error_light"
end