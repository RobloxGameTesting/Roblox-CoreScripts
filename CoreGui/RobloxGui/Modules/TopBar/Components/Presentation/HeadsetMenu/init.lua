local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local parent = script.Parent.Parent
local parent2 = parent.Parent
local EventConnection = require(parent2.Parent.Common.EventConnection)

local isSubjectToDesktopPolicies = require(CorePackages.Workspace.Packages.SharedFlags).isSubjectToDesktopPolicies
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local DisconnectedDialog = require(script.DisconnectedDialog)

local HeadsetMenu = Roact.PureComponent:extend("HeadsetMenu")

HeadsetMenu.validateProps = t.strictInterface({
	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,

	vrService = t.optional(t.union(t.instanceOf("VRService"), t.table)),
	guiService = t.optional(t.union(t.instanceOf("GuiService"), t.table)),
})

HeadsetMenu.defaultProps = {
	vrService = VRService,
	guiService = GuiService,
}

function HeadsetMenu:init()
	self.state = {
		vrDeviceAvailable = false,
		shouldShowDisconnectDialog = false,
	}

	function self.restartApp()
		local notificationTypeList = self.props.guiService:GetNotificationTypeList()

		if isSubjectToDesktopPolicies() then
			if game:GetEngineFeature("EnableLuaControlsRestartApp") then
				self.props.guiService:BroadcastNotification("", notificationTypeList.RESTART_APP)
			else
				self.props.guiService:BroadcastNotification("", notificationTypeList.NATIVE_EXIT)
			end
		else
			RunService.Heartbeat:Wait()
			game:Shutdown()
		end

		self:setState({ shouldShowDisconnectDialog = false })
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function HeadsetMenu:render()
	return Roact.createFragment({
		HeadsetConnection = Roact.createElement(EventConnection, {
			event = self.props.vrService:GetPropertyChangedSignal("VRDeviceAvailable"),
			callback = function()
				self:setState({ vrDeviceAvailable = self.props.vrService.VRDeviceAvailable })
			end,
		}, {
			HeadsetDisconnectedDialog = Roact.createElement(DisconnectedDialog, {
				visible = self.state.shouldShowDisconnectDialog,
				screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize,
				onConfirm = self.restartApp,
				guiService = self.props.guiService,
			}),
		}),
	})
end

function HeadsetMenu.didMount(object)
	object:setState({ vrDeviceAvailable = object.props.vrService.VRDeviceAvailable })
end

function HeadsetMenu:willUnmount()
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end

function HeadsetMenu:didUpdate(_, p)
	if self.state.vrDeviceAvailable ~= p.vrDeviceAvailable and not self.state.vrDeviceAvailable then
		self:setState({ shouldShowDisconnectDialog = true })
	end
end

if not FFlagTopBarSignalizeScreenSize then
	HeadsetMenu = RoactRodux.connect(function(p)
		return { screenSize = p.displayOptions.screenSize }
	end)(HeadsetMenu)
end

return HeadsetMenu