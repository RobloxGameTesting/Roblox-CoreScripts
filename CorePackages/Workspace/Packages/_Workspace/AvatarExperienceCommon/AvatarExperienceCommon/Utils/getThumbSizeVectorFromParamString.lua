local function getThumbSizeVectorFromParamString(text: string): Vector2?
	local parts = string.split(text, "&")
	if #parts == 2 then
		local result = string.match(parts[1], "%d[%d.]*")
		local result2 = string.match(parts[2], "%d[%d.]*")
		if result and result2 then
			return Vector2.new(tonumber(result), tonumber(result2))
		end
	end
	return nil
end

return getThumbSizeVectorFromParamString