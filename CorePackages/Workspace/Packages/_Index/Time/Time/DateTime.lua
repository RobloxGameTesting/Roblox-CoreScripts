local LocalizationService = game:GetService("LocalizationService")

local TimeZone = require(script.Parent.TimeZone)

local DateTime2 = {}

function DateTime2.new(
	value: number?,
	value2: number?,
	value3: number?,
	value4: number?,
	value5: number?,
	value6: number?,
	value7: number?
)
	local self = {
		dateTime = DateTime.fromUniversalTime(
			value or 1970,
			value2 or 1,
			value3 or 1,
			value4 or 0,
			value5 or 0,
			value6 or 0,
			value7 or 0
		),
	}
	setmetatable(self, DateTime2)
	return self
end

function DateTime2.now()
	local self = { dateTime = DateTime.now() }
	setmetatable(self, DateTime2)
	return self
end

function DateTime2.fromUnixTimestamp(value)
	assert(type(value) == "number", "Invalid argument #1 to fromUnixTimestamp, expected number.")

	local self = {
		dateTime = DateTime.fromUnixTimestampMillis(value * 1000),
	}
	setmetatable(self, DateTime2)
	return self
end

function DateTime2.fromUnixTimestampMillis(value)
	assert(type(value) == "number", "Invalid argument #1 to fromUnixTimestampMillis, expected number.")

	local self = {
		dateTime = DateTime.fromUnixTimestampMillis(value),
	}
	setmetatable(self, DateTime2)
	return self
end

function DateTime2.fromIsoDate(value)
	assert(type(value) == "string", "Invalid argument #1 to DateTime.fromIsoDate, expected string.")

	local self = { dateTime = DateTime.fromIsoDate(value) }
	setmetatable(self, DateTime2)
	return self
end

function DateTime2:Format(value, p, p2)
	assert(type(value) == "string", "Invalid argument #1 to Format, expected string.")

	p = p or TimeZone.Current
	p2 = p2 or LocalizationService.RobloxLocaleId

	if p == TimeZone.UTC then
		return self.dateTime:FormatUniversalTime(value, p2)
	elseif p == TimeZone.Current then
		return self.dateTime:FormatLocalTime(value, p2)
	end
	error(('Invalid TimeZone "%s"'):format(tostring(p)), 2)
end

function DateTime2:GetValues(p)
	p = p or TimeZone.Current

	if p == TimeZone.UTC then
		return self.dateTime:ToUniversalTime()
	elseif p == TimeZone.Current then
		return self.dateTime:ToLocalTime()
	end
	error(('Invalid TimeZone "%s"'):format(tostring(p)), 2)
end

function DateTime2:GetUnixTimestamp()
	if self.dateTime:ToUniversalTime().Millisecond > 0 then
		return self.dateTime.UnixTimestamp + self.dateTime.UnixTimestampMillis % 1000 / 1000
	end
	return self.dateTime.UnixTimestamp
end

function DateTime2:GetIsoDate()
	return self.dateTime:ToIsoDate()
end

function DateTime2:GetLongRelativeTime(_, p, p2)
	return self:Format("lll", p, p2)
end

function DateTime2:GetShortRelativeTime(_, p, p2)
	p = p or TimeZone.Current

	return self:Format("ll", p, p2)
end

DateTime2.__index = DateTime2

return DateTime2