local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local UserInputService = game:GetService("UserInputService")

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local MouseIconOverrideService = require(parent.CoreScriptsCommon).MouseIconOverrideService

local SetGamepadEnabled = require(PurchasePrompt.Actions.SetGamepadEnabled)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local connectToStore = require(PurchasePrompt.connectToStore)

local ExternalEventConnection = require(script.Parent.ExternalEventConnection)

local set = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
}

local InputTypeManager = Roact.Component:extend("InputTypeManager")

function InputTypeManager:init()
	local setGamepadEnabled = self.props.setGamepadEnabled

	function self.dispatchOnChange(key)
		local gamepadEnabled = if set[key] then true else false

		if gamepadEnabled == self.props.gamepadEnabled then
			return
		end
		setGamepadEnabled(gamepadEnabled)
	end

	self.cursorOverridden = false
end

function InputTypeManager:render()
	return Roact.createElement(ExternalEventConnection, {
		event = UserInputService.LastInputTypeChanged,
		callback = self.dispatchOnChange,
	})
end

function InputTypeManager:didUpdate(p, _)
	local flag = p.promptState == PromptState.None and self.props.promptState ~= PromptState.None
	local isNone = p.promptState ~= PromptState.None and self.props.promptState == PromptState.None

	local flag2 = self.props.promptState ~= PromptState.None

	local v = self.props.gamepadEnabled and Enum.OverrideMouseIconBehavior.ForceHide
		or Enum.OverrideMouseIconBehavior.ForceShow

	if flag2 and p.gamepadEnabled ~= self.props.gamepadEnabled then
		if self.cursorOverridden then
			MouseIconOverrideService.pop("PurchasePromptOverrideKey")
		end
		MouseIconOverrideService.push("PurchasePromptOverrideKey", v)
		self.cursorOverridden = true
	elseif flag then
		MouseIconOverrideService.push("PurchasePromptOverrideKey", v)
		self.cursorOverridden = true
	elseif isNone then
		MouseIconOverrideService.pop("PurchasePromptOverrideKey")
		self.cursorOverridden = false
	end
end

local function mapStateToProps(props)
	return {
		promptState = props.promptState,
		gamepadEnabled = props.gamepadEnabled,
	}
end

local function mapDispatchToProps(callback)
	return {
		setGamepadEnabled = function(gamepadEnabled)
			callback(SetGamepadEnabled(gamepadEnabled))
		end,
	}
end

InputTypeManager = connectToStore(mapStateToProps, mapDispatchToProps)(InputTypeManager)

return InputTypeManager