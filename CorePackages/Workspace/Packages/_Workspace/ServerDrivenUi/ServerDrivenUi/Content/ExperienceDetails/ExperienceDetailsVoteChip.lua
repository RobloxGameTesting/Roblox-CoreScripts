local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local Players = game:GetService("Players")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local VotesUtils = Game.VotesUtils

local SduiSharedContent = require(parent.SduiSharedContent)
local ToastRodux = require(parent.ToastRodux)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local SharedFlags = require(parent.SharedFlags)

local IconVariant = Foundation.Enums.IconVariant
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local SduiDualActionChip = SduiSharedContent.SduiDualActionChip
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local gameVote = DiscoveryAnalytics.Events.gameVote
local useOptimisticUpdateStatus = require(script.Parent.Hooks.useOptimisticUpdateStatus)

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

local function ExperienceDetailsVoteChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId
	local dispatch = useDispatch()

	local signalState = SignalsReact.useSignalState(Game.getVotesStore(false).getAndFetchVote(universeId).data)
	local signalState2 = SignalsReact.useSignalState(Game.getVotesStore(false).getAndFetchUserVote(universeId).data)

	local gameInfoStore = Game.getGameInfoStore(false)
	local signalState3 = SignalsReact.useSignalState(gameInfoStore.getAndFetchGameInfo(universeId).data)
	local rootPlaceId = signalState3 and signalState3.rootPlaceId

	local callback = React.useCallback(function(flag: boolean?)
		local votesStore = Game.getVotesStore(false)
		return votesStore.updateUserVote(universeId, flag)
	end, { universeId })

	local callback2 = React.useCallback(function(data)
		if data == nil then
			return
		end

		if data.type == "error" then
			local toastMessage = "Feature.Toast.VoteError.Default"
			local reasonForNotVoteable = data.reasonForNotVoteable
			if reasonForNotVoteable == "PlayGame" then
				toastMessage = "Feature.Toast.VoteError.PlayGame"
			elseif reasonForNotVoteable == "FloodCheckThresholdMet" then
				toastMessage = "Feature.Toast.VoteError.FloodCheckThresholdMet"
			elseif reasonForNotVoteable == "AssetNotVoteable" then
				toastMessage = "Feature.Toast.VoteError.AssetNotVoteable"
			end

			dispatch(SetCurrentToastMessage({
				toastType = ToastType.NetworkingError,
				toastMessage = toastMessage,
			}))
		elseif data.type == "success" then
			local userVote = data.userVote

			if GetFFlagEdpPlayerFeedbackEnabled() and userVote ~= nil and rootPlaceId then
				local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(false)
				userVoteFeedbackMetadataStore.getAndFetchUserVoteFeedbackMetadata(rootPlaceId)
			end
		end
	end, { rootPlaceId, dispatch })

	local optimisticUpdateStatus = useOptimisticUpdateStatus(callback, callback2)

	local callback3 = React.useCallback(
		function(flag: boolean?)
			local userVote = signalState2 and signalState2.userVote

			local flag2 = flag

			if userVote == flag then
				flag2 = nil
			end

			if rootPlaceId then
				gameVote({
					uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
					placeId = rootPlaceId,
					vote = convertBooleanToVoteForAnalytics(flag2), -- inferred equivalent call
					prevVote = convertBooleanToVoteForAnalytics(userVote), -- inferred equivalent call
					targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then universeId else nil,
				}, "ExperienceDetailsVoteChip")
			end

			if GetFFlagEdpPlayerFeedbackEnabled() and rootPlaceId then
				local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(false)
				userVoteFeedbackMetadataStore.clearItem(rootPlaceId)
			end

			optimisticUpdateStatus(flag2)
		end,
		{
			universeId,
			signalState2,
			rootPlaceId,
			optimisticUpdateStatus,
			dispatch,
		}
	)

	local leadingOnActivated = React.useCallback(function()
		callback3(true)
	end, { callback3 })

	local trailingOnActivated = React.useCallback(function()
		callback3(false)
	end, { callback3 })

	local ratingDisplayText = React.useMemo(function()
		return VotesUtils.getRatingDisplayText(signalState)
	end, { signalState })

	local leadingIconVariant = React.useMemo(function()
		if signalState2 and signalState2.userVote == true then
			return IconVariant.Filled
		end
		return IconVariant.Regular
	end, { signalState2 })

	local trailingIconVariant = React.useMemo(function()
		if signalState2 and signalState2.userVote == false then
			return IconVariant.Filled
		end
		return IconVariant.Regular
	end, { signalState2 })

	local appPolicy = useAppPolicy(function(p)
		return p.getGamePlaysAndRatings()
	end)

	if not appPolicy then
		return nil
	end

	return React.createElement(SduiDualActionChip, {
		text = ratingDisplayText,
		leadingIconName = Foundation.Enums.IconName.ThumbUp,
		leadingIconVariant = leadingIconVariant,
		leadingOnActivated = leadingOnActivated,
		trailingIconName = Foundation.Enums.IconName.ThumbDown,
		trailingIconVariant = trailingIconVariant,
		trailingOnActivated = trailingOnActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsVoteChip)