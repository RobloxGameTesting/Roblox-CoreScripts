local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")
local UserInputService = game:GetService("UserInputService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux

local Package = script.Parent.Parent.Parent

local SetInputType = require(Package.Actions.SetInputType)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local Constants = require(Package.Resources.Constants)

local InputTypeMap = Constants.InputTypeMap

local LastInputTypeConnector = Roact.PureComponent:extend("LastInputTypeConnector")

function LastInputTypeConnector:updateInputType(inputType)
	if VRService.VREnabled then
		inputType = InputTypeMap[Enum.UserInputType.MouseMovement]
	end
	if inputType then
		self.props.setInputType(inputType)
	end
end

function LastInputTypeConnector:init()
	local inputType = InputTypeMap[UserInputService:GetLastInputType()]
	self:updateInputType(inputType)
end

function LastInputTypeConnector:render()
	return Roact.createElement(ExternalEventConnection, {
		event = UserInputService.LastInputTypeChanged,
		callback = function(key)
			local inputType = InputTypeMap[key]
			self:updateInputType(inputType)
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		setInputType = function(inputType)
			return callback(SetInputType(inputType))
		end,
	}
end)(LastInputTypeConnector)