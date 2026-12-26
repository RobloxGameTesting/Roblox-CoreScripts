local AcceptFriendRequestActions = require(script.AcceptFriendRequestActions)
local AddFriendActions = require(script.AddFriendActions)
local BlockActions = require(script.BlockActions)
local CallAction = require(script.CallAction)
local ChatAction = require(script.ChatAction)
local CommunityActions = require(script.CommunityActions)
local CurrencyTransferAction = require(script.CurrencyTransferAction)
local EditAliasAction = require(script.EditAliasAction)
local EditAppearanceActions = require(script.EditAppearanceActions)
local EditProfileAction = require(script.EditProfileAction)
local FollowActions = require(script.FollowActions)
local IgnoreFriendRequestAction = require(script.IgnoreFriendRequestAction)
local JoinExperienceAction = require(script.JoinExperienceAction)
local PlayExperienceAction = require(script.PlayExperienceAction)
local PendingFriendRequestAction = require(script.PendingFriendRequestAction)
local QrCodeAction = require(script.QrCodeAction)
local ReportAction = require(script.ReportAction)
local ShareProfileAction = require(script.ShareProfileAction)
local TradeItemsAction = require(script.TradeItemsAction)
local TrustedConnectionActions = require(script.TrustedConnectionActions)
local UnfriendAction = require(script.UnfriendAction)
local UnlockChatAction = require(script.UnlockChatAction)
local ViewAboutAction = require(script.ViewAboutAction)
local ViewPlatformProfileAction = require(script.ViewPlatformProfileAction)

local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local SupportedProfileTypes = require(script.SupportedProfileTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagDisableProfilePlayExperienceAction = require(ProfilePlatform.Flags.FFlagDisableProfilePlayExperienceAction)

local ProfileActions = {}

local actions = {
	AcceptFriendRequestActions,
	AddFriendActions,
	BlockActions,
	ChatAction,
	CommunityActions,
	CurrencyTransferAction,
	EditAliasAction,
	EditAppearanceActions,
	EditProfileAction,
	FollowActions,
	IgnoreFriendRequestAction,
	JoinExperienceAction,
	PendingFriendRequestAction,
	QrCodeAction,
	ReportAction,
	ShareProfileAction,
	TradeItemsAction,
	TrustedConnectionActions,
	UnfriendAction,
	UnlockChatAction,
	ViewAboutAction,
	ViewPlatformProfileAction,
}

if FFlagFriendsCallingClientGate_DEV then
	table.insert(actions, CallAction)
end

if FFlagJoinabilityCTARefactor and not FFlagDisableProfilePlayExperienceAction then
	table.insert(actions, PlayExperienceAction)
end

local function withValidation(p: string, callback) -- 1 equivalent call inferred from this helper
	return function(p2)
		local result = callback(p2)
		if result ~= nil then
			assert(
				type(result.onActivated) == "table",
				p .. " has onActivated as " .. type(result.onActivated) .. ", expected table"
			)

			for k in result.onActivated do
				local supportedProfileType = SupportedProfileTypes[k]
				assert(
					supportedProfileType and table.find(supportedProfileType, p),
					p .. " has onActivated for " .. tostring(k) .. " but is missing from SupportedProfileTypes"
				)
			end
		end

		return result
	end
end

for _, action in actions do
	for k, callback in action do
		assert(ProfileActions[k] == nil, "Duplicate ProfileAction key: " .. tostring(k))
		ProfileActions[k] = withValidation(k, callback) -- inferred equivalent call
	end
end

for k, supportedProfileType in SupportedProfileTypes do
	for _, v in supportedProfileType do
		assert(
			ProfileActions[v] ~= nil,
			v .. " is listed in SupportedProfileTypes for " .. tostring(k) .. " but has no matching factory"
		)
	end
end

return ProfileActions