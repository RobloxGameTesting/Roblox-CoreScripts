local function getArgs(text: string, items): string?
	for _, item in pairs(items) do
		local text2 = item .. " "
		local result = string.len(text2)

		if string.sub(text, 1, result):lower() == text2 then
			return string.sub(text, result + 1)
		end
	end

	return nil
end

return function(text: string, items)
	local args = getArgs(text, items)
	if args then
		local parts = string.split(args, " ")
		return parts[1]
	end

	return nil
end