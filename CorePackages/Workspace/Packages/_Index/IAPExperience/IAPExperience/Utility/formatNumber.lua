local dict = {
	["en-us"] = ",",
	["en-gb"] = ",",
	["es-mx"] = ",",
	["es-es"] = ".",
	["fr-fr"] = " ",
	["de-de"] = " ",
	["pt-br"] = ".",
	["zh-cn"] = ",",
	["zh-cjv"] = ",",
	["zh-tw"] = ",",
	["ko-kr"] = ",",
	["ja-jp"] = ",",
	["it-it"] = " ",
	["ru-ru"] = ".",
	["id-id"] = ".",
	["vi-vn"] = ".",
	["th-th"] = ",",
	["tr-tr"] = ".",
}

local function addGroupDelimiters(text: string, p: string)
	local replacement = string.format("%%1%s%%2", p)

	repeat
		local count
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", replacement)
	until count == 0

	return text
end

return function(key: string, p: number)
	return addGroupDelimiters(p, dict[key] or ",")
end