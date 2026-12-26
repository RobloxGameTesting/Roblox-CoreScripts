local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local convertActions = require(parent.SocialReducerAdaptors).convertActions
local usersActionAdaptor = require(parent.SocialReducerAdaptors).usersActionAdaptor
local RoduxUsers = require(script.Parent.RoduxUsers)

local options = {
	byUserId = {},
	byUsername = {},
}

local result = RoduxUsers.installReducer()

return function()
	return convertActions(result, usersActionAdaptor(RoduxUsers), options)
end