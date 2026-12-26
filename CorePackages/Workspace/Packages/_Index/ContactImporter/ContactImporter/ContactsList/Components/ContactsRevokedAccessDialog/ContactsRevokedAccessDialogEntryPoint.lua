local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Dash = require(parent2.Dash)
local useNavigation = require(parent2.Navigation).useNavigation

local ContactsRevokedAccessDialog = require(script.Parent.ContactsRevokedAccessDialog)

local function ContactsRevokedAccessDialogEntryPoint(p)
	local navigation = useNavigation()
	return React.createElement(
		ContactsRevokedAccessDialog,
		Dash.join(p, { navigation = navigation })
	)
end

return ContactsRevokedAccessDialogEntryPoint