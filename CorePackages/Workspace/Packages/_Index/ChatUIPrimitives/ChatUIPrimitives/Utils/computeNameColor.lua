local colors = {
	Color3.new(253 / 255, 41 / 255, 67 / 255),
	Color3.new(1 / 255, 162 / 255, 1),
	Color3.new(2 / 255, 184 / 255, 87 / 255),
	BrickColor.new("Alder").Color,
	BrickColor.new("Bright orange").Color,
	BrickColor.new("Bright yellow").Color,
	BrickColor.new("Light reddish violet").Color,
	BrickColor.new("Brick yellow").Color,
}

local function HashNameToColor(text: string)
	local sum = 0
	for i = 1, #text do
		local byte = string.byte(string.sub(text, i, i))
		local v = #text - i + 1
		if #text % 2 == 1 then
			v -= 1
		end
		if v % 4 >= 2 then
			byte = -byte
		end
		sum += byte
	end
	return sum
end

local function computeNameColor(text: string)
	return colors[(HashNameToColor(text) + 0) % #colors + 1]
end

return computeNameColor