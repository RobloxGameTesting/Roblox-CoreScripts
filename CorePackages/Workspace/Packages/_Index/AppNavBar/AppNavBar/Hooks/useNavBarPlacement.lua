local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode

local UserInputService = require(parent.MockableProxyServices).UserInputService

local Placement = require(Package.Enum.Placement)
local Mocks = require(Package.Mocks)

local function useNavBarPlacement()
	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == DeviceOrientationMode.Portrait

	local state, setState = React.useState(UserInputService.TouchEnabled)
	React.useEffect(function()
		setState(UserInputService.TouchEnabled)
		local touchEnabledChangedConnection = UserInputService:GetPropertyChangedSignal("TouchEnabled")
			:Connect(function()
				setState(UserInputService.TouchEnabled)
			end)
		return function()
			touchEnabledChangedConnection:Disconnect()
		end
	end, {})
	if Mocks.navBarPlacement ~= nil then
		return Mocks.navBarPlacement
	end

	if state and isPortrait then
		return Placement.Bottom
	end
	return Placement.Left
end

return useNavBarPlacement