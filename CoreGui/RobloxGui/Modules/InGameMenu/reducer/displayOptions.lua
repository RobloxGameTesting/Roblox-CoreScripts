local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Rodux = InGameMenuDependencies.Rodux

local Package = script.Parent.Parent

local Constants = require(Package.Resources.Constants)

local SetInspectMenuEnabled = require(Package.Actions.SetInspectMenuEnabled)
local SetInputType = require(Package.Actions.SetInputType)

local InputType = Constants.InputType

return Rodux.createReducer({
	inspectMenuEnabled = true,
	inputType = InputType.MouseAndKeyboard,
}, {
	[SetInspectMenuEnabled.name] = function(p, p2)
		return {
			inspectMenuEnabled = p2.enabled,
			inputType = p.inputType,
		}
	end,

	[SetInputType.name] = function(p, p2)
		return {
			inspectMenuEnabled = p.inspectMenuEnabled,
			inputType = p2.inputType,
		}
	end,
})