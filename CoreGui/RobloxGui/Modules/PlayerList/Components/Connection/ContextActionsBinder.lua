local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local SetPlayerListVisibility = require(parent2.Actions.SetPlayerListVisibility)
local ClosePlayerDropDown = require(parent2.Actions.ClosePlayerDropDown)

local FFlagPlayerListReduceRerenders = require(parent2.Flags.FFlagPlayerListReduceRerenders)

local ContextActionsBinder = Roact.PureComponent:extend("ContextActionsBinder")

local gamepads = {
	Enum.UserInputType.Gamepad1,
	Enum.UserInputType.Gamepad2,
	Enum.UserInputType.Gamepad3,
	Enum.UserInputType.Gamepad4,
	Enum.UserInputType.Gamepad5,
	Enum.UserInputType.Gamepad6,
	Enum.UserInputType.Gamepad7,
	Enum.UserInputType.Gamepad8,
}

function ContextActionsBinder:init()
	self.boundPlayerListActions = false
end

function ContextActionsBinder:bindActions()
	ContextActionService:BindCoreAction(
		"RbxPlayerListToggle",
		function(_, userInputState, _)
			if self.props.displayOptions.isSmallTouchDevice then
				return Enum.ContextActionResult.Pass
			end

			if GuiService.MenuIsOpen then
				return Enum.ContextActionResult.Pass
			end

			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			self.props.setVisibility(not self.props.displayOptions.isVisible)
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.Tab
	)
	ContextActionService:BindCoreAction(
		"RbxPlayerListStopMovement",
		function(_, _, _)
			if self.props.displayOptions.isVisible and self.props.displayOptions.isTenFootInterface then
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		unpack(gamepads)
	)
	ContextActionService:BindCoreAction(
		"RbxPlayerListGamepadClose",
		function(_, userInputState, _)
			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end

			if
				not self.props.displayOptions.isTenFootInterface
				and not self.props.displayOptions.isSmallTouchDevice
			then
				return Enum.ContextActionResult.Pass
			end

			if self.props.playerDropDown.isVisible then
				self.props.closePlayerDropDown()
				return Enum.ContextActionResult.Sink
			end

			if self.props.displayOptions.isVisible then
				self.props.setVisibility(false)
				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.KeyCode.ButtonB
	)
	self.boundPlayerListActions = true
end

function ContextActionsBinder:unbindActions()
	ContextActionService:UnbindCoreAction("RbxPlayerListToggle")
	ContextActionService:UnbindCoreAction("RbxPlayerListStopMovement")
	ContextActionService:UnbindCoreAction("RbxPlayerListGamepadClose")
	self.boundPlayerListActions = false
end

function ContextActionsBinder:didMount()
	self:bindActions()
end

function ContextActionsBinder:render()
	return nil
end

function ContextActionsBinder:willUnmount()
	if self.boundPlayerListActions then
		self:unbindActions()
	end
end

local function mapStateToProps(props)
	return {
		displayOptions = props.displayOptions,
		playerDropDown = props.playerDropDown,
	}
end

local function mapDispatchToProps(callback)
	return {
		setVisibility = function(visibility)
			return callback(SetPlayerListVisibility(visibility))
		end,
		closePlayerDropDown = function()
			return callback(ClosePlayerDropDown())
		end,
	}
end

if FFlagPlayerListReduceRerenders then
	return React.memo(RoactRodux.connect(mapStateToProps, mapDispatchToProps)(ContextActionsBinder))
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(ContextActionsBinder)