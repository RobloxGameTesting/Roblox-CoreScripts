local function getScoreValue(value)
	if typeof(value) == "boolean" then
		if value then
			return 1
		end
		return 0
	end

	return value
end

return getScoreValue