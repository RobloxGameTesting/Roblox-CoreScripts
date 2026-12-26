local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local GetFFlagEnableCrossExpVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableCrossExpVoice

local FFlagKeepSideSheetOpenBesideMenu = require(CorePackages.Workspace.Packages.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local PartyMicIcon = require(Chrome.Integrations.Party.PartyMicIcon)
local Constants = require(Chrome.Integrations.Party.Constants)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal
local MappedSignal = ChromeUtils.MappedSignal

local default = CrossExperienceVoice.CrossExperienceVoiceManager.default

local v
local v2 = false

local signal = Signal.new()
local signal2 = Signal.new()

signal:connect(function(p)
	v = p
end)

signal2:connect(function(p)
	v2 = p
end)

local mappedSignal = MappedSignal.new(signal, function()
	return v2 and v == false
end)

local result

if GetFFlagEnableCrossExpVoice() then
	result = Service:register({
		id = Constants.TOGGLE_MIC_INTEGRATION_ID,
		label = "CoreScripts.TopBar.Mic",
		sideSheetPlacement = SideSheetPlacement.Unibar,
		sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
		isActivated = mappedSignal,
		activated = function()
			local userId = Players and Players.LocalPlayer and Players.LocalPlayer.UserId or -1
			if userId ~= -1 and v2 and v ~= nil then
				if v then
					default:unmuteVoiceParticipant(userId)
				else
					default:muteVoiceParticipant(userId)
				end
			end
		end,
		components = {
			Icon = function()
				return PartyMicIcon({
					isLocalPlayerMutedSignal = signal,
					isVoiceConnectedSignal = signal2,
				})
			end,
		},
		initialAvailability = Service.AvailabilitySignal.Unavailable,
	})
end

return result