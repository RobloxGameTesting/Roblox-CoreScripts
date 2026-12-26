local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local useSignalState = require(CorePackages.Packages.SignalsReact).useSignalState

local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization
local useDispatch = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useDispatch

local AvatarExperienceCommon = require(CorePackages.Workspace.Packages.AvatarExperienceCommon)
local AXPartialPageModal = AvatarExperienceCommon.Components.AXPartialPageModal
local getTimeoutStatusStore = AvatarExperienceCommon.Stores.getTimeoutStatusStore
local formatTimeoutEndTime = AvatarExperienceCommon.Utils.formatTimeoutEndTime
local LabelAbuseTypeMapping = AvatarExperienceCommon.Constants.LabelAbuseTypeMapping
local Foundation = require(CorePackages.Packages.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local parent = script.Parent.Parent
local parent2 = parent.Parent

local CloseOpenPrompt = require(parent2.Thunks.CloseOpenPrompt)

local function SaveAvatarTimeoutPrompt()
	local dispatch = useDispatch()
	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState = useSignalState(timeoutStatusStore.getTimeoutDetails)

	local callback = React.useCallback(function()
		dispatch(CloseOpenPrompt)
	end, { dispatch })

	local rule = signalState and LabelAbuseTypeMapping and LabelAbuseTypeMapping[signalState.labelTranslationKey]
		or "Feature.NotApproved.Label.AbuseType.Other"

	local localization = useLocalization({ rule = rule })
	local localization2 = useLocalization({
		titleText = "Feature.Timeout.Prompt.SaveTitleText",
		bodyText = {
			"Feature.Timeout.Prompt.BodyText",
			rule = localization.rule or "",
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

return SaveAvatarTimeoutPrompt