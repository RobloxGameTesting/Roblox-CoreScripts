local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local AddAvatarDialogView = require(script.Parent.AddAvatarDialogView)
local useAddAvatarDialogViewModel = require(script.Parent.useAddAvatarDialogViewModel)

local function AddAvatarDialog(p)
	local addAvatarDialogViewModel = useAddAvatarDialogViewModel(p)
	return React.createElement(AddAvatarDialogView, addAvatarDialogViewModel)
end

return AddAvatarDialog