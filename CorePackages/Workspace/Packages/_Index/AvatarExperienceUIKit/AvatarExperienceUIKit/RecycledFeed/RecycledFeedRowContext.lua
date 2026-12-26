local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)

local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)

return React.createContext({
	rowViews = {},
	itemsByKey = {},
	clearRemovedRows = false,
	onRowCommitted = function() end,
})