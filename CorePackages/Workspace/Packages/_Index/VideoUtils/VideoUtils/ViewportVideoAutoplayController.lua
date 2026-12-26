local CollectionService = game:GetService("CollectionService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local Signals = require(parent.Signals)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local ViewportVideoAutoplayMode = require(VideoUtils.ViewportVideoAutoplayMode)
local ViewportAutoplayVideoKeyAttribute = require(VideoUtils.ViewportAutoplayVideoKeyAttribute)
local UserIntentModeAutoplayCandidateTag = require(VideoUtils.UserIntentModeAutoplayCandidateTag)
local VideoPlaybackCoordinator = require(VideoUtils.VideoPlaybackCoordinator)
local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local getIsInstanceVisible = require(VideoUtils.getIsInstanceVisible)
local ViewportAutoplayCandidateTag = require(VideoUtils.ViewportAutoplayCandidateTag)
local ViewportAutoplayHelpers = require(VideoUtils.ViewportAutoplayHelpers)
local getTileRowSpan = ViewportAutoplayHelpers.getTileRowSpan
local resolveOneByOneHeight = ViewportAutoplayHelpers.resolveOneByOneHeight
local getReadingOrderPositions = ViewportAutoplayHelpers.getReadingOrderPositions
local isTilePinnedLeft = ViewportAutoplayHelpers.isTilePinnedLeft
local computeRowAnchorOverrides = ViewportAutoplayHelpers.computeRowAnchorOverrides
local findGridCell = ViewportAutoplayHelpers.findGridCell
local getTopRowReadingOrderPositions = ViewportAutoplayHelpers.getTopRowReadingOrderPositions
local ReadingOrderPosition = require(VideoUtils.ReadingOrderPosition)

local FIntLuaAppGameTileVideoVisiblePercent = require(parent.SharedFlags).FIntLuaAppGameTileVideoVisiblePercent

local FIntLuaAppOneByTwoTileVideoVisiblePercent = require(parent.SharedFlags).FIntLuaAppOneByTwoTileVideoVisiblePercent
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressVideoDetectorDuringScroll

local FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll

local FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
local FFlagLuaAppTileVideoKeepPlayingOnScroll = require(parent.SharedFlags).FFlagLuaAppTileVideoKeepPlayingOnScroll
local FFlagLuaAppVideoAutoplayFeedElection = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayFeedElection
local FFlagMobileGameJoinCardVideo = require(parent.SharedFlags).FFlagMobileGameJoinCardVideo

local FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
local FFlagLuaAppVideoAutoplayElectOnNewCandidate = require(script.Parent.FFlagLuaAppVideoAutoplayElectOnNewCandidate)
local FFlagLuaAppVideoAutoplayPause = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayPause
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local defineFastInt = game:DefineFastInt("LuaAppVideoAutoplayMaxDistanceToWinnerLinePercent", 50)

local defineFastInt2 = game:DefineFastInt("LuaAppVideoAutoplayScrollUpdateIntervalMs", 100)

local FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx = require(parent.SharedFlags).FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx

local winnerState = {
	instance = nil,
	shouldUseDwell = true,
	isUserIntentWinner = if FFlagLuaAppOneByTwoHoverIdleAutoplay then false else nil,
}

local function winnerStateEquals(a, b): boolean
	return a.instance == b.instance
		and a.shouldUseDwell == b.shouldUseDwell
		and (not FFlagLuaAppOneByTwoHoverIdleAutoplay or a.isUserIntentWinner == b.isUserIntentWinner)
end

local function shouldSuppressReelection(p: string?) -- 1 equivalent call inferred from this helper
	return p == VideoEndReason.TileClicked
		or p == VideoEndReason.ExperienceLaunched
		or p == VideoEndReason.AppBackgrounded
		or FFlagMobileGameJoinCardVideo and p == VideoEndReason.OverlayTakeover
end

local function reportCandidateOverlap(guiObject, guiObject2, absolutePositionX: number)
	DiscoveryEventErrorLogger.reportError(
		"ViewportAutoplayCandidateOverlap",
		"Two visible autoplay candidates share identical reading-order position and AbsolutePosition.X",
		{
			candidateA = guiObject.Name,
			candidateB = guiObject2.Name,
			absolutePositionX = absolutePositionX,
			absolutePositionY = guiObject2.AbsolutePosition.Y,
			absoluteSizeX = guiObject2.AbsoluteSize.X,
			absoluteSizeY = guiObject2.AbsoluteSize.Y,
		}
	)
end

local ViewportVideoAutoplayController = {}
ViewportVideoAutoplayController.__index = ViewportVideoAutoplayController

function ViewportVideoAutoplayController.new(coordinator, visibleTopY: boolean?, p, p2)
	local signal, setWinnerState = Signals.createSignal(winnerState, winnerStateEquals)
	local signal2, v
	if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then
		signal2, v = Signals.createSignal(false)
	end

	local self = setmetatable({
		coordinator = coordinator,
		mode = if FFlagLuaAppOneByTwoHoverIdleAutoplay then p else nil,
		isScrolling = false,
		pendingUpdateTask = nil,
		pendingAdsUpdateTask = nil,
		viewPortBounds = nil,
		feedScopeRef = nil,
		winnerLineOffsetFromTopBarPx = if FFlagLuaAppSduiSearchResultsVideoPreview then nil else 0,
		electOnNewCandidate = if FFlagLuaAppVideoAutoplayFeedElection then visibleTopY == true else false,
		playedVideoKeys = if FFlagLuaAppOneByTwoHoverIdleAutoplay then {} else nil,
		suppressDetectorsDuringScroll = if FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
			then false
			else nil,

		getWinnerState = signal,
		setWinnerState = setWinnerState,
		adsPlaybackCoordinatorInfo = nil,
		isResettingPairedPlayback = if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then false else nil,
		getDetectorsUnmounted = if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then signal2 else nil,

		setDetectorsUnmounted = if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then v else nil,

		electionOptions = if FFlagLuaAppSduiSearchResultsVideoPreview then p2 else nil,
		isPaused = if FFlagLuaAppVideoAutoplayPause then false else nil,
	}, ViewportVideoAutoplayController)

	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		function coordinator.onPlaybackReset(p: string, p3: string?)
			self:_resetPairedPlayback(coordinator, p, p3)
		end
	end

	if FFlagLuaAppOneByTwoHoverIdleAutoplay and p == ViewportVideoAutoplayMode.UserIntentWithSelectiveAutoplay then
		self.playbackChangedConnection = coordinator.changed:connect(
			function(p: string?, p3: string?)
				local instance = self.getWinnerState(false).instance
				local attribute = if instance then instance:GetAttribute(ViewportAutoplayVideoKeyAttribute) else nil

				if p == nil then
					if instance ~= nil then
						self.setWinnerState(winnerState)
					end
					if shouldSuppressReelection(p3) then -- inferred equivalent call
						self:_cancelPendingUpdate()
						self:_cancelScrollUpdate()
						return
					end
					self:scheduleUpdateWinner("Y", nil, false)
				elseif attribute ~= p then
					self.setWinnerState(winnerState)
				end
			end
		)
	end

	return self
end

function ViewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay(): boolean
	return self.mode == ViewportVideoAutoplayMode.UserIntentWithSelectiveAutoplay
end

function ViewportVideoAutoplayController:setCandidateUserIntent(currentUserIntentCandidate, flag: boolean)
	if not self:isUserIntentWithSelectiveAutoplay() then
		return
	end

	if flag then
		if self.currentUserIntentCandidate == currentUserIntentCandidate then
			return
		end
		self.currentUserIntentCandidate = currentUserIntentCandidate
	elseif self.currentUserIntentCandidate == currentUserIntentCandidate then
		self.currentUserIntentCandidate = nil
	else
		return
	end

	if self.isScrolling then
		self:_scheduleScrollUpdate()
	else
		self:scheduleUpdateWinner("Y", nil, false)
	end
end

function ViewportVideoAutoplayController:clearUserIntentCandidate()
	self.currentUserIntentCandidate = nil
end

function ViewportVideoAutoplayController:requestWinnerPlayback(instance, callback)
	local winnerState = self.getWinnerState(false)
	if winnerState.instance ~= instance then
		return
	end

	if not self:isUserIntentWithSelectiveAutoplay() then
		callback(winnerState.shouldUseDwell)
		return
	end

	if winnerState.isUserIntentWinner then
		callback(false)
		return
	end

	local attribute = instance:GetAttribute(ViewportAutoplayVideoKeyAttribute)
	if typeof(attribute) ~= "string" or self.playedVideoKeys[attribute] or self.coordinator.playingVideoKey ~= nil then
		return
	end

	callback(false)
end

function ViewportVideoAutoplayController:onVideoCompleted(instance)
	if not self:isUserIntentWithSelectiveAutoplay() then
		return
	end

	local attribute = instance:GetAttribute(ViewportAutoplayVideoKeyAttribute)

	if
		typeof(attribute) ~= "string"
		or self.coordinator.playingVideoKey ~= attribute
		or self.currentUserIntentCandidate == instance
	then
		return
	end

	self.playedVideoKeys[attribute] = true
	self.coordinator:reset(VideoEndReason.Completed)
end

function ViewportVideoAutoplayController:getAdsPlaybackCoordinator()
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	return if adsPlaybackCoordinatorInfo then adsPlaybackCoordinatorInfo.coordinator else nil
end

function ViewportVideoAutoplayController:getWinnerStateForCoordinator(coordinator)
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if adsPlaybackCoordinatorInfo and adsPlaybackCoordinatorInfo.coordinator == coordinator then
		return adsPlaybackCoordinatorInfo.getWinnerState
	end
	return self.getWinnerState
end

function ViewportVideoAutoplayController:completeAdsPlayback(instance, key: string)
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if not adsPlaybackCoordinatorInfo then
		return
	end

	adsPlaybackCoordinatorInfo.completedVideoKeys[key] = true
	adsPlaybackCoordinatorInfo.handedOffInstances[instance] = true
	if adsPlaybackCoordinatorInfo.getWinnerState(false).instance == instance then
		adsPlaybackCoordinatorInfo.coordinator:reset(VideoEndReason.Completed)
		adsPlaybackCoordinatorInfo.setWinnerState({ instance = nil, shouldUseDwell = false })
	end
end

function ViewportVideoAutoplayController:_consumeAdsHandoff(key): boolean
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if not adsPlaybackCoordinatorInfo or not adsPlaybackCoordinatorInfo.handedOffInstances[key] then
		return false
	end

	adsPlaybackCoordinatorInfo.handedOffInstances[key] = nil
	return true
end

function ViewportVideoAutoplayController:hasCompletedAdsPlayback(key: string): boolean
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	return adsPlaybackCoordinatorInfo ~= nil and adsPlaybackCoordinatorInfo.completedVideoKeys[key] == true
end

function ViewportVideoAutoplayController:attachAdsPlaybackCoordinator(coordinator, candidateTag: string)
	if self.adsPlaybackCoordinatorInfo then
		return
	end

	local signal, setWinnerState = Signals.createSignal(winnerState, winnerStateEquals)
	self.adsPlaybackCoordinatorInfo = {
		coordinator = coordinator,
		candidateTag = candidateTag,
		getWinnerState = signal,
		setWinnerState = setWinnerState,
		completedVideoKeys = {},
		handedOffInstances = setmetatable({}, { __mode = "k" }),
	}
	function coordinator.onPlaybackReset(p: string, p2: string?)
		self:_resetPairedPlayback(coordinator, p, p2)
	end
end

function ViewportVideoAutoplayController:_hasUsableViewportBounds(): boolean
	if not self.viewPortBounds then
		return false
	end

	return self.viewPortBounds.max.X > self.viewPortBounds.min.X
		and self.viewPortBounds.max.Y > self.viewPortBounds.min.Y
end

function ViewportVideoAutoplayController:_getWinnerLineY(viewPortBounds)
	local electionOptions = self.electionOptions
	local getWinnerLineOffsetPx = if electionOptions then electionOptions.getWinnerLineOffsetPx else nil
	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	local winnerLineOffsetPx
	if getWinnerLineOffsetPx and current then
		winnerLineOffsetPx = getWinnerLineOffsetPx(viewPortBounds, current)
	end
	return viewPortBounds.min.Y + (winnerLineOffsetPx or FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx)
end

function ViewportVideoAutoplayController:_getVisibilityBounds(viewPortBounds)
	local electionOptions = self.electionOptions
	local getVisibleTopY = if electionOptions then electionOptions.getVisibleTopY else nil
	local visibleTopY = if getVisibleTopY then getVisibleTopY() else nil
	if visibleTopY == nil then
		return viewPortBounds
	end
	return {
		min = Vector2.new(viewPortBounds.min.X, visibleTopY),
		max = viewPortBounds.max,
	}
end

function ViewportVideoAutoplayController:_maybeScheduleInitialWinnerUpdate()
	local winnerState = self.getWinnerState(false)
	if winnerState.instance ~= nil or self.isScrolling then
		return
	end

	if not self:_hasUsableViewportBounds() then
		return
	end

	self:scheduleUpdateWinner("Y", nil, true)
end

function ViewportVideoAutoplayController:onCandidateRegistered(instance)
	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and self:_consumeAdsHandoff(instance) then
		return
	end

	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	if not current or not instance:IsDescendantOf(current) then
		return
	end

	if self.isScrolling then
		return
	end

	if not self:_hasUsableViewportBounds() then
		return
	end

	if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then
		self:scheduleUpdateWinner("Y", nil, false)
		return
	end

	if self.coordinator.playingVideoKey ~= nil then
		return
	end

	if FFlagLuaAppVideoAutoplayFeedElection then
		if self.getWinnerState(false).instance == nil then
			self:_maybeScheduleInitialWinnerUpdate()
			return
		end

		if self.pendingUpdateTask ~= nil then
			return
		end
		self.pendingUpdateTask = task.defer(function()
			self.pendingUpdateTask = nil
			if self.isScrolling then
				return
			end
			if self.coordinator.playingVideoKey ~= nil then
				return
			end
			self:_updateWinner("Y", nil, true)
		end)
		return
	end
	self:scheduleUpdateWinner("Y", nil, true)
end

function ViewportVideoAutoplayController:forceScheduleInitialWinnerUpdate()
	self:_cancelPendingUpdate()
	self:scheduleUpdateWinner("Y", nil, true)
end

function ViewportVideoAutoplayController:setViewPortBounds(viewPortBounds)
	self.viewPortBounds = viewPortBounds

	self:_maybeScheduleInitialWinnerUpdate()

	local winnerState = self.getWinnerState(false)
	local instance = winnerState.instance
	if instance ~= nil and not self.isScrolling and self:_hasUsableViewportBounds() then
		self:_cancelPendingUpdate()

		local instance2
		local v
		if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then
			instance2, v = self:_selectUserIntentOrAutoplayWinner("Y", nil)
		else
			instance2 = self:_selectWinner("Y", nil)
		end
		local shouldUseDwell = winnerState.shouldUseDwell
		if instance2 ~= instance then
			self.coordinator:reset(VideoEndReason.ViewportResized)

			shouldUseDwell = true
		end

		self.setWinnerState({
			instance = instance2,
			shouldUseDwell = shouldUseDwell,
			isUserIntentWinner =
				if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then v else nil,
		})
	end

	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		self:_refreshAdsWinnerForViewportChange()
	end
end

function ViewportVideoAutoplayController:setWinnerLineOffsetFromTopBarPx(winnerLineOffsetFromTopBarPx: number)
	if FFlagLuaAppSduiSearchResultsVideoPreview then
		return
	end
	self.winnerLineOffsetFromTopBarPx = winnerLineOffsetFromTopBarPx
end

function ViewportVideoAutoplayController:setPaused(isPaused: boolean)
	if not FFlagLuaAppVideoAutoplayPause then
		return
	end
	if isPaused == self.isPaused then
		return
	end
	self.isPaused = isPaused
	if isPaused then
		self:reset(VideoEndReason.ExitViewport)
	else
		self:forceScheduleInitialWinnerUpdate()
	end
end

function ViewportVideoAutoplayController:setSuppressDetectorsDuringScroll(suppressDetectorsDuringScroll: boolean)
	self.suppressDetectorsDuringScroll = suppressDetectorsDuringScroll
end

function ViewportVideoAutoplayController:setFeedScopeRef(feedScopeRef)
	self.feedScopeRef = feedScopeRef

	self:_maybeScheduleInitialWinnerUpdate()
end

function ViewportVideoAutoplayController:_cancelPendingUpdate()
	if self.pendingUpdateTask ~= nil then
		task.cancel(self.pendingUpdateTask)
		self.pendingUpdateTask = nil
	end
end

function ViewportVideoAutoplayController:_cancelPendingAdsUpdate()
	if self.pendingAdsUpdateTask ~= nil then
		task.cancel(self.pendingAdsUpdateTask)
		self.pendingAdsUpdateTask = nil
	end
end

function ViewportVideoAutoplayController:_deferApplyAdsWinner()
	self:_cancelPendingAdsUpdate()
	self.pendingAdsUpdateTask = task.defer(function()
		self.pendingAdsUpdateTask = nil
		if self.isScrolling or not self.adsPlaybackCoordinatorInfo then
			return
		end

		self:_applyAdsWinner(true, VideoEndReason.ExitViewport)
	end)
end

function ViewportVideoAutoplayController:_cancelScrollUpdate()
	if self.scrollUpdateTask ~= nil then
		task.cancel(self.scrollUpdateTask)
		self.scrollUpdateTask = nil
	end
end

function ViewportVideoAutoplayController:_scheduleScrollUpdate()
	if self.scrollUpdateTask ~= nil or not self.isScrolling or not self:isUserIntentWithSelectiveAutoplay() then
		return
	end

	self.scrollUpdateTask = task.delay(defineFastInt2 / 1000, function()
		self.scrollUpdateTask = nil
		if not self.isScrolling then
			return
		end

		self:_updateWinner("Y", nil, false)
	end)
end

function ViewportVideoAutoplayController:onScrollStart()
	self:_cancelPendingUpdate()
	self.isScrolling = true

	if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then
		return
	end

	if
		not (
			FFlagLuaAppTileVideoKeepPlayingOnScroll
			or (FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll)
				and self.suppressDetectorsDuringScroll
		)
	then
		self.coordinator:reset(VideoEndReason.ScrollStart)
		self.setWinnerState({ instance = nil, shouldUseDwell = false })
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
			self:_resetAdsPlayback(VideoEndReason.ScrollStart)
		end
	elseif
		(FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll)
		and self.suppressDetectorsDuringScroll
	then
		self.coordinator:cancelPendingDwells()
		local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo

		if
			FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
			and FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll
			and adsPlaybackCoordinatorInfo
		then
			adsPlaybackCoordinatorInfo.coordinator:cancelPendingDwells()
		end
	end
end

function ViewportVideoAutoplayController:onScrollSettled(p: string, _: number, p2)
	self:_cancelPendingUpdate()
	self.isScrolling = false
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		self:_cancelScrollUpdate()
	end

	if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then
		self:_updateWinner(p, p2, false)
		return
	end

	if
		FFlagLuaAppTileVideoKeepPlayingOnScroll
		or (FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll)
			and self.suppressDetectorsDuringScroll
	then
		local instance = self.getWinnerState(false).instance
		local instance2 = self:_selectWinner(p, p2)

		if
			(FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll)
			and self.suppressDetectorsDuringScroll
			and instance2 == nil
			and instance ~= nil
		then
			self.pendingUpdateTask = task.defer(function()
				self.pendingUpdateTask = nil
				if self.isScrolling then
					return
				end
				local instance = self:_selectWinner(p, p2)
				local instance3 = self.getWinnerState(false).instance
				if instance ~= instance3 and instance3 ~= nil then
					self.coordinator:reset(VideoEndReason.ScrollSettled)
				end
				self.setWinnerState({ instance = instance, shouldUseDwell = false })
				if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
					self:_applyAdsWinner(false, VideoEndReason.ScrollSettled)
				end
			end)
			return
		end

		if instance ~= instance2 and instance ~= nil then
			self.coordinator:reset(VideoEndReason.ScrollSettled)
		end

		self.setWinnerState({ instance = instance2, shouldUseDwell = false })
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
			self:_applyAdsWinner(false, VideoEndReason.ScrollSettled)
		end
	else
		self:_updateWinner(p, p2, false)
	end
end

function ViewportVideoAutoplayController:_resetPairedPlayback(coordinator, p: string, p2: string?)
	if
		self.isResettingPairedPlayback
		or p ~= VideoEndReason.TileClicked
			and p ~= VideoEndReason.ExperienceLaunched
			and (not FFlagMobileGameJoinCardVideo or p ~= VideoEndReason.OverlayTakeover)
	then
		return
	end

	self.isResettingPairedPlayback = true
	self:_cancelPendingUpdate()
	self:_cancelPendingAdsUpdate()
	if coordinator == self.coordinator then
		local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
		if adsPlaybackCoordinatorInfo then
			adsPlaybackCoordinatorInfo.coordinator:reset(p, nil, p2, nil)
		end
	else
		self.coordinator:reset(p, nil, p2, nil)
	end
	self.isResettingPairedPlayback = false
end

function ViewportVideoAutoplayController:reset(p: string)
	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		self:_resetOrganicPlayback(p)
		self:_cancelPendingAdsUpdate()
		self:_resetAdsPlayback(p)
	else
		self:_cancelPendingUpdate()
		if FFlagLuaAppOneByTwoHoverIdleAutoplay then
			self:_cancelScrollUpdate()
		end
		self.isScrolling = false
		if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then
			self.setDetectorsUnmounted(false)
		end
		self.coordinator:reset(p)
		self.setWinnerState({
			instance = nil,
			shouldUseDwell = false,
			isUserIntentWinner =
				if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then false else nil,
		})
	end
end

function ViewportVideoAutoplayController:_resetOrganicPlayback(p: string)
	self:_cancelPendingUpdate()
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		self:_cancelScrollUpdate()
	end
	self.isScrolling = false
	if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then
		self.setDetectorsUnmounted(false)
	end
	self.coordinator:reset(p)
	self.setWinnerState({
		instance = nil,
		shouldUseDwell = false,
		isUserIntentWinner =
			if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then false else nil,
	})
end

function ViewportVideoAutoplayController:resetIfActiveInstance(instance, p: string)
	local winnerState = self.getWinnerState(false)
	if winnerState.instance == instance then
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
			self:_resetOrganicPlayback(p)
		else
			self:reset(p)
		end

		self:_maybeScheduleInitialWinnerUpdate()
	elseif FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
		if adsPlaybackCoordinatorInfo and adsPlaybackCoordinatorInfo.getWinnerState(false).instance == instance then
			self:_resetAdsPlayback(p)
			if not self.isScrolling and self:_hasUsableViewportBounds() then
				self:_deferApplyAdsWinner()
			end
		end
	end
end

function ViewportVideoAutoplayController:onAdsCandidateRegistered(instance)
	if not self.adsPlaybackCoordinatorInfo then
		return
	end

	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	if not current or not instance:IsDescendantOf(current) then
		return
	end

	if self.isScrolling or not self:_hasUsableViewportBounds() then
		return
	end

	self:_deferApplyAdsWinner()
end

function ViewportVideoAutoplayController:scheduleUpdateWinner(p: string, p2, shouldUseDwell: boolean)
	if self.pendingUpdateTask ~= nil then
		return
	end

	self.pendingUpdateTask = task.defer(function()
		self.pendingUpdateTask = nil

		if self.isScrolling then
			return
		end

		self:_updateWinner(p, p2, shouldUseDwell)
	end)
end

function ViewportVideoAutoplayController:_updateWinner(p: string, p2, shouldUseDwell: boolean)
	if FFlagLuaAppOneByTwoHoverIdleAutoplay and self:isUserIntentWithSelectiveAutoplay() then
		local winnerState = self.getWinnerState(false)
		local instance = winnerState.instance
		local instance2, isUserIntentWinner = self:_selectUserIntentOrAutoplayWinner(p, p2)
		if instance2 == instance and isUserIntentWinner == winnerState.isUserIntentWinner then
			return
		end

		local playingVideoKey = self.coordinator.playingVideoKey
		local attribute = if instance2 then instance2:GetAttribute(ViewportAutoplayVideoKeyAttribute) else nil

		local attribute2 = if instance then instance:GetAttribute(ViewportAutoplayVideoKeyAttribute) else nil

		if
			playingVideoKey ~= nil
			and attribute ~= playingVideoKey
			and (isUserIntentWinner or attribute2 == playingVideoKey)
		then
			local hasTag = instance ~= nil and CollectionService:HasTag(instance, UserIntentModeAutoplayCandidateTag)

			local v
			if isUserIntentWinner then
				v = VideoEndReason.HoverTakeover
			elseif instance and (not hasTag or typeof(attribute2) == "string" and self.playedVideoKeys[attribute2]) then
				v = VideoEndReason.Unhovered
			else
				v = VideoEndReason.ExitViewport
			end
			self.coordinator:reset(v)
		end

		self.setWinnerState({
			instance = instance2,
			shouldUseDwell = false,
			isUserIntentWinner = isUserIntentWinner,
		})
		return
	end

	if FFlagLuaAppVideoAutoplayFeedElection then
		local instance = self.getWinnerState(false).instance
		local instance2 = self:_selectWinner(p, p2)

		if
			(self.electOnNewCandidate or FFlagLuaAppVideoAutoplayElectOnNewCandidate)
			and instance ~= nil
			and instance2 ~= instance
		then
			self.coordinator:reset(VideoEndReason.ExitViewport)
		end

		self.setWinnerState({ instance = instance2, shouldUseDwell = shouldUseDwell })
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
			self:_applyAdsWinner(shouldUseDwell, VideoEndReason.ExitViewport)
		end
		return
	end

	local instance = self:_selectWinner(p, p2)
	self.setWinnerState({ instance = instance, shouldUseDwell = shouldUseDwell })
	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		self:_applyAdsWinner(shouldUseDwell, VideoEndReason.ExitViewport)
	end
end

function ViewportVideoAutoplayController:_resetAdsPlayback(p: string)
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if not adsPlaybackCoordinatorInfo then
		return
	end

	adsPlaybackCoordinatorInfo.coordinator:reset(p)
	adsPlaybackCoordinatorInfo.setWinnerState({ instance = nil, shouldUseDwell = false })
end

function ViewportVideoAutoplayController:_refreshAdsWinnerForViewportChange()
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if not adsPlaybackCoordinatorInfo or self.isScrolling or not self:_hasUsableViewportBounds() then
		return
	end

	local winnerState = adsPlaybackCoordinatorInfo.getWinnerState(false)
	local instance = self:_selectAdsWinner()
	local shouldUseDwell = winnerState.shouldUseDwell
	if instance ~= winnerState.instance and winnerState.instance ~= nil then
		adsPlaybackCoordinatorInfo.coordinator:reset(VideoEndReason.ViewportResized)
		shouldUseDwell = true
	end

	adsPlaybackCoordinatorInfo.setWinnerState({ instance = instance, shouldUseDwell = shouldUseDwell })
end

function ViewportVideoAutoplayController:_applyAdsWinner(shouldUseDwell: boolean, p: string)
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	if not adsPlaybackCoordinatorInfo then
		return
	end

	local instance = adsPlaybackCoordinatorInfo.getWinnerState(false).instance
	local instance2 = self:_selectAdsWinner()
	if instance2 ~= instance and instance ~= nil then
		adsPlaybackCoordinatorInfo.coordinator:reset(p)
	end

	adsPlaybackCoordinatorInfo.setWinnerState({ instance = instance2, shouldUseDwell = shouldUseDwell })
end

function ViewportVideoAutoplayController:_selectAdsWinner()
	local adsPlaybackCoordinatorInfo = self.adsPlaybackCoordinatorInfo
	local viewPortBounds = self.viewPortBounds
	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	if
		not adsPlaybackCoordinatorInfo
		or not viewPortBounds
		or not current
		or FFlagLuaAppVideoAutoplayPause and self.isPaused
	then
		return nil
	end

	local v
	if FFlagLuaAppSduiSearchResultsVideoPreview then
		v = self:_getWinnerLineY(viewPortBounds)
	else
		v = viewPortBounds.min.Y + self.winnerLineOffsetFromTopBarPx
	end
	local dx = math.max(viewPortBounds.max.X - viewPortBounds.min.X, 1)
	local foundGuiObject
	local minValue = math.huge
	local minX = math.huge
	local flag = false

	for _, guiObject in CollectionService:GetTagged(adsPlaybackCoordinatorInfo.candidateTag) do
		if not guiObject:IsA("GuiObject") then
			continue
		end
		if not guiObject:IsDescendantOf(current) then
			continue
		end
		if not getIsInstanceVisible(
			guiObject,
			if FFlagLuaAppSduiSearchResultsVideoPreview then self:_getVisibilityBounds(viewPortBounds) else viewPortBounds,
			FIntLuaAppOneByTwoTileVideoVisiblePercent
		) then
			continue
		end

		local x = guiObject.AbsolutePosition.X

		local v2
		if FFlagLuaAppSduiSearchResultsVideoPreview then
			v2 = ReadingOrderPosition.get(guiObject.AbsolutePosition.Y, x, guiObject.AbsoluteSize.Y, dx)
		else
			v2 = guiObject.AbsolutePosition.Y + x / dx * guiObject.AbsoluteSize.Y
		end
		local difference = math.abs(v2 - v)
		local flag2 = false
		if difference < minValue or difference == minValue and x < minX then
			flag2 = true
		elseif difference == minValue and x == minX and not flag and foundGuiObject then
			flag = true
			reportCandidateOverlap(foundGuiObject, guiObject, x)
		end

		if flag2 then
			minValue = difference
			minX = x
			foundGuiObject = guiObject
		end
	end

	return foundGuiObject
end

function ViewportVideoAutoplayController:_selectUserIntentOrAutoplayWinner(p: string, userId)
	if FFlagLuaAppVideoAutoplayPause and self.isPaused then
		return nil, false
	end

	local userIntentWinner = self:_selectUserIntentWinner()
	if userIntentWinner then
		return userIntentWinner, true
	end

	local playingVideoKey = self.coordinator.playingVideoKey
	if playingVideoKey ~= nil then
		local currentIdleWinner = self:_selectCurrentIdleWinner(playingVideoKey)
		return currentIdleWinner, false
	elseif not self.isScrolling then
		return self:_selectWinner(p, userId, UserIntentModeAutoplayCandidateTag, true), false
	end

	return nil, false
end

function ViewportVideoAutoplayController:_selectUserIntentWinner()
	local currentUserIntentCandidate = self.currentUserIntentCandidate
	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	if
		currentUserIntentCandidate == nil
		or current == nil
		or not currentUserIntentCandidate:IsDescendantOf(current)
		or not CollectionService:HasTag(currentUserIntentCandidate, ViewportAutoplayCandidateTag)
	then
		return nil
	end

	return currentUserIntentCandidate
end

function ViewportVideoAutoplayController:_selectCurrentIdleWinner(playingVideoKey: string)
	local current = if self.feedScopeRef then self.feedScopeRef.current else nil
	local viewPortBounds = self.viewPortBounds
	if current == nil or viewPortBounds == nil then
		return nil
	end

	for _, guiObject in CollectionService:GetTagged(UserIntentModeAutoplayCandidateTag) do
		if not guiObject:IsA("GuiObject") then
			continue
		end
		if
			guiObject:GetAttribute(ViewportAutoplayVideoKeyAttribute) == playingVideoKey
			and not self.playedVideoKeys[playingVideoKey]
			and guiObject:IsDescendantOf(current)
		then
			local tileVideoVisiblePercent
			if getTileRowSpan(guiObject) == 2 then
				tileVideoVisiblePercent = FIntLuaAppOneByTwoTileVideoVisiblePercent
			else
				tileVideoVisiblePercent = FIntLuaAppGameTileVideoVisiblePercent
			end

			if getIsInstanceVisible(
				guiObject,
				if FFlagLuaAppSduiSearchResultsVideoPreview then self:_getVisibilityBounds(viewPortBounds) else viewPortBounds,
				tileVideoVisiblePercent
			) then
				return guiObject
			end
		end
	end

	return nil
end

function ViewportVideoAutoplayController:_isCandidateEligibleForSelection(guiObject, flag: boolean?): boolean
	if flag then
		local attribute = guiObject:GetAttribute(ViewportAutoplayVideoKeyAttribute)
		return typeof(attribute) == "string" and not self.playedVideoKeys[attribute]
	end

	return true
end

function ViewportVideoAutoplayController:_selectWinner(kind: string, p, p2: string?, flag: boolean?)
	local viewPortBounds = self.viewPortBounds
	if not viewPortBounds or FFlagLuaAppVideoAutoplayPause and self.isPaused then
		return nil
	end

	local current
	if kind == "X" and p then
		current = p.current
	elseif self.feedScopeRef then
		current = self.feedScopeRef.current
	end

	if not current then
		return nil
	end

	local v = if FFlagLuaAppSduiSearchResultsVideoPreview
		then self:_getWinnerLineY(viewPortBounds)
		else viewPortBounds.min.Y + self.winnerLineOffsetFromTopBarPx
	local dx = math.max(viewPortBounds.max.X - viewPortBounds.min.X, 1)

	local product = (viewPortBounds.max.Y - viewPortBounds.min.Y) * (defineFastInt / 100)

	local currentGuiObject
	local minValue = math.huge
	local currentAbsolutePositionX = math.huge
	local flag2 = false

	local function shouldReplaceByLeftmostX(absolutePositionX: number, guiObject): boolean -- 1 equivalent call inferred from this helper
		if absolutePositionX < currentAbsolutePositionX then
			return true
		elseif absolutePositionX == currentAbsolutePositionX and not flag2 and currentGuiObject then
			flag2 = true
			reportCandidateOverlap(currentGuiObject, guiObject, absolutePositionX)
		end
		return false
	end

	local function considerFoldXCandidate(guiObject, absolutePositionX: number, p: number) -- 4 equivalent calls inferred from this helper
		local difference = math.abs(p - v)
		if difference < minValue then
			minValue = difference
			currentAbsolutePositionX = absolutePositionX
			currentGuiObject = guiObject
		elseif difference == minValue and shouldReplaceByLeftmostX(absolutePositionX, guiObject) then -- inferred equivalent call
			minValue = difference
			currentAbsolutePositionX = absolutePositionX
			currentGuiObject = guiObject
		end
	end

	local instances = CollectionService:GetTagged(
		if FFlagLuaAppOneByTwoHoverIdleAutoplay and p2 then p2 else ViewportAutoplayCandidateTag
	)

	local guiObjects = {}
	for _, guiObject in instances do
		if
			guiObject:IsA("GuiObject")
			and guiObject:IsDescendantOf(current)
			and (not FFlagLuaAppOneByTwoHoverIdleAutoplay or self:_isCandidateEligibleForSelection(guiObject, flag))
		then
			table.insert(guiObjects, guiObject)
		end
	end

	local rowAnchorOverrides = computeRowAnchorOverrides(guiObjects, dx)

	for _, guiObject in instances do
		if not guiObject:IsA("GuiObject") then
			continue
		end
		if not guiObject:IsDescendantOf(current) then
			continue
		end
		if FFlagLuaAppOneByTwoHoverIdleAutoplay and not self:_isCandidateEligibleForSelection(guiObject, flag) then
			continue
		end

		local tileVideoVisiblePercent
		if getTileRowSpan(guiObject) == 2 then
			tileVideoVisiblePercent = FIntLuaAppOneByTwoTileVideoVisiblePercent
		else
			tileVideoVisiblePercent = FIntLuaAppGameTileVideoVisiblePercent
		end

		if not getIsInstanceVisible(
			guiObject,
			if FFlagLuaAppSduiSearchResultsVideoPreview then self:_getVisibilityBounds(viewPortBounds) else viewPortBounds,
			tileVideoVisiblePercent
		) then
			continue
		end

		local x = guiObject.AbsolutePosition.X
		local tileRowSpan = getTileRowSpan(guiObject)
		local rowAnchorOverride = rowAnchorOverrides[guiObject]
		local electionOptions = self.electionOptions

		local gridCell
		if FFlagLuaAppSduiSearchResultsVideoPreview and electionOptions and electionOptions.scoreWideTilesByTopRow then
			gridCell = findGridCell(guiObject, current)
		end

		local topRowReadingOrderPositions
		if FFlagLuaAppSduiSearchResultsVideoPreview and gridCell then
			topRowReadingOrderPositions = getTopRowReadingOrderPositions(gridCell, dx)
		end

		if topRowReadingOrderPositions then
			for _, topRowReadingOrderPosition in topRowReadingOrderPositions do
				considerFoldXCandidate( -- inferred equivalent call
					guiObject,
					topRowReadingOrderPosition.absoluteX,
					topRowReadingOrderPosition.readingOrderPosition
				)
			end
		elseif tileRowSpan == 2 then
			local oneByOneHeight = resolveOneByOneHeight(guiObject, tileRowSpan)
			local readingOrderPositions = getReadingOrderPositions(guiObject, x, dx, tileRowSpan, oneByOneHeight)
			if rowAnchorOverride ~= nil then
				local tileRowSpan2 = if isTilePinnedLeft(guiObject) then 1 else tileRowSpan
				readingOrderPositions[tileRowSpan2] = rowAnchorOverride
			end
			for _, readingOrderPosition in readingOrderPositions do
				considerFoldXCandidate(guiObject, x, readingOrderPosition) -- inferred equivalent call
			end
		elseif rowAnchorOverride ~= nil then
			considerFoldXCandidate(guiObject, x, rowAnchorOverride) -- inferred equivalent call
		else
			considerFoldXCandidate( -- inferred equivalent call
				guiObject,
				x,
				if FFlagLuaAppSduiSearchResultsVideoPreview then ReadingOrderPosition.get(
					guiObject.AbsolutePosition.Y,
					x,
					guiObject.AbsoluteSize.Y,
					dx
				) else guiObject.AbsolutePosition.Y + x / dx * guiObject.AbsoluteSize.Y
			)
		end
	end

	if product < minValue then
		return nil
	end

	return currentGuiObject
end

return ViewportVideoAutoplayController