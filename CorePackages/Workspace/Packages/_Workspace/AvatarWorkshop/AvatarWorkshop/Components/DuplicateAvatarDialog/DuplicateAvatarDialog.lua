local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local DuplicateAvatarDialogView = require(script.Parent.DuplicateAvatarDialogView)
local useDuplicateAvatarDialogViewModel = require(script.Parent.useDuplicateAvatarDialogViewModel)

local function DuplicateAvatarDialog(p)
	local duplicateAvatarDialogViewModel = useDuplicateAvatarDialogViewModel(p)
	return React.createElement(DuplicateAvatarDialogView, duplicateAvatarDialogViewModel)
end

return DuplicateAvatarDialog