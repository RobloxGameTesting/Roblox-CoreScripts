local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TransientUIOverlay = require(parent.TransientUIOverlay)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)
local useSecondsLeft = require(InExperienceCloudPlay.Hooks.useSecondsLeft)
local useServiceProperty = require(InExperienceCloudPlay.Hooks.useServiceProperty)
local FFlagLuaAppCloudClientRobloxRealityNameParam = require(InExperienceCloudPlay.Flags.FFlagLuaAppCloudClientRobloxRealityNameParam)
local FStringLuaAppCloudClientRobloxRealityName = require(InExperienceCloudPlay.Flags.FStringLuaAppCloudClientRobloxRealityName)

local function RestyleTimeLimitSnackbar()
	local result = React.useMemo(getCloudClientService, {})
	local flag = useServiceProperty(result, "IsRobloxRealityEnvironment") == true
	local serviceProperty = useServiceProperty(result, "SessionTimeLimit")
	local secondsLeft = useSecondsLeft(
		if flag then result else nil,
		if typeof(serviceProperty) == "number" then serviceProperty else nil
	)
	local ref = React.useRef(false)

	local localization = if FFlagLuaAppCloudClientRobloxRealityNameParam
		then useLocalization({
			title = {
				"Feature.CloudClient.Label.RobloxRealityEndingSoonV2",
				productName = FStringLuaAppCloudClientRobloxRealityName,
			},
		})
		else useLocalization({ title = "Feature.CloudClient.Label.RobloxRealityEndingSoon" })

	local flag2 = secondsLeft ~= nil and secondsLeft > 0 and secondsLeft <= 60
	React.useEffect(function()
		if flag2 and not ref.current then
			ref.current = true
			TransientUIOverlay.displaySnackbar({
				kind = "snackbar",
				title = localization.title,
			}, 7)
		end
	end, { flag2, localization.title })

	return nil
end

return RestyleTimeLimitSnackbar