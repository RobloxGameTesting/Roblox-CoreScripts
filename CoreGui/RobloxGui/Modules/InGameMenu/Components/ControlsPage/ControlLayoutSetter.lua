local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux

local Package = script.Parent.Parent.Parent

local Controls = require(Package.Resources.Controls)

local SetControlLayout = require(Package.Actions.SetControlLayout)

local ControlLayoutSetter = Roact.PureComponent:extend("ControlLayoutSetter")

function ControlLayoutSetter:init()
	local inputToControlType = Controls.inputToControlTypeMap[UserInputService:GetLastInputType()]
	if inputToControlType then
		self.props.dispatchSetControlLayout(inputToControlType)
	end
end

function ControlLayoutSetter:render()
	return nil
end

function ControlLayoutSetter:didMount()
	self.inputChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
		local inputToControlType = Controls.inputToControlTypeMap[lastInputType]
		if inputToControlType then
			self.props.dispatchSetControlLayout(inputToControlType)
		end
	end)
end

function ControlLayoutSetter:willUnmount()
	if self.inputChangedConnection then
		self.inputChangedConnection:Disconnect()
	end
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		dispatchSetControlLayout = function(inputToControlType)
			callback(SetControlLayout(inputToControlType))
		end,
	}
end)(ControlLayoutSetter)