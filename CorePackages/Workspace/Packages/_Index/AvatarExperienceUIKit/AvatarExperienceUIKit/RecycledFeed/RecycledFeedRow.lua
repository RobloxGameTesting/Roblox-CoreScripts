local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local RecycledFeedRowView = require(script.Parent.RecycledFeedRowView)
local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)
local useRecycledFeedRowViewModel = require(script.Parent.useRecycledFeedRowViewModel)

local function RecycledFeedRow(p)
	local recycledFeedRowViewModel = useRecycledFeedRowViewModel(p)
	return React.createElement(RecycledFeedRowView, recycledFeedRowViewModel)
end

return RecycledFeedRow