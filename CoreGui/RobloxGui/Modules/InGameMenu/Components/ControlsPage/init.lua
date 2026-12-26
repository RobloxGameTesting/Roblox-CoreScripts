local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local MockableProxyServices = require(CorePackages.Workspace.Packages.MockableProxyServices)
local VRService = MockableProxyServices.VRService
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent

local Controls = require(Package.Resources.Controls)

local KeyboardControls = require(script.ControlLayouts.KeyboardControls)
local GamepadControls = require(script.ControlLayouts.GamepadControls)
local VRGamepadControlsWrapper = require(script.ControlLayouts.VRGamepadControlsWrapper)

local VRUtil = require(CorePackages.Workspace.Packages.VrCommon).VRUtil

local FocusHandler = require(Package.Components.Connection.FocusHandler)

local ControlsPage = Roact.PureComponent:extend("ControlsPage")

ControlsPage.validateProps = t.strictInterface({
	pageTitle = t.string,
	controlLayout = t.optional(t.string),
	canCaptureFocus = t.optional(t.boolean),
})

function ControlsPage:init()
	self.closeButtonRef = Roact.createRef()
end

function ControlsPage:render()
	local controlLayout = self.props.controlLayout

	if controlLayout == Controls.ControlLayouts.KEYBOARD then
		return Roact.createElement(KeyboardControls)
	elseif controlLayout == Controls.ControlLayouts.GAMEPAD then
		if VRService.VREnabled and VRUtil.getCurrentControllerType() == "Touch" then
			return Roact.createElement(VRGamepadControlsWrapper)
		end
		return Roact.createFragment({
			GamepadControls = Roact.createElement(GamepadControls, {
				closeButtonRef = self.closeButtonRef,
			}),
			FocusHandler = Roact.createElement(FocusHandler, {
				isFocused = self.props.canCaptureFocus,
				didFocus = function()
					local value = self.closeButtonRef:getValue()
					GuiService:AddSelectionParent("IGMControlsPage_CloseButtonSelectionGroup", value)
					GuiService.SelectedCoreObject = value
				end,
				didBlur = function()
					GuiService:RemoveSelectionGroup("IGMControlsPage_CloseButtonSelectionGroup")
				end,
			}),
		})
	end

	return nil
end

return RoactRodux.UNSTABLE_connect2(function(p)
	local controlLayout = p.controlLayout

	return {
		controlLayout = controlLayout,
		canCaptureFocus = p.menuPage == "Controls",
	}
end)(ControlsPage)