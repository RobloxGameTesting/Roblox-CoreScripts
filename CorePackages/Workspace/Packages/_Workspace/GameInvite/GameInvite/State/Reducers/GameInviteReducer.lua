local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local parent2 = script.Parent
local userReducer = require(parent.UserLib).Reducers.UserReducer
local Rodux = require(parent.Rodux)
local FFlagUseSignalsForGameInvitesStatus = require(parent.SharedFlags).FFlagUseSignalsForGameInvitesStatus
local FFlagRemoveUnusedFriendCountRoduxSlice = require(parent.SharedFlags).FFlagRemoveUnusedFriendCountRoduxSlice
local LegacyFriendsRodux = require(parent.LegacyFriendsRodux)
local ReducerDependencies = require(parent.NotificationsCommon).ReducerDependencies

local FriendCount = LegacyFriendsRodux.Reducers.FriendCount

local Invites = require(parent2.Invites)

local RoduxNetworking = ReducerDependencies.RoduxNetworking
local ShareLinksRodux = ReducerDependencies.ShareLinksRodux
local networkStatus = RoduxNetworking.installReducer()
local shareLinks = ShareLinksRodux.installReducer()

return Rodux.combineReducers({
	FriendCount = if FFlagRemoveUnusedFriendCountRoduxSlice then nil else FriendCount,
	GameInvitesStatus = if FFlagUseSignalsForGameInvitesStatus then nil else Invites,
	Users = userReducer,
	ShareLinks = shareLinks,
	NetworkStatus = networkStatus,
})