local parent = script.Parent

local parent2 = parent.Parent
local parent3 = parent2.Parent
local StyleTypes = require(parent3.App.Style.StyleTypes)

local IconSize = require(parent.Enum.IconSize)

local dict = {
	[IconSize.Small] = 16,
	[IconSize.Medium] = 36,
	[IconSize.Large] = 48,
	[IconSize.XLarge] = 96,
	[IconSize.XXLarge] = 192,
}

return function(key: number, p)
	assert(IconSize.isEnumValue(key))
	if p ~= nil and p.Tokens ~= nil then
		if key == IconSize.Small then
			return p.Tokens.Size.Size_400
		elseif key == IconSize.Medium then
			return p.Tokens.Size.Size_900
		elseif key == IconSize.Large then
			return p.Tokens.Size.Size_1200
		elseif key == IconSize.XLarge then
			return p.Tokens.Size.Size_2400
		elseif key == IconSize.XXLarge then
			return 192
		end
		return nil
	end

	return dict[key]
end