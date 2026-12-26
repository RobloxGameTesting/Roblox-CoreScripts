local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function getGroupsTransitionConfig()
	if UserGameSettings.ReducedMotion then
		return {
			transitionSpec = {
				frequency = 1_000_000,
				dampingRatio = 1,
			},
		}
	end

	return {}
end

return getGroupsTransitionConfig