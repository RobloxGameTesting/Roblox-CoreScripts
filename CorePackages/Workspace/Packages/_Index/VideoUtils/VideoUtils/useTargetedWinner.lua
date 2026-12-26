local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local VideoPlaybackCoordinator = require(VideoUtils.VideoPlaybackCoordinator)
local ViewportVideoAutoplayController = require(VideoUtils.ViewportVideoAutoplayController)

local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback

local v = table.freeze({ isWinner = false, shouldUseDwell = false })
local signal = Signals.createSignal(v)

local function verdictEquals(a, b): boolean
	return a.isWinner == b.isWinner
		and a.shouldUseDwell == b.shouldUseDwell
		and a.isUserIntentWinner == b.isUserIntentWinner
end

local function useTargetedWinner(data, flag: boolean, flag2: boolean)
	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(nil)
		return { get = signal, set = set }
	end, {})

	React.useEffect(function()
		if result.get(false) ~= data.itemFrameRef.current then
			result.set(data.itemFrameRef.current)
		end
	end)

	local result2 = React.useMemo(
		function()
			local viewportVideoAutoplayController = data.viewportVideoAutoplayController
			if not viewportVideoAutoplayController then
				return signal
			end

			local winnerState = if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
				then viewportVideoAutoplayController:getWinnerStateForCoordinator(data.videoPlaybackCoordinator)
				else viewportVideoAutoplayController.getWinnerState
			return Signals.createComputed(function(p)
				local result2 = winnerState(p)
				local instance = result.get(p)
				local v2

				if instance ~= nil and result2.instance == instance then
					v2 = {
						isWinner = true,
						shouldUseDwell = result2.shouldUseDwell,
						isUserIntentWinner =
							if FFlagLuaAppOneByTwoHoverIdleAutoplay then result2.isUserIntentWinner else nil,
					}
				else
					v2 = v
				end

				return v2
			end, verdictEquals)
		end,
		{
			data.viewportVideoAutoplayController,
			result,
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then data.videoPlaybackCoordinator else nil,
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then flag2 else nil,
		}
	)

	local signalState = SignalsReact.useSignalState(result2)

	React.useEffect(
		function()
			local viewportVideoAutoplayController = data.viewportVideoAutoplayController
			if not viewportVideoAutoplayController then
				return
			end

			if not signalState.isWinner then
				if
					FFlagLuaAppOneByTwoHoverIdleAutoplay
					and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
					and data.videoPlaybackCoordinator.playingVideoKey == data.videoKey
				then
					data.cancelVideoPlayback(VideoEndReason.ExitViewport)
				end
				return
			end

			local playbackAllowed = data.videoPlaybackCoordinator:isPlaybackAllowed(
				flag,
				if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil
			)
			if not playbackAllowed then
				data.cancelVideoPlayback(VideoEndReason.ExitViewport)
			elseif FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and flag2 then
				data.requestVideoPlayback(signalState.shouldUseDwell)
			elseif FFlagLuaAppOneByTwoHoverIdleAutoplay then
				viewportVideoAutoplayController:requestWinnerPlayback(result.get(false), data.requestVideoPlayback)
			else
				data.requestVideoPlayback(signalState.shouldUseDwell)
			end
		end,
		{
			data.viewportVideoAutoplayController,
			data.videoPlaybackCoordinator,
			data.requestVideoPlayback,
			data.cancelVideoPlayback,
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then flag2 else nil,
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then data.videoKey else nil,
			result,
			flag,
			signalState,
			if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil,
		}
	)
end

return useTargetedWinner