local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Types = require(ProfilePlatform.Components.CTARow.Types)

local Foundation = require(parent.Foundation)
local IconName = Foundation.Enums.IconName
local ButtonVariant = Foundation.Enums.ButtonVariant

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffectOnce = RoactUtils.Hooks.useEffectOnce

local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useProfileActions = require(ProfilePlatform.Hooks.useProfileActions)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local Enums = require(ProfilePlatform.Common.Enums)

local FFlagEnableProfilePlatformDisabledActions = require(parent.SharedFlags).FFlagEnableProfilePlatformDisabledActions
local FFlagEnableCommunityVerificationModal = require(ProfilePlatform.Flags.FFlagEnableCommunityVerificationModal)

local FFlagPortEnableCommunityVerificationModal = require(ProfilePlatform.Flags.FFlagPortEnableCommunityVerificationModal)

local FFlagEnableProfilePlatformDisabledReasonText = require(ProfilePlatform.Flags.FFlagEnableProfilePlatformDisabledReasonText)
local FFlagProfilePlatformAddCurrentlyPlaying = require(ProfilePlatform.Flags.FFlagProfilePlatformAddCurrentlyPlaying)
local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor

local presenceStore = require(parent.DataHydration).Presence.PresenceStore.get()

local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)

local function profileMenuItemFromResolvedAction(id, data, profileType)
	local onActivated = data.onActivated[profileType]
	if not onActivated then
		warn("profileMenuItemFromResolvedAction: action not available for profile type", id, profileType)
		return nil
	end
	return {
		id = id,
		displayValue = { icon = data.icon, text = data.text },
		onActivated = onActivated,
		isDisabled = data.isDisabled,
	}
end

local function contextualMenuItemsFromJsonActions(options, profileActions, profileType)
	local result = {}
	for _, option in ipairs(options or {}) do
		local v = { items = {} }
		local option2 = if type(option) == "table" then option else { option }
		for _, id in ipairs(option2) do
			local profileAction = profileActions[id]
			if profileAction then
				local item = profileMenuItemFromResolvedAction(id, profileAction, profileType)
				if item then
					table.insert(v.items, item)
				end
			end
		end
		if #v.items > 0 then
			table.insert(result, v)
		end
	end
	return result
end

local function hasJoinExperience(buttons): boolean
	for _, button in buttons do
		if button.type == Enums.ProfileActions.JoinExperience then
			return true
		end
		if FFlagJoinabilityCTARefactor and button.type == Enums.ProfileActions.PlayExperience then
			return true
		end
	end
	return false
end

local function useMapJsonToButtonList(value: string)
	local dispatch = useDispatch()
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.Actions) or {}

	local profileActions = useProfileActions(Enums.ButtonSurface.Actions)
	local profileType = useProfileWrapperContext().profileType
	local profileAnalyticsContext = useProfileAnalyticsContext()

	if FFlagProfilePlatformAddCurrentlyPlaying then
		React.useEffect(function()
			if profileJsonComponent.buttons and hasJoinExperience(profileJsonComponent.buttons) then
				presenceStore.RefreshPresenceByUserId(value)
			end
		end, { profileJsonComponent.buttons, dispatch, value })
	else
		useEffectOnce(function()
			presenceStore.RefreshPresenceByUserId(value)
		end, profileJsonComponent.buttons ~= nil and hasJoinExperience(profileJsonComponent.buttons) and true)
	end

	local result = React.useMemo(function()
		local result = {}

		for _, button in ipairs(profileJsonComponent.buttons or {}) do
			local profileAction = profileActions[button.type]
			if not profileAction then
				warn("useMapJsonToButtonList: unrecognized action type", button.type)
			else
				local clone = table.clone(profileAction)
				local contextualMenuItems = contextualMenuItemsFromJsonActions(
					button.subActions,
					profileActions,
					profileType
				)

				if FFlagEnableProfilePlatformDisabledActions and button.disabledReason then
					if
						FFlagEnableCommunityVerificationModal
						and button.type == Enums.ProfileActions.JoinCommunity
						and (
							button.disabledReason == Enums.DisabledReasons.InsufficientVerificationLevelLow
							or button.disabledReason == Enums.DisabledReasons.InsufficientVerificationLevelMedium
							or button.disabledReason == Enums.DisabledReasons.InsufficientVerificationLevelHigh
						)
					then
						if FFlagEnableCommunityVerificationModal and FFlagPortEnableCommunityVerificationModal then
							clone.icon = IconName.LockClosed
						else
							clone.icon = nil
						end

						clone.onActivated = {
							[profileType] = function()
								local v = {
									name = Enums.Screens.CommunityVerificationModal,
									extraProps = { disabledReason = button.disabledReason },
								}
								if FFlagSignalsNavP3Dispatch then
									return navigationCommands.down(navigationCommands.fromLegacyPage(v))
								end
								return dispatch(NavigateDown(v))
							end,
						}
					else
						clone.isDisabled = true
						if FFlagEnableProfilePlatformDisabledReasonText then
							clone.disabledReason = button.disabledReason
						else
							clone.disabledReason = nil
						end
					end
				end

				local buttonStyle
				if #result == 0 and not clone.isDisabled then
					buttonStyle = clone.variant or ButtonVariant.Emphasis
				else
					buttonStyle = ButtonVariant.Standard
				end

				local menuItem = profileMenuItemFromResolvedAction(button.type, clone, profileType)
				if menuItem then
					local v = {
						contextualMenuItems = contextualMenuItems,
						menuItem = menuItem,
						buttonStyle = buttonStyle,
						isLoading = clone.isLoading,
						disabledReason = clone.disabledReason,
					}
					table.insert(result, v)
				end
			end
		end
		local contextualMenuItems = contextualMenuItemsFromJsonActions(
			profileJsonComponent.contextual,
			profileActions,
			profileType
		)
		if #contextualMenuItems > 0 then
			table.insert(result, {
				menuItem = {
					id = Enums.ProfileActions.ContextualOverflow,
					displayValue = { icon = IconName.ThreeDotsHorizontal },
					onActivated = function()
						profileAnalyticsContext.fireAnalyticsEvent(EventNames.ContextualMenuButton)
					end,
				},
				contextualMenuItems = contextualMenuItems,
				buttonStyle = ButtonVariant.Standard,
			})
		end

		return result
	end, {
		profileJsonComponent.buttons,
		profileJsonComponent.contextual,
		profileActions,
		dispatch,
		profileType,
		profileAnalyticsContext,
	})

	return result
end

return useMapJsonToButtonList