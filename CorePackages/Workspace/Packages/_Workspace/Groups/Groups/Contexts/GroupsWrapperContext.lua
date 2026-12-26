local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

return React.createContext({
	navigateTo = {
		previousView = nil,
		webView = function() end,
		groupDetails = function() end,
		seeAllGroups = function() end,
		createGroup = function() end,
	},
	userId = "",
	groupId = nil,
	groupOverviewPaneSource = nil,
})