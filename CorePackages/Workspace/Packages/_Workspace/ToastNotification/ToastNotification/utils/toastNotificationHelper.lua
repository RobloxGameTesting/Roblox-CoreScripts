local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Package = script.Parent.Parent
local parent = Package.Parent
local kind = require(Package.type)
local constants = require(Package.constants)
local dependencies = require(Package.dependencies)
local Logger = require(Package.Logger)
local Cryo = dependencies.Cryo
local ToastNotificationProtocolEnums = dependencies.ToastNotificationProtocolEnums
local TimeTrigger = ToastNotificationProtocolEnums.TimeTrigger
local FFlagFriendshipNotifsUseSendrExperiment = require(parent.SharedFlags).FFlagFriendshipNotifsUseSendrExperiment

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

local function fn(visualItem, p) -- 1 equivalent call inferred from this helper
	if visualItem then
		table.insert(visualItem, p)
		return visualItem
	end
	return { p }
end

local function fn2(visualItem): string -- 1 equivalent call inferred from this helper
	if visualItem.button ~= nil then
		return "button"
	elseif visualItem.textBody ~= nil then
		return "textBody"
	elseif visualItem.thumbnail ~= nil then
		return "thumbnail"
	elseif visualItem.metaAction ~= nil then
		return "metaAction"
	elseif visualItem.singleMetaAction ~= nil then
		return "singleMetaAction"
	end
	return "unknown"
end

local function fn3(state)
	if state then
		local visualItems = {
			button = nil,
			textBody = nil,
			thumbnail = nil,
			metaAction = nil,
			singleMetaAction = nil,
		}
		for _, visualItem in ipairs(state.visualItems) do
			local result = fn2(visualItem) -- inferred equivalent call
			if result ~= "unknown" then
				visualItems[result] = fn(visualItems[result], visualItem[result]) -- inferred equivalent call
			end
		end
		return {
			layoutKey = state.layoutKey,
			name = state.name,
			timeOnScreenMs = state.timeOnScreenMs,
			visualItems = visualItems,
		}
	end
	return nil
end

local function marshalNotificationData(data)
	local state = {
		currentState = data.content.currentState,
		notificationType = data.content.notificationType,
		id = data.content.id,
		priority = data.content.priority,
		clientEventsPayload = data.content.clientEventsPayload,
		deliverTimestamp = data.deliverTimestamp,
		notificationReceivedTimestampMs = data.notificationReceivedTimestampMs,
		timers = data.content.timers,
		luaNotifInfo = data.luaNotifInfo,
	}
	if data.content.states then
		state.state = fn3(data.content.states[data.content.currentState])
	end

	return state
end

local function isToastToRight(landscape): boolean
	return landscape == kind.DeviceOrientationEnum.Landscape
end

local v = {
	positionX = 1,
	positionXOffset = -5,
	positionY = 0,
	anchorX = 1,
	anchorY = 0,
}

local v2 = {
	positionX = 1,
	positionXOffset = 20,
	positionY = 0,
	anchorX = 0,
	anchorY = 0,
}

local v3 = {
	positionX = 0.5,
	positionXOffset = 0,
	positionY = 0,
	anchorX = 0.5,
	anchorY = 0,
}

local v4 = {
	positionX = 0.5,
	positionXOffset = 0,
	positionY = 0,
	anchorX = 0.5,
	anchorY = 1,
}

local vector2 = Vector2.new(800, 600)

local function fn4(vector2: Vector2) -- 1 equivalent call inferred from this helper
	local notificationRightInset = constants.FRRToastPosition.NotificationRightInset
	local product = vector2.Y
		* (
			constants.FRRToastPosition.NotificationFrameTopScale
			+ constants.FRRToastPosition.NotificationFrameHeightScale
		)

	return product - notificationRightInset
end

local function fn5(vector2: Vector2) -- 1 equivalent call inferred from this helper
	local result = fn4(vector2) -- inferred equivalent call
	local y = result - vector2.Y
	return -constants.FRRToastPosition.NotificationRightInset, y
end

local function fn6(flag: boolean, flag2: boolean?, vector2: Vector2)
	local positionXOffset, positionYOffset = fn5(vector2) -- inferred equivalent call
	local v = {
		positionX = 1,
		positionXOffset = positionXOffset,
		positionY = 1,
		positionYOffset = positionYOffset,
		anchorX = 1,
		anchorY = 1,
	}
	local v5 = {
		positionX = 1,
		positionXOffset = 20,
		positionY = 1,
		positionYOffset = positionYOffset,
		anchorX = 0,
		anchorY = 1,
	}

	if flag then
		return v
	end

	if flag2 then
		return v
	end

	return v5
end

local function calculateToastPosition(
	flag: boolean,
	flag2: boolean,
	positionYOffset: number,
	flag3: boolean?,
	kind: string?,
	vector2_2: Vector2?
)
	if FFlagFriendshipNotifsUseSendrExperiment and kind == "legacyBottomRight" then
		local v5 = vector2_2 or workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vector2

		return fn6(flag, flag3, v5)
	end
	local v5 = if GuiService then GuiService:GetGuiInset() else Vector2.new(0, 0)
	local y = if GuiService then v5.Y + 20 else 60

	if flag then
		if flag2 then
			return Cryo.Dictionary.union(v, { positionYOffset = positionYOffset })
		end
		return Cryo.Dictionary.union(v3, { positionYOffset = positionYOffset + v5.Y })
	end

	if flag2 then
		if flag3 then
			return Cryo.Dictionary.union(v, { positionYOffset = positionYOffset })
		end
		return Cryo.Dictionary.union(v2, { positionYOffset = positionYOffset })
	end

	if flag3 then
		return Cryo.Dictionary.union(v3, { positionYOffset = positionYOffset + v5.Y })
	end
	return Cryo.Dictionary.union(v4, { positionYOffset = -1 * y })
end

local function fireEvent(p, p2)
	p.sendEventDeferred("ToastNotification", "toastNotificationClientEvent", p2)
end

local function isDesktopDevice(): boolean
	local platform = Enum.Platform.None
	pcall(function()
		platform = UserInputService:GetPlatform()
	end)
	return platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP
end

local function getNearestWholeNumber(value: number): number
	if value % 1 < 0.5 then
		return math.floor(value)
	end
	return math.ceil(value)
end

local function getTimerFromCardData(p, key: string)
	if p and p.timers and p.timers[key] then
		return p.timers[key]
	end
	Logger:warning("timerKey {} not found in list of timers. Using default.", key)
	return { timespanMs = 0, trigger = TimeTrigger.OnDisplay }
end

local function calculateTimeRemaining(p, p2: number?, p3: number?): number
	p2 = p2 or DateTime.now().UnixTimestampMillis
	p3 = p3 or DateTime.now().UnixTimestampMillis
	local v = 0

	if p.trigger == TimeTrigger.OnReceive then
		local timespanMs = p.timespanMs
		v = timespanMs - (DateTime.now().UnixTimestampMillis - p2)
	elseif p.trigger == TimeTrigger.OnDisplay then
		v = p.timespanMs - (DateTime.now().UnixTimestampMillis - p3)
	end

	return math.max(v, 0)
end

local function isUserThumbnail(p): boolean
	return p.idType == kind.SENDERThumbnailTypeEnum.User or p.idType == kind.SENDERThumbnailTypeEnum.AvatarImageUrl
end

return {
	calculateToastPosition = calculateToastPosition,
	getNotificationScript2LegacyToastOffsets = if FFlagFriendshipNotifsUseSendrExperiment then fn5 else nil,

	calculateTimeRemaining = calculateTimeRemaining,
	getDeviceOrientation = getDeviceOrientation,
	getNotificationSize = getNotificationSize,
	marshalNotificationData = marshalNotificationData,
	isToastToRight = isToastToRight,
	isDesktopDevice = isDesktopDevice,
	getNearestWholeNumber = getNearestWholeNumber,
	getTimerFromCardData = getTimerFromCardData,
	fireEvent = fireEvent,
	isUserThumbnail = isUserThumbnail,
}