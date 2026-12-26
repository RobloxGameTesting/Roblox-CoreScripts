local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local events = {
	UserGameSettings:GetPropertyChangedSignal("GamepadCameraSensitivity"),
	UserGameSettings:GetPropertyChangedSignal("MouseSensitivity"),
	UserGameSettings:GetPropertyChangedSignal("MouseSensitivityFirstPerson"),
	UserGameSettings:GetPropertyChangedSignal("MouseSensitivityThirdPerson"),
}

local Package = script.Parent.Parent.Parent

local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local SliderEntry = require(script.Parent.SliderEntry)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local function guiToEngineSensitivity(x): number -- 1 equivalent call inferred from this helper
	local value = if x <= 5 then 0.198 * x + 0.01 else 0.6 * x - 2

	return math.clamp(value, 0, 10)
end

local function engineToGuiSensitivity(engineSensitivity): number -- 1 equivalent call inferred from this helper
	local v
	if engineSensitivity <= 1 then
		v = (engineSensitivity - 0.01) / 0.198
	else
		v = (engineSensitivity + 2) / 0.6
	end

	local value = math.floor(v / 0.01 + 0.5) * 0.01

	return math.clamp(value, 0, 10)
end

local CameraSensitivityEntry = Roact.PureComponent:extend("CameraSensitivityEntry")
CameraSensitivityEntry.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	canCaptureFocus = t.optional(t.boolean),
	isMenuOpen = t.optional(t.boolean),
})

function CameraSensitivityEntry:init()
	function self.onSensitivityChanged()
		self:setState({ engineSensitivity = UserGameSettings.MouseSensitivityFirstPerson.X })
	end

	self.onSensitivityChanged()
end

function CameraSensitivityEntry:render()
	local children = {
		CameraSensitivityMouseSlider = Roact.createElement(SliderEntry, {
			LayoutOrder = self.props.LayoutOrder,
			labelKey = "CoreScripts.InGameMenu.GameSettings.CameraSensitivity",
			value = engineToGuiSensitivity(self.state.engineSensitivity), -- inferred equivalent call
			min = 0,
			max = 10,
			stepInterval = 1,
			keyboardInputStepInterval = 0.01,
			valueChanged = function(p)
				local x = guiToEngineSensitivity(p) -- inferred equivalent call
				local vector2 = Vector2.new(x, x)
				UserGameSettings.MouseSensitivityFirstPerson = vector2
				UserGameSettings.MouseSensitivityThirdPerson = vector2
				SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
			end,
			canCaptureFocus = self.props.canCaptureFocus,
			isMenuOpen = self.props.isMenuOpen,
		}),
	}

	for _, event in ipairs(events) do
		children[tostring(event) .. "CameraSensitivityControlConnection"] = Roact.createElement(ExternalEventConnection, {
			event = event,
			callback = self.onSensitivityChanged,
		})
	end

	return Roact.createFragment(children)
end

return CameraSensitivityEntry