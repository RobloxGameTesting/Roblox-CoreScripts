local SessionService = game:GetService("SessionService")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local ButtonSize = Foundation.Enums.ButtonSize
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local getTimeoutStatusStore = AvatarExperienceCommon.Stores.getTimeoutStatusStore

local function SwitchAvatarButton(props)
	local signalState = SignalsReact.useSignalState(getAvatarSwitcherStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getIsSwitching)
	local signalState3 = SignalsReact.useSignalState(signalState.getSelectedOutfitId)
	local signalState4 = SignalsReact.useSignalState(signalState.getSelectedOutfitDetails)

	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState5 = SignalsReact.useSignalState(timeoutStatusStore.getIsTimedOut)

	local localization = useLocalization({ buttonText = "Feature.AvatarSwitcher.Action.Continue" })

	local isLoading = signalState2 or signalState3 ~= nil and signalState4 == nil
	local isDisabled = isLoading or signalState3 == nil or signalState5
	local ref = React.useRef(nil)

	React.useEffect(function()
		task.delay(0, function()
			addUnifiedEventLogging(ref, {
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
				surface = UnifiedLoggingSurface.IN_EXPERIENCE_AVATAR_SWITCHER,
				elementName = "SWITCH_AVATAR_BUTTON",
			}, { sessionTagName = SessionService:GetSessionTag("level2a") })
		end)
	end, {})

	return (React.createElement(Foundation.Button, {
		text = localization.buttonText,
		size = ButtonSize.Small,
		variant = if isDisabled then ButtonVariant.Standard else ButtonVariant.Emphasis,
		fillBehavior = FillBehavior.Fill,
		onActivated = props.onActivated,
		isLoading = isLoading,
		isDisabled = isDisabled,
		ref = ref,
	}))
end

return SwitchAvatarButton