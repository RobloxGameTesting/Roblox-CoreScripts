local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local React = require(parent.React)
local CloudPlayTelemetry = require(InExperienceCloudPlay.CloudPlayTelemetry)
local RestyleSessionTelemetry = require(script.Parent.RestyleSessionTelemetry)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local RestyleTimerView = require(script.Parent.RestyleTimerView)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)
local useSecondsLeft = require(InExperienceCloudPlay.Hooks.useSecondsLeft)
local useServiceProperty = require(InExperienceCloudPlay.Hooks.useServiceProperty)

local FFlagLuaAppCloudClientRobloxRealityNameParam = require(InExperienceCloudPlay.Flags.FFlagLuaAppCloudClientRobloxRealityNameParam)

local FStringLuaAppCloudClientRobloxRealityName = require(InExperienceCloudPlay.Flags.FStringLuaAppCloudClientRobloxRealityName)

local function formatTimeLeft(secondsLeft: number): string -- 1 equivalent call inferred from this helper
	return string.format("%02d:%02d", secondsLeft // 60, secondsLeft % 60)
end

local function useRestyleTimerViewModel(data)
	local result = React.useMemo(getCloudClientService, {})
	local serviceProperty = useServiceProperty(result, "IsRobloxRealityEnvironment")
	local serviceProperty2 = useServiceProperty(result, "RobloxRealityFilterEnabled")
	local serviceProperty3 = useServiceProperty(result, "SessionTimeLimit")
	local flag = serviceProperty == true and not data.isHidden
	local secondsLeft = useSecondsLeft(
		if flag then result else nil,
		if typeof(serviceProperty3) == "number" then serviceProperty3 else nil
	)
	local isPopoverOpen, setIsPopoverOpen = React.useState(false)

	local ref = React.useRef(nil)

	local localization
	if FFlagLuaAppCloudClientRobloxRealityNameParam then
		localization = useLocalization(if flag then {
			timeLeft = "Feature.CloudClient.Label.TimeLeft",
			description = {
				"Feature.CloudClient.Description.RobloxRealityPreviewV2",
				productName = FStringLuaAppCloudClientRobloxRealityName,
			},
		} else {})
	else
		localization = useLocalization(if flag then {
			restyle = "Feature.CloudClient.Label.RobloxReality",
			timeLeft = "Feature.CloudClient.Label.TimeLeft",
			description = "Feature.CloudClient.Description.RobloxRealityPreview",
		} else {})
	end

	local onChipActivated = React.useCallback(function()
		ref.current = "chip"
		setIsPopoverOpen(function(flag)
			return not flag
		end)
	end, {})
	local onPopoverClosed = React.useCallback(function()
		ref.current = "outside"
		setIsPopoverOpen(false)
	end, {})
	local onRestyleToggled = React.useCallback(function(robloxRealityFilterEnabled: boolean)
		if result then
			result.RobloxRealityFilterEnabled = robloxRealityFilterEnabled
		end
		RestyleSessionTelemetry.toggled(robloxRealityFilterEnabled)
	end, { result })
	local onAreaChanged = data.onAreaChanged
	local onAreaChanged2 = React.useCallback(function(guiObject)
		if onAreaChanged then
			onAreaChanged("restyle-timer", guiObject.AbsolutePosition, guiObject.AbsoluteSize)
		end
	end, { onAreaChanged })

	local ref2 = React.useRef(data.onAreaRemoved)
	ref2.current = data.onAreaRemoved
	React.useEffect(function()
		if not flag then
			ref.current = "hidden"
			setIsPopoverOpen(false)
			return nil
		end
		return function()
			local current = ref2.current
			if current then
				current("restyle-timer")
			end
		end
	end, { flag })

	React.useEffect(function()
		return RestyleSessionTelemetry.mount()
	end, {})
	React.useEffect(function()
		if flag and data.isTopBarVisible ~= false then
			RestyleSessionTelemetry.chipShown()
		end
	end, { flag, data.isTopBarVisible })
	React.useEffect(function()
		if serviceProperty == true then
			RestyleSessionTelemetry.filterChanged(serviceProperty2 == true)
		end
	end, { serviceProperty, serviceProperty2 })
	React.useEffect(function()
		if isPopoverOpen then
			RestyleSessionTelemetry.popoverOpened()
		else
			RestyleSessionTelemetry.popoverClosed(ref.current or "outside")
		end
	end, { isPopoverOpen })
	React.useEffect(function()
		if secondsLeft == 0 then
			RestyleSessionTelemetry.timerExpired()
		end
	end, { secondsLeft })

	if not flag then
		return nil
	end

	return {
		text = {
			restyle = if FFlagLuaAppCloudClientRobloxRealityNameParam
				then FStringLuaAppCloudClientRobloxRealityName
				else localization.restyle,
			timeLeft = localization.timeLeft,
			description = localization.description,
		},
		timeLeft = if secondsLeft then formatTimeLeft(secondsLeft) else nil, -- inferred equivalent call
		isPopoverOpen = isPopoverOpen,
		isRestyleEnabled = serviceProperty2 == true,
		buttonSize = data.buttonSize,
		layoutOrder = data.layoutOrder,
		onChipActivated = onChipActivated,
		onPopoverClosed = onPopoverClosed,
		onRestyleToggled = onRestyleToggled,
		onAreaChanged = onAreaChanged2,
	}
end

return useRestyleTimerViewModel