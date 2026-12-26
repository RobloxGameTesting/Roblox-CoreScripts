local CorePackages = game:GetService("CorePackages")
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableModerateChatRemoteEvent = SharedFlags.FFlagEnableModerateChatRemoteEvent
local FFlagPlatformLeaderboardRccEnabled = SharedFlags.FFlagPlatformLeaderboardRccEnabled
local FFlagLuaAppsEnablePromptVIPServerPurchase = SharedFlags.FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagEnableGetIsVipServerOwnerRemote = SharedFlags.FFlagEnableGetIsVipServerOwnerRemote

local defineFastFlag = game:DefineFastFlag("RemoteAllowListAddExpChatFeatureValueChanged", false)

return function()
	assert(game:FindService("NetworkServer") ~= nil)
	local NetworkServer = game:GetService("NetworkServer")

	local list = {}

	table.insert(list, "GetServerVersion")
	table.insert(list, "GetServerChannel")

	table.insert(list, "WhisperChat")

	table.insert(list, "GetServerType")
	if FFlagEnableGetIsVipServerOwnerRemote then
		table.insert(list, "GetIsVipServerOwner")
	end

	table.insert(list, "ServerSideBulkPurchaseEvent")

	table.insert(list, "CanChatWith")
	table.insert(list, "SetPlayerBlockList")
	table.insert(list, "UpdatePlayerBlockList")
	table.insert(list, "NewPlayerGroupDetails")
	table.insert(list, "NewPlayerCanManageDetails")
	table.insert(list, "SendPlayerBlockList")
	table.insert(list, "UpdateLocalPlayerBlockList")
	table.insert(list, "SendPlayerProfileSettings")
	table.insert(list, "UpdatePlayerProfileSettings")
	table.insert(list, "ShowPlayerJoinedFriendsToast")
	table.insert(list, "ShowFriendJoinedPlayerToast")
	table.insert(list, "CreateOrJoinParty")
	table.insert(list, "RequestPlayerProfileSettings")
	if FFlagEnableModerateChatRemoteEvent then
		table.insert(list, "ModerateChatSettingUpdated")
	end
	if defineFastFlag then
		table.insert(list, "ExpChatFeatureValueChanged")
	end

	table.insert(list, "SetDialogInUse")

	table.insert(list, "RequestDeviceCameraOrientationCapability")
	table.insert(list, "RequestDeviceCameraCFrame")
	table.insert(list, "ReplicateDeviceCameraCFrame")

	table.insert(list, "ReferredPlayerJoin")

	table.insert(list, "BuildExperiencePlaytestTeleport")

	if FFlagLuaAppsEnablePromptVIPServerPurchase then
		table.insert(list, "TeleportToPurchasedVIPServer")
	end

	table.insert(list, "SetUserActive")

	table.insert(list, "AvatarGesturesVRPlayer")

	if FFlagPlatformLeaderboardRccEnabled then
		table.insert(list, "PlatformLeaderboardPush")
		table.insert(list, "PlatformLeaderboardTabOpened")
		table.insert(list, "PlatformLeaderboardTabClosed")
	end

	NetworkServer:InitializeRemoteAllowList(list)
end