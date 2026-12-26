local function toId(value)
	if typeof(value) == "number" then
		if value > 0 and value == math.floor(value) and value < 9007199254740992 then
			return string.format("%d", value)
		end
		return nil
	elseif typeof(value) == "string" then
		return if string.match(value, "^[1-9]%d*$") then value else nil
	end
	return nil
end

return toId