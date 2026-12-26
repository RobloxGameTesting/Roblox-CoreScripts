local ExperienceService = game:GetService("ExperienceService")
local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local VideoUtils = script:FindFirstAncestor("VideoUtils")

local parent = VideoUtils.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavigationFocus = require(parent.Navigation).useNavigationFocus

local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local VideoPlaybackCoordinator = require(VideoUtils.VideoPlaybackCoordinator)
local ViewportVideoAutoplayController = require(VideoUtils.ViewportVideoAutoplayController)
local useTargetedWinner = require(VideoUtils.useTargetedWinner)

local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen

local FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback

local FIntVideoPlaybackDetectorScanDebounceInMilliseconds = require(parent.SharedFlags).FIntVideoPlaybackDetectorScanDebounceInMilliseconds
local FFlagEnableOnScreenAPIIntegration = require(parent.SharedFlags).FFlagEnableOnScreenAPIIntegration

local useIsRouteOnScreen =
	if FFlagEnableOnScreenAPIIntegration then require(parent.RobloxAppNavigation).useIsRouteOnScreen else nil

local FFlagLuaAppVideoViewportTargetedWinnerSubscription = require(parent.SharedFlags).FFlagLuaAppVideoViewportTargetedWinnerSubscription

local v = {
	instance = nil,
	shouldUseDwell = true,
	isUserIntentWinner = if FFlagLuaAppOneByTwoHoverIdleAutoplay then false else nil,
}
local signal = Signals.createSignal(v)

local v2 = FIntVideoPlaybackDetectorScanDebounceInMilliseconds / 1000

local function VideoViewportPlaybackDetector(data)
	local v = if FFlagEnableOnScreenAPIIntegration then useIsRouteOnScreen() else useNavigationFocus()

	local vector = useSelector(function(p)
		return p.ScreenSize
	end)

	local y = useSelector(function(p)
		return p.TopBar.topBarHeight
	end)

	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)

	local result2 = React.useMemo(function()
		return {
			min = Vector2.new(0, y),
			max = Vector2.new(vector.X, vector.Y - result.bottom),
		}
	end, { y, vector, result })

	local v3 = if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
		then data.viewportVideoAutoplayController ~= nil and data.viewportVideoAutoplayController:getAdsPlaybackCoordinator() == data.videoPlaybackCoordinator
		else nil

	if FFlagLuaAppVideoViewportTargetedWinnerSubscription then
		useTargetedWinner(data, v, v3)
	end

	local signalState = SignalsReact.useSignalState(
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and data.viewportVideoAutoplayController and not FFlagLuaAppVideoViewportTargetedWinnerSubscription then data.viewportVideoAutoplayController:getWinnerStateForCoordinator(data.videoPlaybackCoordinator) elseif data.viewportVideoAutoplayController and not FFlagLuaAppVideoViewportTargetedWinnerSubscription then data.viewportVideoAutoplayController.getWinnerState else signal
	)

	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		React.useEffect(
			function()
				local viewportVideoAutoplayController = data.viewportVideoAutoplayController
				local current = data.itemFrameRef.current
				if
					not viewportVideoAutoplayController
					or not viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
					or not current
				then
					return
				end

				viewportVideoAutoplayController:setCandidateUserIntent(current, data.hasVideoPlaybackUserIntent == true)

				return function()
					viewportVideoAutoplayController:setCandidateUserIntent(current, false)
				end
			end,
			{
				data.viewportVideoAutoplayController,
				data.itemFrameRef,
				data.hasVideoPlaybackUserIntent,
			}
		)
	end

	React.useEffect(
		function()
			local viewportVideoAutoplayController = data.viewportVideoAutoplayController
			if FFlagLuaAppVideoViewportTargetedWinnerSubscription or not viewportVideoAutoplayController then
				return
			end

			local current = data.itemFrameRef.current
			if current ~= nil and signalState.instance == current then
				local playbackAllowed = data.videoPlaybackCoordinator:isPlaybackAllowed(
					v,
					if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil
				)

				if playbackAllowed then
					if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and v3 then
						data.requestVideoPlayback(signalState.shouldUseDwell)
					elseif FFlagLuaAppOneByTwoHoverIdleAutoplay then
						viewportVideoAutoplayController:requestWinnerPlayback(current, data.requestVideoPlayback)
					else
						data.requestVideoPlayback(signalState.shouldUseDwell)
					end
				else
					data.cancelVideoPlayback(VideoEndReason.ExitViewport)
				end
			elseif
				FFlagLuaAppOneByTwoHoverIdleAutoplay
				and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
				and data.videoPlaybackCoordinator.playingVideoKey == data.videoKey
			then
				data.cancelVideoPlayback(VideoEndReason.ExitViewport)
			end
		end,
		{
			data.viewportVideoAutoplayController,
			data.itemFrameRef,
			data.requestVideoPlayback,
			data.cancelVideoPlayback,
			data.videoPlaybackCoordinator,
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then v3 else nil,
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then data.videoKey else nil,
			v,
			signalState,
			if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil,
		}
	)

	React.useEffect(function()
		local viewportVideoAutoplayController = data.viewportVideoAutoplayController
		if not viewportVideoAutoplayController then
			return
		end

		local onUnhideConnection = AppLifecycleObserverService.OnUnhide:Connect(function()
			viewportVideoAutoplayController:scheduleUpdateWinner("Y", nil, true)
		end)

		local connection = ExperienceService:RegisterForExperienceLeave(
			function()
				viewportVideoAutoplayController:scheduleUpdateWinner("Y", nil, true)
			end
		)

		return function()
			onUnhideConnection:Disconnect()
			connection:Disconnect()
		end
	end, { data.viewportVideoAutoplayController })

	React.useEffect(
		function()
			if data.viewportVideoAutoplayController ~= nil then
				return
			end

			local connections = {}
			local thread

			if data.itemFrameRef.current ~= nil then
				local current = data.itemFrameRef.current
				local now
				local endTime

				local function requestPlaybackIfEligible()
					now = tick()

					local playbackCandidate = data.videoPlaybackCoordinator:isPlaybackCandidate(
						v,
						if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil,
						data.itemFrameRef,
						result2,
						data.videoVisiblePercent
					)

					if playbackCandidate then
						data.requestVideoPlayback(true)
					else
						data.cancelVideoPlayback(VideoEndReason.ExitViewport)
					end
				end

				local function onItemFrameLayoutChange()
					if endTime ~= nil then
						return
					end

					local timeLeft = 0
					if now ~= nil then
						endTime = now + v2
						timeLeft = endTime - tick()
					end

					if timeLeft > 0 then
						local thread2 = task.delay(timeLeft, function()
							endTime = nil
							requestPlaybackIfEligible()
						end)
						thread = thread2
					else
						endTime = nil
						requestPlaybackIfEligible()
					end
				end

				requestPlaybackIfEligible()

				local onUnhideConnection = AppLifecycleObserverService.OnUnhide:Connect(
					function()
						requestPlaybackIfEligible()
					end
				)

				local connection = ExperienceService:RegisterForExperienceLeave(
					function()
						requestPlaybackIfEligible()
					end
				)

				connections = {
					current:GetPropertyChangedSignal("AbsolutePosition"):Connect(onItemFrameLayoutChange),
					current:GetPropertyChangedSignal("AbsoluteSize"):Connect(onItemFrameLayoutChange),
				}
				table.insert(connections, onUnhideConnection)
				table.insert(connections, connection)
			end

			return function()
				if thread then
					task.cancel(thread)
					thread = nil
				end

				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			if FFlagLuaAppEdpMediaGalleryFullScreen then data.isItemOccluded else nil,
			data.itemFrameRef,
			data.videoVisiblePercent,
			v,
			result2,
			data.videoPlaybackCoordinator,
			data.requestVideoPlayback,
			data.cancelVideoPlayback,
			data.viewportVideoAutoplayController,
		}
	)

	return nil
end

return VideoViewportPlaybackDetector