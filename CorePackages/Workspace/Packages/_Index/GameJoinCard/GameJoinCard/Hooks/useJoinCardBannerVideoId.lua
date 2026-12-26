local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local getGameMediaStore = DataHydration.Game.getGameMediaStore

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameMediaImageType = DiscoveryTypes.GameMediaImageType
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum

local VideoUtils = require(parent.VideoUtils)
local isVideoEligibleForPlayability = VideoUtils.isVideoEligibleForPlayability
local useCanDevicePlayVideoPreview = VideoUtils.useCanDevicePlayVideoPreview
local EdpVideoBlockingConfig = VideoUtils.EdpVideoBlockingConfig

local function isValidVideoId(videoId): boolean -- 1 equivalent call inferred from this helper
	if videoId == nil then
		return false
	end
	local text = tostring(videoId)
	return text ~= "" and text ~= "0"
end

local function useJoinCardBannerVideoId(kind: string, playabilityStatus: string?, flag: boolean)
	local fetchGameMedia = getGameMediaStore(false).getAndFetchGameMedia(kind)
	local signalState = SignalsReact.useSignalState(fetchGameMedia.data)

	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(EdpVideoBlockingConfig, kind, "GameJoinCard")

	return React.useMemo(function()
		if not flag or kind == "" or playabilityStatus == nil or signalState == nil then
			return nil
		end

		local videoEligibleForPlayability = isVideoEligibleForPlayability(true, {
			isPlayable = playabilityStatus == PlayabilityStatusEnum.Playable,
			playabilityStatus = playabilityStatus,
		})
		if not videoEligibleForPlayability then
			return nil
		end

		local videoId
		for _, state in signalState do
			if state.assetTypeId ~= GameMediaImageType.YouTubeVideo and isValidVideoId(state.videoId) then -- inferred equivalent call
				videoId = tostring(state.videoId)
				break
			end
		end

		if videoId == nil or not canDevicePlayVideoPreview() then
			return nil
		end

		return videoId
	end, { flag, kind, playabilityStatus, signalState, canDevicePlayVideoPreview })
end

return useJoinCardBannerVideoId