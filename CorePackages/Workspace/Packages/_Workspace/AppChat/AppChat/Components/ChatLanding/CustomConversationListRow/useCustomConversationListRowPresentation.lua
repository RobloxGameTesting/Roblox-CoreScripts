local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local function useCustomConversationListRowPresentation(p)
	local chatPagePadding = useChatPagePadding()
	local chatPlacementContext = ChatPlacementContext.useChatPlacementContext()
	local hasThemeBackground = useThemeBackground() ~= nil

	local onActivated = p.onActivated
	local onActivated2 = React.useCallback(function()
		if onActivated ~= nil then
			onActivated()
		end
	end, { onActivated })

	return {
		entryHeight = p.entryHeight or 64,
		pagePaddingLeft = chatPagePadding.left,
		pagePaddingRight = chatPagePadding.right,
		showBackground = not ChatPlacementContext.isPlacementInExperience(chatPlacementContext.chatPlacement)
			and not hasThemeBackground,
		onActivated = onActivated2,
	}
end

return useCustomConversationListRowPresentation