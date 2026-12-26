local ExperienceService = game:GetService("ExperienceService")
local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus

local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local FeedVideoPlaybackContext = require(script.Parent.FeedVideoPlaybackContext)
local VideoPlaybackCoordinator = require(script.Parent.VideoPlaybackCoordinator)
local VideoPlaybackDetectionMethod = require(script.Parent.VideoPlaybackDetectionMethod)
local ViewportVideoAutoplayController = require(script.Parent.ViewportVideoAutoplayController)

local FFlagLuaAppSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressVideoDetectorDuringScroll
local FFlagLuaAppVideoAutoplayFeedElection = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayFeedElection
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview
local FFlagLuaAppVideoAutoplayPause = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayPause
local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport
local FFlagEnableOnScreenAPIIntegration = require(parent.SharedFlags).FFlagEnableOnScreenAPIIntegration

local useIsRouteOnScreen =
	if FFlagEnableOnScreenAPIIntegration then require(parent.RobloxAppNavigation).useIsRouteOnScreen else nil

local function useFeedVideoPlaybackContext(flag: boolean?, flag2: boolean?, p, p2, flag3: boolean?, flag4: boolean?)
	local v = if FFlagEnableOnScreenAPIIntegration then useIsRouteOnScreen() else useNavigationFocus()

	local isTouch = if FFlagLuaAppSuppressVideoDetectorDuringScroll
		then Responsive.usePreferredInput() == Responsive.Input.Touch
		else nil

	local state, setState
	if FFlagLuaAppSuppressVideoDetectorDuringScroll then
		state, setState = React.useState(false)
	end
	local v2 = if FFlagLuaAppVideoAutoplayPause and flag3 == true then true else nil

	local flag5 = (not FFlagLuaAppVideoAutoplayPause or not v2) and not v
	local v3 = FFlagLuaAppSuppressVideoDetectorDuringScroll and state == true

	local feedVideoPlaybackContext = React.useMemo(
		function()
			return FeedVideoPlaybackContext.new(
				if FFlagLuaAppOneByTwoHoverIdleAutoplay then nil else flag,
				if FFlagLuaAppVideoAutoplayFeedElection then flag2 else nil,
				if FFlagLuaAppOneByTwoHoverIdleAutoplay then p else nil,
				if FFlagLuaAppSduiSearchResultsVideoPreview then p2 else nil
			)
		end,
		{
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then p else flag,
			if FFlagLuaAppVideoAutoplayFeedElection then flag2 else nil,
			if FFlagLuaAppSduiSearchResultsVideoPreview then p2 else nil,
		}
	)

	local result = React.useMemo(
		function()
			if flag5 or FFlagLuaAppSuppressVideoDetectorDuringScroll and v3 then
				return setmetatable({
					videoPlaybackCoordinator = feedVideoPlaybackContext.videoPlaybackCoordinator,
					viewportVideoAutoplayController = feedVideoPlaybackContext.viewportVideoAutoplayController,
					disablePlayback = if FFlagLuaAppSuppressVideoDetectorDuringScroll and not flag5 then nil else true,

					disableDetectors = if FFlagLuaAppSuppressVideoDetectorDuringScroll and v3 then true else nil,
				}, FeedVideoPlaybackContext)
			end

			return feedVideoPlaybackContext
		end,
		{
			feedVideoPlaybackContext,
			flag5,
			if FFlagLuaAppSuppressVideoDetectorDuringScroll then v3 else nil,
		}
	)

	if FFlagLuaAppVideoAutoplayPause then
		local current = flag4 == true or v2 == true and not v
		local ref = if FFlagPromptsVideoSheetSupport then React.useRef(current) else nil
		if FFlagPromptsVideoSheetSupport and ref then
			ref.current = current
		end

		React.useEffect(function()
			local viewportVideoAutoplayController = feedVideoPlaybackContext.viewportVideoAutoplayController
			if viewportVideoAutoplayController then
				local paused
				if FFlagPromptsVideoSheetSupport then
					paused = current or VideoPlaybackCoordinator.isExclusiveHeld()
				else
					paused = current
				end

				viewportVideoAutoplayController:setPaused(paused)
			end
		end, { feedVideoPlaybackContext.viewportVideoAutoplayController, current })

		if FFlagPromptsVideoSheetSupport then
			React.useEffect(function()
				local viewportVideoAutoplayController = feedVideoPlaybackContext.viewportVideoAutoplayController
				local ref2 = ref
				return VideoPlaybackCoordinator.registerFeedPauseHandler(function(flag: boolean)
					local current = ref2.current or flag
					if viewportVideoAutoplayController then
						viewportVideoAutoplayController:setPaused(current)
					elseif current then
						feedVideoPlaybackContext.videoPlaybackCoordinator:reset(VideoEndReason.OverlayTakeover)
					end
				end)
			end, { feedVideoPlaybackContext })
		end
	end

	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		React.useEffect(function()
			local viewportVideoAutoplayController = feedVideoPlaybackContext.viewportVideoAutoplayController
			if
				v
				and viewportVideoAutoplayController
				and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
			then
				viewportVideoAutoplayController:scheduleUpdateWinner("Y", nil, true)
			end
		end, { feedVideoPlaybackContext.viewportVideoAutoplayController, v })
	end

	local callback = React.useCallback(
		function()
			if result.viewportVideoAutoplayController then
				if FFlagLuaAppSuppressVideoDetectorDuringScroll then
					result.viewportVideoAutoplayController:setSuppressDetectorsDuringScroll(
						isTouch == true
					)
				end
				result.viewportVideoAutoplayController:onScrollStart()
			end
			if FFlagLuaAppSuppressVideoDetectorDuringScroll and isTouch and setState then
				setState(true)
			end
		end,
		{
			result.viewportVideoAutoplayController,
			if FFlagLuaAppSuppressVideoDetectorDuringScroll then isTouch else nil,
		}
	)

	local callback2 = React.useCallback(function(p: number)
		if FFlagLuaAppSuppressVideoDetectorDuringScroll and setState then
			setState(false)
		end
		if result.viewportVideoAutoplayController then
			result.viewportVideoAutoplayController:onScrollSettled("Y", p, nil)
		end
	end, { result.viewportVideoAutoplayController })

	if FFlagLuaAppSuppressVideoDetectorDuringScroll then
		React.useEffect(function()
			local viewportVideoAutoplayController = result.viewportVideoAutoplayController
			if not viewportVideoAutoplayController or not isTouch then
				return
			end

			local onHideConnection = AppLifecycleObserverService.OnHide:Connect(function()
				viewportVideoAutoplayController:reset(VideoEndReason.AppBackgrounded)
			end)
			local connection = ExperienceService:RegisterForExperienceJoin(function()
				viewportVideoAutoplayController:reset(VideoEndReason.ExperienceLaunched)
			end)

			return function()
				onHideConnection:Disconnect()
				connection:Disconnect()
			end
		end, { result.viewportVideoAutoplayController, isTouch })
	end

	return result, callback, callback2
end

return useFeedVideoPlaybackContext