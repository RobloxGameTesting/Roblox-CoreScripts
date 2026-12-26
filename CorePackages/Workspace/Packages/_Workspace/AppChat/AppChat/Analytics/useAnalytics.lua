local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local RoactChatAnalyticsContext = require(script.Parent.RoactChatAnalyticsContext)

return function()
	return React.useContext(RoactChatAnalyticsContext)
end