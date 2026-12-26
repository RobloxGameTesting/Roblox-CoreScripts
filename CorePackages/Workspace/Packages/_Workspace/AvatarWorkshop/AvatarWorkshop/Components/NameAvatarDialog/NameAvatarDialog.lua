local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local NameAvatarDialogView = require(script.Parent.NameAvatarDialogView)
local useNameAvatarDialogViewModel = require(script.Parent.useNameAvatarDialogViewModel)

local function NameAvatarDialog(p)
	local nameAvatarDialogViewModel = useNameAvatarDialogViewModel(p)
	return React.createElement(NameAvatarDialogView, nameAvatarDialogViewModel)
end

return NameAvatarDialog