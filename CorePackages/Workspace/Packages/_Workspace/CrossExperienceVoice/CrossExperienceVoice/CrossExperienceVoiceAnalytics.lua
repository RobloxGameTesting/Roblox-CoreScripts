local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)
local Players = game:GetService("Players")

local Analytics = require(CrossExperienceVoice.Analytics)
local Flags = require(CrossExperienceVoice.Flags)
local LoggingProtocol = dependencies.LoggingProtocol

local CrossExperience = dependencies.CrossExperience
local getMemStorageKey = CrossExperience.Utils.getMemStorageKey

local CrossExperienceVoiceAnalytics = {}
CrossExperienceVoiceAnalytics.__index = CrossExperienceVoiceAnalytics

local CEV_JOIN_ATTEMPT_ID_KEY = CrossExperience.Constants.CEV_JOIN_ATTEMPT_ID_KEY

function CrossExperienceVoiceAnalytics.new()
	local self = {
		previousStatus = nil,
		connections = {},
		isInitialized = false,
		eventManager = nil,
		analytics = Analytics.Analytics(),
	}
	setmetatable(self, CrossExperienceVoiceAnalytics)
	return self
end

function CrossExperienceVoiceAnalytics:initialize(eventManager)
	self.eventManager = eventManager
	self.isInitialized = true
end

function CrossExperienceVoiceAnalytics:fireCEVAnalyticsEvent(p: string, options)
	local options2 = options or {}
	options2.cevJoinAttemptId = getMemStorageKey(CEV_JOIN_ATTEMPT_ID_KEY)
	options2.clientTimeStamp = os.time()
	self.analytics.fireAnalyticsEvent(p, options2)
end

function CrossExperienceVoiceAnalytics:logPartyVoiceTimeout(partyId: string?)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceStateChanged, {
		partyId = partyId or "",
		status = CrossExperience.Constants.VOICE_STATUS.ERROR_RCC_TIMEOUT,
		previousStatus = self.previousStatus or "",
		userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceStatusChanged(data, partyId: string?, activeDm: string?)
	if not self.isInitialized then
		return
	end

	if self.previousStatus ~= data.status then
		if Flags.FFlagEnablePartyVoiceStatusChangedDetailAnalytics then
			if Flags.FFlagPartyVoiceLogActiveDM then
				self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceStateChanged, {
					partyId = partyId or "",
					status = data.status,
					detail = data.detail or "",
					previousStatus = self.previousStatus or "",
					voiceChannelId = data.voiceChannelId,
					voiceSessionId = data.voiceSessionId,
					userId = data.userId,
					activeDm = activeDm or "",
				})
			else
				self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceStateChanged, {
					partyId = partyId or "",
					status = data.status,
					detail = data.detail or "",
					previousStatus = self.previousStatus or "",
					voiceChannelId = data.voiceChannelId,
					voiceSessionId = data.voiceSessionId,
					userId = data.userId,
					activeDm = "",
				})
			end
		else
			self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceStateChanged, {
				partyId = partyId or "",
				status = data.status,
				previousStatus = self.previousStatus or "",
				voiceChannelId = data.voiceChannelId,
				voiceSessionId = data.voiceSessionId,
				userId = data.userId,
			})
		end
	end

	self.previousStatus = data.status
end

function CrossExperienceVoiceAnalytics:logPartyVoiceConnectedState(data, partyId: string?, activeDm: string?)
	if not self.isInitialized then
		return
	end

	if Flags.FFlagPartyVoiceLogActiveDM then
		self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceConnectedParticipantsOnJoin, {
			userId = if data.userId then data.userId else 0,
			partyId = partyId or "",
			status = if data.status then data.status else "",
			voiceChannelId = if data.voiceChannelId then data.voiceChannelId else "",
			voiceSessionId = if data.voiceSessionId then data.voiceSessionId else "",
			voicePlaySessionId = if data.voicePlaySessionId then data.voicePlaySessionId else "",
			participants = if data.participants then data.participants else "",
			numberActive = data.numberActive or 0,
			activeDm = activeDm or "",
		})
	else
		self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceConnectedParticipantsOnJoin, {
			userId = if data.userId then data.userId else 0,
			partyId = partyId or "",
			status = if data.status then data.status else "",
			voiceChannelId = if data.voiceChannelId then data.voiceChannelId else "",
			voiceSessionId = if data.voiceSessionId then data.voiceSessionId else "",
			voicePlaySessionId = if data.voicePlaySessionId then data.voicePlaySessionId else "",
			participants = if data.participants then data.participants else "",
			numberActive = data.numberActive or 0,
			activeDm = "",
		})
	end

	self:logLaunchFlowEndEvent()
end

function CrossExperienceVoiceAnalytics:logPartyVoiceJoinAttempt(data)
	if not self.isInitialized then
		return
	end
	if Flags.FFlagPartyVoiceLogActiveDM then
		self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceJoinAttempt, {
			userId = if data.userId then data.userId else 0,
			partyId = if data.partyId then data.partyId else "",
			targetPlaceId = if data.targetPlaceId then data.targetPlaceId else 0,
			isConnected = if data.isConnected then data.isConnected else false,
			activeDm = if data.activeDm then data.activeDm else "",
		})
	else
		self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceJoinAttempt, {
			userId = if data.userId then data.userId else 0,
			partyId = if data.partyId then data.partyId else "",
			targetPlaceId = if data.targetPlaceId then data.targetPlaceId else 0,
			isConnected = if data.isConnected then data.isConnected else false,
			activeDm = "",
		})
	end

	self:logLaunchFlowBeginEvent()
end

function CrossExperienceVoiceAnalytics:logLaunchFlowBeginEvent()
	LoggingProtocol.default:logEvent("party_voice_launch_flow_begin")
end

function CrossExperienceVoiceAnalytics:logLaunchFlowEndEvent()
	LoggingProtocol.default:logEvent("party_voice_launch_flow_end")
end

function CrossExperienceVoiceAnalytics:logPartyVoiceJoinFailure(partyId: string, errorMessage: string?, userId: number?)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceJoinFailure, {
		partyId = partyId,
		errorMessage = errorMessage or "",
		userId = userId or 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceUnmuteParticipant(partyId: string, userId: number)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceUnmuteParticipant, {
		partyId = partyId,
		userId = userId or 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceMuteParticipant(partyId: string, userId: number)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceMuteParticipant, {
		partyId = partyId,
		userId = userId or 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceBlockParticipant(partyId: string, userId: number)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceBlockParticipant, {
		partyId = partyId,
		userId = userId or 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceUnblockParticipant(partyId: string, userId: number)
	if not self.isInitialized then
		return
	end

	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceUnblockParticipant, {
		partyId = partyId,
		userId = userId or 0,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceOnCrossExperienceStartedSignalReceived(
	hasExperienceStarted: boolean,
	isActiveDM: boolean
)
	if not self.isInitialized then
		return
	end
	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceOnCrossExperienceStartedSignalReceived, {
		hasExperienceStarted = hasExperienceStarted,
		isActiveDM = isActiveDM,
	})
end

function CrossExperienceVoiceAnalytics:logPartyVoiceStateChangeHandlerRun(isActiveDM: boolean, p)
	if not self.isInitialized then
		return
	end
	self:fireCEVAnalyticsEvent(Analytics.EventNames.PartyVoiceStateChangeHandlerRun, {
		isActiveDM = isActiveDM,
		status = p.status,
		detail = p.detail or "",
	})
end

function CrossExperienceVoiceAnalytics:reset()
	self.previousStatus = nil
end

CrossExperienceVoiceAnalytics.default = CrossExperienceVoiceAnalytics.new()
return CrossExperienceVoiceAnalytics