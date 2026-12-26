local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)

local AddPrivateServerMemberConfirmationView = require(script.Parent.AddPrivateServerMemberConfirmationView)

local useAddPrivateServerMemberConfirmationViewModel = require(script.Parent.useAddPrivateServerMemberConfirmationViewModel)

local function AddPrivateServerMemberConfirmationContainer(player)
	local addPrivateServerMemberConfirmationViewModel = useAddPrivateServerMemberConfirmationViewModel(player)
	if addPrivateServerMemberConfirmationViewModel == nil then
		return nil
	end
	return React.createElement(AddPrivateServerMemberConfirmationView, addPrivateServerMemberConfirmationViewModel)
end

return AddPrivateServerMemberConfirmationContainer