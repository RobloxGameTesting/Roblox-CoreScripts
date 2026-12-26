local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent
local AppCommonLib = require(parent.AppCommonLib)
local ArgCheck = require(parent.ArgCheck)
local Signal = AppCommonLib.Signal

local VideoAnalyticsTypes = require(VideoUtils.Analytics.VideoAnalyticsTypes)
local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local getIsInstanceVisible = require(VideoUtils.getIsInstanceVisible)

local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport

local VideoPlaybackCoordinator = {}
VideoPlaybackCoordinator.__index = VideoPlaybackCoordinator

VideoPlaybackCoordinator.preferredFramerateThrottling = false
VideoPlaybackCoordinator.isSettingFramerateThrottleAllowedByPolicy = false

local count = 0

local states = {}
local count2 = 0
local set = {}
local default

VideoPlaybackCoordinator.exclusiveHoldChanged = if FFlagPromptsVideoSheetSupport then Signal.new() else nil

function VideoPlaybackCoordinator.new()
	local self = {
		changed = Signal.new(),
		playingVideoKey = nil,
		currentPlaybackSessionId = nil,
		currentplaybackSessionStartTime = nil,
		videoAnalytics = nil,
		playingVideoItemIndex = nil,
		videoDwellTaskHandles = {},
	}

	setmetatable(self, VideoPlaybackCoordinator)

	return self
end

function VideoPlaybackCoordinator:__setRunServiceThrottleFramerateEnabled(throttleFramerateEnabled: boolean)
	if not VideoPlaybackCoordinator.isSettingFramerateThrottleAllowedByPolicy then
		return
	end

	RunService:setThrottleFramerateEnabled(throttleFramerateEnabled)
end

function VideoPlaybackCoordinator:isPlaybackAllowed(flag: boolean, flag2: boolean?): boolean
	if FFlagLuaAppEdpMediaGalleryFullScreen and flag2 or not flag then
		return false
	end

	return true
end

function VideoPlaybackCoordinator:isPlaybackCandidate(flag: boolean, flag2: boolean?, p, p2, p3: number)
	if not self:isPlaybackAllowed(flag, flag2) then
		return false
	end

	return getIsInstanceVisible(p.current, p2, p3)
end

function VideoPlaybackCoordinator:forcePlayback(
	playingVideoKey: string,
	p: string,
	playingVideoItemIndex: number?,
	videoAnalytics
)
	if self.playingVideoKey == playingVideoKey then
		return
	end

	self:__cancelCurrentPlayback(p, playingVideoItemIndex, nil, self.videoAnalytics)
	self:requestPlayback(playingVideoKey, false, 0, playingVideoItemIndex, videoAnalytics)
end

function VideoPlaybackCoordinator:requestPlayback(
	playingVideoKey: string,
	flag: boolean,
	duration: number,
	playingVideoItemIndex: number?,
	videoAnalytics
)
	if FFlagPromptsVideoSheetSupport and self == default and #states > 0 then
		return
	end

	if self.playingVideoKey == playingVideoKey then
		return
	end

	if self.videoDwellTaskHandles[playingVideoKey] ~= nil then
		return
	end

	if flag then
		local thread = task.delay(duration, function()
			self.videoDwellTaskHandles[playingVideoKey] = nil
			self:__startPlayback(playingVideoKey, playingVideoItemIndex, videoAnalytics)
		end)

		self.videoDwellTaskHandles[playingVideoKey] = thread
	else
		self:__startPlayback(playingVideoKey, playingVideoItemIndex, videoAnalytics)
	end
end

function VideoPlaybackCoordinator:__startPlayback(
	playingVideoKey: string,
	playingVideoItemIndex: number?,
	videoAnalytics
)
	self:__setRunServiceThrottleFramerateEnabled(false)

	if self.playingVideoKey == nil then
		count += 1
	end

	self.playingVideoKey = playingVideoKey
	self.currentPlaybackSessionId = HttpService:GenerateGUID(false)
	self.currentPlaybackSessionStartTime = tick()
	self.videoAnalytics = videoAnalytics
	self.playingVideoItemIndex = playingVideoItemIndex

	if videoAnalytics then
		videoAnalytics.reportVideoPlay(playingVideoItemIndex, self.currentPlaybackSessionId)
	end

	self.changed:fire(playingVideoKey)
end

function VideoPlaybackCoordinator:cancelPlayback(playingVideoKey: string, p: string, p2: number?, p3)
	if self.playingVideoKey == playingVideoKey then
		self:__cancelCurrentPlayback(p, p2, nil, p3)
	elseif self.videoDwellTaskHandles[playingVideoKey] ~= nil then
		local videoDwellTaskHandle = self.videoDwellTaskHandles[playingVideoKey]
		task.cancel(videoDwellTaskHandle)
		self.videoDwellTaskHandles[playingVideoKey] = nil
	end

	if count == 0 then
		self:__setRunServiceThrottleFramerateEnabled(VideoPlaybackCoordinator.preferredFramerateThrottling)
	end
end

function VideoPlaybackCoordinator:reset(overlayTakeover: string, _: number?, p: string?, _)
	if self.playingVideoKey ~= nil then
		self:__cancelCurrentPlayback(overlayTakeover, self.playingVideoItemIndex, p, self.videoAnalytics)
	end

	for _, thread in self.videoDwellTaskHandles do
		if thread ~= nil then
			task.cancel(thread)
		end
	end
	self.videoDwellTaskHandles = {}

	if count == 0 then
		self:__setRunServiceThrottleFramerateEnabled(VideoPlaybackCoordinator.preferredFramerateThrottling)
	end

	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and self.onPlaybackReset then
		self.onPlaybackReset(overlayTakeover, p)
	end
end

function VideoPlaybackCoordinator:cancelPendingDwells()
	for _, thread in self.videoDwellTaskHandles do
		if thread ~= nil then
			task.cancel(thread)
		end
	end
	self.videoDwellTaskHandles = {}
end

function VideoPlaybackCoordinator:__cancelCurrentPlayback(p: string, p2: number?, p3: string?, p4)
	local currentPlaybackSessionStartTime = self.currentPlaybackSessionStartTime

	if p4 then
		local now = tick()
		ArgCheck.assert(currentPlaybackSessionStartTime and currentPlaybackSessionStartTime <= now)

		local elapsed
		if currentPlaybackSessionStartTime and currentPlaybackSessionStartTime <= now then
			elapsed = now - currentPlaybackSessionStartTime
		else
			elapsed = -1
		end

		p4.reportVideoEnd(p2, p, self.currentPlaybackSessionId, elapsed, p3)
	end

	if self.playingVideoKey ~= nil then
		count -= 1
	end

	self.playingVideoKey = nil
	self.currentPlaybackSessionId = nil
	self.currentPlaybackSessionStartTime = nil
	self.videoAnalytics = nil
	self.playingVideoItemIndex = nil
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		self.changed:fire(nil, p)
	else
		self.changed:fire(nil)
	end
end

function VideoPlaybackCoordinator:setIsSettingFramerateThrottleAllowedByPolicy(isSettingFramerateThrottleAllowedByPolicy: boolean)
	VideoPlaybackCoordinator.isSettingFramerateThrottleAllowedByPolicy = isSettingFramerateThrottleAllowedByPolicy
end

function VideoPlaybackCoordinator:setPreferredFramerateThrottling(preferredFramerateThrottling: boolean)
	VideoPlaybackCoordinator.preferredFramerateThrottling = preferredFramerateThrottling
end
function VideoPlaybackCoordinator.isAnyPlaying(): boolean
	return count > 0
end

local videoPlaybackCoordinator

local function getExclusiveCoordinator() -- 1 equivalent call inferred from this helper
	if videoPlaybackCoordinator == nil then
		videoPlaybackCoordinator = VideoPlaybackCoordinator.new()
	end

	return videoPlaybackCoordinator
end

local function notifyFeedPauseHandlers(flag: boolean)
	local keys = {}
	for key in set do
		table.insert(keys, key)
	end
	for _, key in keys do
		key(flag)
	end
	VideoPlaybackCoordinator.exclusiveHoldChanged:fire(flag)
end

function VideoPlaybackCoordinator.isExclusiveHeld()
	return FFlagPromptsVideoSheetSupport and #states > 0
end

function VideoPlaybackCoordinator.registerFeedPauseHandler(callback)
	if not FFlagPromptsVideoSheetSupport then
		return function() end
	end

	set[callback] = true
	if #states > 0 then
		callback(true)
	end

	return function()
		set[callback] = nil
	end
end

function VideoPlaybackCoordinator.acquireExclusivePlayback(p: string, onActiveChanged)
	if not FFlagPromptsVideoSheetSupport then
		return function() end
	end
	local exclusiveCoordinator = getExclusiveCoordinator() -- inferred equivalent call
	local state = states[#states]
	if state ~= nil and state.isActive then
		state.isActive = false
		exclusiveCoordinator:cancelPlayback(state.key, VideoEndReason.OverlayTakeover)
		state.onActiveChanged(false)
	end

	count2 += 1
	local text = `{p}_{count2}`
	local state2 = {
		key = text,
		onActiveChanged = onActiveChanged,
		isActive = false,
	}
	table.insert(states, state2)

	if #states == 1 then
		notifyFeedPauseHandlers(true)
		VideoPlaybackCoordinator.default:reset(VideoEndReason.OverlayTakeover)
	end

	if states[#states] == state2 then
		state2.isActive = true
		exclusiveCoordinator:requestPlayback(text, false, 0)
		onActiveChanged(true)
	end

	local done = false
	return function()
		if done then
			return
		end
		done = true

		local index = table.find(states, state2)
		if index == nil then
			return
		end

		local flag = index == #states
		table.remove(states, index)

		if state2.isActive then
			state2.isActive = false
			exclusiveCoordinator:cancelPlayback(text, VideoEndReason.Unmounted)
		end

		if flag then
			local state = states[#states]
			if state ~= nil then
				state.isActive = true
				exclusiveCoordinator:requestPlayback(state.key, false, 0)
				state.onActiveChanged(true)
			else
				notifyFeedPauseHandlers(false)
			end
		end
	end
end

VideoPlaybackCoordinator.default = VideoPlaybackCoordinator.new()
default = VideoPlaybackCoordinator.default

return VideoPlaybackCoordinator