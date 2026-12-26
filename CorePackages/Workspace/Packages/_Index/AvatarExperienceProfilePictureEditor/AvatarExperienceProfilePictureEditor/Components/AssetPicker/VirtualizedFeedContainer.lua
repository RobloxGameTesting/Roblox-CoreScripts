local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)

local VirtualizedFeedView = require(script.Parent.VirtualizedFeedView)
local useVirtualizedFeedViewModel = require(script.Parent.useVirtualizedFeedViewModel)

local function AssetPickerVirtualizedFeedContainer(p)
	local virtualizedFeedViewModel = useVirtualizedFeedViewModel(p)
	return React.createElement(VirtualizedFeedView, virtualizedFeedViewModel)
end

return AssetPickerVirtualizedFeedContainer