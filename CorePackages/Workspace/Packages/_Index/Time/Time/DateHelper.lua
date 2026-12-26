local parent = script:FindFirstAncestor("Time").Parent

local ArgCheck = require(parent.ArgCheck)
local TimeUnit = require(script.Parent.TimeUnit)
local DateTime = require(script.Parent.DateTime)

local GetFFlagSignUpBirthdayPickerRequireManualSelection = require(parent.SharedFlags).GetFFlagSignUpBirthdayPickerRequireManualSelection

local DateHelper = {}

DateHelper.ReasonDateInvalid = {
	IsFutureDate = "IsFutureDate",
	IsInvalidDayOfMonth = "IsInvalidDayOfMonth",
	IsIncompleteDate = "IsIncompleteDate",
}

DateHelper.MonthsLocalizationKeys = {
	"CommonUI.Controls.Label.January",
	"CommonUI.Controls.Label.February",
	"CommonUI.Controls.Label.March",
	"CommonUI.Controls.Label.April",
	"CommonUI.Controls.Label.May",
	"CommonUI.Controls.Label.June",
	"CommonUI.Controls.Label.July",
	"CommonUI.Controls.Label.August",
	"CommonUI.Controls.Label.September",
	"CommonUI.Controls.Label.October",
	"CommonUI.Controls.Label.November",
	"CommonUI.Controls.Label.December",
}

DateHelper.DateTypeOrder = setmetatable({
	["en-us"] = {
		[TimeUnit.Months] = 1,
		[TimeUnit.Days] = 2,
		[TimeUnit.Years] = 3,
	},
	["es-es"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["fr-fr"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["de-de"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["pt-br"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["zh-cn"] = {
		[TimeUnit.Years] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Days] = 3,
	},
	["zh-cjv"] = {
		[TimeUnit.Years] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Days] = 3,
	},
	["zh-tw"] = {
		[TimeUnit.Years] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Days] = 3,
	},
	["ko-kr"] = {
		[TimeUnit.Years] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Days] = 3,
	},
	["ja-jp"] = {
		[TimeUnit.Years] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Days] = 3,
	},
	["it-it"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["ru-ru"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["id-id"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["vi-vn"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["th-th"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
	["tr-tr"] = {
		[TimeUnit.Days] = 1,
		[TimeUnit.Months] = 2,
		[TimeUnit.Years] = 3,
	},
}, {
	__index = function(self, _)
		return {
			[TimeUnit.Years] = 1,
			[TimeUnit.Months] = 2,
			[TimeUnit.Days] = 3,
		}
	end,
})

local _ = {
	Prefix = "Prefix",
	Suffix = "Suffix",
	None = "None",
}

DateHelper.DayAffixLocalizationKey = "CommonUI.Controls.Label.Day"
DateHelper.DayAffixType = setmetatable({
	["zh-cn"] = "Suffix",
	["zh-tw"] = "Suffix",
	["ko-kr"] = "Suffix",
	["ja-jp"] = "Suffix",
}, {
	__index = function(self, _): string
		return "None"
	end,
})

DateHelper.YearAffixLocalizationKey = "CommonUI.Controls.Label.Year"
DateHelper.YearAffixType = setmetatable({
	["zh-cn"] = "Suffix",
	["zh-tw"] = "Suffix",
	["ko-kr"] = "Suffix",
	["ja-jp"] = "Suffix",
}, {
	__index = function(self, _): string
		return "None"
	end,
})

function DateHelper:GetFormattedDayString(p: number, p2: string, key: string)
	return self:GetFormattedString(TimeUnit.Days, p, p2, key)
end

function DateHelper:GetFormattedYearString(p: number, p2: string, key: string)
	return self:GetFormattedString(TimeUnit.Years, p, p2, key)
end

function DateHelper:GetFormattedString(p: string, p2, p3, key)
	ArgCheck.isNotNil(p, "timeUnit passed into DateHelper:GetFormattedString")
	ArgCheck.isNotNil(p3, "affix passed into DateHelper:GetFormattedString")
	p2 = ArgCheck.isType(tostring(p2), "string", "dateValue passed into DateHelper:GetFormattedString")

	local kind
	if p == TimeUnit.Days then
		kind = self.DayAffixType[key]
	elseif p == TimeUnit.Years then
		kind = self.YearAffixType[key]
	end

	if kind == "Prefix" then
		return p3 .. p2
	elseif kind == "Suffix" then
		return p2 .. p3
	end
	return p2
end

function DateHelper:GetFormattedFullString(p, p2, p3, p4, p5, p6, key)
	p = ArgCheck.isType(
		p,
		"string",
		"localizedMonthString passed into DateHelper:GetFormattedFullString"
	)
	p6 = ArgCheck.isType(p6, "string", "divider passed into DateHelper:GetFormattedFullString")
	key = ArgCheck.isType(key, "string", "localeKey passed into DateHelper:GetFormattedFullString")

	local entry = self.DateTypeOrder[key]

	local formattedDayString = self:GetFormattedDayString(p2, p3, key)
	local formattedYearString = self:GetFormattedYearString(p4, p5, key)

	local formattedFullString = ""

	local list = {}
	list[entry[TimeUnit.Months]] = p
	list[entry[TimeUnit.Days]] = formattedDayString
	list[entry[TimeUnit.Years]] = formattedYearString

	for i, item in ipairs(list) do
		formattedFullString ..= item
		if i < #list then
			formattedFullString ..= p6
		end
	end

	return formattedFullString
end

local function getCurrentDate()
	local values = DateTime.now():GetValues()

	return {
		[TimeUnit.Months] = ArgCheck.isNonNegativeNumber(values.Month, "current month in BirthdayPicker"),
		[TimeUnit.Days] = ArgCheck.isNonNegativeNumber(values.Day, "current day in BirthdayPicker"),
		[TimeUnit.Years] = ArgCheck.isNonNegativeNumber(values.Year, "current year in BirthdayPicker"),
	}
end

function DateHelper:getCurrentDate()
	return getCurrentDate()
end

local function getCurrentDateWithOffset(x: number)
	local values = DateTime.fromUnixTimestamp(DateTime.now():GetUnixTimestamp() + x)
		:GetValues()

	return {
		[TimeUnit.Months] = ArgCheck.isNonNegativeNumber(values.Month, "current month in BirthdayPicker"),
		[TimeUnit.Days] = ArgCheck.isNonNegativeNumber(values.Day, "current day in BirthdayPicker"),
		[TimeUnit.Years] = ArgCheck.isNonNegativeNumber(values.Year, "current year in BirthdayPicker"),
	}
end

function DateHelper:isLeapYear(key: number): boolean
	return key % 4 == 0 and (key % 100 ~= 0 or key % 400 == 0)
end

local dict = {}

function DateHelper:_isFutureDate(currentDate, p: number, p2: number, p3: number): boolean
	if currentDate[TimeUnit.Years] < p3 then
		return true
	elseif p3 == currentDate[TimeUnit.Years] and currentDate[TimeUnit.Months] < p then
		return true
	end
	if p3 == currentDate[TimeUnit.Years] and p == currentDate[TimeUnit.Months] and currentDate[TimeUnit.Days] < p2 then
		return true
	end

	return false
end

function DateHelper:isFutureDate(p: number, p2: number, p3: number)
	local currentDate = getCurrentDate()
	return self:_isFutureDate(currentDate, p, p2, p3)
end

function DateHelper:isRecentOrFutureDate(p: number, p2: number, p3: number)
	local currentDate = getCurrentDateWithOffset(-172800)
	return self:_isFutureDate(currentDate, p, p2, p3)
end

function DateHelper:getLastDayOfTheMonthInYear(key: number, key2: number)
	if dict[key] and dict[key][key2] then
		return dict[key][key2]
	end

	local v
	if key == 2 then
		v = if self:isLeapYear(key2) then 29 else 28
	elseif key % 2 == 0 and key < 7 or key % 2 == 1 and key > 7 then
		v = 30
	else
		v = 31
	end

	if not dict[key] then
		dict[key] = {}
	end
	dict[key][key2] = v

	return v
end

function DateHelper:isInvalidDayOfTheMonth(p: number, p2: number, p3: number): boolean
	return self:getLastDayOfTheMonthInYear(p, p3) < p2
end

function DateHelper:isValidDate(p, p2, p3)
	if GetFFlagSignUpBirthdayPickerRequireManualSelection() and (p == nil or p2 == nil or p3 == nil) then
		return false, self.ReasonDateInvalid.IsIncompleteDate
	end

	if self:isRecentOrFutureDate(p, p2, p3) then
		return false, self.ReasonDateInvalid.IsFutureDate
	elseif self:isInvalidDayOfTheMonth(p, p2, p3) then
		return false, self.ReasonDateInvalid.IsInvalidDayOfMonth
	end

	return true, nil
end

local function generateCellDatas(start: number, limit: number, value: number?)
	local cellDatas = {}
	for i = start, limit, value or 1 do
		table.insert(cellDatas, {
			text = tostring(i),
			value = i,
		})
	end
	return cellDatas
end

function DateHelper:generateMonthCellDatas()
	return generateCellDatas(1, 12)
end

function DateHelper:generateDayCellDatas()
	return generateCellDatas(1, 31)
end

function DateHelper:generateYearCellDatas(p: number, p2: number)
	local currentDate = getCurrentDate()
	return generateCellDatas(p2 or currentDate[TimeUnit.Years], p or p2 - 100, -1)
end

return DateHelper