local ExpChatIntegration = script:FindFirstAncestor("ExpChatIntegration")
local parent = ExpChatIntegration.Parent

local React = require(parent.React)

local useChatPlatform = require(script.Parent.useChatPlatform)

local function useChatInputBarOnFocus()
	local getTransparencyStore = useChatPlatform().getTransparencyStore

	local onFocusGained = React.useCallback(function()
		getTransparencyStore(false).setTextboxFocus()
	end, { getTransparencyStore })
	local onFocusLost = React.useCallback(function()
		getTransparencyStore(false).clearTextboxFocus()
	end, { getTransparencyStore })

	return {
		onFocusGained = onFocusGained,
		onFocusLost = onFocusLost,
	}
end

return useChatInputBarOnFocus