local parent = script.Parent.Parent.Parent.Parent
local types = parent.Types
local parent2 = parent.Parent
local ActionTypes = require(types.ActionTypes)
local ReducerTypes = require(types.ReducerTypes)
local Dash = require(parent2.Dash)

return function(p, p2)
	local userContactsEntities = p2.responseBody.userContactsEntities
	local byId = {}

	Dash.forEach(userContactsEntities, function(userContactsEntity)
		byId[userContactsEntity.id] = {
			contactName = userContactsEntity.name,
			mutualContacts = userContactsEntity.mutualContacts,
			avatarAssetHashId = userContactsEntity.avatarAssetHashId,
			headshotThumbnailUrl = userContactsEntity.headshotThumbnailUrl,
			avatarThumbnailUrl = userContactsEntity.avatarThumbnailUrl,
		}
	end)

	return Dash.join(p, byId)
end