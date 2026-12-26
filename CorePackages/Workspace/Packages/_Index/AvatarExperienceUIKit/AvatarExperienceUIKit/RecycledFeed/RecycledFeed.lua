local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)

local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)
local RecycledFeedView = require(script.Parent.RecycledFeedView)
local useRecycledFeedViewModel = require(script.Parent.useRecycledFeedViewModel)

local function RecycledFeed(p)
	local recycledFeedViewModel = useRecycledFeedViewModel(p)
	return React.createElement(RecycledFeedView, recycledFeedViewModel)
end

return RecycledFeed