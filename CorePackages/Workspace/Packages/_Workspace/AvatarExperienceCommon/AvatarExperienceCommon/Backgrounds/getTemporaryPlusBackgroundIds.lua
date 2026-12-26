local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local FStringAXPlusExclusiveBackgroundIds = require(parent.AvatarExperienceFlags).FStringAXPlusExclusiveBackgroundIds

local lastText
local v = table.freeze({})
local flag = false

local function isNumericId(text: string): boolean -- 1 equivalent call inferred from this helper
	return string.match(text, "^%d+$") ~= nil
end

local function getTemporaryPlusBackgroundIds()
	local text = FStringAXPlusExclusiveBackgroundIds()
	if text == lastText then
		return v, flag
	end

	lastText = text
	local text2 = string.gsub(text, "^%s*(.-)%s*$", "%1")
	if text2 == "" then
		flag = false
		v = table.freeze({})
		return v, flag
	end

	if string.find(text, "[;|]") ~= nil then
		flag = true
		v = table.freeze({})
		return v, flag
	end

	local set = {}
	for _, text3 in string.split(text, ",") do
		local text4 = string.gsub(text3, "^%s*(.-)%s*$", "%1")
		if text4 ~= "" then
			if not isNumericId(text4) then -- inferred equivalent call
				flag = true
				v = table.freeze({})
				return v, flag
			end
			set[text4] = true
		end
	end

	flag = false
	v = table.freeze(set)
	return v, flag
end

return getTemporaryPlusBackgroundIds