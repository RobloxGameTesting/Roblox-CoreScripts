local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local ViewportVideoAutoplayMode = require(VideoUtils.ViewportVideoAutoplayMode)
local VideoPlaybackCoordinator = require(VideoUtils.VideoPlaybackCoordinator)
local VideoPlaybackDetectionMethod = require(VideoUtils.VideoPlaybackDetectionMethod)
local ViewportVideoAutoplayController = require(VideoUtils.ViewportVideoAutoplayController)

local FFlagLuaAppVideoAutoplayFeedElection = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayFeedElection
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local FeedVideoPlaybackContext = {}
FeedVideoPlaybackContext.__index = FeedVideoPlaybackContext

function FeedVideoPlaybackContext.new(flag: boolean?, flag2: boolean?, p, p2)
	local videoPlaybackCoordinator = VideoPlaybackCoordinator.new()
	local v
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		if p == VideoPlaybackDetectionMethod.Viewport then
			v = ViewportVideoAutoplayMode.AutoplayAllCandidates
		elseif p == VideoPlaybackDetectionMethod.Hover then
			v = ViewportVideoAutoplayMode.UserIntentWithSelectiveAutoplay
		end
	end

	local viewportVideoAutoplayController
	if FFlagLuaAppOneByTwoHoverIdleAutoplay and v ~= nil then
		viewportVideoAutoplayController = ViewportVideoAutoplayController.new(
			videoPlaybackCoordinator,
			if FFlagLuaAppVideoAutoplayFeedElection then flag2 else nil,
			v,
			if FFlagLuaAppSduiSearchResultsVideoPreview then p2 else nil
		)
	end

	if flag then
		viewportVideoAutoplayController = ViewportVideoAutoplayController.new(
			videoPlaybackCoordinator,
			if FFlagLuaAppVideoAutoplayFeedElection then flag2 else nil,
			nil,
			if FFlagLuaAppSduiSearchResultsVideoPreview then p2 else nil
		)
	end

	local self = {
		videoPlaybackCoordinator = videoPlaybackCoordinator,
		viewportVideoAutoplayController = viewportVideoAutoplayController,
	}

	setmetatable(self, FeedVideoPlaybackContext)

	return self
end

return FeedVideoPlaybackContext