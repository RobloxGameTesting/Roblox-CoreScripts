local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent
local Cryo = require(parent.Cryo)

local kind = require(NotificationsCommon.type)
local constants = require(NotificationsCommon.constants)

local defineFastFlag = game:DefineFastFlag("FFlagLuaAppFixToastNotificationClosePosition", false)

local function getDeviceOrientation(vector: Vector2)
	if vector.X > vector.Y then
		return kind.DeviceOrientationEnum.Landscape
	end
	return kind.DeviceOrientationEnum.Portrait
end

local function getNotificationSize(flag: boolean, p: number): UDim2
	if p < constants.FullWidthDeviceThreshold then
		return UDim2.new(0, p - 24, 0, 0)
	elseif flag then
		if p < constants.CompactCardThreashold then
			return UDim2.new(0, constants.InExperienceToastWidth, 0, 0)
		end
		return UDim2.new(0, constants.InAppToastWidth, 0, 0)
	end

	return UDim2.new(0, constants.InAppToastWidth, 0, 0)
end

local function marshalStreamNotificationData(p, _: number?)
	local state = {
		currentState = p.content.currentState,
		notificationType = p.content.notificationType,
		id = p.id,
	}
	if p.content.states then
		local state2 = p.content.states[p.content.currentState]
		state.state = {
			layoutKey = state2.layoutKey,
			name = state2.name,
			visualItems = state2.visualItems,
		}
	end

	return state
end

local function isToastToRight(landscape): boolean
	return landscape == kind.DeviceOrientationEnum.Landscape
end

local function calculateToastPosition(flag: boolean, flag2: boolean, positionYOffset: number)
	local y = 60
	if defineFastFlag and GuiService then
		y = GuiService:GetGuiInset().Y + 20
	end
	if flag then
		if flag2 then
			return {
				positionX = 1,
				positionXOffset = -20,
				positionY = 0,
				positionYOffset = positionYOffset,
				anchorX = 1,
				anchorY = 0,
			}
		end
		return {
			positionX = 0.5,
			positionXOffset = 0,
			positionY = 0,
			positionYOffset = positionYOffset,
			anchorX = 0.5,
			anchorY = 0,
		}
	end

	if flag2 then
		return {
			positionX = 1,
			positionXOffset = 20,
			positionY = 0,
			positionYOffset = positionYOffset,
			anchorX = 0,
			anchorY = 0,
		}
	end
	return {
		positionX = 0.5,
		positionXOffset = 0,
		positionY = 0,
		positionYOffset = if defineFastFlag then y * -1 else -50,
		anchorX = 0.5,
		anchorY = 1,
	}
end

local function fireEvent(p, p2: string, kind: string, p3)
	local v = { streamContext = "InApp" }

	if kind == nil or kind == "" then
		kind = constants.NotificationsClientEventNameDefault
	end

	p.sendEventDeferred(p2, kind, Cryo.Dictionary.join(p3, v))
end

local function isDesktopDevice(): boolean
	local platform = Enum.Platform.None
	pcall(function()
		platform = UserInputService:GetPlatform()
	end)
	return platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP
end

return {
	calculateToastPosition = calculateToastPosition,
	getDeviceOrientation = getDeviceOrientation,
	getNotificationSize = getNotificationSize,
	marshalStreamNotificationData = marshalStreamNotificationData,
	isToastToRight = isToastToRight,
	isDesktopDevice = isDesktopDevice,
	fireEvent = fireEvent,
}