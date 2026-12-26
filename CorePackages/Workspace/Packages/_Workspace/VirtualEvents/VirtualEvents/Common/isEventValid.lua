local function isEventValid(data): boolean
	if data.title == nil then
		return false
	elseif data.imageUrl == nil then
		return false
	elseif data.pagePath == nil then
		return false
	end
	return true
end

return isEventValid