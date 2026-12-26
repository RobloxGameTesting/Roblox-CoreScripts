local Players = game:GetService("Players")
local VoiceChatService = game:GetService("VoiceChatService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreGui = game:GetService("CoreGui")

local PeopleService = script:FindFirstAncestor("PeopleService")
local parent = PeopleService.Parent

local Flags = require(PeopleService.Flags)

local FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = Flags.FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
local FFlagVoiceVolumeControlsPerUserPlayerListButton = Flags.FFlagVoiceVolumeControlsPerUserPlayerListButton
local FFlagVoiceVolumeControlsPerUserPlayerGridMenu = Flags.FFlagVoiceVolumeControlsPerUserPlayerGridMenu

local VoiceVolumeControlsEligibility = require(parent.VoiceChatCore).VoiceVolumeControlsEligibility

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local done = false
local debounce = false
local voiceChatVolumeSliderVisible = false
local voiceSessionId
local fn
local playerRemovingConnection

local function getVoiceChatServiceManager() -- 1 equivalent call inferred from this helper
	local robloxGui = CoreGui:WaitForChild("RobloxGui")
	return require(robloxGui:WaitForChild("Modules"):WaitForChild("VoiceChat"):WaitForChild("VoiceChatServiceManager")).default
end

local function getPlaySessionId() -- 1 equivalent call inferred from this helper
	if rbxAnalyticsServiceExposePlaySessionId then
		return RbxAnalyticsService:GetPlaySessionId()
	end
	return nil
end

local function getVoiceSessionId(object) -- 1 equivalent call inferred from this helper
	local sessionId
	local success = pcall(function()
		sessionId = object:GetSessionId()
	end)
	if success and sessionId ~= nil and sessionId ~= "" then
		return sessionId
	end
	return nil
end

local function beginSession(voiceChatServiceManager) -- 2 equivalent calls inferred from this helper
	if debounce then
		return
	end
	debounce = true
	voiceChatVolumeSliderVisible = VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(
		true,
		VoiceChatService.UseNewAudioApi
	)
	voiceSessionId = getVoiceSessionId(voiceChatServiceManager) -- inferred equivalent call
	if voiceChatVolumeSliderVisible then
		local PeopleAnalyticsManager = require(PeopleService.Analytics.PeopleAnalyticsManager)
		PeopleAnalyticsManager:resetPerUserVoiceVolumeSession()
	end
end

local function flushSession() -- 2 equivalent calls inferred from this helper
	if not debounce then
		return
	end
	debounce = false

	if not voiceChatVolumeSliderVisible then
		voiceChatVolumeSliderVisible = false
		voiceSessionId = nil
		return
	end

	local PeopleAnalyticsManager = require(PeopleService.Analytics.PeopleAnalyticsManager)
	PeopleAnalyticsManager:flushPerUserVoiceVolumeSession(getPlaySessionId(), voiceSessionId) -- inferred equivalent call

	voiceChatVolumeSliderVisible = false
	voiceSessionId = nil
end

local function tryBeginIfJoined(voiceChatServiceManager) -- 1 equivalent call inferred from this helper
	local service = voiceChatServiceManager:getService()
	if (service and service.VoiceChatState) == Enum.VoiceChatState.Joined then
		beginSession(voiceChatServiceManager) -- inferred equivalent call
	end
end

local function ensureStarted()
	if done then
		return
	end
	if not FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		return
	end
	if not FFlagVoiceVolumeControlsPerUserPlayerListButton and not FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
		return
	end
	if not game:GetEngineFeature("VoiceChatSupported") then
		return
	end

	done = true

	task.defer(function()
		local voiceChatServiceManager = getVoiceChatServiceManager() -- inferred equivalent call
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			playerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
				if player ~= localPlayer then
					return
				end
				flushSession() -- inferred equivalent call
			end)
		end

		voiceChatServiceManager:asyncInit()
			:andThen(function()
				fn = function(_, voiceChatState)
					if voiceChatState == Enum.VoiceChatState.Joined then
						beginSession(voiceChatServiceManager) -- inferred equivalent call
					elseif
						voiceChatState == Enum.VoiceChatState.Ended
						or voiceChatState == Enum.VoiceChatState.Failed
					then
						flushSession() -- inferred equivalent call
					end
				end
				voiceChatServiceManager:subscribe("OnStateChanged", fn)

				tryBeginIfJoined(voiceChatServiceManager) -- inferred equivalent call
			end)
			:catch(function() end)
	end)
end

return { ensureStarted = ensureStarted }