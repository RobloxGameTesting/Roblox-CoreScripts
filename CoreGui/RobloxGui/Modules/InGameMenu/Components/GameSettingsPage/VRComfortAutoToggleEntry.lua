local CorePackages = game:GetService("CorePackages")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent

local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local ToggleEntry = require(script.Parent.ToggleEntry)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local vrComfortSetting = UserGameSettings:GetPropertyChangedSignal("VRComfortSetting")

local VRComfortAutoToggleEntry = Roact.PureComponent:extend("VRComfortAutoToggleEntry")
VRComfortAutoToggleEntry.validateProps = t.strictInterface({
	customValueKey = t.string,

	derivedValueKey = t.string,

	labelKey = t.string,

	LayoutOrder = t.integer,

	checkedValue = t.optional(t.any),
})

VRComfortAutoToggleEntry.defaultProps = { checkedValue = true }

function VRComfortAutoToggleEntry:init(data)
	self.derivedValueChangeEvent = UserGameSettings:GetPropertyChangedSignal(data.derivedValueKey)

	self:setState({
		checked = UserGameSettings[data.derivedValueKey] == data.checkedValue,
		vrComfortSetting = UserGameSettings.VRComfortSetting,
	})

	function self.onExternalChange()
		local userGameSetting = UserGameSettings[data.derivedValueKey]
		self:setState({
			checked = userGameSetting == data.checkedValue,
		})
	end

	function self.onToggled()
		if self.state.vrComfortSetting == Enum.VRComfortSetting.Custom then
			if UserGameSettings[data.customValueKey] == data.checkedValue then
				UserGameSettings[data.customValueKey] = not data.checkedValue
			else
				UserGameSettings[data.customValueKey] = data.checkedValue
			end
			SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
		end
	end
end

function VRComfortAutoToggleEntry:render()
	local props = self.props

	return Roact.createFragment({
		Toggle = Roact.createElement(ToggleEntry, {
			checked = self.state.checked,
			labelKey = props.labelKey,
			LayoutOrder = props.LayoutOrder,
			onToggled = self.onToggled,
			isDisabled = self.state.vrComfortSetting ~= Enum.VRComfortSetting.Custom,
		}),

		DerivedValueListener = Roact.createElement(ExternalEventConnection, {
			event = self.derivedValueChangeEvent,
			callback = self.onExternalChange,
		}),
		VRComfortSettingListener = Roact.createElement(ExternalEventConnection, {
			event = vrComfortSetting,
			callback = function()
				self:setState({ vrComfortSetting = UserGameSettings.VRComfortSetting })
			end,
		}),
	})
end

return VRComfortAutoToggleEntry