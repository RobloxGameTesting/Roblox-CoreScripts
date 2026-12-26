local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local RoduxPresence = require(UserSearch.Rodux.RoduxPresence)
local convertActions = require(parent.SocialReducerAdaptors).convertActions
local presenceActionAdaptor = require(parent.SocialReducerAdaptors).presenceActionAdaptor

local options = {
	byUserId = {},
	byGameId = {},
	byGameInstanceId = {},
	byPlaceId = {},
}

local result = RoduxPresence.installReducer()

return convertActions(result, presenceActionAdaptor(RoduxPresence), options)