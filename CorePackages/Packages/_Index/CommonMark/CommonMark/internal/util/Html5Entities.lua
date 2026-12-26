local CommonMark = script:FindFirstAncestor("CommonMark")
local HtmlEntities = require(CommonMark.internal.data.HtmlEntities)

local byte, find, sub = string.byte, string.find, string.sub

local function parseInt(text: string, p: number): number?
	local byte2 = byte(text, 1)
	local flag = byte2 == 45
	local text2 = if flag or byte2 == 43 then sub(text, 2) else text
	local pattern = p == 16 and "^[0-9A-Fa-f]+$" or "^[0-9]+$"
	if find(text2, pattern) == nil then
		return nil
	end
	local start = find(text2, "[^0]")
	local text3 = if start then sub(text2, start) else ""

	if #text3 > 10 then
		return nil
	end
	local v = tonumber(text3, p) or 0
	local v2 = if flag then -v else v
	if v2 < -2147483648 or v2 > 2147483647 then
		return nil
	end
	return v2
end

local Html5Entities = {}

function Html5Entities.entityToString(text: string)
	if byte(text, 1) ~= 38 or byte(text, #text) ~= 59 then
		return text
	end

	local text2 = sub(text, 2, #text - 1)
	if byte(text2, 1) == 35 then
		text2 = sub(text2, 2)
		local v = 10
		local byte2 = byte(text2, 1)
		if byte2 == 120 or byte2 == 88 then
			text2 = sub(text2, 2)
			v = 16
		end

		local int = parseInt(text2, v)
		if int == 0 then
			return "�"
		end

		if int == nil or int < 0 or int > 1114111 or int >= 55296 and int <= 57343 then
			return "�"
		end
		return utf8.char(int)
	end
	local htmlEntity = HtmlEntities[text2]
	if htmlEntity ~= nil then
		return htmlEntity
	end
	return text
end

return Html5Entities