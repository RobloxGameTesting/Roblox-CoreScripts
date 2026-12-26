local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol
local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Resources.Constants)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local InGameMenuCursorOverride = Symbol.named("InGameMenuCursorOverride")

local InputType = Constants.InputType

local MouseOverrideManager = Roact.PureComponent:extend("MouseOverrideManager")

MouseOverrideManager.validateProps = t.strictInterface({
	menuOpen = t.boolean,
	exitModalOpen = t.boolean,
	inputType = t.string,
})

function MouseOverrideManager:render()
	local exitModalOpen = self.props.exitModalOpen

	return Roact.createElement(ExternalEventConnection, {
		event = UserInputService:GetPropertyChangedSignal("OverrideMouseIconBehavior"),
		callback = function()
			if
				(self.props.menuOpen or exitModalOpen)
				and UserInputService.OverrideMouseIconBehavior == Enum.OverrideMouseIconBehavior.None
			then
				self:updateMouseIconOverride()
			end
		end,
	})
end

function MouseOverrideManager:init()
	self.didOverrideMouse = false
end

function MouseOverrideManager:updateMouseIconOverride()
	local exitModalOpen = self.props.exitModalOpen

	if self.props.menuOpen or exitModalOpen then
		self.didOverrideMouse = true
		if self.props.inputType == InputType.Gamepad or VRService.VREnabled then
			MouseIconOverrideService.push(InGameMenuCursorOverride, Enum.OverrideMouseIconBehavior.ForceHide)
		else
			MouseIconOverrideService.push(InGameMenuCursorOverride, Enum.OverrideMouseIconBehavior.ForceShow)
		end
	elseif self.didOverrideMouse then
		self.didOverrideMouse = false
		MouseIconOverrideService.pop(InGameMenuCursorOverride)
	end
end

function MouseOverrideManager:didMount()
	self:updateMouseIconOverride()
end

function MouseOverrideManager:didUpdate()
	self:updateMouseIconOverride()
end

return RoactRodux.UNSTABLE_connect2(function(data)
	local closingApp = data.nativeClosePrompt.closingApp

	return {
		menuOpen = data.isMenuOpen,
		exitModalOpen = closingApp,
		inputType = data.displayOptions.inputType,
	}
end, nil)(MouseOverrideManager)