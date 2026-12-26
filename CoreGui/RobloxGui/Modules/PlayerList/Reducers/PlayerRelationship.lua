local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local Actions = script.Parent.Parent.Actions
local AddPlayer = require(Actions.AddPlayer)
local RemovePlayer = require(Actions.RemovePlayer)
local SetPlayerIsBlocked = require(Actions.SetPlayerIsBlocked)
local SetPlayerFollowRelationship = require(Actions.SetPlayerFollowRelationship)
local SetPlayerFriendStatus = require(Actions.SetPlayerFriendStatus)
local SetPlayerIsFollowing = require(Actions.SetPlayerIsFollowing)

local reducer = Rodux.createReducer({}, {
	[AddPlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			[p2.userId] = {
				isBlocked = false,
				friendStatus = Enum.FriendStatus.Unknown,
				isFollowing = false,
				isFollower = false,
			},
		})
	end,

	[RemovePlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { [p2.userId] = Cryo.None })
	end,

	[SetPlayerIsBlocked.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isBlocked = p.isBlocked,
				friendStatus = byUserId[p.userId].friendStatus,
				isFollowing = byUserId[p.userId].isFollowing,
				isFollower = byUserId[p.userId].isFollower,
			},
		})
	end,

	[SetPlayerFollowRelationship.name] = function(byUserId, data)
		return Cryo.Dictionary.join(byUserId, {
			[data.userId] = {
				isBlocked = byUserId[data.userId].isBlocked,
				friendStatus = byUserId[data.userId].friendStatus,
				isFollowing = data.isFollowing,
				isFollower = data.isFollower,
			},
		})
	end,

	[SetPlayerIsFollowing.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isBlocked = byUserId[p.userId].isBlocked,
				friendStatus = byUserId[p.userId].friendStatus,
				isFollowing = p.isFollowing,
				isFollower = byUserId[p.userId].isFollower,
			},
		})
	end,

	[SetPlayerFriendStatus.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isBlocked = byUserId[p.userId].isBlocked,
				friendStatus = p.friendStatus,
				isFollowing = byUserId[p.userId].isFollowing,
				isFollower = byUserId[p.userId].isFollower,
			},
		})
	end,
})

return reducer