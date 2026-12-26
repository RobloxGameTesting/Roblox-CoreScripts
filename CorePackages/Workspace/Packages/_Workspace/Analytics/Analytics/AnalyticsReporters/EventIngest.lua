local Analytics = script:FindFirstAncestor("Analytics")
local parent = Analytics.Parent

local UserInputService = game:GetService("UserInputService")

local GetFFlagShareGetPlatformTargetImpl = require(parent.SharedFlags).GetFFlagShareGetPlatformTargetImpl

local getPlatformTarget = if GetFFlagShareGetPlatformTargetImpl()
	then require(Analytics.getPlatformTarget)
	else function()
		local text = "unknownLua"
		local platform = Enum.Platform.None

		pcall(function()
			platform = UserInputService:GetPlatform()
		end)

		local isWindows = platform == Enum.Platform.Windows or platform == Enum.Platform.OSX

		local isIOS = platform == Enum.Platform.IOS
			or platform == Enum.Platform.Android
			or platform == Enum.Platform.UWP

		local isXBox360 = platform == Enum.Platform.XBox360
			or platform == Enum.Platform.XBoxOne
			or platform == Enum.Platform.PS3
			or platform == Enum.Platform.PS4
			or game:GetEngineFeature("PlatformEnumPS5") and platform == Enum.Platform.PS5
		local v = isXBox360 or platform == Enum.Platform.WiiU

		return isWindows and "client" or isIOS and "mobile" or v and "console" or text .. tostring(platform)
	end

local EventIngest = {}
EventIngest.__index = EventIngest

function EventIngest.new(eventIngest)
	local typeName = type(eventIngest)
	assert(typeName == "table" or typeName == "userdata", "Unexpected value for eventIngestService")

	local self = { _eventIngest = eventIngest }
	setmetatable(self, EventIngest)

	return self
end

function EventIngest:setRBXEvent(value, value2, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")

	self._eventIngest:SetRBXEvent(platformTarget, value, value2, options)
end

function EventIngest:setRBXEventStream(value, value2, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")

	self._eventIngest:SetRBXEventStream(platformTarget, value, value2, options)
end

function EventIngest:sendEventDeferred(value, value2, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")

	self._eventIngest:SendEventDeferred(platformTarget, value, value2, options)
end

function EventIngest:sendEventImmediately(value, value2, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")

	self._eventIngest:SendEventImmediately(platformTarget, value, value2, options)
end

return EventIngest