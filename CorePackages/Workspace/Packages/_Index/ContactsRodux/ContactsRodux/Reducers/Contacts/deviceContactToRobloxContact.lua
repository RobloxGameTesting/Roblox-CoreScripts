local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local types = parent.Types
local Rodux = require(parent2.Rodux)
local Dash = require(parent2.Dash)
local ActionTypes = require(types.ActionTypes)
local ReducerTypes = require(types.ReducerTypes)
local config = require(parent2.LuaSocialLibrariesDeps).SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue
local v = {}

return function(p)
	local networkingContacts = p.networkingContacts

	return Rodux.createReducer(v, {
		[networkingContacts.UploadContactsByUser.Succeeded.name] = function(_, p)
			local deepValue = getDeepValue(p, "responseBody.matchedContactFields")
			if not deepValue then
				return {}
			end

			local dict = {}

			Dash.forEach(p.responseBody.matchedContactFields, function(matchedContactField)
				if not dict[matchedContactField.idAssignedByFE] then
					dict[matchedContactField.idAssignedByFE] = {}
				end

				dict[matchedContactField.idAssignedByFE][matchedContactField.userContactId] = true
			end)

			return dict
		end,
	})
end