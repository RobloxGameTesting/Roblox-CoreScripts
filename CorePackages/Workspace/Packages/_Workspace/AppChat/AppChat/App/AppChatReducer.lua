local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local GameDetailRodux = require(parent.GameDetailRodux)
local Http = require(parent.Http)
local PlayabilityRodux = require(parent.PlayabilityRodux)
local Rodux = require(parent.Rodux)
local Constants = require(parent.SquadsCore.Constants)
local installReducer = require(parent.SquadsCore.installReducer)
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagRemoveUnusedFriendCountRoduxSlice = require(parent.SharedFlags).FFlagRemoveUnusedFriendCountRoduxSlice

local FormFactorReducer = require(parent.FormFactor).FormFactorReducer
local UserLib = require(parent.UserLib)

local GameDetailReducer = GameDetailRodux.GameDetails.GameDetailReducer
local FetchingStatus = Http.Reducers.FetchingStatus
local UserReducer = UserLib.Reducers.UserReducer
local LocalUserIdReducer = UserLib.Reducers.LocalUserIdReducer
local PlayabilityStatusReducer = PlayabilityRodux.PlayabilityStatus.PlayabilityStatusReducer
local SocialBlockingModal = require(parent.SocialBlockingModal)

local appChatInstallReducer = require(AppChat.installReducer)
local ScreenSize = require(AppChat.installReducer.ScreenSize)

local friendCount = require(parent.LegacyFriendsRodux).Reducers.FriendCount
local PlayerContextualMenu = require(parent.PlayerContextualMenu)

local SquadLocation = require(parent.SquadsCore.Enums).SquadLocation

local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation

local combinedReducers = Rodux.combineReducers({
	PlayerContextualMenu = PlayerContextualMenu.installReducer(),
	EventReceievers = Rodux.combineReducers({
		NetworkStatus = require(AppChat.Http.RoduxNetworking).installReducer(),
	}),
	ChatAppReducer = appChatInstallReducer(),
	FetchingStatus = FetchingStatus,
	GameDetails = GameDetailReducer,
	LocalUserId = LocalUserIdReducer,
	FriendCount = if FFlagRemoveUnusedFriendCountRoduxSlice then nil else friendCount,
	PlayabilityStatus = PlayabilityStatusReducer,
	ScreenSize = if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then ScreenSize else nil,
	FormFactor = FormFactorReducer,
	Users = UserReducer,
	[Constants.RODUX_KEY] = if GetFFlagIsSquadEnabled() then installReducer(SquadLocation.InExperience) else nil,

	[SocialBlockingModal.RoduxKey] = SocialBlockingModal.installReducer(),
})

return combinedReducers