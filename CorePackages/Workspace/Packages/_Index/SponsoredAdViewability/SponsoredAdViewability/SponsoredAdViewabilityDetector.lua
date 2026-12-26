local CollectionService = game:GetService("CollectionService")

local Constants = require(script.Parent.Constants)
local calculateIntersectionRatio = require(script.Parent.calculateIntersectionRatio)
local sponsoredAdViewabilityRegistry = require(script.Parent.sponsoredAdViewabilityRegistry)
local sponsoredAdViewabilityState = require(script.Parent.sponsoredAdViewabilityState)
local sponsoredAdViewabilityTypes = require(script.Parent.sponsoredAdViewabilityTypes)

local terminalReason = {
	SurfaceTeardown = "SurfaceTeardown",
	FeedRefresh = "FeedRefresh",
}

local function invokeCallback(p: string, callback, ...)
	local currentErr
	local success = xpcall(callback, function(err)
		currentErr = err
	end, ...)
	if not success then
		warn(`SponsoredAdViewability {p} failed`, currentErr)
	end
end

local v = table.freeze({})

local SponsoredAdViewabilityDetector = {}
SponsoredAdViewabilityDetector.__index = SponsoredAdViewabilityDetector

function SponsoredAdViewabilityDetector.new(callbacks)
	return setmetatable({
		_callbacks = callbacks,
		_surfaceScope = nil,
		_viewportBounds = nil,
		_sessions = {},
		_running = false,
		_paused = false,
		_scanThread = nil,
	}, SponsoredAdViewabilityDetector)
end

local function isVideoMetadata(metadata): boolean -- 5 equivalent calls inferred from this helper
	return metadata.mediaType == "video"
end

local function readVideoPlaybackState(metadata) -- 1 equivalent call inferred from this helper
	if not isVideoMetadata(metadata) then -- inferred equivalent call
		return nil
	end
	local videoPlaybackStateRef = metadata.videoPlaybackStateRef
	local current = if videoPlaybackStateRef then videoPlaybackStateRef.current else nil
	if current == nil then
		return nil
	end
	local success, result = pcall(current)
	return if success then result else nil
end

local function getLayerCollectorAndVisibility(registeredTile)
	local instance = registeredTile
	local flag = true
	while instance do
		if instance:IsA("GuiObject") and not instance.Visible then
			flag = false
		end
		if instance:IsA("LayerCollector") then
			return instance, flag and instance.Enabled
		end
		instance = instance.Parent
	end
	return nil, false
end

local function getRegisteredTile(guiObject, ancestor)
	if not guiObject:IsA("GuiObject") then
		return nil, nil, nil
	end
	local attribute = guiObject:GetAttribute(Constants.ViewabilityTargetIdAttribute)
	if typeof(attribute) ~= "string" then
		return nil, nil, nil
	end
	local result = sponsoredAdViewabilityRegistry.get(attribute)
	if result == nil then
		return nil, nil, nil
	end
	local isFullscreen = result.isFullscreen == true
	if not isFullscreen and not guiObject:IsDescendantOf(ancestor) then
		return nil, nil, nil
	end
	return guiObject, attribute, result
end

local function measureRegisteredTile(registeredTile, viewabilityTargetId: string, metadata, viewportBounds)
	local isFullscreen = metadata.isFullscreen == true
	local absolutePosition
	local absoluteSize
	local viewportBounds2 = viewportBounds
	local success = pcall(function()
		if isFullscreen then
			local layerCollectorAndVisibility, v = getLayerCollectorAndVisibility(registeredTile)
			if layerCollectorAndVisibility == nil or not v then
				return
			end
			viewportBounds2 = {
				min = layerCollectorAndVisibility.AbsolutePosition,
				max = layerCollectorAndVisibility.AbsolutePosition + layerCollectorAndVisibility.AbsoluteSize,
			}
		end
		absolutePosition = registeredTile.AbsolutePosition
		absoluteSize = registeredTile.AbsoluteSize
	end)
	if not success or absolutePosition == nil or absoluteSize == nil then
		return nil
	end
	return {
		metadata = metadata,
		geometry = { adSize = absoluteSize, viewportBounds = viewportBounds2 },
		ratio = calculateIntersectionRatio(absolutePosition, absoluteSize, viewportBounds2),
		viewabilityTargetId = viewabilityTargetId,
		videoStateSnapshot = readVideoPlaybackState(metadata), -- inferred equivalent call
		isFullscreen = isFullscreen,
	}
end

local function shouldReplaceCandidate(data, registeredTile)
	if data.isFullscreen ~= registeredTile.isFullscreen then
		if (data.videoStateSnapshot ~= nil) ~= (registeredTile.videoStateSnapshot ~= nil) then
			return registeredTile.videoStateSnapshot ~= nil
		end

		return registeredTile.isFullscreen
	end
	if data.ratio ~= registeredTile.ratio then
		return registeredTile.ratio > data.ratio
	end
	if (data.videoStateSnapshot ~= nil) ~= (registeredTile.videoStateSnapshot ~= nil) then
		return registeredTile.videoStateSnapshot ~= nil
	end

	local viewabilityTargetId = tonumber(registeredTile.viewabilityTargetId)
	local viewabilityTargetId2 = tonumber(data.viewabilityTargetId)
	if viewabilityTargetId == nil or viewabilityTargetId2 == nil then
		return viewabilityTargetId ~= nil
	end
	return viewabilityTargetId > viewabilityTargetId2
end

local function selectBetterMeasurement(dict, registeredTile) -- 2 equivalent calls inferred from this helper
	local encryptedAdTrackingData = registeredTile.metadata.encryptedAdTrackingData
	local data = dict[encryptedAdTrackingData]
	if data ~= nil and data.metadata.mediaType ~= registeredTile.metadata.mediaType then
		return
	end
	if data == nil or shouldReplaceCandidate(data, registeredTile) then
		dict[encryptedAdTrackingData] = registeredTile
	end
end

local function canStartOrContinueSession(registeredTile, session): boolean -- 2 equivalent calls inferred from this helper
	return not registeredTile.isFullscreen or session ~= nil and session.video ~= nil
end

local function canMeasureViewport(viewportBounds): boolean -- 2 equivalent calls inferred from this helper
	return viewportBounds.max.X > viewportBounds.min.X and viewportBounds.max.Y > viewportBounds.min.Y
end

local function hasVideoSession(sessions): boolean -- 1 equivalent call inferred from this helper
	for _, session in sessions do
		if session.video ~= nil then
			return true
		end
	end
	return false
end

function SponsoredAdViewabilityDetector:_advanceSession(session, p: number, p2: number, p3, p4, flag: boolean, p5)
	local v, v2 = session.state:advance(p, p2, p3, p4, flag)
	local v3 = p5 or session.metadata
	for _, v4 in v do
		invokeCallback("onMilestone", self._callbacks.onMilestone, v3, v4)
	end
	local onVideoProgress = self._callbacks.onVideoProgress
	if onVideoProgress ~= nil and v2 ~= nil then
		for _, v4 in v2 do
			invokeCallback("onVideoProgress", onVideoProgress, v3, v4)
		end
	end
end

function SponsoredAdViewabilityDetector:_processMeasurement(key: string, data, p: number)
	local metadata = data.metadata
	local videoMetadata = isVideoMetadata(metadata) -- inferred equivalent call
	local session = self._sessions[key]
	if not session then
		session = {
			state = sponsoredAdViewabilityState.new(p, videoMetadata),
			metadata = metadata,
			video = if videoMetadata
				then {
					viewabilityTargetId = data.viewabilityTargetId,
					isFullscreen = data.isFullscreen,
				}
				else nil,
		}

		self._sessions[key] = session
		invokeCallback(
			"onSessionStart",
			self._callbacks.onSessionStart,
			metadata,
			data.geometry,
			p,
			data.videoStateSnapshot
		)
	end
	if videoMetadata then
		self:_applySelectedVideoMeasurement(session, data, p)
	elseif session.video == nil then
		self:_advanceSession(session, p, data.ratio, data.geometry, nil, false, metadata)
	end
end

function SponsoredAdViewabilityDetector:_applySelectedVideoMeasurement(session, data, p: number)
	local video = session.video
	if video == nil then
		return
	end
	if data == nil then
		self:_advanceSession(session, p, 0, nil, nil, video.isFullscreen)
		return
	end

	local metadata = data.metadata
	if not isVideoMetadata(metadata) then -- inferred equivalent call
		return
	end
	if video.viewabilityTargetId ~= data.viewabilityTargetId then
		local flag = video.isFullscreen ~= data.isFullscreen
		session.state:transitionVideoSource(p, flag)
	end

	session.metadata = metadata
	video.viewabilityTargetId = data.viewabilityTargetId
	video.isFullscreen = data.isFullscreen
	self:_advanceSession(
		session,
		p,
		data.ratio,
		data.geometry,
		data.videoStateSnapshot,
		data.isFullscreen
	)
end

function SponsoredAdViewabilityDetector:_collectCurrentVideoMeasurements()
	if not hasVideoSession(self._sessions) then -- inferred equivalent call
		return v
	end

	local v2 = {}
	local surfaceScope = self._surfaceScope
	local viewportBounds = self._viewportBounds
	if surfaceScope == nil or viewportBounds == nil or not canMeasureViewport(viewportBounds) then -- inferred equivalent call
		return v2
	end

	for _, instance in CollectionService:GetTagged(Constants.CandidateTag) do
		local registeredTile, attribute, metadata = getRegisteredTile(instance, surfaceScope)
		if registeredTile ~= nil and attribute ~= nil and metadata ~= nil and isVideoMetadata(metadata) then -- inferred equivalent call
			local registeredTile2 = measureRegisteredTile(registeredTile, attribute, metadata, viewportBounds)
			if
				registeredTile2 ~= nil
				and canStartOrContinueSession(registeredTile2, self._sessions[metadata.encryptedAdTrackingData]) -- inferred equivalent call
			then
				selectBetterMeasurement(v2, registeredTile2) -- inferred equivalent call
			end
		end
	end

	return v2
end

function SponsoredAdViewabilityDetector:setSurfaceScope(surfaceScope)
	self._surfaceScope = surfaceScope
end

function SponsoredAdViewabilityDetector:setViewportBounds(viewportBounds)
	self._viewportBounds = viewportBounds
end

function SponsoredAdViewabilityDetector:start()
	if self._running then
		return
	end
	self._running = true
	if not self._paused then
		self:_scheduleNextScan()
	end
end

function SponsoredAdViewabilityDetector:_cancelScheduledScan()
	local scanThread = self._scanThread
	if scanThread ~= nil and coroutine.status(scanThread) == "suspended" then
		task.cancel(scanThread)
	end
	self._scanThread = nil
end

function SponsoredAdViewabilityDetector:_scheduleNextScan()
	if self._scanThread ~= nil then
		return
	end
	self._scanThread = task.delay(0.2, function()
		self._scanThread = nil
		if not self._running or self._paused then
			return
		end
		local success, result = pcall(self._scanTick, self, DateTime.now().UnixTimestampMillis)
		if not success then
			warn("SponsoredAdViewability scan failed; disabling detector", result)

			self._running = false
			self._sessions = {}
			return
		end

		if self._running and not self._paused then
			self:_scheduleNextScan()
		end
	end)
end

function SponsoredAdViewabilityDetector:_scanTick(dt: number)
	local surfaceScope = self._surfaceScope
	local viewportBounds = self._viewportBounds
	if surfaceScope == nil or viewportBounds == nil then
		return
	elseif not canMeasureViewport(viewportBounds) then -- inferred equivalent call
		return
	end

	local encryptedAdTrackingDataSet = {}
	local encryptedAdTrackingDataSet2 = {}
	local v = {}
	for _, instance in CollectionService:GetTagged(Constants.CandidateTag) do
		local registeredTile, attribute, metadata = getRegisteredTile(instance, surfaceScope)
		if registeredTile == nil or attribute == nil or metadata == nil then
			continue
		end
		local encryptedAdTrackingData = metadata.encryptedAdTrackingData
		local registeredTile2 = measureRegisteredTile(registeredTile, attribute, metadata, viewportBounds)
		if registeredTile2 == nil then
			local session = self._sessions[encryptedAdTrackingData]

			if
				metadata.isFullscreen == true
				and isVideoMetadata(metadata) -- inferred equivalent call
				and session ~= nil
				and session.video ~= nil
			then
				encryptedAdTrackingDataSet2[encryptedAdTrackingData] = true
			end
		elseif canStartOrContinueSession(registeredTile2, self._sessions[encryptedAdTrackingData]) then -- inferred equivalent call
			encryptedAdTrackingDataSet[encryptedAdTrackingData] = true
			selectBetterMeasurement(v, registeredTile2) -- inferred equivalent call
		end
	end
	for k, data in v do
		if not encryptedAdTrackingDataSet2[k] or data.isFullscreen then
			self:_processMeasurement(k, data, dt)
		end
	end

	for k, session in self._sessions do
		if not encryptedAdTrackingDataSet[k] and not encryptedAdTrackingDataSet2[k] then
			local video = session.video
			self:_advanceSession(session, dt, 0, nil, nil, video ~= nil and video.isFullscreen)
		end
	end
end

function SponsoredAdViewabilityDetector:pause(p: number?)
	if self._paused then
		return
	end
	local v = p or DateTime.now().UnixTimestampMillis
	local currentVideoMeasurements = self:_collectCurrentVideoMeasurements()
	for k, session in self._sessions do
		if session.video ~= nil then
			self:_applySelectedVideoMeasurement(session, currentVideoMeasurements[k], v)
		end
		session.state:pause(v)
	end
	self._paused = true
	self:_cancelScheduledScan()
end

function SponsoredAdViewabilityDetector:resume(p: number?)
	if not self._paused then
		return
	end
	local v = p or DateTime.now().UnixTimestampMillis
	for _, session in self._sessions do
		session.state:resume(v)
	end
	self._paused = false
	if self._running then
		self:_scheduleNextScan()
	end
end

function SponsoredAdViewabilityDetector:_terminateAllSessions(p: number, p2: string)
	local sessions = self._sessions
	local currentVideoMeasurements = if self._paused then {} else self:_collectCurrentVideoMeasurements()
	self._sessions = {}
	for k, session in sessions do
		if not self._paused and session.video ~= nil then
			self:_applySelectedVideoMeasurement(session, currentVideoMeasurements[k], p)
		end
		local finalize = session.state:finalize(p)
		invokeCallback("onUnload", self._callbacks.onUnload, session.metadata, finalize, p2)
	end
end

function SponsoredAdViewabilityDetector:onFeedRefresh(p: number?)
	self:_terminateAllSessions(p or DateTime.now().UnixTimestampMillis, terminalReason.FeedRefresh)
end

function SponsoredAdViewabilityDetector:reset(p: number?)
	self._running = false
	self:_cancelScheduledScan()

	self:_terminateAllSessions(p or DateTime.now().UnixTimestampMillis, terminalReason.SurfaceTeardown)
end

SponsoredAdViewabilityDetector.TerminalReason = terminalReason

return SponsoredAdViewabilityDetector