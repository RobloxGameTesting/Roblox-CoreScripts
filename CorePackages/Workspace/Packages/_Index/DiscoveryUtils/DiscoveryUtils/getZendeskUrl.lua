local dict = {
	["zh-cn"] = "zh-cn",
	zh_cn = "zh-cn",
	["zh-cjv"] = "zh-cn",
	zh_cjv = "zh-cn",
	["zh-hans"] = "zh-cn",
	zh_hans = "zh-cn",
	["zh-tw"] = "zh-tw",
	zh_tw = "zh-tw",
	["zh-hant"] = "zh-tw",
	zh_hant = "zh-tw",
	["en-us"] = "en-us",
	en_us = "en-us",
	en = "en-us",
	["en-gb"] = "en-gb",
	en_gb = "en-gb",
	["fr-ca"] = "fr-ca",
	fr_ca = "fr-ca",
	nb = "no",
	["nb-no"] = "no",
	nb_no = "no",
}

local function fn(text: string)
	if dict[text] then
		return dict[text]
	end

	local list = {}
	for match in text:gmatch("([^%-_]+)") do
		table.insert(list, match)
	end

	if list[1] then
		return list[1]
	end

	return "en-us"
end

local function fn2(text: string?): boolean? -- 1 equivalent call inferred from this helper
	return text and string.match(text, "^[%w%-_]+$") ~= nil
end

local function fn3(text: string?): boolean? -- 1 equivalent call inferred from this helper
	return text and string.match(text, "^[a-zA-Z0-9]+$") ~= nil
end

local function getZendeskUrl(value: string?, text: string?, text2: string?): string
	value = value or "https://en.help.roblox.com/hc"
	local v = if fn2(text) then fn(text) else "en-us" -- inferred equivalent call
	local text3 = if fn3(text2) then `articles/{text2}` else "" -- inferred equivalent call

	return `{value}/{v}/{text3}`
end

return getZendeskUrl