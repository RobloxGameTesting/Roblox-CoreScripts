local Players = game:GetService("Players")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local Game = DataHydration.Game
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope

local gameVote = DiscoveryAnalytics.Events.gameVote
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore

local GetFFlagEdpPlayerFeedbackEnabled = SharedFlags.GetFFlagEdpPlayerFeedbackEnabled
local FFlagLuaAppAddUniverseIdToEngagementEvents = SharedFlags.FFlagLuaAppAddUniverseIdToEngagementEvents

local function convertBooleanToVoteForAnalytics(flag: boolean?): string -- 2 equivalent calls inferred from this helper
	if flag == true then
		return "UpVoted"
	elseif flag == false then
		return "DownVoted"
	end
	return "NotVoted"
end

local function SduiToggleExperienceVoteAction(p, _, data, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceVote,
			message = "Missing action params",
		}, data.appPage)
		return
	end

	local universeId = actionParams.universeId
	local voteDirection = actionParams.voteDirection
	local placeId = actionParams.placeId

	if
		universeId == nil
		or typeof(universeId) ~= "string"
		or voteDirection == nil
		or typeof(voteDirection) ~= "boolean"
	then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleExperienceVote,
			message = "Missing universeId or voteDirection",
		}, data.appPage)
		return
	end

	local ctx = actionParams.ctx or ""

	local votesStore = Game.getVotesStore(false)

	local userVote = votesStore.getUserVote(universeId)
	local data2 = userVote.data(false)
	local userVote2 = if data2 then data2.userVote else nil

	local voteDirection2 = voteDirection
	if userVote2 == voteDirection then
		voteDirection2 = nil
	end

	gameVote({
		uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
		placeId = tostring(placeId),
		vote = convertBooleanToVoteForAnalytics(voteDirection2), -- inferred equivalent call
		prevVote = convertBooleanToVoteForAnalytics(userVote2), -- inferred equivalent call
		targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
	}, ctx)

	if GetFFlagEdpPlayerFeedbackEnabled() and placeId then
		local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(false)
		userVoteFeedbackMetadataStore.clearItem(placeId)

		if data.configKey then
			getSduiClientPageScope(data.configKey).set("showPlayerFeedback", false)
		end
	end

	local fn = votesStore.updateUserVote(universeId, voteDirection2)

	local v = {}
	v.dispose = Signals.createEffect(function(p)
		local result = fn(p)
		if result == nil then
			return
		end

		if result.type == "error" then
			local configKey = data.configKey
			if configKey then
				local text = "Feature.Toast.VoteError.Default"
				local reasonForNotVoteable = result.reasonForNotVoteable
				if reasonForNotVoteable == "PlayGame" then
					text = "Feature.Toast.VoteError.PlayGame"
				elseif reasonForNotVoteable == "FloodCheckThresholdMet" then
					text = "Feature.Toast.VoteError.FloodCheckThresholdMet"
				elseif reasonForNotVoteable == "AssetNotVoteable" then
					text = "Feature.Toast.VoteError.AssetNotVoteable"
				end

				local title = data.dependencies.localization:Format(text)
				getSduiPageEntrySnackbarStore().show(configKey, {
					title = title,
					icon = Foundation.Enums.IconName.TriangleExclamation,
				})
			end
		elseif result.type == "success" then
			local userVote = result.userVote
			if GetFFlagEdpPlayerFeedbackEnabled() and userVote ~= nil and placeId then
				local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(false)
				userVoteFeedbackMetadataStore.getAndFetchUserVoteFeedbackMetadata(placeId)

				if data.configKey then
					getSduiClientPageScope(data.configKey).set("showPlayerFeedback", true)
				end
			end
		end

		local dispose = v.dispose
		if dispose then
			dispose()
			v.dispose = nil
		end
	end)
end

return SduiToggleExperienceVoteAction