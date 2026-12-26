local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)

local ContactsListContainer = require(script.ContactsListContainer)

local Dash = dependencies.Dash
local Roact = dependencies.Roact
local useNavigation = dependencies.useNavigation

function ContactsList(options)
	local navigation = useNavigation()
	return Roact.createElement(ContactsListContainer, Dash.join({ navigation = navigation }, options or {}))
end

return ContactsList