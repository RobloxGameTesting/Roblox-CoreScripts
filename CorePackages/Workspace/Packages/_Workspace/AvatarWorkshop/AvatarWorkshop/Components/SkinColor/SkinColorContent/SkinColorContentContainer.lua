local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local SkinColorContentTypes = require(script.Parent.SkinColorContentTypes)
local SkinColorContentView = require(script.Parent.SkinColorContentView)
local useSkinColorContentViewModel = require(script.Parent.useSkinColorContentViewModel)

local function SkinColorContentContainer(p)
	local skinColorContentViewModel = useSkinColorContentViewModel(p)
	return React.createElement(SkinColorContentView, skinColorContentViewModel)
end

return SkinColorContentContainer