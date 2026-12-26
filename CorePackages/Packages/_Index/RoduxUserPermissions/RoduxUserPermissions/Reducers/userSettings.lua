local parent = script.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local ReducerTypes = require(parent.Types.ReducerTypes)

local v = { canUploadContacts = nil }

return function(p)
	local networkingUserSettings = p.networkingUserSettings

	return Rodux.createReducer(v, {
		[networkingUserSettings.GetUserSettings.Succeeded.name] = function(_, p)
			return {
				canUploadContacts = p.responseBody and p.responseBody.canUploadContacts,
			}
		end,

		[networkingUserSettings.UpdateUserSettings.Succeeded.name] = function(p, p2)
			if p2.postBody and p2.postBody.canUploadContacts ~= nil then
				return { canUploadContacts = p2.postBody.canUploadContacts }
			end

			return p
		end,
	})
end