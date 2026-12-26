local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local EventConnection = require(parent2.Parent.Common.EventConnection)

local SetInputType = require(parent2.Actions.SetInputType)
local Constants = require(parent2.Constants)

local InputType = Constants.InputType

local LastInputTypeConnector = Roact.PureComponent:extend("LastInputTypeConnector")

local inputTypes = {
	[Enum.UserInputType.MouseButton2] = InputType.MouseAndKeyBoard,
	[Enum.UserInputType.MouseButton3] = InputType.MouseAndKeyBoard,
	[Enum.UserInputType.MouseWheel] = InputType.MouseAndKeyBoard,
	[Enum.UserInputType.MouseMovement] = InputType.MouseAndKeyBoard,
	[Enum.UserInputType.Keyboard] = InputType.MouseAndKeyBoard,

	[Enum.UserInputType.Gamepad1] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad2] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad3] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad4] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad5] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad6] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad7] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad8] = InputType.Gamepad,

	[Enum.UserInputType.Touch] = InputType.Touch,
}

function LastInputTypeConnector:didMount()
	local inputType = inputTypes[UserInputService:GetLastInputType()]
	if inputType then
		self.props.setInputType(inputType)
	end
end

function LastInputTypeConnector:render()
	return Roact.createElement(EventConnection, {
		event = UserInputService.LastInputTypeChanged,
		callback = function(key)
			local inputType = inputTypes[key]
			if inputType then
				self.props.setInputType(inputType)
			end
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