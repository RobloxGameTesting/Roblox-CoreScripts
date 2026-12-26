local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame
local ReducerDependencies = require(CorePackages.Workspace.Packages.NotificationsCommon).ReducerDependencies

local placeInfosReducer = require(CorePackages.Workspace.Packages.PlaceInfoRodux).Reducers.PlaceInfosReducer
local userReducer = require(CorePackages.Workspace.Packages.UserLib).Reducers.UserReducer
local friends = require(CorePackages.Workspace.Packages.LegacyFriendsRodux).Reducers.Friends
local friendCount = require(CorePackages.Workspace.Packages.LegacyFriendsRodux).Reducers.FriendCount

local FFlagRemoveUnusedFriendCountRoduxSlice = require(CorePackages.Workspace.Packages.SharedFlags).FFlagRemoveUnusedFriendCountRoduxSlice

local ConversationsSearch = require(ShareGame.Reducers.ConversationsSearch)
local DeviceInfo = require(ShareGame.Reducers.DeviceInfo)
local Invites = require(ShareGame.Reducers.Invites)
local GameInfo = require(ShareGame.Reducers.GameInfo)
local Page = require(ShareGame.Reducers.Page)
local Toasts = require(ShareGame.Reducers.Toasts)

local ShareLinksRodux = ReducerDependencies.ShareLinksRodux
local RoduxNetworking = ReducerDependencies.RoduxNetworking
local fn = RoduxNetworking.installReducer()
local fn2 = ShareLinksRodux.installReducer()

return function(options, p)
	options = options or {}

	return {
		ConversationsSearch = ConversationsSearch(options.ConversationsSearch, p),
		DeviceInfo = DeviceInfo(options.DeviceInfo, p),
		Invites = Invites(options.Invites, p),
		Page = Page(options.Page, p),
		PlaceInfos = placeInfosReducer(options.PlaceInfos, p),
		Toasts = Toasts(options.Toasts, p),
		Users = userReducer(options.Users, p),
		Friends = friends(options.Friends, p),
		FriendCount = if FFlagRemoveUnusedFriendCountRoduxSlice then nil else friendCount(options.FriendCount, p),
		ShareLinks = fn2(options.ShareLinks, p),
		GameInfo = GameInfo(options.GameInfo, p),
		NetworkStatus = fn(options.NetworkStatus, p),
	}
end