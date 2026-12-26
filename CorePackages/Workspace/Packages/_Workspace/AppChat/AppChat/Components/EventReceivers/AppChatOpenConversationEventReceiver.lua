local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)
local openConversationRequestSignal = require(script.Parent.openConversationRequestSignal)

return function(p)
	React.useEffect(function()
		local connection = openConversationRequestSignal:connect(p.navigateToChat)
		return function()
			connection:disconnect()
		end
	end, { p.navigateToChat })

	return nil
end