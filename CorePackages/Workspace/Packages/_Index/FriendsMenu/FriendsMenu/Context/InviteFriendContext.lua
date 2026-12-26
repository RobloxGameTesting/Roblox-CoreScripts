local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)

return (React.createContext({
	inviteSingleFriend = function() end,
	getMaxRecipientRowNum = function() end,
}))