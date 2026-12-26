local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local constants = require(parent.InterventionShared).Utils.Constants
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)

local useStyle = UIBlox.Core.Style.useStyle
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local FillBehavior = Foundation.Enums.FillBehavior
local View = Foundation.View
local Images = UIBlox.App.ImageSet.Images

local useLocalization = require(parent.Localization).Hooks.useLocalization
local NotificationModalsManager = require(parent.NotificationModalsManager)
local iconsactionsaccept = Images["icons/actions/accept"]
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

function getDynamicViewTagForTranslatedText(mistakeText, letUsKnowLinkText, x)
	local dynamicViewTag = "align-x-center align-y-center row"
	local sum = string.len(mistakeText) + string.len(letUsKnowLinkText)

	if
		sum >= constants.MAX_CHARACTERS_IN_SHORT_LINE and x < constants.SMALL_SCREEN_THRESHOLD
		or sum >= constants.MAX_CHARACTERS_IN_LONG_LINE
	then
		dynamicViewTag = "align-x-center align-y-center col flex-fill"
	end
	return dynamicViewTag
end

function InterventionFeedbackFooter(props)
	local localization = useLocalization(constants.localizationKeys)
	local layerCollector = useLayerCollector()
	local dynamicViewTag = getDynamicViewTagForTranslatedText(
		localization.MistakeText,
		localization.LetUsKnowLinkText,
		layerCollector.absoluteSize.X
	)
	local style = useStyle()

	local function handleMistakeActivated()
		props.onDismiss()
		NotificationModalsManager.SetUIBloxToast({
			iconImage = iconsactionsaccept,
			toastTitle = localization.TakeALookText,
			toastSubtitle = localization.FeedbackHelpsText,

			sequenceNumber = DateTime.now().UnixTimestamp,
			iconColorStyle = {
				Color = style.Tokens.Color.System.Success.Color3,
				Transparency = 0,
			},
		})
		InExperienceInterventionAnalytics.sendAnalyticsEvent(
			InExperienceInterventionAnalytics.Constants.EventTypes.AppealClicked,
			props.interventionType,
			props.renderTimestamp,
			props.eventId,
			props.violatingChatLine,
			props.duration
		)
	end

	return React.createElement(View, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		tag = dynamicViewTag,
		Wraps = true,
	}, {
		MistakeTextLabelFrame = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.new(0.5, 0, 0, constants.TIMEOUT_INLINE_HEIGHT),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
		}, {
			MistakeTextLabel = React.createElement(Text, {
				Text = localization.MistakeText,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				tag = "padding-small text-align-x-center size-1200-900",
				AutomaticSize = Enum.AutomaticSize.X,
			}),
		}),
		LinkFrame = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(0.5, 0, 0, constants.TIMEOUT_INLINE_HEIGHT),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
		}, {
			Button = React.createElement(Button, {
				text = localization.LetUsKnowLinkText,
				variant = ButtonVariant.Text,
				onActivated = handleMistakeActivated,
				size = ButtonSize.Small,
				fillBehavior = FillBehavior.Fill,
			}),
		}),
	})
end

return InterventionFeedbackFooter