local ChromeShared = script:FindFirstAncestor("ChromeShared")

local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ChromeUtils = require(ChromeShared.Service.ChromeUtils)
local ObservableValue = ChromeUtils.ObservableValue

local observableValue = ObservableValue.new(Vector2.new(0, 0))
local observableValue2 = ObservableValue.new(false)
local viewportSizeChangedConnection

function createViewportInfo(size: Vector2)
	local portraitOrientation = size.Y > size.X
	local platform = UserInputService:GetPlatform()
	local isIOS = platform == Enum.Platform.IOS or platform == Enum.Platform.Android
	return {
		size = size,
		portraitOrientation = portraitOrientation,
		tinyPortrait = isIOS and portraitOrientation and size.X < 360,
		isMobileDevice = isIOS,
	}
end

local observableValue3 = ObservableValue.new(createViewportInfo(Vector2.zero))

function updateViewportSize(viewportSize: Vector2)
	local vector2 = Vector2.new(viewportSize.X, viewportSize.Y)
	observableValue:set(vector2)
	observableValue3:set(createViewportInfo(vector2))
end

function setCurrentCamera(currentCamera)
	if viewportSizeChangedConnection then
		pcall(function()
			viewportSizeChangedConnection:Disconnect()
		end)
		viewportSizeChangedConnection = nil
	end

	if currentCamera then
		local platform = UserInputService:GetPlatform()
		observableValue2:set(platform == Enum.Platform.IOS or platform == Enum.Platform.Android)
		viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			updateViewportSize(currentCamera.ViewportSize)
		end)
		updateViewportSize(currentCamera.ViewportSize)
	end
end

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	setCurrentCamera(Workspace.CurrentCamera)
end)
setCurrentCamera(Workspace.CurrentCamera)

return {
	screenSize = observableValue,
	mobileDevice = observableValue2,
	viewport = observableValue3,
	isSmallTouchScreen = function()
		local observableValueValue = observableValue:get()
		return UserInputService.TouchEnabled and (observableValueValue.Y < 500 or observableValueValue.X < 700)
	end,
}