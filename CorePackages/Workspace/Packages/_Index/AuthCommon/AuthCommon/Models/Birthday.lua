local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local ArgCheck = require(parent.ArgCheck)
local DateTime = require(parent.Time).DateTime

local Birthday = {}
local key = {}

Birthday[key] = true

function Birthday.new(data)
	local self = {
		Month = 1,
		Day = 1,
		Year = 1970,
	}

	if data then
		self.Month = data.Month or self.Month
		self.Day = data.Day or self.Day
		self.Year = data.Year or self.Year

		ArgCheck.isNonNegativeNumber(self.Month, "month in Birthday constructor")
		ArgCheck.isNonNegativeNumber(self.Day, "day in Birthday constructor")
		ArgCheck.isNonNegativeNumber(self.Year, "year in Birthday constructor")
	end

	setmetatable(self, Birthday)
	return self
end

function Birthday:IsUnder13(): boolean
	local birthday = Birthday.new(DateTime.now():GetValues())
	if birthday.Year - 13 < self.Year then
		return true
	elseif birthday.Year - 13 > self.Year then
		return false
	end
	return birthday.Month < self.Month or birthday.Month == self.Month and birthday.Day < self.Day
end

function Birthday:GetAgeInYears(seconds)
	local data = seconds or DateTime.now():GetValues()
	local birthday = Birthday.new(data)

	if birthday.Month < self.Month or birthday.Month == self.Month and birthday.Day < self.Day then
		return birthday.Year - self.Year - 1
	end
	return birthday.Year - self.Year
end

function Birthday:FormatForEndpoint()
	return self.Year .. "-" .. self.Month .. "-" .. self.Day .. "T12:00:00.000Z"
end

function Birthday:ToString(value: string?)
	local v = value or " "

	return self.Month .. v .. self.Day .. v .. self.Year
end

function Birthday.is(value): boolean
	if type(value) ~= "table" then
		return false
	end

	return value[key] == true
end

Birthday.__index = Birthday

return Birthday