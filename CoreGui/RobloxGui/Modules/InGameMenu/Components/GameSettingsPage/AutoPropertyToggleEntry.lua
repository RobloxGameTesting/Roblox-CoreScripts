local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent

local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local ToggleEntry = require(script.Parent.ToggleEntry)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local AutoPropertyToggleEntry = Roact.PureComponent:extend("AutoPropertyToggleEntry")
AutoPropertyToggleEntry.validateProps = t.strictInterface({
	instance = t.Instance,
	valueKey = t.string,
	lockedToOff = t.optional(t.boolean),
	onValue = t.optional(t.any),
	offValue = t.optional(t.any),
	labelKey = t.string,
	LayoutOrder = t.integer,
	subtextEnabled = t.optional(t.boolean),
	subtextKey = t.optional(t.string),
})

AutoPropertyToggleEntry.defaultProps = {
	onValue = true,
	offValue = false,
	lockedToOff = false,
	subtextEnabled = false,
	subtextKey = "",
}

function AutoPropertyToggleEntry:init(data)
	local onValue = data.instance[data.valueKey]
	self.changeEvent = data.instance:GetPropertyChangedSignal(data.valueKey)

	self:setState({
		checked = not data.lockedToOff and onValue == data.onValue,
	})

	function self.onExternalChange()
		local onValue = data.instance[data.valueKey]
		self:setState({
			checked = onValue == data.onValue,
		})
	end

	function self.onToggled()
		if self.props.lockedToOff then
			return
		end

		if data.instance[data.valueKey] == data.onValue then
			data.instance[data.valueKey] = data.offValue
		else
			data.instance[data.valueKey] = data.onValue
		end

		SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
	end
end

function AutoPropertyToggleEntry:render()
	local props = self.props

	return Roact.createFragment({
		Toggle = Roact.createElement(ToggleEntry, {
			checked = self.state.checked,
			lockedToOff = props.lockedToOff,
			labelKey = props.labelKey,
			LayoutOrder = props.LayoutOrder,
			onToggled = self.onToggled,
			subtextEnabled = props.subtextEnabled,
			subtextKey = props.subtextKey,
		}),

		Listener = Roact.createElement(ExternalEventConnection, {
			event = self.changeEvent,
			callback = self.onExternalChange,
		}),
	})
end

return AutoPropertyToggleEntry