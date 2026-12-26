local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local Actions = script.Parent.Parent.Actions
local AddPlayer = require(Actions.AddPlayer)
local RemovePlayer = require(Actions.RemovePlayer)
local SetPlayerSpecialGroupIcon = require(Actions.SetPlayerSpecialGroupIcon)
local SetPlayerIsCreator = require(Actions.SetPlayerIsCreator)
local SetPlayerAvatarIcon = require(Actions.SetPlayerAvatarIcon)

local reducer = Rodux.createReducer({}, {
	[AddPlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			[p2.userId] = {
				isPlaceOwner = game.CreatorType == Enum.CreatorType.User and p2.userId == game.CreatorId,
				avatarIcon = nil,
				specialGroupIcon = nil,
			},
		})
	end,

	[RemovePlayer.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { [p2.userId] = Cryo.None })
	end,

	[SetPlayerAvatarIcon.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isPlaceOwner = byUserId[p.userId].isPlaceOwner,
				avatarIcon = p.avatarIcon,
				specialGroupIcon = byUserId[p.userId].specialGroupIcon,
			},
		})
	end,

	[SetPlayerIsCreator.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isPlaceOwner = p.isCreator,
				avatarIcon = byUserId[p.userId].avatarIcon,
				specialGroupIcon = byUserId[p.userId].specialGroupIcon,
			},
		})
	end,

	[SetPlayerSpecialGroupIcon.name] = function(byUserId, p)
		return Cryo.Dictionary.join(byUserId, {
			[p.userId] = {
				isPlaceOwner = byUserId[p.userId].isPlaceOwner,
				avatarIcon = byUserId[p.userId].avatarIcon,
				specialGroupIcon = p.specialGroupIcon,
			},
		})
	end,
})

return reducer