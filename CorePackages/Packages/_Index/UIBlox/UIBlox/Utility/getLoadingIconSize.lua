local parent = script.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local IconSize = Foundation.Enums.IconSize

local function getLoadingIconSize(udim: UDim2?, p)
	if udim == nil then
		return nil
	end

	local offset = udim.Y.Offset

	if udim.Y.Scale > 0 and offset <= 0 then
		return IconSize.Large
	end

	local list = {
		{ IconSize.XSmall, p.Size.Size_200 },
		{ IconSize.Small, p.Size.Size_400 },
		{ IconSize.Medium, p.Size.Size_900 },
		{ IconSize.Large, p.Size.Size_1200 },
	}

	local entry = list[1][1]
	local v = math.abs(offset - list[1][2])

	for i = 2, #list do
		local difference = math.abs(offset - list[i][2])
		if difference < v then
			entry = list[i][1]
			v = difference
		end
	end

	return entry
end

return getLoadingIconSize