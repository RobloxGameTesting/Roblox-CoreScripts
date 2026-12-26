local RoundingBehaviour = require(script.Parent.RoundingBehaviour)

local Logger = require(script.Parent.Logger)

game:DefineFastFlag("AllowNumberLocalizationSigFigParam", false)

local dict = ({})

dict["en-us"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "K" },
	{ 1_000_000, "M" },
	{ 1_000_000_000, "B" },
}

dict["es-es"] = {
	decimalSeparator = ",",
	groupDelimiter = ".", { 1, "" },
	{ 1000, " mil" },
	{ 1_000_000, " M" },
}

dict["fr-fr"] = {
	decimalSeparator = ",",
	groupDelimiter = " ", { 1, "" },
	{ 1000, " k" },
	{ 1_000_000, " M" },
	{ 1_000_000_000, " Md" },
}

dict["de-de"] = {
	decimalSeparator = ",",
	groupDelimiter = " ", { 1, "" },
	{ 1000, " Tsd." },
	{ 1_000_000, " Mio." },
	{ 1_000_000_000, " Mrd." },
}

dict["pt-br"] = {
	decimalSeparator = ",",
	groupDelimiter = ".", { 1, "" },
	{ 1000, " mil" },
	{ 1_000_000, " mi" },
	{ 1_000_000_000, " bi" },
}

dict["zh-cn"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "千" },
	{ 10000, "万" },
	{ 100_000_000, "亿" },
}

dict["zh-cjv"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "千" },
	{ 10000, "万" },
	{ 100_000_000, "亿" },
}

dict["zh-tw"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "千" },
	{ 10000, "萬" },
	{ 100_000_000, "億" },
}

dict["ko-kr"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "천" },
	{ 10000, "만" },
	{ 100_000_000, "억" },
}

dict["ja-jp"] = {
	decimalSeparator = ".",
	groupDelimiter = ",", { 1, "" },
	{ 1000, "千" },
	{ 10000, "万" },
	{ 100_000_000, "億" },
}

dict["it-it"] = {
	decimalSeparator = ",",
	groupDelimiter = " ", { 1, "" },
	{ 1000, " mila" },
	{ 1_000_000, " Mln" },
	{ 1_000_000_000, " Mld" },
}

dict["ru-ru"] = {
	decimalSeparator = ",",
	groupDelimiter = ".", { 1, "" },
	{ 1000, " тыс" },
	{ 1_000_000, " млн" },
	{ 1_000_000_000, " млрд" },
}

dict["id-id"] = {
	decimalSeparator = ",",
	groupDelimiter = ".", { 1, "" },
	{ 1000, " rb" },
	{ 1_000_000, " jt" },
	{ 1_000_000_000, " M" },
}

dict["vi-vn"] = {
	decimalSeparator = ".",
	groupDelimiter = " ", { 1, "" },
	{ 1000, " N" },
	{ 1_000_000, " Tr" },
	{ 1_000_000_000, " T" },
}

dict["tr-tr"] = {
	decimalSeparator = ",",
	groupDelimiter = ".", { 1, "" },
	{ 1000, " B" },
	{ 1_000_000, " Mn" },
	{ 1_000_000_000, " Mr" },
}

dict["en-gb"] = dict["en-us"]
dict["es-mx"] = dict["es-es"]
dict["th-th"] = dict["en-us"]

local function findDecimalPointIndex(text) -- 2 equivalent calls inferred from this helper
	return string.find(text, "%.") or #text + 1
end

local function findDecimalOffset(value: number): number -- 1 equivalent call inferred from this helper
	if value == 0 then
		return 0
	end

	local rounded = math.floor(math.log10(math.abs(value)))
	return -(rounded + 1)
end

local function roundToSignificantDigits(p, p2, p3) -- 1 equivalent call inferred from this helper
	local decimalOffset = findDecimalOffset(p) -- inferred equivalent call
	local v = 10 ^ (p2 + decimalOffset)

	local v2
	if p3 == RoundingBehaviour.Truncate then
		v2 = math.modf(p * v)
	else
		v2 = math.floor(p * v + 0.5)
	end

	return v2 / v
end

local function addGroupDelimiters(p, groupDelimiter)
	local groupDelimiters = p
	local replacement = string.format("%%1%s%%2", groupDelimiter)
	repeat
		local replaced, count = string.gsub(groupDelimiters, "^(-?%d+)(%d%d%d)", replacement)
		groupDelimiters = replaced
	until count == 0

	return groupDelimiters
end

local function findDenominationEntry(list, value: number, p)
	local denominationEntry = list[1]
	local v = math.abs(value)
	for i = #list, 2, -1 do
		local item = list[i]

		local v2 = if p == RoundingBehaviour.Truncate then item[1] else item[1] - list[i - 1][1] / 2

		if v2 <= v then
			denominationEntry = item
			break
		end
	end
	return denominationEntry
end

local NumberLocalization = {}

function NumberLocalization.localize(p, key)
	if p == 0 then
		return "0"
	end

	local v = dict[key]
	if not v then
		v = dict["en-us"]

		Logger:warning(
			string.format(
				"Warning: Locale not found: '%s', reverting to '%s' instead.",
				tostring(key),
				"en-us"
			)
		)
	end

	if v.groupDelimiter then
		return addGroupDelimiters(p, v.groupDelimiter)
	end

	return p
end

function NumberLocalization.abbreviate(p, key, p2, p3)
	if p == 0 then
		return "0"
	end

	if p2 == nil then
		p2 = RoundingBehaviour.RoundToClosest
	end

	if game:GetFastFlag("AllowNumberLocalizationSigFigParam") then
		if p3 == nil then
			p3 = 3
		end
	else
		p3 = 3
	end

	local v = dict[key]
	if not v then
		v = dict["en-us"]

		Logger:warning(
			string.format(
				"Warning: Locale not found: '%s', reverting to '%s' instead.",
				tostring(key),
				"en-us"
			)
		)
	end

	local denominationEntry = findDenominationEntry(v, p, p2)
	local entry = denominationEntry[1]
	local entry2 = denominationEntry[2]

	local result = roundToSignificantDigits(p / entry, p3, p2) -- inferred equivalent call

	local v2
	if p2 == RoundingBehaviour.Truncate then
		v2 = math.modf(result * 10) / 10
	else
		v2 = math.floor(result * 10 + 0.5) / 10
	end

	local text = tostring(v2)
	local decimalPointIndex = findDecimalPointIndex(text) -- inferred equivalent call
	local text2 = string.sub(text, 1, decimalPointIndex - 1)
	local text3 = string.sub(text, decimalPointIndex + 1, #text)

	if v.groupDelimiter then
		text2 = addGroupDelimiters(text2, v.groupDelimiter)
	end

	if #text3 > 0 then
		return text2 .. v.decimalSeparator .. text3 .. entry2
	end
	return text2 .. entry2
end

function NumberLocalization.localizeDecimal(value: number, key, p)
	if value == 0 then
		return "0"
	end

	if p == nil then
		p = 2
	end

	local v = dict[key]
	if not v then
		v = dict["en-us"]

		Logger:warning(
			string.format(
				"Warning: Locale not found: '%s', reverting to '%s' instead.",
				tostring(key),
				"en-us"
			)
		)
	end

	local v2 = 10 ^ p
	local ratio = math.floor(math.abs(value) * v2 + 0.5) / v2

	local text = value < 0 and ratio ~= 0 and "-" or ""

	local text2 = string.format(string.format("%%.%df", p), ratio)
	local decimalPointIndex = findDecimalPointIndex(text2) -- inferred equivalent call
	local text3 = string.sub(text2, 1, decimalPointIndex - 1)
	local text4 = string.sub(text2, decimalPointIndex + 1, #text2)

	if v.groupDelimiter then
		text3 = addGroupDelimiters(text3, v.groupDelimiter)
	end

	text4 = string.gsub(text4, "0+$", "")

	if #text4 > 0 then
		return text .. text3 .. v.decimalSeparator .. text4
	end
	return text .. text3
end

function NumberLocalization.abbreviateDecimal(p, key, p2)
	local denominationEntry = findDenominationEntry(dict[key] or dict["en-us"], p, RoundingBehaviour.RoundToClosest)
	return NumberLocalization.localizeDecimal(p / denominationEntry[1], key, p2) .. denominationEntry[2]
end

NumberLocalization.logger = Logger

return NumberLocalization