local function toRect(value)
	local typeName = typeof(value)
	if typeName == "Rect" then
		return value
	elseif typeName == "Instance" then
		return Rect.new(value.AbsolutePosition, value.AbsolutePosition + value.AbsoluteSize)
	end
end

return toRect