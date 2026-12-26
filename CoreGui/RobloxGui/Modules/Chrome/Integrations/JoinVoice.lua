local Chrome = script:FindFirstAncestor("Chrome")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local Foundation = require(CorePackages.Packages.Foundation)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local CommonFtuxTooltip = require(Chrome.Integrations.CommonFtuxTooltip)
local UnibarConstants = require(Chrome.ChromeShared.Unibar.Constants)
local isVoiceChatSupported = require(Chrome.Integrations.isVoiceChatSupported)
local VOICE_JOIN_PROGRESS = Constants.VOICE_JOIN_PROGRESS
local PromptType = require(RobloxGui.Modules.VoiceChatPrompt.PromptType)
local observeCurrentContextId = require(CorePackages.Workspace.Packages.CrossExperience).Utils.observeCurrentContextId
local getIcon = require(CorePackages.Workspace.Packages.VoiceChat).Utils.GetIcon

local CONTEXT_ID = require(CorePackages.Workspace.Packages.CrossExperience).Constants.AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID

local GetFFlagIntegratePhoneUpsellJoinVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIntegratePhoneUpsellJoinVoice

local FFlagKeepSideSheetOpenBesideMenu = require(CorePackages.Workspace.Packages.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice

local FFlagProactiveVoiceRestrictionsUFR = require(CorePackages.Workspace.Packages.SharedFlags).FFlagProactiveVoiceRestrictionsUFR

local FFlagAgeCheckJoinIntentUnmutes = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAgeCheckJoinIntentUnmutes

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider
local defineFastFlag = game:DefineFastFlag("CheckShouldShowJoinVoiceInEvent", false)

local defineFastFlag2 = game:DefineFastFlag("ReplaceJoinVoiceIconToMuted", false)
local showDelay = game:DefineFastInt("JoinVoiceFtuxShowDelayMs", 1000)
local dismissDelay = game:DefineFastInt("JoinVoiceFtuxDismissDelayMs", 5000)
local priority = game:DefineFastInt("UnibarJoinVoiceTooltipPriority", 1000)
local defineFastFlag3 = game:DefineFastFlag("EnableChromeJoinVoiceTooltip", false)

local Service = require(Chrome.Service)
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local lastValue = false
local flag = false
local unavailable = Service.AvailabilitySignal.Unavailable

function getShouldShowJoinVoiceTooltip()
	local ageVerificationOverlay = default:FetchAgeVerificationOverlay()
	local showJoinVoiceUpsellTooltip = not flag
		and ageVerificationOverlay
		and ageVerificationOverlay.showJoinVoiceUpsellTooltip
	flag = true
	return showJoinVoiceUpsellTooltip
end

local result = Service:register({
	initialAvailability = Service.AvailabilitySignal.Unavailable,
	id = "join_voice",
	label = "CoreScripts.TopBar.JoinVoice",
	sideSheetPlacement = SideSheetPlacement.Unibar,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function()
		if FFlagProactiveVoiceRestrictionsUFR and default:GetVoiceRestrictionState(false) ~= "normal" then
			return
		end
		local SettingsHub
		if GetFFlagIntegratePhoneUpsellJoinVoice() then
			SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
		end

		default.pendingConnectionSource = Constants.VOICE_CONNECTION_SOURCE.IN_EXPERIENCE
		default:JoinVoice(SettingsHub)
	end,
	components = {
		Icon = function()
			local ICON_SIZE
			if FFlagTokenizeUnibarConstantsWithStyleProvider then
				ICON_SIZE = UnibarStyle.use().ICON_SIZE
			else
				ICON_SIZE = UnibarConstants.ICON_SIZE
			end

			local icon = "icons/controls/publicAudioJoin"
			if defineFastFlag2 then
				icon = getIcon("Muted", "MicLight")
			end
			if defineFastFlag3 then
				local shouldShowJoinVoiceTooltip = getShouldShowJoinVoiceTooltip()
				return React.createElement(Foundation.View, {
					Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
				}, {
					Icon = CommonIcon(icon),
					Tooltip = CommonFtuxTooltip({
						id = "JOIN_VOICE",
						priority = priority,
						isIconVisible = shouldShowJoinVoiceTooltip,
						dismissOnOutsideInput = true,
						headerKey = "CoreScripts.FTUX.Heading.JoinVoice",
						bodyKey = "CoreScripts.FTUX.Label.JoinVoiceDescription",
						showDelay = showDelay,
						dismissDelay = dismissDelay,
						onDismissed = function()
							pcall(function()
								default:RecordUserSeenModal(
									Constants.MODAL_IDS.IN_EXP_JOIN_VOICE_UPSELL
								)
							end)
						end,
					}),
				})
			end
			return (CommonIcon(icon))
		end,
	},
})

if GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice() then
	return result
end

local function setAvailability(availability: number)
	if FFlagProactiveVoiceRestrictionsUFR and default:GetVoiceRestrictionState(false) ~= "normal" then
		result.availability:unavailable()
		return
	end
	unavailable = availability
	if not lastValue then
		if availability == Service.AvailabilitySignal.Available then
			result.availability:available()
		elseif availability == Service.AvailabilitySignal.Unavailable then
			result.availability:unavailable()
		end
	end
end

local function HideOrShowJoinVoiceButton(props)
	if FFlagProactiveVoiceRestrictionsUFR and default:GetVoiceRestrictionState(false) ~= "normal" then
		result.availability:unavailable()
		return
	end

	if props == VOICE_JOIN_PROGRESS.Suspended and (not defineFastFlag or default:ShouldShowJoinVoice()) then
		setAvailability(Service.AvailabilitySignal.Available)
	elseif props == VOICE_JOIN_PROGRESS.Joined then
		setAvailability(Service.AvailabilitySignal.Unavailable)

		if default.inExpUpsellEntrypoint == Constants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE then
			default:ToggleMic()
			default:showPrompt(PromptType.VoiceConsentAcceptedToast)
		end
	end
end

if FFlagProactiveVoiceRestrictionsUFR then
	local effect = Signals.createEffect(function(p)
		if default:GetVoiceRestrictionState(p) ~= "normal" then
			result.availability:unavailable()
		end
	end)
	script.Destroying:Once(effect)
end

observeCurrentContextId(function(p)
	local flag = p == CONTEXT_ID
	if lastValue ~= flag then
		lastValue = flag
		if lastValue then
			unavailable = result.availability:get()
			result.availability:unavailable()
		else
			setAvailability(unavailable)
		end
	end
end)

if FFlagAgeCheckJoinIntentUnmutes then
	default.ageCheckEndedWithoutVoice.Event:Connect(function()
		setAvailability(Service.AvailabilitySignal.Unavailable)
	end)
end

if isVoiceChatSupported() then
	if GetFFlagIntegratePhoneUpsellJoinVoice() then
		task.spawn(function()
			if default:ShouldShowJoinVoice() then
				setAvailability(Service.AvailabilitySignal.Available)
			end
			default.VoiceJoinProgressChanged.Event:Connect(HideOrShowJoinVoiceButton)
		end)
	else
		if default:ShouldShowJoinVoice() then
			setAvailability(Service.AvailabilitySignal.Available)
		end
		default.VoiceJoinProgressChanged.Event:Connect(HideOrShowJoinVoiceButton)
	end
end

return result