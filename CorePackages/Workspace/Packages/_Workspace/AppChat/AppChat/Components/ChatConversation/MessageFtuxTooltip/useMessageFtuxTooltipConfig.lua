local UserInputService = game:GetService("UserInputService")

local MessageFtuxTooltipVariant = require(script.Parent.MessageFtuxTooltipVariant)

local function useRepliesTooltipConfig()
	return {
		textKey = UserInputService.TouchEnabled
			and not UserInputService.MouseEnabled
			and "Feature.Chat.Label.SwipeToReplyTooltip"
			or "Feature.Chat.Label.HoverToReplyTooltip",
		storageKey = "AppChatEnableRepliesUIFtuxTooltip",
	}
end

local dict = { [MessageFtuxTooltipVariant.Replies] = useRepliesTooltipConfig }

return function(key)
	local fn = dict[key]
	return fn()
end