local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local Foundation = require(CorePackages.Packages.Foundation)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceIndicatorFunc = require(RobloxGui.Modules.VoiceChat.Components.VoiceIndicatorFunc)
local showVoiceRestrictionEndedSnackbar = require(RobloxGui.Modules.VoiceChat.Helpers.showVoiceRestrictionEndedSnackbar)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagProactiveVoiceRestrictionsUFR = SharedFlags.FFlagProactiveVoiceRestrictionsUFR
local FFlagReactiveVoiceRestrictionsUFR = SharedFlags.FFlagReactiveVoiceRestrictionsUFR
local FFlagMicIndicatorRequiresVoiceDevice = SharedFlags.FFlagMicIndicatorRequiresVoiceDevice
local VoiceAnalytics = require(RobloxGui.Modules.Settings.Analytics.VoiceAnalytics)
local GetFFlagEnableVoiceMuteAnalytics = require(RobloxGui.Modules.Flags.GetFFlagEnableVoiceMuteAnalytics)
local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")
local defineFastFlag = game:DefineFastFlag("EnableChromeAudioFocusManagement", false)
local v = audioFocusManagement and defineFastFlag

local defineFastFlag2 = game:DefineFastFlag("MicConsumerRegistry", false)

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local isVoiceChatSupported = require(Chrome.Integrations.isVoiceChatSupported)
local RedVoiceDot = require(Chrome.Integrations.RedVoiceDot)
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle
local useIsPlaytestMode = require(Chrome.ChromeShared.Hooks.useIsPlaytestMode)

local FFlagEnablePlaytestModeUnibar = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnablePlaytestModeUnibar
local MappedSignal = ChromeUtils.MappedSignal

local isActivated = if FFlagProactiveVoiceRestrictionsUFR
	then ChromeUtils.ObservableValue.new(false)
	else MappedSignal.new(default.muteChanged.Event, function()
		return default.localMuted == false
	end)

local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local analytics = require(RobloxGui.Modules.SelfView.Analytics).new()

local voiceAnalytics
if GetFFlagEnableVoiceMuteAnalytics() then
	voiceAnalytics = VoiceAnalytics.new(RbxAnalyticsService, "Chrome.Integrations.ToggleMic")
end

local function handleRestrictedActivation(): boolean -- 3 equivalent calls inferred from this helper
	local voiceRestrictionState = default:GetVoiceRestrictionState(false)
	if voiceRestrictionState == "restricted" then
		default:ShowVoiceRestriction()
	elseif FFlagReactiveVoiceRestrictionsUFR and voiceRestrictionState == "hiddenUntilRejoin" then
		showVoiceRestrictionEndedSnackbar()
	end
	return voiceRestrictionState ~= "normal"
end

local function activated(_)
	if FFlagProactiveVoiceRestrictionsUFR and handleRestrictedActivation() then -- inferred equivalent call
		return
	end

	if defineFastFlag2 then
		local micManager = default:GetMicManager()
		if micManager and not micManager:HasConsumer("voice_chat") and micManager:GetConsumerCount() > 0 then
			local localMuted = micManager.localMuted ~= false
			micManager:SetMicActiveForAllConsumers(localMuted, "ChromeIntegrationsToggleMic")
			analytics:setLastCtx("SelfView")
			return
		end
	end

	default:ToggleMic("ChromeIntegrationsToggleMic")
	analytics:setLastCtx("SelfView")
	if voiceAnalytics then
		voiceAnalytics:onToggleMuteSelf(not default.localMuted)
	end
end

local function activated2(_)
	if FFlagProactiveVoiceRestrictionsUFR and handleRestrictedActivation() then -- inferred equivalent call
		return
	end
	default:RejoinPreviousChannel()
end

local function activated3(_)
	if FFlagProactiveVoiceRestrictionsUFR and handleRestrictedActivation() then -- inferred equivalent call
		return
	end
	default:ShowVoiceChatLoadingMessage()
end

local FFlagHideMicWhileJoinVoiceShown = SharedFlags.FFlagHideMicWhileJoinVoiceShown
local result
result = Service:register({
	id = "toggle_mic_mute",
	label = "CoreScripts.TopBar.Mic",

	sideSheetPlacement = SideSheetPlacement.Unibar,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = activated,
	isActivated = isActivated,
	components = {
		Icon = function(_)
			local ICON_SIZE
			if FFlagTokenizeUnibarConstantsWithStyleProvider then
				ICON_SIZE = UnibarStyle.use().ICON_SIZE
			else
				ICON_SIZE = Constants.ICON_SIZE
			end

			local isPlaytestMode = if FFlagEnablePlaytestModeUnibar then useIsPlaytestMode() else nil
			local iconStyle = FFlagEnablePlaytestModeUnibar and isPlaytestMode and "MicDark" or "MicLight"
			local element
			if defineFastFlag2 then
				local micManager = default:GetMicManager()
				local v = not (micManager and micManager:HasConsumer("voice_chat"))
					and micManager
					and micManager:GetConsumerCount() > 0
				local localMuted = if micManager then micManager.localMuted else nil
				local state, setState = React.useState(localMuted ~= false)
				local state2, setState2 = React.useBinding(0)
				local _, setState3 = React.useState(0)
				React.useEffect(function()
					if not micManager then
						return
					end
					local eventConnection = micManager.muteChanged.Event:Connect(function(p)
						setState(p ~= false)
					end)
					local eventConnection2 = micManager.levelChanged.Event:Connect(function(p)
						setState2(p)
					end)
					local eventConnection3 = micManager.hasConsumersChanged.Event:Connect(function()
						setState3(function(x)
							return x + 1
						end)
					end)
					return function()
						eventConnection:Disconnect()
						eventConnection2:Disconnect()
						eventConnection3:Disconnect()
					end
				end, { micManager })

				local text = state and "Muted" or "Unmuted"
				local mapped = state2:map(function(value)
					return default:GetIcon(text .. tostring(value), iconStyle)
				end)

				if v then
					element = React.createElement("ImageLabel", {
						Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = if state then default:GetIcon(text, iconStyle) else mapped,
					})
				end
			end

			local signalState = "normal"
			if FFlagProactiveVoiceRestrictionsUFR then
				signalState = SignalsReact.useSignalState(function(p)
					return default:GetVoiceRestrictionState(p)
				end)
			end

			if FFlagProactiveVoiceRestrictionsUFR and signalState == "restricted" then
				return React.createElement(Foundation.Image, {
					Image = "icons/controls/microphoneMute",
					imageStyle = { Transparency = 0.5 },
					Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE),
				})
			end

			if FFlagReactiveVoiceRestrictionsUFR and signalState == "hiddenUntilRejoin" then
				return React.createElement("ImageLabel", {
					Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = default:GetIcon("Muted", iconStyle),
				})
			end

			if element then
				return element
			end

			return React.createElement("Frame", {
				Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
				BackgroundTransparency = 1,
			}, {
				React.createElement(VoiceIndicatorFunc, {
					userId = tostring(Players.LocalPlayer.UserId),
					hideOnError = false,
					iconStyle = iconStyle,
					selectable = false,
					size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
					showConnectingShimmer = true,
				}),
				(React.createElement(RedVoiceDot, { position = UDim2.new(1, -7, 1, -7) })),
			})
		end,
	},
})

local function updateMicActivated(voiceRestrictionState: string) -- 2 equivalent calls inferred from this helper
	isActivated:set(voiceRestrictionState == "normal" and default.localMuted == false)
end

local function applyRestrictionState(): boolean -- 5 equivalent calls inferred from this helper
	local voiceRestrictionState = default:GetVoiceRestrictionState(false)
	if voiceRestrictionState == "normal" then
		return false
	end

	result.activated = handleRestrictedActivation
	if FFlagReactiveVoiceRestrictionsUFR then
		result.availability:pinned()
	else
		result.availability:unavailable()
	end

	return true
end

local function observeMicPresentation()
	local effect = Signals.createEffect(function(p)
		local _ = result
		updateMicActivated(default:GetVoiceRestrictionState(p)) -- inferred equivalent call
		applyRestrictionState() -- inferred equivalent call
	end)

	local eventConnection = default.muteChanged.Event:Connect(function()
		updateMicActivated(default:GetVoiceRestrictionState(false)) -- inferred equivalent call
	end)

	return function()
		effect()
		eventConnection:Disconnect()
	end
end

local function hasNonVoiceMicConsumer(): boolean -- 2 equivalent calls inferred from this helper
	local micManager = default:GetMicManager()
	if not defineFastFlag2 or not micManager then
		return false
	end
	local v = if micManager:HasConsumer("voice_chat") then 1 else 0
	return micManager:GetConsumerCount() > v
end

local function pinVoiceMicWhenDeviceReady() -- 3 equivalent calls inferred from this helper
	if default:HasLocalVoiceDevice() or hasNonVoiceMicConsumer() then -- inferred equivalent call
		result.availability:pinned()
	else
		result.availability:unavailable()
	end
end

local function applyVoiceUIVisibility()
	if FFlagProactiveVoiceRestrictionsUFR and applyRestrictionState() then -- inferred equivalent call
		return
	end

	if FFlagMicIndicatorRequiresVoiceDevice and default.voiceUIVisible then
		pinVoiceMicWhenDeviceReady() -- inferred equivalent call
	else
		if FFlagMicIndicatorRequiresVoiceDevice and hasNonVoiceMicConsumer() then -- inferred equivalent call
			result.availability:pinned()
			return
		end

		if default.voiceUIVisible then
			result.availability:pinned()
		else
			result.availability:unavailable()
		end
	end
end

local v2

local function isJoinVoiceShownWithoutVoiceChat(): boolean -- 2 equivalent calls inferred from this helper
	local micManager = default:GetMicManager()
	return v2 ~= nil
		and micManager ~= nil
		and v2.availability:get() ~= Service.AvailabilitySignal.Unavailable
		and not micManager:HasConsumer("voice_chat")
end

local function updateMicAvailabilityFromConsumers()
	if FFlagProactiveVoiceRestrictionsUFR and applyRestrictionState() then -- inferred equivalent call
		return
	end

	local micManager = default:GetMicManager()
	if FFlagHideMicWhileJoinVoiceShown and isJoinVoiceShownWithoutVoiceChat() then -- inferred equivalent call
		result.availability:unavailable()
		return
	end

	if micManager and micManager:GetConsumerCount() > 0 then
		result.availability:pinned()
	elseif not default.voiceUIVisible then
		result.availability:unavailable()
	end
end

local function updateMicIndicatorReady() -- 3 equivalent calls inferred from this helper
	local micManager = default:GetMicManager()
	if micManager then
		micManager:SetMicIndicatorReady(micManager:GetConsumerCount() > 0 and not isJoinVoiceShownWithoutVoiceChat()) -- inferred equivalent call
	end
end

local function updateVoiceState(_, newState)
	if FFlagProactiveVoiceRestrictionsUFR and applyRestrictionState() then -- inferred equivalent call
		return
	end

	if newState ~= Enum.VoiceChatState.Ended then
		if v then
			applyVoiceUIVisibility()
		elseif FFlagMicIndicatorRequiresVoiceDevice then
			pinVoiceMicWhenDeviceReady() -- inferred equivalent call
		else
			result.availability:pinned()
		end
	elseif defineFastFlag2 then
		updateMicAvailabilityFromConsumers()
	else
		result.availability:unavailable()
	end

	local isFailed = newState == Enum.VoiceChatState.Failed
	local isJoining = newState == Enum.VoiceChatState.Joining or newState == Enum.VoiceChatState.JoiningRetry

	if isFailed then
		result.activated = activated2
	elseif isJoining then
		result.activated = activated3
	else
		result.activated = activated
	end
end

if isVoiceChatSupported() then
	if FFlagProactiveVoiceRestrictionsUFR then
		script.Destroying:Once(observeMicPresentation())
	end

	default:asyncInit()
		:andThen(function()
			local service = default:getService()
			if service then
				service.StateChanged:Connect(updateVoiceState)
				default:SetupParticipantListeners()
				if FFlagMicIndicatorRequiresVoiceDevice then
					default:SubscribeToLocalAudioDeviceChanges(function()
						updateVoiceState(nil, service.VoiceChatState)
					end)
				end
				if v then
					default.showVoiceUI.Event:Connect(applyVoiceUIVisibility)
					default.hideVoiceUI.Event:Connect(applyVoiceUIVisibility)
					applyVoiceUIVisibility()
				elseif not FFlagProactiveVoiceRestrictionsUFR or not applyRestrictionState() then -- inferred equivalent call
					if FFlagMicIndicatorRequiresVoiceDevice then
						pinVoiceMicWhenDeviceReady() -- inferred equivalent call
					else
						result.availability:pinned()
					end
				end
			end
		end)
		:catch(function() end)
end

if defineFastFlag2 then
	local micManager = default:GetMicManager()
	if micManager and micManager.hasConsumersChanged then
		micManager.hasConsumersChanged.Event:Connect(function()
			updateMicAvailabilityFromConsumers()
			if FFlagHideMicWhileJoinVoiceShown then
				updateMicIndicatorReady() -- inferred equivalent call
			else
				micManager:SetMicIndicatorReady(micManager:GetConsumerCount() > 0)
			end
		end)
		if FFlagHideMicWhileJoinVoiceShown then
			local JoinVoice = require(Chrome.Integrations.JoinVoice)
			v2 = JoinVoice
			JoinVoice.availability:connect(function()
				updateMicAvailabilityFromConsumers()
				updateMicIndicatorReady() -- inferred equivalent call
			end)
		end
		updateMicAvailabilityFromConsumers()
		if FFlagHideMicWhileJoinVoiceShown then
			updateMicIndicatorReady() -- inferred equivalent call
		else
			micManager:SetMicIndicatorReady(micManager:GetConsumerCount() > 0)
		end
	end
end

return result