local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local EventNames = require(script.Parent.EventNames)

return React.createContext({
	fireAnalyticsEvent = function() end,
})