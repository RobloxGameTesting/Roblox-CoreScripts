local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local SkinColorContentContainer = require(AvatarWorkshop.Components.SkinColor.SkinColorContent.SkinColorContentContainer)
local useNavigation = require(AvatarWorkshop.Hooks.useNavigation)

local function SkinColorPage()
	local navigation = useNavigation()
	local param = navigation.getParam("bodyParts")

	assert(param ~= nil and #param > 0, "SkinColorPage: route must specify at least one bodyPart")

	return React.createElement(SkinColorContentContainer, { bodyParts = param })
end

return SkinColorPage