local CommonMark = script:FindFirstAncestor("CommonMark")
local UrlSanitizer = require(CommonMark.renderer.html.UrlSanitizer)

local byte, gsub, lower, sub = string.byte, string.gsub, string.lower, string.sub

local DefaultUrlSanitizer = {}
DefaultUrlSanitizer.__index = DefaultUrlSanitizer

function DefaultUrlSanitizer.new()
	return DefaultUrlSanitizer.newCollection({ "http", "https", "mailto", "data" })
end

function DefaultUrlSanitizer.newCollection(list)
	local protocols = {}
	for _, item in ipairs(list) do
		protocols[item] = true
	end
	return setmetatable({ _protocols = protocols }, DefaultUrlSanitizer)
end

function DefaultUrlSanitizer:sanitizeLinkUrl(text: string)
	text = self:stripHtmlSpaces(text)

	for i = 0, #text - 1 do
		local byte2 = byte(text, i + 1)
		if byte2 == 47 or byte2 == 35 or byte2 == 63 then
			break
		end

		if byte2 == 58 then
			local text2 = gsub(lower((sub(text, 1, i))), "K", "k")
			if self._protocols[text2] then
				break
			end
			return ""
		end
	end

	return text
end

function DefaultUrlSanitizer:sanitizeImageUrl(text: string)
	return self:sanitizeLinkUrl(text)
end

function DefaultUrlSanitizer:stripHtmlSpaces(text: string): string
	local count, count2 = 0, #text
	while count < count2 and self:isHtmlSpace(byte(text, count2 - 1 + 1)) do
		count2 -= 1
	end
	while count < count2 and self:isHtmlSpace(byte(text, count + 1)) do
		count += 1
	end
	if count == 0 and count2 == #text then
		return text
	end
	return (sub(text, count + 1, count2))
end

function DefaultUrlSanitizer:isHtmlSpace(byte: number): boolean
	return byte == 32 or byte == 9 or byte == 10 or byte == 12 or byte == 13
end

return DefaultUrlSanitizer