local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent
local React = require(parent.React)

local context = React.createContext(nil)

return context