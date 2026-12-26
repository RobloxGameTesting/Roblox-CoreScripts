local parent = script.Parent

local types = require(parent.types)
local FFlagLuaAppInterstitialAdViewableFrameCap = require(parent.Flags.FFlagLuaAppInterstitialAdViewableFrameCap)

local FFlagLuaAppInterstitialAdPlusUpsell = require(parent.Flags.FFlagLuaAppInterstitialAdPlusUpsell)
local plusUpsellChipSeconds = game:DefineFastInt("LuaAppInterstitialAdPlusUpsellChipSeconds", 5)
local FFlagLuaAppInterstitialAdEndCard = require(parent.Flags.FFlagLuaAppInterstitialAdEndCard)
local FFlagLuaAppInterstitialAdEndCardImage = require(parent.Flags.FFlagLuaAppInterstitialAdEndCardImage)
local FFlagLuaAppInterstitialAdPlayerR1 = require(parent.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlayerR5 = require(parent.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppInterstitialAdPlayerEvents = require(parent.Flags.FFlagLuaAppInterstitialAdPlayerEvents)

local endCardSeconds = game:DefineFastInt("LuaAppInterstitialAdEndCardAutoJoinSeconds", 5)

local defineFastInt = game:DefineFastInt("LuaAppInterstitialAdBackButtonSeconds", 3)

local defineFastInt2 = game:DefineFastInt("LuaAppInterstitialAdStartControlsSeconds", 2)

local defineFastInt3 = game:DefineFastInt("LuaAppInterstitialAdStallTimeoutMs", 8000)

local result = table.freeze({
	Completed = "Completed",
	Skipped = "Skipped",

	Subscribed = FFlagLuaAppInterstitialAdPlusUpsell and "Subscribed" or nil,
	Failed = "Failed",
	Cancelled = "Cancelled",
})

local config = table.freeze({
	LoadFailed = 401,
	LoadTimeout = 402,
	RenderTimeout = 405,
	PlaybackFailed = 400,
})

local byOverlay = {
	WhyThisAd = true,
	ReportAd = true,
	Browser = true,
	PlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell then true else nil,
}

local video_progresses = { 25, 50, 75 }

local AdSession = {}
AdSession.__index = AdSession

AdSession.Result = result

AdSession.StartTimeoutSeconds = 8
AdSession.StallTimeoutSeconds = defineFastInt3 / 1000

AdSession.MaxFrameSeconds = 1

AdSession.JoiningServerSeconds = 3
AdSession.JoiningServerAfterResumeSeconds = 3

AdSession.ViewableSeconds = 2

AdSession.MaxViewableFrameSeconds = 0.2
AdSession.EnterFadeSeconds = 0.6

if FFlagLuaAppInterstitialAdPlayerR5 then
	AdSession.BackButtonSeconds = defineFastInt2
else
	AdSession.BackButtonSeconds = defineFastInt
end

AdSession.PlusUpsellChipSeconds = plusUpsellChipSeconds

AdSession.EndCardSeconds = endCardSeconds

AdSession.EndCardBrowserReopenSeconds = 1

AdSession.PlusGrantWaitSeconds = if FFlagLuaAppInterstitialAdPlayerR1 then 10 else nil

AdSession.MaxCarriedAdvanceSeconds = 0.1

function AdSession.new(config)
	return setmetatable({
		config = config,
		phase = "Loading",
		result = nil,
		loaded = false,
		shown = false,
		endedBeforeShown = false,
		position = 0,
		length = 0,
		carriedAdvance = 0,
		watchedSeconds = 0,
		loadingSeconds = 0,
		stalledSeconds = 0,
		userPaused = false,
		overlay = nil,
		muted = false,
		backgrounded = false,
		toggleCount = 0,
		joiningServerUntil = config.joiningServerSeconds or AdSession.JoiningServerSeconds,
		playSeconds = 0,
		audibleSeconds = 0,
		viewableRun = 0,
		viewableSent = false,
		quartilesSent = {},
		completeSent = false,
		backgroundCount = 0,
		backgroundSeconds = 0,
		backgroundedAtMs = nil,
		returnedAtMs = nil,
		clock = 0,
		loadedAt = nil,
		audioLevel = 0,
		maxAudioLevel = 0,
		audibleInViewSeconds = 0,
		fullScreenSeconds = 0,
		enterFade = nil,
		readySent = false,
		offersPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell then false else nil,
		endCardSeconds = if FFlagLuaAppInterstitialAdEndCard then 0 else nil,
		showedEndCard = if FFlagLuaAppInterstitialAdEndCard then false else nil,
		browserOpenedAt = nil,
		endCardShownSeconds = if FFlagLuaAppInterstitialAdEndCard then 0 else nil,
		plusGrantAwaitedSince = nil,
		closeReason = nil,
	}, AdSession)
end

local function ms(x: number): number -- 11 equivalent calls inferred from this helper
	return math.round(x * 1000)
end

function AdSession:isActive(): boolean
	return self.phase == "Loading" or self.phase == "Playing"
end

local function isCovered(p) -- 5 equivalent calls inferred from this helper
	return p.backgrounded or p.overlay ~= nil and byOverlay[p.overlay] == true
end

function AdSession:isHeld()
	return self.userPaused or isCovered(self) -- inferred equivalent call
end

local function hasClickThrough(p): boolean -- 4 equivalent calls inferred from this helper
	local clickThroughUrl = p.config.clickThroughUrl
	return clickThroughUrl ~= nil
		and string.match(clickThroughUrl, "^https://") ~= nil
		and string.find(clickThroughUrl, "[<>]") == nil
		and #clickThroughUrl <= 4096
end

local function showsEndCardAfterVideo(p) -- 2 equivalent calls inferred from this helper
	return FFlagLuaAppInterstitialAdEndCard and hasClickThrough(p) -- inferred equivalent call
end
local function progressPercent(value): number -- 3 equivalent calls inferred from this helper
	if value.length <= 0 then
		return 0
	end
	return math.clamp(value.position / value.length * 100, 0, 100)
end

local function measure(data, p)
	local fields = {
		video_progress = progressPercent(data), -- inferred equivalent call
		video_length_ms = ms(data.length), -- inferred equivalent call
		video_cumulative_playtime_ms = ms(data.playSeconds), -- inferred equivalent call
		cumulative_audio_playback_duration_ms = ms(data.audibleSeconds), -- inferred equivalent call
		background_count = data.backgroundCount,
		cumulative_background_duration_ms = ms(data.backgroundSeconds), -- inferred equivalent call
		max_audio_level = data.maxAudioLevel,
		cumulative_ad_full_screen_duration_ms = ms(data.fullScreenSeconds), -- inferred equivalent call

		dwell_duration_ms = if data.loadedAt then ms(data.clock - data.loadedAt) else 0, -- inferred equivalent call
	}

	local fields2 = p.fields
	if fields2 then
		for k, field in fields2 do
			fields[k] = field
		end
	end
	return { kind = "Measure", event = { name = p.name, fields = fields } }
end

local function resumed(state) -- 3 equivalent calls inferred from this helper
	state.joiningServerUntil = state.watchedSeconds + AdSession.JoiningServerAfterResumeSeconds
end

local function unload(state, unload_reason: string)
	local video_cumulative_playtime_ms = ms(if state.length > 0 then math.min(state.playSeconds, state.length) else state.playSeconds) -- inferred equivalent call
	return measure(state, {
		name = "ImmersiveAdUnload",
		fields = {
			unload_reason = unload_reason,
			video_cumulative_playtime_ms = video_cumulative_playtime_ms,
			cumulative_50_percent_in_view_duration_ms = video_cumulative_playtime_ms,
			is_viewability_measurable = true,
		},
	})
end

local function finish(state, result2, unload_reason: string?, items)
	if state.result ~= nil then
		return {}
	end
	state.result = result2
	if FFlagLuaAppInterstitialAdPlayerEvents and state.closeReason == nil then
		state.closeReason = unload_reason
	end
	state.phase = result2 == result.Cancelled and "Finished" or "Entering"
	local result3 = {}

	if state.overlay == "Browser" then
		table.insert(result3, { kind = "CloseBrowser" })
	end
	if FFlagLuaAppInterstitialAdPlusUpsell and state.overlay == "PlusUpsell" then
		table.insert(result3, { kind = "ClosePlusUpsell" })
	end
	state.overlay = nil
	state.userPaused = false
	if items then
		for _, item in items do
			table.insert(result3, item)
		end
	end
	if FFlagLuaAppInterstitialAdEndCard then
		if state.loaded and unload_reason ~= nil then
			table.insert(result3, unload(state, unload_reason))
		end
	elseif state.loaded then
		local video_cumulative_playtime_ms = ms(if state.length > 0 then math.min(state.playSeconds, state.length) else state.playSeconds) -- inferred equivalent call
		table.insert(result3, measure(state, {
			name = "ImmersiveAdUnload",
			fields = {
				unload_reason = unload_reason,
				video_cumulative_playtime_ms = video_cumulative_playtime_ms,
				cumulative_50_percent_in_view_duration_ms = video_cumulative_playtime_ms,
				is_viewability_measurable = true,
			},
		}))
	end

	table.insert(result3, { kind = "Result", result = result2, watchedSeconds = state.watchedSeconds })
	return result3
end

local function closeEndCard(state, result, p: string)
	if FFlagLuaAppInterstitialAdPlayerEvents and state.result == nil then
		state.closeReason = p
	end
	return finish(state, result, nil, {
		measure(state, { name = "ImmersiveAdEndCardClose", fields = { end_card_close_reason = p } }),
	})
end

local function errorEvent(data, error_stage: string, error_code: number, error_message: string)
	return measure(data, {
		name = "ImmersiveAdVideoGenericError",
		fields = { error_stage = error_stage, error_code = error_code, error_message = error_message },
	})
end

function AdSession:videoLoaded()
	if self.phase ~= "Loading" or self.loaded then
		return {}
	end
	self.loaded = true
	self.loadedAt = self.clock
	return { measure(self, { name = "ImmersiveAdLoad" }) }
end

local function completion(state)
	return measure(state, {
		name = "ImmersiveAdVideoProgress",
		fields = {
			video_progress = 100,
			average_percent_seen_pre_event = 100,
			quartile_4_audible = state.audioLevel,
			cumulative_100_percent_audible_time_ms = ms(state.audibleInViewSeconds), -- inferred equivalent call
		},
	})
end

local function reportProgress(state, list)
	local progressPercent2 = progressPercent(state) -- inferred equivalent call
	for _, video_progress in video_progresses do
		if video_progress <= progressPercent2 and not state.quartilesSent[video_progress] then
			state.quartilesSent[video_progress] = true
			table.insert(list, measure(state, {
				name = "ImmersiveAdVideoProgress",
				fields = { video_progress = video_progress, average_percent_seen_pre_event = 100 },
			}))
		end
	end

	if progressPercent2 >= 99 and not state.completeSent then
		state.completeSent = true
		table.insert(list, completion(state))
	end
end

local function advancePlaying(object, data, amount: number, amount2: number, flag: boolean, list)
	object.watchedSeconds = math.max(object.watchedSeconds, data.position)
	local flag2 = not object:isHeld()
	local flag3 = not isCovered(object) -- inferred equivalent call
	local v = flag2 and data.audioLevel > 0
	if flag2 then
		object.playSeconds += amount2
		object.maxAudioLevel = math.max(object.maxAudioLevel, data.audioLevel)
	end
	if v then
		object.audibleSeconds += amount2
		if flag3 then
			object.audibleInViewSeconds += amount2
		end
	end

	if flag3 then
		object.fullScreenSeconds += amount
	end

	reportProgress(object, list)

	if flag2 and flag3 and flag then
		if FFlagLuaAppInterstitialAdViewableFrameCap then
			object.viewableRun += math.min(amount2, AdSession.MaxViewableFrameSeconds)
		else
			object.viewableRun += amount2
		end
	else
		object.viewableRun = 0
	end
	if not object.viewableSent and object.viewableRun >= AdSession.ViewableSeconds then
		object.viewableSent = true
		table.insert(list, measure(object, {
			name = "ImmersiveAdViewableImpression",
			fields = {
				max_50_percent_in_view_duration_ms = ms(object.viewableRun), -- inferred equivalent call
				impression_start_timestamp_ms = data.nowMs - ms(object.viewableRun), -- inferred equivalent call
				impression_end_timestamp_ms = data.nowMs,
				average_percent_seen = 100,
				is_viewability_measurable = true,
			},
		}))
	end
end

function AdSession:advance(data)
	local result2 = {}
	if self.phase == "Entering" then
		if self.enterFade == nil then
			self.enterFade = 0
		else
			self.enterFade = math.min(AdSession.EnterFadeSeconds, self.enterFade + data.dt)
		end
		if not self.readySent and self.enterFade >= AdSession.EnterFadeSeconds then
			self.readySent = true
			table.insert(result2, { kind = "ReadyToEnter" })
		end
		return result2
	end
	if FFlagLuaAppInterstitialAdEndCard and self.phase == "EndCard" then
		self.clock += data.dt

		local v = math.min(data.dt, AdSession.MaxFrameSeconds)
		if self.returnedAtMs ~= nil then
			v = math.min(v, math.max(0, data.nowMs - self.returnedAtMs) / 1000)
			self.returnedAtMs = nil
		end
		self.endCardShownSeconds += v
		local endCardSeconds = self.endCardSeconds

		local isMenu = FFlagLuaAppInterstitialAdPlayerR1 and self.overlay == "Menu"

		local v2 = FFlagLuaAppInterstitialAdPlayerR1
			and self.plusGrantAwaitedSince ~= nil
			and self.clock - self.plusGrantAwaitedSince < AdSession.PlusGrantWaitSeconds
		if not isCovered(self) and not isMenu and not v2 then -- inferred equivalent call
			endCardSeconds += v
			self.endCardSeconds = endCardSeconds
		end
		if AdSession.EndCardSeconds > 0 and endCardSeconds >= AdSession.EndCardSeconds then
			return closeEndCard(self, result.Completed, "completed_auto_close")
		end
		return result2
	end
	if not self:isActive() then
		return result2
	end

	self.clock += data.dt

	local v = math.min(data.dt, AdSession.MaxFrameSeconds)
	if self.returnedAtMs ~= nil then
		v = math.min(v, math.max(0, data.nowMs - self.returnedAtMs) / 1000)
		self.returnedAtMs = nil
	end
	local flag = data.position > self.position
	local sum = math.max(0, data.position - self.position) + self.carriedAdvance
	local amount = math.min(data.dt, sum)
	self.carriedAdvance = if self:isHeld() then 0 else math.min(sum - amount, AdSession.MaxCarriedAdvanceSeconds)
	self.position = data.position
	self.length = data.length
	self.audioLevel = data.audioLevel
	if isCovered(self) and not self.backgrounded then -- inferred equivalent call
		self.backgroundSeconds += v
	end

	if self.phase == "Loading" then
		if self.loaded and data.position > 0 and not self:isHeld() then
			self.phase = "Playing"
			self.shown = true
			table.insert(result2, measure(self, {
				name = "ImmersiveAdVideoProgress",
				fields = {
					video_progress = 0,
					video_player_state = "autoplayed",
					screen_width = data.screenSize.X,
					screen_height = data.screenSize.Y,
					ad_width = data.adSize.X,
					ad_height = data.adSize.Y,
				},
			}))
		elseif not self:isHeld() then
			self.loadingSeconds += v
			if self.loadingSeconds >= (self.config.startTimeoutSeconds or AdSession.StartTimeoutSeconds) then
				local v2
				if self.loaded then
					v2 = errorEvent(self, "render", config.RenderTimeout, "the video loaded but showed no frame")
				else
					v2 = errorEvent(self, "load", config.LoadTimeout, "the video didn't load")
				end
				return finish(self, result.Failed, "error", { v2 })
			end
		end
	end
	if self.phase == "Playing" then
		advancePlaying(self, data, v, amount, flag, result2)
		if self.endedBeforeShown then
			for _, v2 in self:videoEnded() do
				table.insert(result2, v2)
			end
			return result2
		end
		self.stalledSeconds = if self:isHeld() or flag then 0 else self.stalledSeconds + v
		if AdSession.StallTimeoutSeconds > 0 and self.stalledSeconds >= AdSession.StallTimeoutSeconds then
			if self.completeSent then
				return finish(self, result.Completed, "completed_auto_close", result2)
			end
			table.insert(result2, errorEvent(self, "playback", config.PlaybackFailed, "the video stopped playing"))
			return finish(self, result.Failed, "error", result2)
		end
	end
	return result2
end

function AdSession:setVisible(backgrounded: boolean, p: number)
	local active
	if FFlagLuaAppInterstitialAdEndCard then
		active = self:isActive() or self.phase == "EndCard"
	else
		active = self:isActive()
	end
	if backgrounded ~= self.backgrounded or not active then
		return {}
	end
	if backgrounded then
		self.backgroundSeconds += math.max(0, p - (self.backgroundedAtMs or p)) / 1000
		self.backgroundedAtMs = nil
		self.backgrounded = false
		self.returnedAtMs = p
		if self.phase == "Playing" and not self:isHeld() then
			resumed(self) -- inferred equivalent call
		end
	else
		if not isCovered(self) then -- inferred equivalent call
			self.backgroundCount += 1
		end

		self.backgroundedAtMs = p
		self.backgrounded = true

		self.viewableRun = 0
	end
	return {}
end

function AdSession:videoEnded()
	if self.phase == "Loading" and self.loaded then
		self.endedBeforeShown = true
		return {}
	end
	if self.phase ~= "Playing" then
		return {}
	end

	if self.length > 0 then
		self.position = self.length
	end
	self.watchedSeconds = math.max(self.watchedSeconds, self.position)
	local list = {}
	reportProgress(self, list)
	if not self.completeSent then
		self.completeSent = true
		table.insert(list, completion(self))
	end
	if showsEndCardAfterVideo(self) then -- inferred equivalent call
		self.phase = "EndCard"
		self.showedEndCard = true
		self.overlay = nil
		self.userPaused = false
		table.insert(list, unload(self, "completed_auto_close"))
		return list
	end
	return finish(self, result.Completed, "completed_auto_close", list)
end

function AdSession:videoFailed()
	if self.phase == "Loading" then
		return finish(self, result.Failed, "error", {
			errorEvent(self, "load", config.LoadFailed, "the video couldn't load"),
		})
	end
	if self.phase ~= "Playing" then
		return {}
	end
	return finish(self, result.Failed, "error", {
		errorEvent(self, "playback", config.PlaybackFailed, "the video failed while playing"),
	})
end

local function holdsControls(object): boolean -- 3 equivalent calls inferred from this helper
	return object.overlay ~= nil and object.overlay ~= "Browser"
end

local function closeBrowser(object) -- 4 equivalent calls inferred from this helper
	local list = object:closeOverlay()
	table.insert(list, { kind = "CloseBrowser" })
	return list
end

function AdSession:togglePause()
	if self.overlay == "Menu" then
		self.overlay = nil
		return {}
	elseif self.overlay == "Browser" then
		return closeBrowser(self) -- inferred equivalent call
	end

	if self.phase ~= "Playing" or self.overlay ~= nil then
		return {}
	end
	self.userPaused = not self.userPaused
	self.toggleCount += 1

	self.viewableRun = 0
	if self.userPaused then
		return { measure(self, { name = "ImmersiveAdVideoPause" }) }
	end
	resumed(self) -- inferred equivalent call
	return { measure(self, { name = "ImmersiveAdVideoResume" }) }
end
function AdSession:toggleMute()
	if not self:isActive() or holdsControls(self) then -- inferred equivalent call
		return {}
	end
	self.muted = not self.muted

	if not self.shown then
		return {}
	end
	return { measure(self, { name = self.muted and "ImmersiveAdVideoMute" or "ImmersiveAdVideoUnmute" }) }
end

local function browserWentAway(data): boolean -- 2 equivalent calls inferred from this helper
	return data.overlay == "Browser"
		and data.clock - (data.browserOpenedAt or data.clock) >= AdSession.EndCardBrowserReopenSeconds
end

function AdSession:canOpenOverlay(overlay: string)
	if FFlagLuaAppInterstitialAdPlusUpsell and overlay == "PlusUpsell" and self.offersPlusUpsell ~= true then
		return false
	end

	if FFlagLuaAppInterstitialAdEndCard and self.phase == "EndCard" then
		if FFlagLuaAppInterstitialAdPlayerR1 and overlay ~= "Browser" then
			return self.overlay == nil or browserWentAway(self) or self.overlay == "Menu" and overlay ~= "Menu" -- inferred equivalent call
		end
		return overlay == "Browser" and (self.overlay == nil or browserWentAway(self)) and hasClickThrough(self) -- inferred equivalent call
	elseif not self:isActive() or self.overlay == overlay or self.overlay ~= nil and self.overlay ~= "Menu" then
		return false
	end
	return overlay ~= "Browser" or hasClickThrough(self) -- inferred equivalent call
end

function AdSession:openOverlay(overlay: string)
	if not self:canOpenOverlay(overlay) then
		return {}
	end

	local flag = self.overlay == "Browser" and overlay ~= "Browser"
	if FFlagLuaAppInterstitialAdPlayerR1 and self.phase == "EndCard" and flag then
		local list = closeBrowser(self) -- inferred equivalent call
		for _, v in self:openOverlay(overlay) do
			table.insert(list, v)
		end
		return list
	end
	if byOverlay[overlay] then
		if not self.backgrounded then
			self.backgroundCount += 1
		end
		self.viewableRun = 0
	end
	if FFlagLuaAppInterstitialAdEndCard and self.phase == "EndCard" and overlay == "Browser" then
		self.browserOpenedAt = self.clock
	end
	self.overlay = overlay
	if not self.shown then
		return {}
	end
	local v

	if overlay == "Browser" then
		v = {
			measure(self, {
				name = "ImmersiveAdClickCTA",
				fields = {
					click_element = "cta_button",
					is_end_card_visible = if FFlagLuaAppInterstitialAdEndCard then self.phase == "EndCard" else false,
				},
			}),
		}
	elseif overlay == "WhyThisAd" then
		v = {
			measure(self, {
				name = "ImmersiveAdClickCTA",
				fields = {
					click_element = "ad_info",

					is_end_card_visible = if FFlagLuaAppInterstitialAdPlayerR1 then self.phase == "EndCard" else false,
				},
			}),
		}
	else
		v = {}
	end

	return v
end

function AdSession:closeOverlay()
	local overlay = self.overlay
	if overlay == nil then
		return {}
	end
	self.overlay = nil
	if byOverlay[overlay] and not self.userPaused then
		resumed(self) -- inferred equivalent call
	end
	return {}
end

function AdSession:canSkip(): boolean
	local skipAfterSeconds = self.config.skipAfterSeconds
	return self.phase == "Playing" and skipAfterSeconds ~= nil and skipAfterSeconds <= self.watchedSeconds
end

function AdSession:skip()
	if holdsControls(self) or not self:canSkip() then -- inferred equivalent call
		return {}
	end
	return finish(self, result.Skipped, "skip")
end

function AdSession:back(kind: string)
	local result2

	if FFlagLuaAppInterstitialAdEndCard and self.phase == "EndCard" then
		if kind == "Device" and self.overlay == "Browser" then
			return closeBrowser(self) -- inferred equivalent call
		end

		if FFlagLuaAppInterstitialAdPlayerR1 and kind == "Device" and self.overlay ~= nil then
			local isPlusUpsell = FFlagLuaAppInterstitialAdPlusUpsell and self.overlay == "PlusUpsell"
			local list = self:closeOverlay()
			if isPlusUpsell then
				table.insert(list, { kind = "ClosePlusUpsell" })
			end
			return list
		end
		result2 = closeEndCard(self, result.Cancelled, kind == "Button" and "close_button" or "system_back")
	else
		if not self:isActive() then
			return {}
		end
		if FFlagLuaAppInterstitialAdPlusUpsell and kind == "Device" and self.overlay == "PlusUpsell" then
			local list = self:closeOverlay()
			table.insert(list, { kind = "ClosePlusUpsell" })
			return list
		elseif kind == "Device" and self.overlay ~= nil then
			if self.overlay == "Browser" then
				return closeBrowser(self) -- inferred equivalent call
			end

			return (self:closeOverlay())
		elseif holdsControls(self) then -- inferred equivalent call
			return {}
		end
		result2 = finish(self, result.Cancelled, kind == "Button" and "close_button" or "system_back")
	end

	return result2
end

function AdSession:setOffersPlusUpsell(offersPlusUpsell: boolean)
	self.offersPlusUpsell = offersPlusUpsell
	return {}
end

function AdSession:setAwaitingPlusGrant(awaitingPlusGrant: boolean)
	if awaitingPlusGrant and self.phase ~= "EndCard" then
		return {}
	end
	self.plusGrantAwaitedSince = if awaitingPlusGrant then self.clock else nil
	return {}
end

function AdSession:subscribedToPlus()
	if FFlagLuaAppInterstitialAdPlayerR1 and self.phase == "EndCard" then
		return closeEndCard(self, result.Subscribed, "plus_subscribed")
	end
	if not self:isActive() then
		return {}
	end
	return finish(self, result.Subscribed, "plus_subscribed")
end

function AdSession:playFromEndCard()
	if self.phase ~= "EndCard" then
		return {}
	end
	return closeEndCard(self, result.Completed, "join_experience")
end

local function showsJoiningServer(object): boolean -- 1 equivalent call inferred from this helper
	if object.phase == "Finished" or object.phase == "Entering" then
		return object.result ~= result.Cancelled
	end
	return object.phase == "Playing"
		and not object:isHeld()
		and not object:canSkip()
		and object.watchedSeconds < object.joiningServerUntil
end

function AdSession:view()
	return {
		isActive = self:isActive(),
		isHeld = self:isHeld(),
		userPaused = self.userPaused,
		overlay = self.overlay,
		muted = self.muted,
		hasClickThrough = hasClickThrough(self), -- inferred equivalent call
		isSkippable = self.config.skipAfterSeconds ~= nil,
		canSkip = self:canSkip(),
		secondsUntilSkip = math.max(0, math.ceil((self.config.skipAfterSeconds or 0) - self.watchedSeconds)),
		showsJoiningServer = if FFlagLuaAppInterstitialAdPlayerR1 then nil else showsJoiningServer(self), -- inferred equivalent call
		toggleCount = self.toggleCount,
		showsPlusUpsellChip = if FFlagLuaAppInterstitialAdPlusUpsell
			then self.offersPlusUpsell == true and self.phase == "Playing" and self.watchedSeconds < AdSession.PlusUpsellChipSeconds
			else nil,

		offersPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell
			then (if FFlagLuaAppInterstitialAdPlayerR1 then self.offersPlusUpsell == true and (self:isActive() or self.phase == "EndCard") else self.offersPlusUpsell == true and self:isActive())
			else nil,

		showsEndCard = if FFlagLuaAppInterstitialAdEndCard
			then self.phase == "EndCard" or self.phase == "Entering" and self.showedEndCard == true
			else nil,

		endCardSecondsLeft = if FFlagLuaAppInterstitialAdEndCard and self.phase == "EndCard" and AdSession.EndCardSeconds > 0
			then math.max(0, math.ceil(AdSession.EndCardSeconds - self.endCardSeconds))
			else nil,

		showsBackButton = if FFlagLuaAppInterstitialAdPlayerR1
			then self:isActive() and (self.userPaused or self.watchedSeconds < AdSession.BackButtonSeconds)
			else nil,

		videoShown =
			if FFlagLuaAppInterstitialAdPlayerR1 or FFlagLuaAppInterstitialAdEndCardImage then self.shown else nil,

		showsEndCardAfterVideo = if FFlagLuaAppInterstitialAdPlayerR1 or FFlagLuaAppInterstitialAdEndCardImage
			then showsEndCardAfterVideo(self) -- inferred equivalent call
			else nil,

		showsPauseButton = if FFlagLuaAppInterstitialAdPlayerR5
			then self.phase == "Playing" and not self.userPaused and self.watchedSeconds < AdSession.BackButtonSeconds
			else nil,
	}
end

function AdSession.progress(p)
	return progressPercent(p) / 100 -- inferred equivalent call
end

function AdSession:endCardTime()
	return self.endCardShownSeconds or 0
end

function AdSession:pauseButtonFade(): number
	if AdSession.BackButtonSeconds <= 0 then
		return 1
	end
	return math.clamp(self.watchedSeconds / AdSession.BackButtonSeconds, 0, 1) ^ 5
end

function AdSession:enterFadeProgress()
	return if self.enterFade then self.enterFade / AdSession.EnterFadeSeconds else 0
end

return AdSession