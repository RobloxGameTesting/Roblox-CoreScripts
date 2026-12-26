local function parseCompressQualitySteps(text: string)
	local list = {}
	for _, text2 in string.split(text, ",") do
		local result = string.match(text2, "^%s*(%d+)%s*$")
		local v = if result ~= nil then tonumber(result) else nil
		if v == nil or v < 1 or v > 100 or #list > 0 and v >= list[#list] then
			return nil
		end
		table.insert(list, v)
	end
	return if #list <= 6 then list else nil
end

return parseCompressQualitySteps