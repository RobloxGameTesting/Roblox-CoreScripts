local AppsFlyerUtil = {}

function AppsFlyerUtil.replaceNewlines(text, value: string?): (string, number)
	value = value or " "

	return text:gsub("\r\n", value)
		:gsub("\r", value)
		:gsub("\n", value)
end

function AppsFlyerUtil.truncateLength(text, value: number?)
	value = value or 140

	if value >= text:len() then
		return text
	end

	local text2 = ""
	local result = ("..."):len()

	for k, last in utf8.graphemes(text) do
		local text3 = text:sub(k, last)

		if value < text2:len() + text3:len() + result then
			break
		end
		text2 ..= text3
	end

	local replaced, count = text2:gsub("%s+%S-$", "...", 1)

	return if count > 0 then replaced else text2 .. "..."
end

function AppsFlyerUtil.sanitizeDescription(value)
	value = AppsFlyerUtil.replaceNewlines(value)
	value = AppsFlyerUtil.truncateLength(value)

	return value
end

return AppsFlyerUtil