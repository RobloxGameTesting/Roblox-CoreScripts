local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SetInspectMenuEnabled = require(parent2.Actions.SetInspectMenuEnabled)

local EventConnection = require(script.Parent.EventConnection)

local GuiServiceConnector = Roact.PureComponent:extend("GuiServiceConnector")

function GuiServiceConnector:render()
	return Roact.createFragment({
		InspectMenuEnabledConnection = Roact.createElement(EventConnection, {
			event = GuiService.InspectMenuEnabledChangedSignal,
			callback = function(inspectMenuEnabled)
				self.props.setInspectMenuEnabled(inspectMenuEnabled)
			end,
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		setInspectMenuEnabled = function(inspectMenuEnabled)
			return callback(SetInspectMenuEnabled(inspectMenuEnabled))
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(GuiServiceConnector)