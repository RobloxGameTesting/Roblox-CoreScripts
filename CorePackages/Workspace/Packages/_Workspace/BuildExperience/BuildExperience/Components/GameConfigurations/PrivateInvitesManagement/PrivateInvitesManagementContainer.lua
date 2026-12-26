local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local PrivateInvitesManagementView = require(script.Parent.PrivateInvitesManagementView)
local usePrivateInvitesManagementViewModel = require(script.Parent.usePrivateInvitesManagementViewModel)

local function PrivateInvitesManagementContainer(p)
	local privateInvitesManagementViewModel = usePrivateInvitesManagementViewModel(p)
	return React.createElement(PrivateInvitesManagementView, privateInvitesManagementViewModel)
end

return PrivateInvitesManagementContainer