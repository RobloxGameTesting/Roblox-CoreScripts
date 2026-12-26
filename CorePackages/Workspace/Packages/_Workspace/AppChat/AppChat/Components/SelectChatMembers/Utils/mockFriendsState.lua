local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local userModel = require(parent.UserLib).Models.UserModel
local mockUser = require(parent.UserLib).Models.MockUser
local MockUserData = require(AppChat.Users.MockUserData)

local object = mockUser.new()
local _1 = MockUserData.USERS["1"]
object.name = _1.displayName
object.id = _1.id
object.presence = userModel.PresenceType.ONLINE
object.lastLocation = _1.lastLocation
object.isFriend = true

local object2 = mockUser.new()
local _2 = MockUserData.USERS["2"]
object2.name = _2.displayName
object2.id = _2.id
object2.presence = userModel.PresenceType.IN_GAME
object2.lastLocation = _2.lastLocation
object2.isFriend = true

local object3 = mockUser.new()
local _3 = MockUserData.USERS["3"]
object3.name = _3.displayName
object3.id = _3.id
object3.isFriend = true

return {
	Users = {
		object,
		object2,
		object3,
	},
	ChatAppReducer = {
		Presence = {
			byUserId = MockUserData.createMockPresenceData(),
		},
	},
}