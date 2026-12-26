local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local useSignalState = require(parent.SignalsReact).useSignalState

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2
local Constants = require(AvatarExperienceCatalog.Constants)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AXPartialPageModal = AvatarExperienceCommon.Components.AXPartialPageModal
local getTimeoutStatusStore = AvatarExperienceCommon.Stores.getTimeoutStatusStore
local formatTimeoutEndTime = AvatarExperienceCommon.Utils.formatTimeoutEndTime
local LabelAbuseTypeMapping = AvatarExperienceCommon.Constants.LabelAbuseTypeMapping
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local function TimeoutStatusPrompt()
	local navigation = useNavigation()
	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState = useSignalState(timeoutStatusStore.getTimeoutDetails)

	React.useEffect(function()
		sendAXCounterV2(Constants.COUNTERS.TimeoutStatusPromptShown, {
			labelTranslationKey = if signalState then signalState.labelTranslationKey else "",
		})
	end, {})

	local callback = React.useCallback(function()
		navigation.dispatch(RoactNavigation.Actions.back(nil))
	end, { navigation })

	local rule = signalState and LabelAbuseTypeMapping and LabelAbuseTypeMapping[signalState.labelTranslationKey]
		or "Feature.NotApproved.Label.AbuseType.Other"

	local localization = useLocalization({ rule = rule })

	local localization2 = useLocalization({
		titleText = "Feature.Timeout.Prompt.TitleText",
		bodyText = {
			"Feature.Timeout.Prompt.BodyText",
			rule = localization.rule,
			time = if signalState then formatTimeoutEndTime(signalState.endDate) else "",
		},
		closeText = "Feature.Timeout.Label.OK",
	})

	return React.createElement(
		AXPartialPageModal,
		{
			onBackgroundPress = callback,
			buttonStackProps = {
				rowLayout = false,
				buttons = {
					{
						props = {
							onActivated = callback,
							text = localization2.closeText,
							variant = ButtonVariant.Standard,
							size = InputSize.Medium,
						},
					},
				},
			},
		},
		{
			ViewFrame = React.createElement(
				View,
				{ tag = "auto-y size-full-0 padding-bottom-xxlarge col align-x-left align-y-top" },
				{
					PromptBodyTitle = React.createElement(Text, {
						tag = "auto-xy padding-bottom-small text-align-x-left text-heading-small text-wrap",
						Text = localization2.titleText,
						LayoutOrder = 2,
					}),
					PromptBodyText = React.createElement(Text, {
						tag = "auto-xy text-align-x-left text-body-large text-wrap font-family-code",
						Text = localization2.bodyText,
						LayoutOrder = 3,
					}),
				}
			),
		}
	)
end

return TimeoutStatusPrompt