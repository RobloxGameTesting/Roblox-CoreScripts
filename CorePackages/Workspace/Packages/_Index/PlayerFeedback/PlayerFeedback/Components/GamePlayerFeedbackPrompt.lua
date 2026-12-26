local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local parent = PlayerFeedback.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InlinePrompt = require(parent.AppBlox).InlinePrompt
local useLocalization = require(parent.Localization).Hooks.useLocalization
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactServiceTags = require(parent.RoactServiceTags)
local useRoactService = RobloxAppHooks.useRoactService
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local PlayerFeedbackEvents = require(PlayerFeedback.Analytics.Events.PlayerFeedbackEvents)
local GetFFlagEdpPlayerFeedbackPromptTitleOnly = require(parent.SharedFlags).GetFFlagEdpPlayerFeedbackPromptTitleOnly
local Images = UIBlox.App.ImageSet.Images
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local function GamePlayerFeedbackPrompt(props)
	local localization = useLocalization({
		buttonLabelKey = "PlayerFeedbacks.VoteForm.PromptBanner.GiveFeedbackButton",
		messageKey = "PlayerFeedbacks.VoteForm.PromptBanner.Message",
		titleKey = "PlayerFeedbacks.VoteForm.PromptBanner.Title",
		titleOnlyKey = GetFFlagEdpPlayerFeedbackPromptTitleOnly() and "PlayerFeedbacks.VoteForm.PromptBanner.TitleOnly"
			or nil,
	})

	local roactService = useRoactService(AppEventIngestService)
	local onActivated = React.useCallback(function()
		PlayerFeedbackEvents.ClickPlayerFeedbackPromptCta(roactService, props.placeId)
		props.onButtonClick()
	end, { roactService, props.placeId, props.onButtonClick })

	local onDismiss = React.useCallback(function()
		PlayerFeedbackEvents.DismissPlayerFeedbackPrompt(roactService, props.placeId)
		props.onDimiss()
	end, { roactService, props.placeId, props.onDimiss })

	React.useEffect(function()
		PlayerFeedbackEvents.PlayerFeedbackPromptMounted(roactService, props.placeId)
	end, { roactService, props.placeId })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = if props.width then UDim2.new(0, props.width, 0, 0) else UDim2.new(1, 0, 0, 0),
		LayoutOrder = props.LayoutOrder,
	}, {
		InlinePrompt = React.createElement(InlinePrompt, {
			iconImage = if GetFFlagEdpPlayerFeedbackPromptTitleOnly() then nil else Images["icons/menu/platformChatOff"],
			titleMessage =
				if GetFFlagEdpPlayerFeedbackPromptTitleOnly() then localization.titleOnlyKey else localization.titleKey,
			sublineMessage = if GetFFlagEdpPlayerFeedbackPromptTitleOnly() then nil else localization.messageKey,
			buttonProps = {
				text = localization.buttonLabelKey,
				buttonType = ButtonType.Secondary,
				standardSize = StandardButtonSize.XSmall,
				onActivated = onActivated,
			},
			showDismiss = true,
			onDismiss = onDismiss,
			backgroundTransparency = props.backgroundTransparency,
			backgroundColor3 = props.backgroundColor3,
		}),
	})
end

return GamePlayerFeedbackPrompt