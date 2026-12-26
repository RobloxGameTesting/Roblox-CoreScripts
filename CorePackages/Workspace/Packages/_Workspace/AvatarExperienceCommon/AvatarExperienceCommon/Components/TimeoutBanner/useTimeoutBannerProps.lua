local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local getTimeoutStatusStore = require(AvatarExperienceCommon.Stores.TimeoutStatusStore.getTimeoutStatusStore)
local formatTimeoutEndTime = require(AvatarExperienceCommon.Utils.formatTimeoutEndTime)
local useIsAvatarChangeTimeoutActive = require(AvatarExperienceCommon.Hooks.useIsAvatarChangeTimeoutActive)
local showAvatarChangeFeatureRestriction = require(AvatarExperienceCommon.Utils.showAvatarChangeFeatureRestriction)

local FFlagAXUseUFRForTimeoutPromptInApp = require(parent.AvatarExperienceFlags).FFlagAXUseUFRForTimeoutPromptInApp
local FFlagAXTimeoutAcknowledgementGating = require(parent.AvatarExperienceFlags).FFlagAXTimeoutAcknowledgementGating

local function useTimeoutBannerProps(props)
	local shouldFetch = if props and props.shouldFetch ~= nil then props.shouldFetch else false
	local v = not props or props.shouldNavigateOnClick == nil or props.shouldNavigateOnClick

	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState = useSignalState(timeoutStatusStore.getStatus)
	local signalState2 = useSignalState(timeoutStatusStore.getIsTimedOut)
	local navigation = useNavigation()

	React.useEffect(function()
		if shouldFetch then
			timeoutStatusStore.fetchStatus()
		end
	end, { shouldFetch, timeoutStatusStore })

	local v2 = signalState.timeoutAction and signalState.timeoutAction.endTime
		or signalState.details and signalState.details.endDate
	local time = formatTimeoutEndTime(v2)

	local localization = useLocalization({
		messageText = if time
			then { "Feature.Timeout.WarningBanner.DisabledUntilMessage", time = time }
			else "Feature.Timeout.WarningBanner.DisabledMessage",
	})

	local callback = React.useCallback(function()
		navigation.navigate(avatarScreen.TimeoutStatusPrompt)
	end, { navigation })

	local shouldShow = signalState2
	if FFlagAXTimeoutAcknowledgementGating then
		local isAvatarChangeTimeoutActive = useIsAvatarChangeTimeoutActive()
		shouldShow = signalState2 and isAvatarChangeTimeoutActive
	end
	local v3

	if FFlagAXUseUFRForTimeoutPromptInApp then
		v3 = {
			messageText = localization.messageText,
			onBannerActivated = if v then showAvatarChangeFeatureRestriction else nil,
			shouldShow = shouldShow,
		}
	else
		v3 = {
			messageText = localization.messageText,
			onBannerActivated = if v then callback else nil,
			shouldShow = shouldShow,
		}
	end

	return v3
end

return useTimeoutBannerProps