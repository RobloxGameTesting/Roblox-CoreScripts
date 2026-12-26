local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local PrivateInvitesPickerView = require(script.Parent.PrivateInvitesPickerView)
local usePrivateInvitesPickerViewModel = require(script.Parent.usePrivateInvitesPickerViewModel)

local function PrivateInvitesPickerContainer(p)
	local privateInvitesPickerViewModel = usePrivateInvitesPickerViewModel(p)
	return React.createElement(PrivateInvitesPickerView, privateInvitesPickerViewModel)
end

return PrivateInvitesPickerContainer