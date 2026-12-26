local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useCallback = React.useCallback
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize

local EventNames = require(AppChat.Analytics.EventNames)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local PartialModal = require(script.Parent.PartialModal)

local v = {
	conversationId = "",
	onDismissed = function() end,
	titleKey = "Feature.Chat.Heading.ExpressiveChat",
	bodyKey = "Feature.Chat.Description.ExpressiveChatLearnMore",
	cancelAlertKey = "CommonUI.Features.Action.Close",
}

local function LearnMorePartialModalContainer(p)
	local union = Cryo.Dictionary.union(v, p)
	local style = useStyle()
	local screenSize = useScreenSize()
	local layerCollector = useLayerCollector()
	if layerCollector and layerCollector.absoluteSize then
		screenSize = layerCollector.absoluteSize
	end
	local analytics = useAnalytics()

	useEffectOnMount(function()
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.ConversationLearnMoreDialogRendered, {
				conversationId = union.conversationId,
			})
		end
	end)

	local onDismissed = useCallback(function()
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.ConversationLearnMoreDialogDismissed, {
				conversationId = union.conversationId,
			})
		end
		union.onDismissed()
	end, { analytics, union.conversationId, union.onDismissed })

	local localization = useLocalization({
		titleText = union.titleKey,
		bodyText = union.bodyKey,
		cancelAlertText = union.cancelAlertKey,
	})

	return React.createElement(PartialModal, {
		titleText = localization.titleText,
		bodyText = localization.bodyText,
		cancelAlertText = localization.cancelAlertText,
		screenSize = screenSize,
		onDismissed = onDismissed,
		style = style,
	})
end

return memo(LearnMorePartialModalContainer)