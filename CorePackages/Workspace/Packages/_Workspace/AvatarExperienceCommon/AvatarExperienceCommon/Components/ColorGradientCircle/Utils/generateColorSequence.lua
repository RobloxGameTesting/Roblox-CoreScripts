local function deduplicateBodyColor3s(items)
	local result = {}
	local set = {}

	for _, item in items do
		local text = tostring(item)
		if not set[text] then
			table.insert(result, item)
			set[text] = true
		end
	end

	return result
end

local function generateColorSequence(items): ColorSequence
	local colors = deduplicateBodyColor3s(items)
	local len = #colors

	if len == 1 then
		local color = colors[1]
		return ColorSequence.new(color, color)
	end

	local colorSequenceKeypoints = {}

	local v = len - 1 + 1.6
	local v2 = 1 / v

	for i, color in colors do
		local time = if i == 1 then 0 elseif i == len then 1 else (i - 1 + 0.8) * v2

		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(time, color))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

return generateColorSequence