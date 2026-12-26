local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local UserGameSettings = UserSettings():GetService("UserGameSettings")
local masterVolume = UserGameSettings:GetPropertyChangedSignal("MasterVolume")

local Package = script.Parent.Parent.Parent

local FFlagRenameVolumeToMainVolume = require(CoreGui.RobloxGui.Modules.Flags.FFlagRenameVolumeToMainVolume)

local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local SliderEntry = require(script.Parent.SliderEntry)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

if CoreGui.RobloxGui:FindFirstChild("Sounds") == nil then
	local sounds = Instance.new("Folder")
	sounds.Name = "Sounds"
	sounds.Parent = CoreGui.RobloxGui
end

local volumeChangeSound = Instance.new("Sound", CoreGui.RobloxGui.Sounds)
volumeChangeSound.Name = "VolumeChangeSound"
volumeChangeSound.Volume = 1
volumeChangeSound.SoundId = "rbxasset://sounds/uuhhh.mp3"

local VolumeEntry = Roact.PureComponent:extend("VolumeEntry")
VolumeEntry.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	canCaptureFocus = t.optional(t.boolean),
	isMenuOpen = t.optional(t.boolean),
	buttonRef = t.optional(t.table),
})

function VolumeEntry:init()
	function self.onVolumeChanged()
		self:setState({
			volume = math.floor(UserGameSettings.MasterVolume * 10 + 0.5),
		})
	end

	self.onVolumeChanged()
end

function VolumeEntry:render()
	return Roact.createFragment({
		VolumeSlider = Roact.createElement(SliderEntry, {
			labelKey = FFlagRenameVolumeToMainVolume and "CoreScripts.InGameMenu.GameSettings.MainVolume"
				or "CoreScripts.InGameMenu.GameSettings.Volume",

			LayoutOrder = self.props.LayoutOrder,
			min = 0,
			max = 10,
			stepInterval = 1,
			value = self.state.volume,
			valueChanged = function(x)
				UserGameSettings.MasterVolume = x / 10
				volumeChangeSound:Play()
				SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
			end,
			canCaptureFocus = self.props.canCaptureFocus,
			isMenuOpen = self.props.isMenuOpen,
			buttonRef = self.props.buttonRef,
		}),
		VolumeListener = Roact.createElement(ExternalEventConnection, {
			event = masterVolume,
			callback = self.onVolumeChanged,
		}),
	})
end

return VolumeEntry