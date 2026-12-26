local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SharedFlags = require(parent.SharedFlags)
local Enums = require(ProfilePlatform.Common.Enums)
local ProfileTypes = Enums.ProfileTypes

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)
local FFlagProfilePlatformEnableEditLook = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditLook)
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader

local FFlagEnablePlatformProfileContextualMenuOption = SharedFlags.FFlagEnablePlatformProfileContextualMenuOption
local FFlagProfilePlatformEnableCurrencyTransfer = SharedFlags.FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)
local FFlagProfilePlatformAddTC = SharedFlags.FFlagProfilePlatformAddTC
local FFlagProfilePlatformEnableUserFollow = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableUserFollow)
local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagDisableProfilePlayExperienceAction = require(ProfilePlatform.Flags.FFlagDisableProfilePlayExperienceAction)

local list = {
	Enums.ProfileActions.AddFriend,
	Enums.ProfileActions.CannotAddFriend,
	Enums.ProfileActions.AcceptFriendRequest,
	Enums.ProfileActions.AcceptOffNetworkFriendRequest,
	Enums.ProfileActions.Block,
	Enums.ProfileActions.Unblock,
	Enums.ProfileActions.Chat,
	Enums.ProfileActions.EditAlias,
	Enums.ProfileActions.EditAvatar,
	Enums.ProfileActions.EditProfile,
	Enums.ProfileActions.IgnoreFriendRequest,
	Enums.ProfileActions.JoinExperience,
	Enums.ProfileActions.PendingFriendRequest,
	Enums.ProfileActions.QrCode,
	Enums.ProfileActions.Report,
	Enums.ProfileActions.ShareProfile,
	Enums.ProfileActions.Unfriend,
	Enums.ProfileActions.RemoveTrustedConnection,
	Enums.ProfileActions.UnlockChat,
}

if FFlagFriendsCallingClientGate_DEV then
	table.insert(list, Enums.ProfileActions.Call)
end

if FFlagJoinabilityCTARefactor and not FFlagDisableProfilePlayExperienceAction then
	table.insert(list, Enums.ProfileActions.PlayExperience)
end

if FFlagProfilePlatformEnableEditAppearanceMenu then
	table.insert(list, Enums.ProfileActions.EditAppearance)
	table.insert(list, Enums.ProfileActions.EditEmotes)
	table.insert(list, Enums.ProfileActions.SwitchAvatar)
	if FFlagProfilePlatformEditBackgroundMenuItem then
		table.insert(list, Enums.ProfileActions.EditBackground)
	end
end

if FFlagProfilePlatformEnableEditLook then
	table.insert(list, Enums.ProfileActions.EditLook)
end

if FFlagProfilePlatformEnableCurrencyTransfer then
	table.insert(list, Enums.ProfileActions.CurrencyTransfer)
end

if FFlagProfilePlatformEnableTradeItems then
	table.insert(list, Enums.ProfileActions.TradeItems)
end

if FFlagProfilePlatformAddTC then
	table.insert(list, Enums.ProfileActions.AddTrustedConnection)
	table.insert(list, Enums.ProfileActions.AddIncomingTrustedConnection)
	table.insert(list, Enums.ProfileActions.PendingTrustedConnection)
end
if FFlagProfilePlatformAddTC then
	table.insert(list, Enums.ProfileActions.AddTrustedConnectionViaLink)
end

table.insert(list, Enums.ProfileActions.PendingIncomingTrustedConnection)

if FFlagProfilePlatformNewProfileHeader then
	table.insert(list, Enums.ProfileActions.ViewAbout)
end

if FFlagEnablePlatformProfileContextualMenuOption then
	table.insert(list, Enums.ProfileActions.ViewPlatformProfile)
end

if FFlagProfilePlatformEnableUserFollow then
	table.insert(list, Enums.ProfileActions.Follow)
	table.insert(list, Enums.ProfileActions.Unfollow)
end

local list2 = {}
table.insert(list2, Enums.ProfileActions.CopyLink)
table.insert(list2, Enums.ProfileActions.JoinCommunity)
table.insert(list2, Enums.ProfileActions.CancelJoinCommunityRequest)
table.insert(list2, Enums.ProfileActions.ViewCommunity)
table.insert(list2, Enums.ProfileActions.LeaveCommunity)
table.insert(list2, Enums.ProfileActions.MakePrimaryCommunity)
table.insert(list2, Enums.ProfileActions.RemovePrimaryCommunity)
table.insert(list2, Enums.ProfileActions.Report)
table.insert(list2, Enums.ProfileActions.ViewFullProfile)
table.insert(list2, Enums.ProfileActions.Follow)
table.insert(list2, Enums.ProfileActions.Unfollow)

local list3 = {
	Enums.ProfileActions.AddFriendFromContacts,
	Enums.ProfileActions.AddFriendFromContactsSent,
}

return {
	[ProfileTypes.User] = list,
	[ProfileTypes.Community] = list2,
	[ProfileTypes.Contact] = list3,
}