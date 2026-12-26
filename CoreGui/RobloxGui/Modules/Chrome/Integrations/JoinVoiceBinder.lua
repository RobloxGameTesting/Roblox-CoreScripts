local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local CrossExperience = require(CorePackages.Workspace.Packages.CrossExperience)

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Service = if Enabled() then require(Chrome.ChromeShared.Service) else nil
local isVoiceFocused = CrossExperience.Utils.isVoiceFocused
local useIsVoiceFocused = CrossExperienceVoice.Hooks.useIsVoiceFocused
local useIsVoiceConnecting = CrossExperienceVoice.Hooks.useIsVoiceConnecting

local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local VOICE_JOIN_PROGRESS = Constants.VOICE_JOIN_PROGRESS
local PromptType = require(RobloxGui.Modules.VoiceChatPrompt.PromptType)

local GetFFlagIntegratePhoneUpsellJoinVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIntegratePhoneUpsellJoinVoice
local FFlagVoiceRewarmTelemetry = require(CorePackages.Workspace.Packages.SharedFlags).FFlagVoiceRewarmTelemetry

local FFlagAgeCheckJoinIntentUnmutes = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAgeCheckJoinIntentUnmutes

local FFlagProactiveVoiceRestrictionsUFR = require(CorePackages.Workspace.Packages.SharedFlags).FFlagProactiveVoiceRestrictionsUFR
local FFlagVoiceRewarmGrafanaMetrics = require(RobloxGui.Modules.VoiceChat.Flags.FFlagVoiceRewarmGrafanaMetrics)

local function fn(callback) -- 1 equivalent call inferred from this helper
	local flag = false
	return function(...)
		if not flag then
			flag = true
			return callback(...)
		end
		return nil
	end
end

local fn2 = fn(function() -- inferred equivalent call
	default:reportJoinVoiceUpsellEvent(
		"Shown",
		if FFlagVoiceRewarmTelemetry then default.joinVoiceButtonContext else nil
	)
end)

local function JoinVoiceBinder()
	local isVoiceFocused2 = useIsVoiceFocused()
	local isVoiceConnecting = useIsVoiceConnecting()
	local result = React.useMemo(function()
		return isVoiceFocused2 or isVoiceConnecting
	end, { isVoiceConnecting, isVoiceFocused2 })

	local join_voice = React.useMemo(function()
		if Service then
			return Service:integrations().join_voice
		end
		return nil
	end, {})

	local callback = React.useCallback(function(p: number)
		if not join_voice or not Service then
			return
		end

		if FFlagProactiveVoiceRestrictionsUFR and default:GetVoiceRestrictionState(false) ~= "normal" then
			join_voice.availability:unavailable()
			return
		end

		if not isVoiceFocused2 then
			if p == Service.AvailabilitySignal.Available then
				fn2()
				if FFlagVoiceRewarmGrafanaMetrics then
					default:reportVoiceRewarmShown()
				end
				join_voice.availability:available()
			elseif p == Service.AvailabilitySignal.Unavailable then
				join_voice.availability:unavailable()
			end
		end
	end, {})

	local callback2 = React.useCallback(function()
		if not Service then
			return
		end

		if GetFFlagIntegratePhoneUpsellJoinVoice() then
			task.spawn(function()
				if default:ShouldShowJoinVoice() and not result and not isVoiceFocused() then
					callback(Service.AvailabilitySignal.Available)
				end
			end)
		elseif default:ShouldShowJoinVoice() and not result and not isVoiceFocused() then
			callback(Service.AvailabilitySignal.Available)
		end
	end, { join_voice, result })

	local callback3 = React.useCallback(function(p)
		if not join_voice then
			return
		end

		if FFlagProactiveVoiceRestrictionsUFR and default:GetVoiceRestrictionState(false) ~= "normal" then
			join_voice.availability:unavailable()
			return
		end

		if result or isVoiceFocused() then
			join_voice.availability:unavailable()
		elseif p == VOICE_JOIN_PROGRESS.Idle then
			callback2()
		elseif p == VOICE_JOIN_PROGRESS.Joined then
			join_voice.availability:unavailable()

			if default.inExpUpsellEntrypoint == Constants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE then
				default:ToggleMic()
				default:showPrompt(PromptType.VoiceConsentAcceptedToast)
			end
		end
	end, { join_voice, result })

	local callback4 = React.useCallback(function()
		join_voice.availability:unavailable()
	end, { join_voice })

	local callback5 = React.useCallback(function()
		local effect
		if FFlagProactiveVoiceRestrictionsUFR and join_voice then
			effect = Signals.createEffect(function(p)
				if default:GetVoiceRestrictionState(p) ~= "normal" then
					join_voice.availability:unavailable()
				end
			end)
		end
		local eventConnection = default.VoiceJoinProgressChanged.Event:Connect(callback3)
		local eventConnection2 = default.showVoiceUI.Event:Connect(callback4)
		local eventConnection3
		if FFlagAgeCheckJoinIntentUnmutes then
			eventConnection3 = default.ageCheckEndedWithoutVoice.Event:Connect(
				function()
					join_voice.availability:unavailable()
				end
			)
		end

		return function()
			if eventConnection3 then
				eventConnection3:Disconnect()
			end
			if effect then
				effect()
			end
			if eventConnection then
				eventConnection:Disconnect()
			end
			if eventConnection2 then
				eventConnection2:Disconnect()
			end
		end
	end, {})

	React.useEffect(function()
		callback2()
		if FFlagProactiveVoiceRestrictionsUFR or FFlagAgeCheckJoinIntentUnmutes then
			return callback5()
		end
		callback5()
		return nil
	end, {})

	React.useEffect(function()
		callback3(default.VoiceJoinProgress)
	end, { result })

	return nil
end

return JoinVoiceBinder