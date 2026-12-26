local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local SaveAvatarFlowView = require(script.Parent.SaveAvatarFlowView)
local useSaveAvatarFlowViewModel = require(script.Parent.useSaveAvatarFlowViewModel)

local function SaveAvatarFlow(_)
	local saveAvatarFlowViewModel = useSaveAvatarFlowViewModel()
	return React.createElement(SaveAvatarFlowView, saveAvatarFlowViewModel)
end

return SaveAvatarFlow