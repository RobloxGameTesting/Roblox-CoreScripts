local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens

local BuilderIcons = require(parent.BuilderIcons)
local IconVariant = BuilderIcons.IconVariant

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useEscapeDismiss = require(CoreScriptsPlayerFeedback.Hooks.useEscapeDismiss)
local FFlagPlayerSupportPromptEventIngest = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportPromptEventIngest)
local PlayerSupportPromptTelemetry = require(CoreScriptsPlayerFeedback.Telemetry.PlayerSupportPromptTelemetry)

local dict = {
	TICKET_CREATION_TEXT_FILTER_ERROR = {
		titleKey = "TextFilterTitle",
		bodyKey = "TextFilterBody",
		hasReportLink = true,
	},
	TICKET_CREATION_GIBBERISH_ERROR = {
		titleKey = "TextFilterTitle",
		bodyKey = "GibberishBody",
	},
	TICKET_CREATION_ELIGIBILITY_FAILURE_REASON_UNDER13 = {
		titleKey = "Under13Title",
		bodyKey = "Under13Body",
	},
	TICKET_CREATION_ELIGIBILITY_FAILURE_REASON_NOT_RECENTLY_VISITED = {
		titleKey = "NotRecentlyVisitedTitle",
		bodyKey = "NotRecentlyVisitedBody",
	},
	TICKET_CREATION_ELIGIBILITY_FAILURE_REASON_OPEN_TICKET_LIMIT_REACHED = {
		titleKey = "OpenTicketLimitTitle",
		bodyKey = "OpenTicketLimitBody",
	},
	RateLimited = {
		titleKey = "RateLimitedTitle",
		bodyKey = "RateLimitedBody",
	},
}

local v = {
	titleKey = "DefaultTitle",
	bodyKey = "DefaultBody",
}

local function openAbuseReportPage() -- 1 equivalent call inferred from this helper
	pcall(function()
		local CoreGui = game:GetService("CoreGui")
		local robloxGui = CoreGui:FindFirstChild("RobloxGui")
		local modules = robloxGui and robloxGui:FindFirstChild("Modules") or nil
		local settings = modules and modules:FindFirstChild("Settings") or nil
		local settingsHub = settings and settings:FindFirstChild("SettingsHub") or nil
		if not settingsHub then
			return
		end
		local module = require(settingsHub)
		module:SetVisibility(true, false, module.Instance.ReportAbusePage)
	end)
end

local memo = React.memo(function(props)
	local tokens = useTokens()

	local localization = useLocalization({
		BackButton = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.BackButton",
		Under13Title = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.Under13.Title",
		Under13Body = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.Under13.Body",
		NotRecentlyVisitedTitle = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.NotRecentlyVisited.Title",
		NotRecentlyVisitedBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.NotRecentlyVisited.Body",
		OpenTicketLimitTitle = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.OpenTicketLimit.Title",
		OpenTicketLimitBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.OpenTicketLimit.Body",
		RateLimitedTitle = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.RateLimited.Title",
		RateLimitedBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.RateLimited.Body",
		DefaultTitle = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.Default.Title",
		DefaultBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.Default.Body",
		TextFilterTitle = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.TextFilter.Title",
		TextFilterBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.TextFilter.Body",
		GibberishBody = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Unavailable.Gibberish.Body",
		TextFilterLink = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ReportAbuse.Link",
	})

	local v2 = dict[props.reason or ""] or v
	local v3 = {
		title = localization[v2.titleKey],
		body = localization[v2.bodyKey],
		hasReportLink = v2.hasReportLink,
	}

	local reason = props.reason or ""

	if FFlagPlayerSupportPromptEventIngest then
		React.useEffect(function()
			PlayerSupportPromptTelemetry.logUnavailableShown(reason)
		end, { reason })
	end

	local onActivated = React.useCallback(
		function()
			if FFlagPlayerSupportPromptEventIngest and props.openPlayerSupportPrompt then
				PlayerSupportPromptTelemetry.log({
					action = PlayerSupportPromptTelemetry.Action.RejectionRetry,
					reason = reason,
				})
			end
			props.closePrompt()
			if props.openPlayerSupportPrompt then
				props.openPlayerSupportPrompt()
			end
		end,
		if FFlagPlayerSupportPromptEventIngest then { props.closePrompt, props.openPlayerSupportPrompt, reason } else {
			props.closePrompt,
			props.openPlayerSupportPrompt,
		}
	)

	local onActivated2 = React.useCallback(
		function()
			if FFlagPlayerSupportPromptEventIngest then
				PlayerSupportPromptTelemetry.log({
					action = PlayerSupportPromptTelemetry.Action.ReportAbuseClicked,
					reason = reason,
				})
			end
			props.closePrompt()
			openAbuseReportPage() -- inferred equivalent call
		end,
		if FFlagPlayerSupportPromptEventIngest then { props.closePrompt, reason } else { props.closePrompt }
	)

	useEscapeDismiss("PlayerSupportUnavailableCancel", onActivated)

	return React.createElement(
		Dialog.Root,
		{ hasBackdrop = true },
		{
			Content = React.createElement(
				Dialog.Content,
				{ LayoutOrder = 1 },
				{
					Body = React.createElement(View, {
						tag = "col gap-large size-full-0 auto-y",
						padding = { top = UDim.new(0, tokens.Size.Size_500) },
					}, {
						TitleRow = React.createElement(
							View,
							{ tag = "row items-center gap-small auto-y", LayoutOrder = 1 },
							{
								AlertIcon = React.createElement(Icon, {
									name = BuilderIcons.Icon.TriangleExclamation,
									size = IconSize.Large,
									variant = IconVariant.Filled,
									style = tokens.Color.System.Alert,
									LayoutOrder = 1,
								}),

								TitleText = React.createElement(Text, {
									Text = v3.title,
									tag = "auto-xy text-heading-small text-align-x-left",
									TextYAlignment = Enum.TextYAlignment.Center,
									textStyle = tokens.Color.Content.Emphasis,
									LayoutOrder = 2,
								}),
							}
						),
						Paragraph = React.createElement(Text, {
							Text = v3.body,
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
							textStyle = tokens.Color.Content.Default,
							LayoutOrder = 2,
						}),

						LinkRow = if v3.hasReportLink
							then React.createElement(Text, {
								Text = localization.TextFilterLink,
								RichText = true,
								onActivated = onActivated2,
								selection = { Selectable = true },
								tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
								textStyle = tokens.Color.Content.Default,
								LayoutOrder = 3,
							})
							else nil,
					}),
				}
			),

			Actions = React.createElement(Dialog.Actions, {
				LayoutOrder = 2,
				actions = {
					{
						text = localization.BackButton,
						variant = ButtonVariant.Emphasis,
						onActivated = onActivated,
					},
				},
			}),
		}
	)
end)

return memo