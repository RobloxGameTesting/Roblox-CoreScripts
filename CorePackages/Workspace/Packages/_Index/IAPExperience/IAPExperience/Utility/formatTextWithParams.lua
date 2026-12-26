local function formatTextWithParams(text: string, items)
	if items ~= nil then
		for k, item in pairs(items) do
			local pattern = ("{%s}"):format(k)
			text = string.gsub(text, pattern, function()
				return item
			end)
		end
	end
	return text
end

return formatTextWithParams