local parent = script.Parent
local Dash = require(parent.Dash)
local RoduxNetworking = require(parent.LuaSocialLibrariesDeps).RoduxNetworking
local NetworkingContacts = require(parent.LuaSocialLibrariesDeps).NetworkingContacts

local ContactsReducer = require(script.Reducers.ContactsReducer)
local Selectors = require(script.Selectors)

return {
	["jest.config"] = script["jest.config"],
	config = function(p)
		p = Dash.join(p, {
			networkingContacts = NetworkingContacts.config({
				roduxNetworking = RoduxNetworking.mock(),
			}),
		})

		return {
			installReducer = function()
				return ContactsReducer(p)
			end,
			Selectors = Selectors(p),
			Models = require(script.Models),
			Actions = require(script.Actions),
		}
	end,
}