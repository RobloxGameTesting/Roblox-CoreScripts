local function getTrackWidth(data, flag: boolean)
	if not data.isSides then
		return data.width
	end

	local width = data.width
	for _, accessory in data.accessories do
		local v = accessory.hasIcon and (flag or not accessory.hasText)
		local width2 = if v then data.iconWidth else accessory.textWidth
		if width2 == nil then
			return nil
		end
		width -= width2 + data.gap
	end
	return width
end

local function getDataSliderAccessoryForm(data): string
	local trackWidth = getTrackWidth(data, false)
	if trackWidth == nil or trackWidth >= data.textMinTrackWidth then
		return "Text"
	end

	local trackWidth2 = getTrackWidth(data, true)
	if trackWidth2 and trackWidth2 >= data.accessoryMinTrackWidth then
		return "Icon"
	end
	return "Hidden"
end

return getDataSliderAccessoryForm