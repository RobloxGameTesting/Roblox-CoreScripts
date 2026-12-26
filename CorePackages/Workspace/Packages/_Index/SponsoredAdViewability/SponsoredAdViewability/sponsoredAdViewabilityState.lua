local calculateIntersectionRatio = require(script.Parent.calculateIntersectionRatio)
local sponsoredAdViewabilityTypes = require(script.Parent.sponsoredAdViewabilityTypes)

local highestProgresses = { 0, 25, 50, 75, 100 }

local milestoneLabels = {
	IabDisplayStandard = "IabDisplayStandard",
	IabDisplayLarge = "IabDisplayLarge",
	FullView = "FullView",
	IabVideoStandard = "IabVideoStandard",
	FullViewVideo = "FullViewVideo",
}

local function newBand(threshold: number, currentContinuousMs: number?) -- 2 equivalent calls inferred from this helper
	if currentContinuousMs == nil then
		return { threshold = threshold, enteredAtMs = nil, cumulativeMs = 0, maxContinuousMs = 0 }
	end
	return {
		threshold = threshold,
		enteredAtMs = nil,
		currentContinuousMs = currentContinuousMs,
		pendingContinuity = false,
		cumulativeMs = 0,
		maxContinuousMs = 0,
	}
end

local function recordClosedWindow(state, maxContinuousMs: number) -- 2 equivalent calls inferred from this helper
	state.cumulativeMs += maxContinuousMs
	if maxContinuousMs > state.maxContinuousMs then
		state.maxContinuousMs = maxContinuousMs
	end
	state.enteredAtMs = nil
end

local function closeWindow(state, p: number?) -- 34 equivalent calls inferred from this helper
	local enteredAtMs = state.enteredAtMs
	local currentContinuousMs = state.currentContinuousMs
	if currentContinuousMs ~= nil then
		if enteredAtMs == nil and not state.pendingContinuity then
			return
		end
		recordClosedWindow(state, currentContinuousMs) -- inferred equivalent call
		state.currentContinuousMs = 0
		state.pendingContinuity = false
		return
	end

	if enteredAtMs == nil then
		return
	end
	recordClosedWindow(state, assert(p, "image band requires an end timestamp") - enteredAtMs) -- inferred equivalent call
end

local function updateBandTimer(band, p: number, enteredAtMs: number) -- 3 equivalent calls inferred from this helper
	if band.threshold <= p then
		if band.enteredAtMs == nil then
			band.enteredAtMs = enteredAtMs
		end
	else
		closeWindow(band, enteredAtMs) -- inferred equivalent call
	end
end

local function durationAsOf(band, p: number?) -- 10 equivalent calls inferred from this helper
	local cumulativeMs, maxContinuousMs = band.cumulativeMs, band.maxContinuousMs
	local enteredAtMs = band.enteredAtMs
	local currentContinuousMs = band.currentContinuousMs
	local v
	if currentContinuousMs ~= nil then
		if enteredAtMs ~= nil or band.pendingContinuity then
			v = currentContinuousMs
		end
	elseif enteredAtMs ~= nil then
		v = assert(p, "image band requires the current timestamp") - enteredAtMs
	end
	if v ~= nil then
		cumulativeMs += v
		if maxContinuousMs < v then
			maxContinuousMs = v
		end
	end
	return cumulativeMs, maxContinuousMs
end

local function continuousVideoDurationAsOf(band) -- 1 equivalent call inferred from this helper
	if band.enteredAtMs == nil then
		return 0
	end
	return band.currentContinuousMs or 0
end

local function preserveVideoBandAcrossSourceChange(state) -- 3 equivalent calls inferred from this helper
	if state.enteredAtMs ~= nil then
		state.enteredAtMs = nil
		state.pendingContinuity = true
	end
end

local function copyGeometry(p)
	return {
		adSize = p.adSize,
		viewportBounds = {
			min = p.viewportBounds.min,
			max = p.viewportBounds.max,
		},
	}
end

local function audioOn(lastSnapshot) -- 3 equivalent calls inferred from this helper
	return lastSnapshot ~= nil and lastSnapshot.isPlaying and lastSnapshot.audioLevel > 0
end

local function isNonnegativeInteger(count): boolean -- 2 equivalent calls inferred from this helper
	return typeof(count) == "number" and count >= 0 and count % 1 == 0
end

local function isValidVideoPlaybackSnapshot(lastSnapshot)
	local playbackPositionMs = lastSnapshot.playbackPositionMs
	local loopCount = lastSnapshot.loopCount
	local endedCount = lastSnapshot.endedCount
	local audioLevel = lastSnapshot.audioLevel
	local videoLengthMs = lastSnapshot.videoLengthMs
	return typeof(lastSnapshot.isPlaying) == "boolean"
		and typeof(playbackPositionMs) == "number"
		and playbackPositionMs >= 0
		and isNonnegativeInteger(loopCount) -- inferred equivalent call
		and (endedCount == nil or isNonnegativeInteger(endedCount)) -- inferred equivalent call
		and typeof(audioLevel) == "number"
		and audioLevel >= 0
		and audioLevel <= 1
		and (videoLengthMs == nil or typeof(videoLengthMs) == "number" and videoLengthMs > 0)
end

local function realEstateOf(p: number, p2) -- 1 equivalent call inferred from this helper
	if p2 == nil then
		return 0
	end
	local viewportBounds = p2.viewportBounds
	local product = (viewportBounds.max.X - viewportBounds.min.X) * (viewportBounds.max.Y - viewportBounds.min.Y)
	if product <= 0 then
		return 0
	end
	return p * p2.adSize.X * p2.adSize.Y / product
end

local SponsoredAdViewabilityState = {}
SponsoredAdViewabilityState.__index = SponsoredAdViewabilityState

function SponsoredAdViewabilityState.new(startTimestampMs: number, flag: boolean)
	local flag2 = flag == true
	return setmetatable({
		startTimestampMs = startTimestampMs,
		_achieved = {},
		_band30 = newBand(0.3, if flag2 then 0 else nil),
		_band50 = newBand(0.5, if flag2 then 0 else nil),
		_band100 = newBand(1, if flag2 then 0 else nil),
		_inGridBand50 = if flag2 then newBand(0.5, 0) else nil, -- inferred equivalent call
		_fullscreenBand50 = if flag2 then newBand(0.5, 0) else nil, -- inferred equivalent call
		_displayLabel = nil,
		_lastSampleMs = nil,
		_lastRatio = 0,
		_lastRealEstate = 0,
		_percentWeightedSum = 0,
		_realEstateWeightedSum = 0,
		_visibleWeightedMs = 0,
		_minPercentSeen = nil,
		_maxPercentSeen = nil,
		_latchedGeometry = nil,
		_pausedAtMs = nil,
		_pausedDurationMs = 0,
		_video = if flag2
			then {
				highestProgress = nil,
				lengthMs = nil,
				cumulativePlaytimeMs = 0,
				lastSampleMs = nil,
				lastSnapshot = nil,
				isFullscreen = false,
				cumulativeAudioPlaybackMs = 0,
				cumulative100PercentAudibleMs = 0,
				maxAudioLevel = 0,
				audioOnAtEvent = false,
			}
			else nil,
		_finalized = false,
		_terminalSnapshot = nil,
	}, SponsoredAdViewabilityState)
end

function SponsoredAdViewabilityState:_classifyDisplayOnce(adSize: Vector2)
	if self._displayLabel ~= nil then
		return
	end
	local product = adSize.X * adSize.Y
	if product <= 0 then
		return
	end
	if product > 242500 then
		self._displayLabel = milestoneLabels.IabDisplayLarge
	else
		self._displayLabel = milestoneLabels.IabDisplayStandard
	end
end

function SponsoredAdViewabilityState:_tryFire(
	band,
	milestoneLabel: string,
	ms: number,
	latchedGeometry,
	list,
	value: number?
)
	if self._achieved[milestoneLabel] then
		return
	end
	local video = self._video
	local v

	if video == nil then
		local enteredAtMs = band.enteredAtMs
		v = enteredAtMs ~= nil and ms - enteredAtMs >= 1000
	else
		v = continuousVideoDurationAsOf(band) >= (value or 1000) -- inferred equivalent call
	end
	if not v then
		return
	end

	local cumulative30PercentInViewDurationMs, maxContinuous30PercentInViewDurationMs = durationAsOf(self._band30, ms) -- inferred equivalent call
	local cumulative50PercentInViewDurationMs, maxContinuous50PercentInViewDurationMs = durationAsOf(self._band50, ms) -- inferred equivalent call
	local cumulative100PercentInViewDurationMs, maxContinuous100PercentInViewDurationMs = durationAsOf(self._band100, ms) -- inferred equivalent call
	local state = {
		milestoneLabel = milestoneLabel,
		geometry = copyGeometry(latchedGeometry),
		viewabilitySessionStartTimestampMs = self.startTimestampMs,
		cumulative30PercentInViewDurationMs = cumulative30PercentInViewDurationMs,
		cumulative50PercentInViewDurationMs = cumulative50PercentInViewDurationMs,
		cumulative100PercentInViewDurationMs = cumulative100PercentInViewDurationMs,
		maxContinuous30PercentInViewDurationMs = maxContinuous30PercentInViewDurationMs,
		maxContinuous50PercentInViewDurationMs = maxContinuous50PercentInViewDurationMs,
		maxContinuous100PercentInViewDurationMs = maxContinuous100PercentInViewDurationMs,
	}
	if video ~= nil then
		local inGridBand50 = self._inGridBand50
		local fullscreenBand50 = self._fullscreenBand50
		if inGridBand50 == nil or fullscreenBand50 == nil then
			return
		end
		state.isFullScreen = video.isFullscreen
		state.videoLengthMs = video.lengthMs
		state.maxAudioLevel = video.maxAudioLevel
		state.cumulativeInGridViewDurationMs = durationAsOf(inGridBand50) -- inferred equivalent call
		state.cumulativeFullScreenViewDurationMs = durationAsOf(fullscreenBand50) -- inferred equivalent call
	end
	self._achieved[milestoneLabel] = true
	table.insert(list, state)
end

function SponsoredAdViewabilityState:_accumulate(lastSampleMs: number, p: number, p2)
	local _lastSampleMs = self._lastSampleMs
	if _lastSampleMs ~= nil and self._lastRatio > 0 then
		local difference = lastSampleMs - _lastSampleMs
		if difference > 0 then
			self._percentWeightedSum += self._lastRatio * difference
			self._realEstateWeightedSum += self._lastRealEstate * difference
			self._visibleWeightedMs += difference
		end
	end

	self._lastSampleMs = lastSampleMs
	self._lastRatio = p
	self._lastRealEstate = realEstateOf(p, p2) -- inferred equivalent call

	if p > 0 then
		if self._minPercentSeen == nil or p < self._minPercentSeen then
			self._minPercentSeen = p
		end
		if self._maxPercentSeen == nil or self._maxPercentSeen < p then
			self._maxPercentSeen = p
		end
	end
end

local function updateVideoBand(
	state,
	flag: boolean,
	flag2: boolean,
	p: number,
	p2: number,
	p3: number,
	enteredAtMs: number
) -- 5 equivalent calls inferred from this helper
	if state.pendingContinuity then
		if flag2 and state.threshold <= p2 then
			state.pendingContinuity = false
			state.enteredAtMs = enteredAtMs
			local currentContinuousMs = state.currentContinuousMs
			if flag and currentContinuousMs ~= nil then
				state.currentContinuousMs = currentContinuousMs + p3
			end
		else
			closeWindow(state) -- inferred equivalent call
		end

		return
	end

	if flag and state.threshold <= p2 then
		if p < state.threshold then
			closeWindow(state) -- inferred equivalent call
			if flag2 then
				state.enteredAtMs = enteredAtMs
			end
			return
		end
		if state.enteredAtMs == nil then
			state.enteredAtMs = enteredAtMs
		end
		local currentContinuousMs = state.currentContinuousMs
		if currentContinuousMs == nil then
			state.enteredAtMs = nil
			state.pendingContinuity = false
			return
		end
		state.currentContinuousMs = currentContinuousMs + p3
		if not flag2 then
			closeWindow(state) -- inferred equivalent call
		end
		return
	end
	closeWindow(state) -- inferred equivalent call
end

local function updateModeBand(
	band,
	flag: boolean,
	flag2: boolean,
	flag3: boolean,
	lastRatio: number,
	p: number,
	p2: number,
	lastSampleMs: number
) -- 2 equivalent calls inferred from this helper
	local v = flag or band.pendingContinuity == true
	updateVideoBand(
		band,
		flag2 and v,
		flag3 and v,
		lastRatio,
		p,
		p2,
		lastSampleMs
	)
end

local function observedVideoMovementMs(
	playbackPositionMs: number?,
	playbackPositionMs2: number?,
	loopCount: number?,
	loopCount2: number?,
	lengthMs: number?
): number -- 1 equivalent call inferred from this helper
	if playbackPositionMs == nil or playbackPositionMs2 == nil or loopCount == nil or loopCount2 == nil then
		return 0
	end

	if loopCount > loopCount2 then
		return 0
	end
	local difference = loopCount2 - loopCount
	if difference == 0 then
		return math.max(0, playbackPositionMs2 - playbackPositionMs)
	end

	if lengthMs == nil or lengthMs <= 0 then
		return 0
	end
	local difference2 = difference * lengthMs + playbackPositionMs2 - playbackPositionMs
	return math.max(0, difference2)
end

local function videoProgressPercent(flag: boolean, lengthMs: number?, playbackPositionMs: number): number -- 1 equivalent call inferred from this helper
	if flag then
		return 100
	end
	if lengthMs == nil or lengthMs <= 0 then
		return 0
	end
	return math.clamp(playbackPositionMs / lengthMs * 100, 0, 100)
end

function SponsoredAdViewabilityState:_buildVideoProgressMilestone(videoProgress: number, latchedGeometry)
	local video = self._video
	local inGridBand50 = self._inGridBand50
	local fullscreenBand50 = self._fullscreenBand50
	if video == nil or inGridBand50 == nil or fullscreenBand50 == nil then
		return nil
	end
	local cumulative30PercentInViewDurationMs, maxContinuous30PercentInViewDurationMs = durationAsOf(self._band30) -- inferred equivalent call
	local cumulative50PercentInViewDurationMs, maxContinuous50PercentInViewDurationMs = durationAsOf(self._band50) -- inferred equivalent call
	local cumulative100PercentInViewDurationMs, maxContinuous100PercentInViewDurationMs = durationAsOf(self._band100) -- inferred equivalent call
	local cumulativeInGridViewDurationMs = durationAsOf(inGridBand50) -- inferred equivalent call
	local cumulativeFullScreenViewDurationMs = durationAsOf(fullscreenBand50) -- inferred equivalent call

	return {
		geometry = copyGeometry(latchedGeometry),
		viewabilitySessionStartTimestampMs = self.startTimestampMs,
		cumulative30PercentInViewDurationMs = cumulative30PercentInViewDurationMs,
		cumulative50PercentInViewDurationMs = cumulative50PercentInViewDurationMs,
		cumulative100PercentInViewDurationMs = cumulative100PercentInViewDurationMs,
		maxContinuous30PercentInViewDurationMs = maxContinuous30PercentInViewDurationMs,
		maxContinuous50PercentInViewDurationMs = maxContinuous50PercentInViewDurationMs,
		maxContinuous100PercentInViewDurationMs = maxContinuous100PercentInViewDurationMs,
		videoProgress = videoProgress,
		videoLengthMs = video.lengthMs,
		videoCumulativePlaytimeMs = video.cumulativePlaytimeMs,
		cumulativeAudioPlaybackDurationMs = video.cumulativeAudioPlaybackMs,
		cumulative100PercentAudibleTimeMs = video.cumulative100PercentAudibleMs,
		maxAudioLevel = video.maxAudioLevel,
		audioOnAtEvent = video.audioOnAtEvent,
		isFullScreen = video.isFullscreen,
		cumulativeInGridViewDurationMs = cumulativeInGridViewDurationMs,
		cumulativeFullScreenViewDurationMs = cumulativeFullScreenViewDurationMs,
	}
end

function SponsoredAdViewabilityState:_advanceVideo(
	lastSampleMs: number,
	lastRatio: number,
	p: number,
	latchedGeometry,
	lastSnapshot,
	isFullscreen: boolean
)
	local videoProgressMilestones = {}
	if self._video == nil or self._inGridBand50 == nil or self._fullscreenBand50 == nil then
		closeWindow(self._band30) -- inferred equivalent call
		closeWindow(self._band50) -- inferred equivalent call
		closeWindow(self._band100) -- inferred equivalent call
		return videoProgressMilestones, false, false
	end
	local video = self._video
	local inGridBand50 = self._inGridBand50
	local fullscreenBand50 = self._fullscreenBand50
	local videoLastSampleMs = video.lastSampleMs
	local videoLastSnapshot = video.lastSnapshot

	if lastSnapshot ~= nil and not isValidVideoPlaybackSnapshot(lastSnapshot) then
		lastSnapshot = nil
	end
	video.isFullscreen = isFullscreen
	video.audioOnAtEvent = audioOn(lastSnapshot) -- inferred equivalent call
	if lastSnapshot == nil then
		updateVideoBand(self._band30) -- inferred equivalent call
		updateVideoBand(self._band50) -- inferred equivalent call
		updateVideoBand(self._band100) -- inferred equivalent call
		updateVideoBand(inGridBand50) -- inferred equivalent call
		updateVideoBand(fullscreenBand50) -- inferred equivalent call
		video.lastSampleMs = lastSampleMs
		video.lastSnapshot = nil
		return videoProgressMilestones, false, false
	end
	if lastSnapshot.videoLengthMs ~= nil then
		video.lengthMs = lastSnapshot.videoLengthMs
	end
	local playbackPositionMs = lastSnapshot.playbackPositionMs
	local loopCount = lastSnapshot.loopCount
	local endedCount = lastSnapshot.endedCount or 0
	local endedCount2 = if videoLastSnapshot then videoLastSnapshot.endedCount or 0 else nil

	local observedVideoMovementMs2 = observedVideoMovementMs( -- inferred equivalent call
		if videoLastSnapshot then videoLastSnapshot.playbackPositionMs else nil,
		playbackPositionMs,
		if videoLastSnapshot then videoLastSnapshot.loopCount else nil,
		loopCount,
		video.lengthMs
	)

	local flag = videoLastSnapshot ~= nil and loopCount > videoLastSnapshot.loopCount
	local flag2 = endedCount2 ~= nil and endedCount < endedCount2
	local flag3 = endedCount2 ~= nil and not flag2 and endedCount > endedCount2
	local v = flag or flag3
	local isPlaying = videoLastSnapshot ~= nil and videoLastSnapshot.isPlaying
	local lastSnapshotIsPlaying = lastSnapshot.isPlaying

	local v2 = isPlaying and observedVideoMovementMs2 > 0 and not flag2 and (lastSnapshotIsPlaying or flag3)
	local v3 = v2 and lastSnapshotIsPlaying and not flag3

	local v4 = 0
	if videoLastSampleMs ~= nil then
		v4 = lastSampleMs - videoLastSampleMs
	end
	local v5 = if v2 then math.min(v4, observedVideoMovementMs2) else 0
	local v6 = flag3 and v2 and latchedGeometry ~= nil
	local v7 = lastSnapshotIsPlaying or v6

	for _, state in { self._band30, self._band50, self._band100 } do
		updateVideoBand(state, v2, v7, lastRatio, p, v5, lastSampleMs)
	end

	updateModeBand(inGridBand50, not isFullscreen, v2, v7, lastRatio, p, v5, lastSampleMs) -- inferred equivalent call
	updateModeBand(fullscreenBand50, isFullscreen, v2, v7, lastRatio, p, v5, lastSampleMs) -- inferred equivalent call

	if v2 then
		video.cumulativePlaytimeMs += v5

		if videoLastSnapshot ~= nil and audioOn(videoLastSnapshot) and (audioOn(lastSnapshot) or flag3) then -- inferred equivalent call
			video.cumulativeAudioPlaybackMs += v5
			video.maxAudioLevel = math.max(video.maxAudioLevel, videoLastSnapshot.audioLevel, lastSnapshot.audioLevel)
			if lastRatio >= 1 and p >= 1 then
				video.cumulative100PercentAudibleMs += v5
			end
		end
	end

	if (v2 or v) and latchedGeometry ~= nil then
		local videoProgressPercent2 = videoProgressPercent(v, video.lengthMs, playbackPositionMs) -- inferred equivalent call

		for _, highestProgress in highestProgresses do
			if
				(video.highestProgress == nil or highestProgress > video.highestProgress)
				and highestProgress <= videoProgressPercent2
			then
				local videoProgressMilestone = self:_buildVideoProgressMilestone(highestProgress, latchedGeometry)
				if videoProgressMilestone ~= nil then
					video.highestProgress = highestProgress
					table.insert(videoProgressMilestones, videoProgressMilestone)
				end
			end
		end
	end

	video.lastSampleMs = lastSampleMs
	video.lastSnapshot = lastSnapshot

	return videoProgressMilestones, v3, v6
end

function SponsoredAdViewabilityState:transitionVideoSource(lastSampleMs: number, flag: boolean?)
	local video = self._video
	local inGridBand50 = self._inGridBand50
	local fullscreenBand50 = self._fullscreenBand50
	if self._finalized or self._pausedAtMs ~= nil or video == nil or inGridBand50 == nil or fullscreenBand50 == nil then
		return
	end
	lastSampleMs = math.max(lastSampleMs, video.lastSampleMs or self.startTimestampMs)

	if flag then
		for _, state in { self._band30, self._band50, self._band100 } do
			preserveVideoBandAcrossSourceChange(state) -- inferred equivalent call
		end

		if video.isFullscreen then
			closeWindow(inGridBand50) -- inferred equivalent call
			preserveVideoBandAcrossSourceChange(fullscreenBand50) -- inferred equivalent call
		else
			preserveVideoBandAcrossSourceChange(inGridBand50) -- inferred equivalent call
			closeWindow(fullscreenBand50) -- inferred equivalent call
		end
	else
		for _, state in { self._band30, self._band50, self._band100 } do
			closeWindow(state) -- inferred equivalent call
		end
		closeWindow(inGridBand50) -- inferred equivalent call
		closeWindow(fullscreenBand50) -- inferred equivalent call
	end

	if not flag then
		video.lastSampleMs = nil
		video.lastSnapshot = nil
	end
	video.audioOnAtEvent = false
	self._lastSampleMs = lastSampleMs
	self._lastRatio = 0
	self._lastRealEstate = 0
end

function SponsoredAdViewabilityState:pause(pausedAtMs: number)
	local hasVideo = self._video ~= nil
	if hasVideo then
		if self._finalized or self._pausedAtMs ~= nil then
			return
		end
		pausedAtMs = math.max(pausedAtMs, self._lastSampleMs or self.startTimestampMs)
	else
		assert(not self._finalized, "pause called after finalize")
		assert(self._pausedAtMs == nil, "pause called while already paused")
		assert(pausedAtMs >= (self._lastSampleMs or self.startTimestampMs), "pause timestamp precedes the last sample")
	end

	self:_accumulate(pausedAtMs, 0, nil)
	if hasVideo then
		local video = self._video
		closeWindow(self._band30) -- inferred equivalent call
		closeWindow(self._band50) -- inferred equivalent call
		closeWindow(self._band100) -- inferred equivalent call
		local inGridBand50 = self._inGridBand50
		local fullscreenBand50 = self._fullscreenBand50
		if inGridBand50 ~= nil then
			closeWindow(inGridBand50) -- inferred equivalent call
		end
		if fullscreenBand50 ~= nil then
			closeWindow(fullscreenBand50) -- inferred equivalent call
		end
		video.lastSampleMs = nil
		video.lastSnapshot = nil
		video.audioOnAtEvent = false
	else
		closeWindow(self._band30, pausedAtMs) -- inferred equivalent call
		closeWindow(self._band50, pausedAtMs) -- inferred equivalent call
		closeWindow(self._band100, pausedAtMs) -- inferred equivalent call
	end
	self._pausedAtMs = pausedAtMs
end

function SponsoredAdViewabilityState:resume(lastSampleMs: number)
	local pausedAtMs = self._pausedAtMs
	if self._video ~= nil then
		if self._finalized or pausedAtMs == nil then
			return
		end
		lastSampleMs = math.max(lastSampleMs, pausedAtMs)
	else
		assert(not self._finalized, "resume called after finalize")
		assert(pausedAtMs ~= nil, "resume called while not paused")
		assert(lastSampleMs >= pausedAtMs, "resume timestamp precedes pause")
	end

	self._pausedDurationMs += lastSampleMs - pausedAtMs
	self._pausedAtMs = nil
	self._lastSampleMs = lastSampleMs
	self._lastRatio = 0
	self._lastRealEstate = 0
end

function SponsoredAdViewabilityState:_advance_deprecated(ms: number, p: number, latchedGeometry)
	assert(not self._finalized, "advance called after finalize")
	assert(self._pausedAtMs == nil, "advance called while paused")
	local list = {}

	if latchedGeometry ~= nil then
		self:_classifyDisplayOnce(latchedGeometry.adSize)
		self._latchedGeometry = latchedGeometry
	end

	self:_accumulate(ms, p, latchedGeometry)

	updateBandTimer(self._band30, p, ms) -- inferred equivalent call
	updateBandTimer(self._band50, p, ms) -- inferred equivalent call
	updateBandTimer(self._band100, p, ms) -- inferred equivalent call

	if latchedGeometry == nil then
		return list
	end

	local displayLabel = self._displayLabel
	if displayLabel ~= nil then
		local band = if displayLabel == milestoneLabels.IabDisplayLarge then self._band30 else self._band50
		self:_tryFire(band, displayLabel, ms, latchedGeometry, list)
	end
	self:_tryFire(self._band100, milestoneLabels.FullView, ms, latchedGeometry, list)

	return list
end

function SponsoredAdViewabilityState:advance(
	lastSampleMs: number,
	p: number,
	latchedGeometry,
	lastSnapshot,
	flag: boolean?
)
	if self._video == nil then
		return self:_advance_deprecated(lastSampleMs, p, latchedGeometry)
	end

	local list = {}
	if self._finalized or self._pausedAtMs ~= nil or lastSampleMs < (self._lastSampleMs or self.startTimestampMs) then
		return list, {}
	end

	if latchedGeometry ~= nil then
		self._latchedGeometry = latchedGeometry
	end

	local lastRatio = self._lastRatio
	self:_accumulate(lastSampleMs, p, latchedGeometry)

	local videoProgressMilestones, v, v2 = self:_advanceVideo(
		lastSampleMs,
		lastRatio,
		p,
		latchedGeometry,
		lastSnapshot,
		flag == true
	)

	if latchedGeometry == nil then
		return list, videoProgressMilestones
	end

	if v or v2 then
		self:_tryFire(
			self._band50,
			milestoneLabels.IabVideoStandard,
			lastSampleMs,
			latchedGeometry,
			list,
			2000
		)
		self:_tryFire(self._band100, milestoneLabels.FullViewVideo, lastSampleMs, latchedGeometry, list, 1000)
	end
	if v2 then
		closeWindow(self._band30) -- inferred equivalent call
		closeWindow(self._band50) -- inferred equivalent call
		closeWindow(self._band100) -- inferred equivalent call
		local inGridBand50 = self._inGridBand50
		local fullscreenBand50 = self._fullscreenBand50
		if inGridBand50 ~= nil then
			closeWindow(inGridBand50) -- inferred equivalent call
		end
		if fullscreenBand50 ~= nil then
			closeWindow(fullscreenBand50) -- inferred equivalent call
		end
	end

	return list, videoProgressMilestones
end

function SponsoredAdViewabilityState:_finalize_deprecated(viewabilitySessionEndTimestampMs: number)
	assert(not self._finalized, "finalize called more than once on the same session")
	self._finalized = true

	self:_accumulate(viewabilitySessionEndTimestampMs, self._lastRatio, self._latchedGeometry)
	closeWindow(self._band30, viewabilitySessionEndTimestampMs) -- inferred equivalent call
	closeWindow(self._band50, viewabilitySessionEndTimestampMs) -- inferred equivalent call
	closeWindow(self._band100, viewabilitySessionEndTimestampMs) -- inferred equivalent call

	local visibleWeightedMs = self._visibleWeightedMs
	local latchedGeometry = self._latchedGeometry
	local pausedDurationMs = self._pausedDurationMs
	local pausedAtMs = self._pausedAtMs
	if pausedAtMs ~= nil then
		assert(pausedAtMs <= viewabilitySessionEndTimestampMs, "session end precedes pause")
		pausedDurationMs += viewabilitySessionEndTimestampMs - pausedAtMs
	end
	return {
		geometry = if latchedGeometry ~= nil
			then {
				adSize = latchedGeometry.adSize,
				viewportBounds = {
					min = latchedGeometry.viewportBounds.min,
					max = latchedGeometry.viewportBounds.max,
				},
			}
			else { adSize = Vector2.zero, viewportBounds = { min = Vector2.zero, max = Vector2.zero } },
		viewabilitySessionStartTimestampMs = self.startTimestampMs,
		viewabilitySessionEndTimestampMs = viewabilitySessionEndTimestampMs,
		dwellDurationMs = viewabilitySessionEndTimestampMs - self.startTimestampMs - pausedDurationMs,
		cumulative30PercentInViewDurationMs = self._band30.cumulativeMs,
		cumulative50PercentInViewDurationMs = self._band50.cumulativeMs,
		cumulative100PercentInViewDurationMs = self._band100.cumulativeMs,
		maxContinuous30PercentInViewDurationMs = self._band30.maxContinuousMs,
		maxContinuous50PercentInViewDurationMs = self._band50.maxContinuousMs,
		maxContinuous100PercentInViewDurationMs = self._band100.maxContinuousMs,
		averagePercentSeen = if visibleWeightedMs > 0 then self._percentWeightedSum / visibleWeightedMs else 0,
		minPercentSeen = self._minPercentSeen or 0,
		maxPercentSeen = self._maxPercentSeen or 0,
		averageOnScreenRealEstate = if visibleWeightedMs > 0 then self._realEstateWeightedSum / visibleWeightedMs else 0,
	}
end

function SponsoredAdViewabilityState:finalize(viewabilitySessionEndTimestampMs: number)
	if self._video == nil then
		return self:_finalize_deprecated(viewabilitySessionEndTimestampMs)
	end

	if self._finalized then
		return self._terminalSnapshot
	end
	local video = self._video
	local inGridBand50 = self._inGridBand50
	local fullscreenBand50 = self._fullscreenBand50
	viewabilitySessionEndTimestampMs = math.max(
		viewabilitySessionEndTimestampMs,
		self.startTimestampMs,
		self._lastSampleMs or self.startTimestampMs,
		self._pausedAtMs or self.startTimestampMs
	)

	if video == nil or inGridBand50 == nil or fullscreenBand50 == nil then
		local terminalSnapshot = self:_finalize_deprecated(viewabilitySessionEndTimestampMs)
		self._terminalSnapshot = terminalSnapshot
		return terminalSnapshot
	end
	self._finalized = true

	self:_accumulate(viewabilitySessionEndTimestampMs, self._lastRatio, self._latchedGeometry)
	closeWindow(self._band30) -- inferred equivalent call
	closeWindow(self._band50) -- inferred equivalent call
	closeWindow(self._band100) -- inferred equivalent call
	closeWindow(inGridBand50) -- inferred equivalent call
	closeWindow(fullscreenBand50) -- inferred equivalent call

	local visibleWeightedMs = self._visibleWeightedMs
	local latchedGeometry = self._latchedGeometry
	local pausedDurationMs = self._pausedDurationMs
	local pausedAtMs = self._pausedAtMs
	if pausedAtMs ~= nil then
		pausedDurationMs += viewabilitySessionEndTimestampMs - pausedAtMs
	end
	local terminalSnapshot = {
		geometry = if latchedGeometry ~= nil
			then copyGeometry(latchedGeometry)
			else { adSize = Vector2.zero, viewportBounds = { min = Vector2.zero, max = Vector2.zero } },
		viewabilitySessionStartTimestampMs = self.startTimestampMs,
		viewabilitySessionEndTimestampMs = viewabilitySessionEndTimestampMs,
		dwellDurationMs = viewabilitySessionEndTimestampMs - self.startTimestampMs - pausedDurationMs,
		cumulative30PercentInViewDurationMs = self._band30.cumulativeMs,
		cumulative50PercentInViewDurationMs = self._band50.cumulativeMs,
		cumulative100PercentInViewDurationMs = self._band100.cumulativeMs,
		maxContinuous30PercentInViewDurationMs = self._band30.maxContinuousMs,
		maxContinuous50PercentInViewDurationMs = self._band50.maxContinuousMs,
		maxContinuous100PercentInViewDurationMs = self._band100.maxContinuousMs,
		averagePercentSeen = if visibleWeightedMs > 0 then self._percentWeightedSum / visibleWeightedMs else 0,
		minPercentSeen = self._minPercentSeen or 0,
		maxPercentSeen = self._maxPercentSeen or 0,
		averageOnScreenRealEstate = if visibleWeightedMs > 0 then self._realEstateWeightedSum / visibleWeightedMs else 0,
		isFullScreen = video.isFullscreen,
		videoProgress = video.highestProgress,
		videoLengthMs = video.lengthMs,
		videoCumulativePlaytimeMs = video.cumulativePlaytimeMs,
		cumulativeAudioPlaybackDurationMs = video.cumulativeAudioPlaybackMs,
		cumulative100PercentAudibleTimeMs = video.cumulative100PercentAudibleMs,
		maxAudioLevel = video.maxAudioLevel,
		audioOnAtEvent = if video.highestProgress ~= nil then video.audioOnAtEvent else nil,
		cumulativeInGridViewDurationMs = inGridBand50.cumulativeMs,
		cumulativeFullScreenViewDurationMs = fullscreenBand50.cumulativeMs,
	}

	self._terminalSnapshot = terminalSnapshot
	return terminalSnapshot
end

SponsoredAdViewabilityState.MilestoneLabels = milestoneLabels
SponsoredAdViewabilityState.MilestoneDurationMs = 1000

return SponsoredAdViewabilityState