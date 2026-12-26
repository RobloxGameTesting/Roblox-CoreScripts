local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local types = parent.Types
local Rodux = require(parent2.Rodux)

local setContactsInStore = require(script.Parent.utils.setContactsInStore)
local updateContactsInStore = require(script.Parent.utils.updateContactsInStore)
local ActionTypes = require(types.ActionTypes)
local ReducerTypes = require(types.ReducerTypes)

local v = {}

return function(p)
	local networkingContacts = p.networkingContacts

	return Rodux.createReducer(v, {
		[networkingContacts.FindContactFriends.Succeeded.name] = function(_, p)
			return setContactsInStore(p)
		end,

		[networkingContacts.GetContactEntitiesByContactId.Succeeded.name] = function(a, b)
			return updateContactsInStore(a, b)
		end,
	})
end