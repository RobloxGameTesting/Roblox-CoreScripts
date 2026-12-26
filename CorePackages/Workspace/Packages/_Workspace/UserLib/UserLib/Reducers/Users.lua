local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local Immutable = require(parent.AppCommonLib).Immutable

local AddUser = require(UserLib.Actions).AddUser
local AddUsers = require(UserLib.Actions).AddUsers
local ReceivedUserPresence = require(UserLib.Actions).ReceivedUserPresence
local RemoveUser = require(UserLib.Actions).RemoveUser
local SetUserIsFriend = require(UserLib.Actions).SetUserIsFriend
local SetUserMembershipType = require(UserLib.Actions).SetUserMembershipType
local SetUserHasRobloxSubscription = require(UserLib.Actions).SetUserHasRobloxSubscription
local SetUserPresence = require(UserLib.Actions).SetUserPresence
local ReceivedDisplayName = require(UserLib.Actions).ReceivedDisplayName

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

return function(options, data)
	options = options or {}
	assert(options, "")

	if data.type == AddUser.name then
		local user = data.user
		options = Immutable.Set(options, user.id, user)
	elseif data.type == AddUsers.name then
		local users = data.users
		local dict = {}
		for k, user in pairs(users) do
			local option = options[k]
			if option then
				dict[k] = Immutable.JoinDictionaries(option, user)
			else
				dict[k] = user
			end
		end

		options = Immutable.JoinDictionaries(options, dict)
	elseif data.type == SetUserIsFriend.name then
		local option = options[data.userId]
		if option then
			local result = Immutable.Set(option, "isFriend", data.isFriend)
			options = Immutable.Set(options, option.id, result)
		else
			warn("Setting isFriend on user", data.userId, "who doesn't exist yet")
		end
	elseif data.type == SetUserPresence.name then
		local option = options[data.userId]
		if option then
			local joinedDictionaries = Immutable.JoinDictionaries(option, {
				presence = data.presence,
				lastLocation = data.lastLocation,
			})
			options = Immutable.Set(options, option.id, joinedDictionaries)
		else
			warn("Setting presence on user", data.userId, "who doesn't exist yet")
		end
	elseif data.type == ReceivedUserPresence.name then
		local option = options[data.userId]
		if option then
			options = Immutable.JoinDictionaries(options, {
				[data.userId] = Immutable.JoinDictionaries(option, {
					presence = data.presence,
					lastLocation = data.lastLocation,
					placeId = data.placeId,
					rootPlaceId = data.rootPlaceId,
					gameInstanceId = data.gameInstanceId,
					lastOnline = data.lastOnline,
					universeId = data.universeId,
				}),
			})
		end
	elseif data.type == SetUserMembershipType.name then
		local option = options[data.userId]
		if option then
			options = Immutable.JoinDictionaries(options, {
				[data.userId] = Immutable.JoinDictionaries(option, {
					membership = data.membershipType,
				}),
			})
		end
	elseif FFlagEnableBlackbirdCheck and data.type == SetUserHasRobloxSubscription.name then
		local option = options[data.userId]
		if option then
			options = Immutable.JoinDictionaries(options, {
				[data.userId] = Immutable.JoinDictionaries(option, {
					hasRobloxSubscription = data.hasRobloxSubscription,
				}),
			})
		end
	elseif data.type == RemoveUser.name then
		if options[data.userId] then
			options = Immutable.RemoveFromDictionary(options, data.userId)
		end
	elseif data.type == ReceivedDisplayName.name then
		local option = options[data.userId]
		if option then
			options = Immutable.JoinDictionaries(options, {
				[data.userId] = Immutable.JoinDictionaries(option, {
					displayName = data.displayName,
				}),
			})
		end
	end
	return options
end