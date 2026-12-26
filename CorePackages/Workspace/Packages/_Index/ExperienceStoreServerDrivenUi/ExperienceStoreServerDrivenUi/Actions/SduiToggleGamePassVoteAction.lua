local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local FFlagGameItemDetailsHideErrorSnackbarIcon = require(ExperienceStoreServerDrivenUi.Flags.FFlagGameItemDetailsHideErrorSnackbarIcon)

local FFlagGameItemDetailsBuyGamePassVoteMessage = require(ExperienceStoreServerDrivenUi.Flags.FFlagGameItemDetailsBuyGamePassVoteMessage)

local v = { FloodCheckThresholdMet = "Feature.Toast.VoteError.FloodCheckThresholdMet" }
if FFlagGameItemDetailsBuyGamePassVoteMessage then
	v.BuyGamePass = "Feature.VotingPanel.Label.BuyGamePassMessage"
end

local function showVoteErrorSnackbar(data, reasonForNotVoteable: string?)
	local configKey = data.configKey
	if configKey == nil then
		return
	end
	local v2 = reasonForNotVoteable and v[reasonForNotVoteable] or "Feature.Toast.VoteError.NotSaved"

	local success, result = pcall(function()
		getSduiPageEntrySnackbarStore().show(configKey, {
			title = data.dependencies.localization:Format(v2),
			icon = if FFlagGameItemDetailsHideErrorSnackbarIcon then nil else Foundation.Enums.IconName.X,
		})
	end)
	if not success then
		data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
			name = SduiActionType.ToggleGamePassVote,
			message = tostring(result),
		}, data.appPage)
	end
end

local effects = {}

local function SduiToggleGamePassVoteAction(p, _, data)
	local actionParams = p and p.actionParams
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleGamePassVote,
			message = "Missing actionParams",
		}, data.appPage)
		return
	end

	local gamePassId = actionParams.gamePassId
	local voteDirection = actionParams.voteDirection
	if gamePassId == nil or typeof(voteDirection) ~= "boolean" then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ToggleGamePassVote,
			message = "Missing gamePassId or voteDirection",
		}, data.appPage)
		return
	end
	gamePassId = tostring(gamePassId)

	local gamePassVoteStore = DataHydration.Game.getGamePassVoteStore(false)
	local data2 = gamePassVoteStore.getGamePassVote(gamePassId).data(false)
	local userVote = if data2 then data2.userVote else nil

	local voteDirection2 = if userVote ~= voteDirection then voteDirection else nil

	local flag = actionParams.isOwned == false
	local fn = gamePassVoteStore.updateUserVote(gamePassId, voteDirection2, flag)

	local key = {}
	local flag2 = false
	local function stopWatching() -- 1 equivalent call inferred from this helper
		flag2 = true
		local effect = effects[key]
		effects[key] = nil
		if effect then
			effect()
		end
	end

	local effect = Signals.createEffect(function(p)
		local result = fn(p)
		if result == nil then
			return
		end
		stopWatching() -- inferred equivalent call

		if result.type == "error" then
			showVoteErrorSnackbar(data, result.reasonForNotVoteable)
		end
	end)
	if flag2 then
		effect()
	else
		effects[key] = effect
	end
end

return SduiToggleGamePassVoteAction