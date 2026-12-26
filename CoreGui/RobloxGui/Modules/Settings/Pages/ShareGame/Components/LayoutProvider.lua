local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local UserInputService = game:GetService("UserInputService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ShareGame = Modules.Settings.Pages.ShareGame
local Constants = require(ShareGame.Constants)

local setDeviceOrientation = require(CorePackages.Workspace.Packages.DeviceOrientationRodux).Actions.SetDeviceOrientation
local SetIsSmallTouchScreen = require(ShareGame.Actions.SetIsSmallTouchScreen)
local SetDeviceLayout = require(ShareGame.Actions.SetDeviceLayout)

local LayoutProvider = Roact.Component:extend("LayoutProvider")

function LayoutProvider:didMount()
	if workspace.CurrentCamera then
		self:setObservedCamera(workspace.CurrentCamera)
	end

	self.cameraChangedListener = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if workspace.CurrentCamera then
			self:setObservedCamera(workspace.CurrentCamera)
		end
	end)
end

function LayoutProvider:willUnmount()
	if self.cameraChangedListener then
		self.cameraChangedListener:Disconnect()
	end

	if self.viewportSizeListener then
		self.viewportSizeListener:Disconnect()
	end
end

function LayoutProvider:setObservedCamera(currentCamera)
	if self.viewportSizeListener then
		self.viewportSizeListener:Disconnect()
	end

	self:checkAllDeviceInfo(currentCamera.ViewportSize)
	self.viewportSizeListener = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		local viewportSize = currentCamera.ViewportSize
		if viewportSize.X <= 1 or viewportSize.Y <= 1 then
			return
		end

		self:checkAllDeviceInfo(viewportSize)
	end)
end

function LayoutProvider:checkDeviceOrientation(viewportSize)
	local deviceOrientation = viewportSize.X > viewportSize.Y and Constants.DeviceOrientation.LANDSCAPE
		or Constants.DeviceOrientation.PORTRAIT

	if self._deviceOrientation ~= deviceOrientation then
		self._deviceOrientation = deviceOrientation
		self.props.setDeviceOrientation(deviceOrientation)
	end
end

function LayoutProvider:checkDeviceIsSmallTouchScreen(viewportSize)
	local isSmallTouchScreen = UserInputService.TouchEnabled and (viewportSize.X < 700 or viewportSize.Y < 500)

	if self._isSmallTouchScreen ~= isSmallTouchScreen then
		self._isSmallTouchScreen = isSmallTouchScreen
		self.props.setIsSmallTouchScreen(self._isSmallTouchScreen)
	end
end

function LayoutProvider:checkDeviceLayout()
	local deviceLayout
	if self._isSmallTouchScreen then
		deviceLayout = if self._deviceOrientation == Constants.DeviceOrientation.LANDSCAPE
			then Constants.DeviceLayout.PHONE_LANDSCAPE
			else Constants.DeviceLayout.PHONE_PORTRAIT
	elseif UserInputService.TouchEnabled then
		deviceLayout = if self._deviceOrientation == Constants.DeviceOrientation.LANDSCAPE
			then Constants.DeviceLayout.TABLET_LANDSCAPE
			else Constants.DeviceLayout.TABLET_PORTRAIT
	else
		deviceLayout = Constants.DeviceLayout.DESKTOP
	end

	if self._deviceLayout ~= deviceLayout then
		self._deviceLayout = deviceLayout
		self.props.setDeviceLayout(self._deviceLayout)
	end
end

function LayoutProvider:checkAllDeviceInfo(viewportSize)
	self:checkDeviceOrientation(viewportSize)
	self:checkDeviceIsSmallTouchScreen(viewportSize)
	self:checkDeviceLayout()
end

function LayoutProvider:render()
	return Roact.oneChild(self.props[Roact.Children])
end

local UNSTABLE_connect2 = RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		setDeviceOrientation = function(deviceOrientation)
			return callback(setDeviceOrientation(deviceOrientation))
		end,
		setIsSmallTouchScreen = function(isSmallTouchScreen)
			return callback(SetIsSmallTouchScreen(isSmallTouchScreen))
		end,
		setDeviceLayout = function(deviceLayout)
			return callback(SetDeviceLayout(deviceLayout))
		end,
	}
end)

return UNSTABLE_connect2(LayoutProvider)