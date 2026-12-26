local Analytics = script:FindFirstAncestor("Analytics")
local parent = Analytics.Parent
local UserInputService = game:GetService("UserInputService")

local GetFFlagShareGetPlatformTargetImpl = require(parent.SharedFlags).GetFFlagShareGetPlatformTargetImpl

local getPlatformTarget = if GetFFlagShareGetPlatformTargetImpl()
	then require(script.Parent.Parent.getPlatformTarget)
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

local EventStream = {}
EventStream.__index = EventStream

function EventStream.new(reporter)
	local typeName = type(reporter)
	assert(typeName == "table" or typeName == "userdata", "Unexpected value for reportingService")

	local self = {
		_reporter = reporter,
		_isEnabled = true,
	}
	setmetatable(self, EventStream)

	return self
end

function EventStream:setEnabled(isEnabled: boolean)
	assert(type(isEnabled) == "boolean", "Expected isEnabled to be a boolean")
	self._isEnabled = isEnabled
end

function EventStream:setRBXEvent(value: string, value2: string, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:SetRBXEvent(platformTarget, value, value2, options)
end

function EventStream:setRBXEventStream(value: string, value2: string, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:SetRBXEventStream(platformTarget, value, value2, options)
end

function EventStream:releaseRBXEventStream()
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:ReleaseRBXEventStream(getPlatformTarget())
end

function EventStream:sendEventDeferred(value: string, value2: string, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:SendEventDeferred(platformTarget, value, value2, options)
end

function EventStream:sendEventImmediately(value: string, value2: string, options)
	local platformTarget = getPlatformTarget()
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:SendEventImmediately(platformTarget, value, value2, options)
end

function EventStream:updateHeartbeatObject(options)
	options = options or {}

	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:UpdateHeartbeatObject(options)
end

return EventStream