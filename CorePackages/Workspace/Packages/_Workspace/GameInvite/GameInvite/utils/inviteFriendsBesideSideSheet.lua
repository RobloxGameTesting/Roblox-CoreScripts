local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Signals = require(parent.Signals)

local function getInviteFriendsIntegrationId() -- 3 equivalent calls inferred from this helper
	return require(parent.InExperienceSideSheetStore.Constants).IntegrationIds.InviteFriends
end

local function getSideSheetStore() -- 2 equivalent calls inferred from this helper
	return require(parent.InExperienceSideSheetStore.GetSideSheetStore)(false)
end

local function isInviteFriendsClaimedBesideSideSheet(): boolean -- 1 equivalent call inferred from this helper
	return getSideSheetStore().getWindowShownBesideSideSheet(false) == getInviteFriendsIntegrationId() -- inferred equivalent call
end

local function getInviteFriendsAreaBesideSideSheet(p)
	local getClaimedWindowAreaBesideSideSheet = require(parent.InExperienceSideSheetStore.getClaimedWindowAreaBesideSideSheet)
	return getClaimedWindowAreaBesideSideSheet(getInviteFriendsIntegrationId(), p) -- inferred equivalent call
end

local function releaseInviteFriendsBesideSideSheet()
	local inviteClosed = require(parent.InExperienceSideSheetStore.AnalyticsConstants).Source.InviteClosed
	local releaseWindowBesideSideSheet = require(parent.InExperienceSideSheetStore.releaseWindowBesideSideSheet)
	releaseWindowBesideSideSheet(getInviteFriendsIntegrationId(), inviteClosed) -- inferred equivalent call
end

local function dropInviteFriendsClaimBesideSideSheet()
	if isInviteFriendsClaimedBesideSideSheet() then -- inferred equivalent call
		getSideSheetStore().setWindowShownBesideSideSheet(nil) -- inferred equivalent call
	end
end

return {
	getInviteFriendsAreaBesideSideSheet = getInviteFriendsAreaBesideSideSheet,
	isInviteFriendsClaimedBesideSideSheet = isInviteFriendsClaimedBesideSideSheet,
	releaseInviteFriendsBesideSideSheet = releaseInviteFriendsBesideSideSheet,
	dropInviteFriendsClaimBesideSideSheet = dropInviteFriendsClaimBesideSideSheet,
}