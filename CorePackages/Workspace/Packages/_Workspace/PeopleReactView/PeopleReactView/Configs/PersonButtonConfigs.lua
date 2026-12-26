local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local PeopleService = require(parent.PeopleService)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)

local ButtonVariant = Foundation.Enums.ButtonVariant

local useSignalState = SignalsReact.useSignalState
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local Constants = require(PeopleReactView.Constants)
local Constants2 = PeopleService.getService("Constants")

local Flags = PeopleService.getService("Flags")
local GetFFlagNewPeopleButtonOrder = Flags.GetFFlagNewPeopleButtonOrder

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout
local FFlagStandardizeSafetyIcon = require(parent.SharedFlags).FFlagStandardizeSafetyIcon
local FFlagPeopleListButtonOverflow = require(PeopleReactView.Flags.FFlagPeopleListButtonOverflow)

local function getPlaySessionId()
	if rbxAnalyticsServiceExposePlaySessionId then
		return RbxAnalyticsService:GetPlaySessionId()
	end
	return ""
end

local function usePersonButtonConfigs(userId: number?, flag: boolean?)
	local PeopleVoiceChatStore = PeopleService.getService("PeopleVoiceChatStore")
	local PeopleReportAbuseMenu = PeopleService.getService("PeopleReportAbuseMenu")
	local PeopleAnalyticsManager = PeopleService.getService("PeopleAnalyticsManager")
	local SettingsHubService = PeopleService.getService("SettingsHubService")
	local FriendStatusStore = PeopleService.getService("FriendStatusStore")
	local PeopleBlockStatusStore = PeopleService.getService("PeopleBlockStatusStore")
	local PeopleUtility = PeopleService.getService("PeopleUtility")

	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait

	local v = isPortrait or FFlagPeopleListButtonOverflow and flag == true

	local localization = useLocalization({
		requestSent = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.REQUEST_SENT,

		friend = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.FRIEND,
		addFriend = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.ADD_FRIEND,

		unblock = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.UNBLOCK,
	})

	local result = React.useMemo(function()
		return {
			isFriend = localization.friend,
			addPerson = localization.addFriend,
			requestSent = localization.requestSent,
		}
	end, { localization })

	local player = React.useMemo(function()
		return if userId then Players:GetPlayerByUserId(userId) else nil
	end, { userId })

	local result2 = React.useMemo(getPlaySessionId, {})

	local playerMuteState = PeopleVoiceChatStore.getPlayerMuteState(userId)
	local playerAnimatedIcon = PeopleVoiceChatStore.getPlayerAnimatedIcon(userId)
	local playerIsLocalMuted = PeopleVoiceChatStore.getPlayerIsLocalMuted(userId)
	local signalState = useSignalState(PeopleVoiceChatStore.getPlayerShouldShowMuteButton(userId))
	local signalState2 = useSignalState(FriendStatusStore.getShouldShowFriendButton(userId, player))
	local buttonState = if GetFFlagAddPeoplePageCardLayout()
		then React.useMemo(function()
			return FriendStatusStore.getFriendStatus(userId)
		end, { userId })
		else FriendStatusStore.getFriendStatus(userId)

	local v2 = if GetFFlagAddPeoplePageCardLayout()
		then React.useMemo(function()
			return FriendStatusStore.getFriendButtonText(userId, result)
		end, { userId, result })
		else FriendStatusStore.getFriendButtonText(userId, result)

	local v3 = if GetFFlagAddPeoplePageCardLayout()
		then React.useMemo(function()
			return FriendStatusStore.getFriendButtonVariant(userId)
		end, { userId })
		else FriendStatusStore.getFriendButtonVariant(userId)

	local playerBlockStatus = React.useMemo(function()
		return if userId then PeopleBlockStatusStore.getPlayerBlockStatus(userId) else nil
	end, { userId })
	local signalState3 = useSignalState(playerBlockStatus)

	local result3 = React.useMemo(function()
		return PeopleUtility.showPersonButtons(player, userId)
	end, { userId })

	local result4 = React.useMemo(function()
		local list = {}

		local v4 = {
			id = Constants2.PERSON_BUTTONS.MUTE_PLAYER,
			animatedIcon = playerAnimatedIcon,
			buttonState = playerMuteState,
			shouldShow = function()
				return signalState
			end,
			onActivated = function(p: string?)
				PeopleAnalyticsManager:trackToggleMutePlayer(
					userId,
					playerIsLocalMuted(false),
					if GetFFlagAddPeoplePageCardLayout() then p else nil
				)

				PeopleVoiceChatStore.togglePlayerMute(userId)
			end,
			layoutOrder = if GetFFlagNewPeopleButtonOrder() then 30 else 10,
			isGrayedOut = playerIsLocalMuted,
			isBuilderIcon = false,
		}

		if GetFFlagAddPeoplePageCardLayout() then
			list[Constants2.PERSON_BUTTONS.MUTE_PLAYER] = v4
		else
			table.insert(list, v4)
		end

		local v5 = {
			id = Constants2.PERSON_BUTTONS.BLOCK_PLAYER,
			text = if signalState3 then localization.unblock else nil,
			onIcon = if signalState3 then nil else Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.BLOCK_NEW,
			shouldShow = function()
				return result3
			end,
			onActivated = function(p: string?)
				if player then
					if signalState3 then
						PeopleBlockStatusStore.unblockPlayer(
							player,
							if GetFFlagAddPeoplePageCardLayout() then p else nil
						)
					else
						PeopleBlockStatusStore.blockPlayer(
							player,
							if GetFFlagAddPeoplePageCardLayout() then p else nil
						)
					end
				end
			end,
			buttonVariant = if signalState3 then ButtonVariant.Subtle else nil,
			layoutOrder = if GetFFlagNewPeopleButtonOrder() then 10 else 40,
			isBuilderIcon = true,
		}

		if GetFFlagAddPeoplePageCardLayout() then
			list[Constants2.PERSON_BUTTONS.BLOCK_PLAYER] = v5
		else
			table.insert(list, v5)
		end

		local v6 = {
			id = Constants2.PERSON_BUTTONS.ADD_FRIEND,
			text = if v then nil else v2,
			onIcon = if v then Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.ADD_FRIEND_NEW else nil,
			offIcon = if v then Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.FRIEND_NEW else nil,
			buttonState = buttonState,
			buttonVariant = if v then nil else v3,
			shouldShow = function()
				return signalState2
			end,
			onActivated = function(p: string?)
				PeopleAnalyticsManager:trackRequestFriendship(
					if GetFFlagAddPeoplePageCardLayout() then p else nil
				)

				FriendStatusStore.sendFriendRequest(player)
			end,
			layoutOrder = 60,
			isDisabled = FriendStatusStore.getIsFriendButtonDisabled(userId),
			isGrayedOut = FriendStatusStore.getIsFriendButtonGrayedOut(userId),
			isBuilderIcon = true,
		}

		if GetFFlagAddPeoplePageCardLayout() then
			list[Constants2.PERSON_BUTTONS.ADD_FRIEND] = v6
		else
			table.insert(list, v6)
		end

		local v7 = {
			id = Constants2.PERSON_BUTTONS.REPORT_PLAYER,
			onIcon = if FFlagStandardizeSafetyIcon
				then Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.REPORT_PLAYER_FLAG
				else Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.REPORT_PLAYER_NEW,
			shouldShow = function()
				return result3
			end,
			onActivated = function(p: string?)
				if player then
					PeopleReportAbuseMenu:ReportPlayer(
						player,
						if GetFFlagAddPeoplePageCardLayout() then p else "MenuPlayerList"
					)
				end
			end,
			layoutOrder = if GetFFlagNewPeopleButtonOrder() then 40 else 30,
			isBuilderIcon = true,
		}

		if GetFFlagAddPeoplePageCardLayout() then
			list[Constants2.PERSON_BUTTONS.REPORT_PLAYER] = v7
		else
			table.insert(list, v7)
		end

		local v8 = {
			id = Constants2.PERSON_BUTTONS.INSPECT,
			onIcon = Constants.PEOPLEPAGE.PERSON_BUTTONS.ICON.INSPECT_NEW,
			shouldShow = function()
				return GuiService:GetInspectMenuEnabled()
			end,
			onActivated = function(p: string?)
				if player then
					if GetFFlagAddPeoplePageCardLayout() then
						PeopleAnalyticsManager:trackInspectButton(game.GameId, result2, p)
					else
						PeopleAnalyticsManager:trackInspectButton(game.GameId, result2)
					end

					GuiService:InspectPlayerFromUserIdWithCtx(player.UserId, "escapeMenu")
					local hubRef = SettingsHubService.hubRef()
					if hubRef then
						hubRef:SetVisibility(false)
					end
				end
			end,
			layoutOrder = 20,
			isBuilderIcon = true,
		}

		if GetFFlagAddPeoplePageCardLayout() then
			list[Constants2.PERSON_BUTTONS.INSPECT] = v8
		else
			table.insert(list, v8)
		end

		return list
	end, {
		signalState,
		signalState2,
		result3,
		signalState3,
		v,
		v2,
		v3,
		buttonState,
	})

	return result4
end

return usePersonButtonConfigs