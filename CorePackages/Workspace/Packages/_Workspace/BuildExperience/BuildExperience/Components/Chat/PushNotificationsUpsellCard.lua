local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local ChatCardPriority = require(script.Parent.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(script.Parent.ChatCardEmphasis.useChatCardEmphasis)

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local function PushNotificationsUpsellCard(props)
	local localization = useLocalization({
		disabledDescription = LocalizationStrings.CHAT_NOTIFICATION_DISABLED_DESCRIPTION,
		dontAskAgain = LocalizationStrings.CHAT_DONT_ASK_AGAIN,
		notifyMe = LocalizationStrings.CHAT_NOTIFY_ME,
		openSettings = LocalizationStrings.CHAT_OPEN_SETTINGS,
		promptDescription = LocalizationStrings.CHAT_NOTIFICATION_PROMPT_DESCRIPTION,
		promptTitle = LocalizationStrings.CHAT_NOTIFICATION_PROMPT_TITLE,
	})
	local shouldOpenSettings = props.shouldOpenSettings == true
	local chatCardEmphasis = useChatCardEmphasis(ChatCardPriority.PushNotificationsUpsell)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y padding-large stroke-standard stroke-default radius-large",
		testId = "PushNotificationsUpsellCard",
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			Text = localization.promptTitle,
			tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
		}),
		Description = React.createElement(Text, {
			LayoutOrder = 2,
			Text = if shouldOpenSettings then localization.disabledDescription else localization.promptDescription,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
		}),
		Actions = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "row gap-small size-full-0 auto-y" },
			{
				PrimaryAction = React.createElement(Button, {
					LayoutOrder = 1,
					text = if shouldOpenSettings then localization.openSettings else localization.notifyMe,
					size = InputSize.Small,
					variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					isLoading = props.isRequestPending == true,
					onActivated = if shouldOpenSettings then props.onOpenSettings else props.onNotifyMe,
					testId = shouldOpenSettings and "PushNotificationsUpsellCard.OpenSettings"
						or "PushNotificationsUpsellCard.NotifyMe",
				}),

				NotNow = React.createElement(Button, {
					LayoutOrder = 2,
					text = localization.dontAskAgain,
					size = InputSize.Small,
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onNotNow,
					testId = "PushNotificationsUpsellCard.NotNow",
				}),
			}
		),
	})
end

return PushNotificationsUpsellCard