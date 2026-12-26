local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local isPageAvailable = require(AppChat.Utils.isPageAvailable)

local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useChatPlacementContext = ChatPlacementContext.useChatPlacementContext

local SharedFlags = require(parent.SharedFlags)
local FFlagAppChatOnConsoles = SharedFlags.FFlagAppChatOnConsoles
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

return function(items)
	local chatPlacement = useChatPlacementContext().chatPlacement

	local appPolicy = if FFlagAppChatOnConsoles
		then useAppPolicy(function(p)
			return p.getWebViewSupport()
		end)
		else nil

	local pageAvailables = {}

	for _, item in items do
		pageAvailables[item] = isPageAvailable(item, chatPlacement, if FFlagAppChatOnConsoles then appPolicy else nil)
	end

	return pageAvailables
end