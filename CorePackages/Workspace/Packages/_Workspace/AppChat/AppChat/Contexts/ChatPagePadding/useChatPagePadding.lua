local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Context = require(script.Parent.Context)

local function useChatPagePadding()
	return React.useContext(Context)
end

return useChatPagePadding