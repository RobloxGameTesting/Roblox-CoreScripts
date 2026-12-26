local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local PublishStatus = require(BuildExperience.Chat.PublishStatus)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)
local launchPlaytestWithLoadingState = require(parent.BuildExperiencePlaytestLaunch.launchPlaytestWithLoadingState)
local getPrivatePlaytestersStore = require(parent.DataHydration.PrivatePlaytesters).getPrivatePlaytestersStore
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperiencePrivateInvites = require(BuildExperience.Flags.FFlagBuildExperiencePrivateInvites)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)
local FFlagBuildExperienceMenuImprovements = require(BuildExperience.Flags.FFlagBuildExperienceMenuImprovements)
local FFlagBuildExperienceAnalytics = require(parent.SharedFlags).FFlagBuildExperienceAnalytics
local FFlagBuildExperienceDisableNonPublicStats = require(BuildExperience.Flags.FFlagBuildExperienceDisableNonPublicStats)
local PrivacyType = UniverseConfiguration.PrivacyType

local function isInApp(): boolean -- 1 equivalent call inferred from this helper
	return game.GameId == 0
end

local function isInGame(): boolean -- 2 equivalent calls inferred from this helper
	return not isInApp() -- inferred equivalent call
end

local function isAssistantDisabled(_): boolean -- 1 equivalent call inferred from this helper
	return not isInGame() -- inferred equivalent call
end

local function isPlaytestDisabled(data) -- 1 equivalent call inferred from this helper
	return isInGame() or data.placeId == nil or data.isNewGameTarget and not data.hasPublishedTurn -- inferred equivalent call
end

local function isStatsDisabled(p): boolean -- 1 equivalent call inferred from this helper
	return p.shareAudience ~= PrivacyType.Public
end

local function isVersionHistoryDisabled(p): boolean -- 1 equivalent call inferred from this helper
	return p.placeId == nil
end

local function hasExistingRoster(p): boolean -- 2 equivalent calls inferred from this helper
	local fetchInvitedPlayers = getPrivatePlaytestersStore(false).getAndFetchInvitedPlayers(p.universeId)
	return fetchInvitedPlayers.status(false) == "Ready" and #fetchInvitedPlayers.players(false) > 0
end

local function isInviteToPlaytestDisabled(p): boolean
	if hasExistingRoster(p) then -- inferred equivalent call
		return false
	end

	local privatePlaytestersStore = getPrivatePlaytestersStore(false)
	return #privatePlaytestersStore.getAndFetchInvitedPlayers(p.universeId).players(false) >= privatePlaytestersStore.MAX_INVITES
end

local function omitInviteToPlaytest(p)
	local clone = table.clone(p)
	for k, v in clone do
		local items = {}
		local flag = false
		for _, item in v.items do
			if item.id == "invite-to-playtest" then
				flag = true
			else
				table.insert(items, item)
			end
		end
		if flag then
			clone[k] = { items = items }
		end
	end
	return clone
end

local function getPublishText(p)
	if PublishStatus.isPublishLatest(p.hasPublishedVersion, p.hasPublishedTurn) then
		return LocalizationStrings.BUILD_MENU_PUBLISH_LATEST
	end
	return LocalizationStrings.BUILD_MENU_PUBLISH
end

local function getShareAudience(p) -- 1 equivalent call inferred from this helper
	local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
	local data = universeConfigurationStore.getAndFetchSummary(p.universeId).data()
	return GameConfigurationLabels.getAudience(data)
end

local function isShareUnavailable(p): boolean -- 1 equivalent call inferred from this helper
	return p.shareAudience == nil or p.shareAudience == PrivacyType.Private
end

local function onShareActivated(p)
	if p.placeId == nil then
		return nil
	elseif isShareUnavailable(p) then -- inferred equivalent call
		return nil
	end
	local shareAudience = getShareAudience(p) -- inferred equivalent call
	if shareAudience == PrivacyType.FriendsOnly then
		return { type = "confirmFriendsShare", placeId = p.placeId }
	elseif shareAudience == PrivacyType.Public then
		return { type = "share", placeId = p.placeId }
	end
	return nil
end

local function onAssistantActivated(_)
	if isAssistantDisabled() then -- inferred equivalent call
		return nil
	end

	return { type = "leaveExperience" }
end
local function onPlaytestActivated(data)
	if isPlaytestDisabled(data) or data.placeId == nil then -- inferred equivalent call
		return nil
	end

	sendBuildExperienceEvent("PLAYTEST_CLICK", {
		universeId = data.universeId,
		placeId = data.placeId,
		conversationId = data.sessionId,
	}, { context = "overflow_menu" })
	launchPlaytestWithLoadingState(data.placeId, "BuildOverflowMenu", true)
	return nil
end

local function onVersionHistoryActivated(p)
	if isVersionHistoryDisabled(p) then -- inferred equivalent call
		return nil
	end

	return { type = "openVersionHistory" }
end

local v = {
	id = "get-users",
	text = LocalizationStrings.BUILD_MENU_GET_USERS,
	requiredPermission = "canAdvertise",

	isDisabled = function(p): boolean
		return p.getUsersUniverseEligible ~= true
	end,

	getTrailingText = function(p)
		if (p.getUsersFreeCreditsRemaining or 0) > 0 then
			return LocalizationStrings.BUILD_MENU_GET_USERS_FREE_TAG
		end
		return nil
	end,
	onActivated = function()
		return { type = "openGetUsers" }
	end,
}

local function createBuildOverflowMenuStore()
	local v2 = {
		id = "settings",
		text = LocalizationStrings.BUILD_MENU_SETTINGS,
		requiredPermission = "canEdit",
		onActivated = function()
			return { type = "openPage", page = "settings" }
		end,
	}
	local v3 = {
		id = "share",
		text = LocalizationStrings.BUILD_MENU_SHARE,

		isDisabled = if not FFlagBuildExperiencePrivateInvites then isShareUnavailable else nil,
		onActivated = function(p)
			if FFlagBuildExperiencePrivateInvites then
				return { type = "share" }
			end
			return onShareActivated(p)
		end,
	}
	local v4 = {
		id = "version-history",
		text = LocalizationStrings.BUILD_MENU_VERSIONS,
		isDisabled = isVersionHistoryDisabled,
		requiredPermission = "canEdit",
		onActivated = onVersionHistoryActivated,
	}
	local item = {
		id = "invite-to-playtest",
		text = LocalizationStrings.BUILD_MENU_INVITE_TO_PLAYTEST,
		isDisabled = isInviteToPlaytestDisabled,
		requiredPermission = "canEdit",
		onActivated = function(data)
			sendBuildExperienceEvent("ADD_TO_PLAYTEST_CLICK", {
				universeId = data.universeId,
				placeId = data.placeId,
				conversationId = data.sessionId,
			}, { source = "overflow_menu" })

			if hasExistingRoster(data) then -- inferred equivalent call
				return { type = "openInviteManagement" }
			end

			return { type = "openInvitePicker" }
		end,
	}

	local item2 = {
		id = "stats",
		text = LocalizationStrings.BUILD_MENU_STATS,

		isDisabled = if FFlagBuildExperienceDisableNonPublicStats then isStatsDisabled else nil,
		requiredPermission = "canViewAnalytics",
		onActivated = function(p)
			if FFlagBuildExperienceDisableNonPublicStats and isStatsDisabled(p) then -- inferred equivalent call
				return nil
			end
			return { type = "openPage", page = "stats" }
		end,
	}
	local item3 = {
		id = "monetization",
		text = LocalizationStrings.BUILD_MENU_MONETIZATION,
		requiredPermission = "canMonetize",
		onActivated = function()
			return { type = "openPage", page = "monetization" }
		end,
	}

	local list
	local v5
	if FFlagBuildExperienceMenuImprovements then
		list = {
			{
				items = {
					{
						id = "publish",

						text = LocalizationStrings.BUILD_MENU_PUBLISH,
						requiredPermission = "canPublish",
						onActivated = function()
							return { type = "openPage", page = "publish" }
						end,
					},
					v3,
					v4,
					v2,
				},
			},
		}
		if FFlagBuildExperiencePrivateInvites then
			table.insert(list[1].items, 3, item)
		end
	else
		list = {
			{
				items = {
					{
						id = "assistant",
						text = LocalizationStrings.BUILD_MENU_BACK_TO_BUILD,
						isDisabled = isAssistantDisabled,
						onActivated = onAssistantActivated,
					},
					{
						id = "playtest",
						text = LocalizationStrings.BUILD_MENU_PLAYTEST,
						isDisabled = isPlaytestDisabled,
						requiredPermission = "canEdit",
						onActivated = onPlaytestActivated,
					},
				},
			},
			{
				items = {
					v2,
					{
						id = "publish",
						text = LocalizationStrings.BUILD_MENU_PUBLISH,
						getText = getPublishText,
						requiredPermission = "canPublish",
						onActivated = function()
							return { type = "openPage", page = "publish" }
						end,
					},
					v3,
					v4,
				},
			},
		}

		if FFlagBuildExperiencePrivateInvites then
			table.insert(list[2].items, 2, item)
		end
		if FFlagBuildExperienceAnalytics then
			v5 = {
				items = { item2 },
			}
			table.insert(list, v5)
		end
	end
	if FFlagBuildExperienceManageDevProduct and not FFlagBuildExperienceMenuImprovements then
		table.insert(list, 1, { items = { item3 } })
	end

	local signal = Signals.createSignal(list)

	local function useItems(data)
		local universeId = if data ~= nil then data.universeId else nil
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				if not FFlagBuildExperiencePrivateInvites or universeId == nil then
					return nil
				end
				local data = UniverseConfiguration.getUniverseConfigurationStore().getAndFetchSummary(universeId).data(p)
				return if data ~= nil then data.creatorType else nil
			end)
		end, { universeId })
		local signalState = SignalsReact.useSignalState(computed)
		local isGroup = signalState == "Group"
		local computed2 = React.useMemo(function()
			return Signals.createComputed(function(p)
				if not FFlagBuildExperiencePrivateInvites or universeId == nil then
					return 0
				end

				local data = UniverseConfiguration.getUniverseConfigurationStore().getAndFetchSummary(universeId).data(p)
				if data ~= nil and data.creatorType == "Group" then
					return 0
				end
				return #getPrivatePlaytestersStore(false).getAndFetchInvitedPlayers(universeId).players(p)
			end)
		end, { universeId })
		local signalState2 = SignalsReact.useSignalState(computed2)

		local signalState3
		if FFlagBuildExperienceAnalytics then
			local computed3 = React.useMemo(function()
				return Signals.createComputed(function(p)
					if universeId == nil then
						return nil
					end
					local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
					local data = universeConfigurationStore.getAndFetchSummary(universeId).data(p)
					return GameConfigurationLabels.getAudience(data)
				end)
			end, { universeId })

			signalState3 = SignalsReact.useSignalState(computed3)
		end
		local signalState4 = SignalsReact.useSignalState(signal)

		local getUsersUserEligible = FFlagEnableBuildAdPromotion
			and data ~= nil
			and data.canOpenGetUsers == true
			and data.getUsersUserEligible == true
		local v6 = FFlagBuildExperiencePrivateInvites and isGroup

		local result = React.useMemo(function()
			if FFlagBuildExperienceMenuImprovements then
				local items = {}

				if
					FFlagBuildExperienceAnalytics
					and (FFlagBuildExperienceDisableNonPublicStats or signalState3 == PrivacyType.Public)
				then
					table.insert(items, item2)
				end
				if FFlagBuildExperienceManageDevProduct then
					table.insert(items, item3)
				end
				if getUsersUserEligible then
					table.insert(items, v)
				end
				if #items == 0 and not FFlagBuildExperiencePrivateInvites then
					return signalState4
				end
				local clone = table.clone(signalState4)
				if #items > 0 then
					table.insert(clone, 1, { items = items })
				end
				if v6 then
					clone = omitInviteToPlaytest(clone)
				end
				return clone
			end

			local v7 = FFlagBuildExperienceAnalytics
				and not FFlagBuildExperienceDisableNonPublicStats
				and signalState3 ~= PrivacyType.Public
			if not FFlagBuildExperiencePrivateInvites and not v7 and not getUsersUserEligible then
				return signalState4
			end
			local clone = table.clone(signalState4)
			if v7 then
				local index = table.find(clone, v5)
				if index ~= nil then
					table.remove(clone, index)
				end
			end
			if getUsersUserEligible then
				local entry = clone[1]
				if entry ~= nil then
					local clone2 = table.clone(entry.items)
					table.insert(clone2, v)
					clone[1] = { items = clone2 }
				end
			end
			if v6 then
				clone = omitInviteToPlaytest(clone)
			end
			return clone
		end, { signalState4, signalState2, signalState3, getUsersUserEligible, v6 })
		if data == nil then
			return {}
		end
		return result
	end

	return {
		getItems = signal,
		useItems = useItems,
	}
end

return createBuildOverflowMenuStore