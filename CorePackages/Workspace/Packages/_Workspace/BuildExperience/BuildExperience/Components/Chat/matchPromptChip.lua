local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)

local patterns = { "‘", "’" }

local patterns2 = {
	"。",
	"、",
	"，",
	"！",
	"？",
	"：",
	"；",
	"「",
	"」",
	"『",
	"』",
	"（",
	"）",
	"…",
	"・",
	"“",
	"”",
	"„",
	"‚",
	"«",
	"»",
}

local patterns3 = {
	"–",
	"—",
	"¿",
	"¡",
	"،",
	"؛",
	"؟",
	"۔",
	"।",
	"॥",
	";",
	"·",
	"։",
}

local dict = {
	[376] = 255,
	[902] = 940,
	[904] = 941,
	[905] = 942,
	[906] = 943,
	[908] = 972,
	[910] = 973,
	[911] = 974,
}

local list = {
	{ 256, 303 },
	{ 306, 311 },
	{ 330, 375 },
	{ 1120, 1153 },
	{ 1162, 1215 },
	{ 1232, 1327 },
	{ 7840, 7929 },
}
local list2 = { { 313, 328 }, { 377, 382 }, { 1217, 1230 } }

local list3 = {
	{ 65, 90, 32 },
	{ 192, 214, 32 },
	{ 216, 222, 32 },
	{ 913, 929, 32 },
	{ 931, 937, 32 },
	{ 1024, 1039, 80 },
	{ 1040, 1071, 32 },
}

local function lowerCodepoint(key: number)
	local entry = dict[key]
	if entry ~= nil then
		return entry
	end
	for _, item in list3 do
		if key >= item[1] and key <= item[2] then
			return key + item[3]
		end
	end
	for _, item in list do
		if key >= item[1] and key <= item[2] then
			return if key % 2 == 0 then key + 1 else key
		end
	end
	for _, item in list2 do
		if key >= item[1] and key <= item[2] then
			return if key % 2 == 1 then key + 1 else key
		end
	end
	return key
end

local function lower(text: string) -- 1 equivalent call inferred from this helper
	local text2 = string.lower(text)

	local success, result = pcall(function(): string
		local list = {}
		for _, code in utf8.codes(text2) do
			table.insert(list, utf8.char(lowerCodepoint(code)))
		end
		return table.concat(list)
	end)
	return if success then result else text2
end

local function normalize(text: string)
	local text2 = lower(text) -- inferred equivalent call
	for _, pattern in patterns do
		text2 = string.gsub(text2, pattern, "'")
	end

	text2 = string.gsub(text2, "[%p]", function(kind: string): string
		if kind == "'" then
			return ""
		end
		return " "
	end)
	for _, pattern in patterns2 do
		text2 = string.gsub(text2, pattern, "")
	end
	for _, pattern in patterns3 do
		text2 = string.gsub(text2, pattern, " ")
	end
	text2 = string.gsub(text2, "%s+", " ")
	return (string.gsub(text2, "^ ?(.-) ?$", "%1"))
end

local function matchPromptChip(text: string, items)
	local result = normalize(text)
	if result == "" then
		return nil
	end
	for _, item in items do
		if normalize(item.value) == result then
			return item
		end
	end
	return nil
end

return matchPromptChip