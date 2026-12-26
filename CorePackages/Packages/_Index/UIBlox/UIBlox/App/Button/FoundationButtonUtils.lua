local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Foundation = require(parent4.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local GetTextSize = require(core.Text.GetTextSize)

local BuilderIcons = require(parent4.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local ButtonType = require(parent.Enum.ButtonType)
local StandardButtonSize = require(core.Button.Enum.StandardButtonSize)

local ImagesInverse = require(parent2.ImageSet.ImagesInverse)

local buttonMapping = {
	[ButtonType.Alert] = ButtonVariant.Alert,
	[ButtonType.PrimaryContextual] = ButtonVariant.Emphasis,
	[ButtonType.PrimarySystem] = ButtonVariant.SubEmphasis,
	[ButtonType.Secondary] = ButtonVariant.Subtle,
}

local sizeMapping = {
	[StandardButtonSize.Regular] = InputSize.Large,
	[StandardButtonSize.Small] = InputSize.Small,
	[StandardButtonSize.XSmall] = InputSize.XSmall,
}

local dict = {
	[StandardButtonSize.Regular] = false,
	[StandardButtonSize.Small] = false,
	[StandardButtonSize.XSmall] = true,
}

local dict2 = {
	[InputSize.XSmall] = { padding = "Small", typography = "Small", height = "Size_600" },
	[InputSize.Small] = { padding = "Small", typography = "Small", height = "Size_800" },
	[InputSize.Medium] = { padding = "Medium", typography = "Medium", height = "Size_1000" },
	[InputSize.Large] = { padding = "Medium", typography = "Large", height = "Size_1200" },
}

local vector2 = Vector2.new(10000, 10000)

local function findIcon(guiObject)
	if not guiObject then
		return nil
	end

	local v = guiObject.Image and uiblox[guiObject.Image] ~= nil

	local v2 = if v then guiObject.Image else ImagesInverse[guiObject]
	if v2 == nil then
		warn("Icon not found")
	end
	return v2
end

local function getSizeMapping(key, udim: UDim2?, p)
	if key then
		return sizeMapping[key]
	elseif udim then
		if udim.Y.Offset >= p.Size.Size_1200 then
			return InputSize.Large
		elseif udim.Y.Scale > 0 then
			return InputSize.Medium
		elseif udim.Y.Offset >= p.Size.Size_1000 then
			return InputSize.Medium
		elseif udim.Y.Offset >= p.Size.Size_800 then
			return InputSize.Small
		end
		return InputSize.XSmall
	end

	return nil
end

local function getWidth(key: string?, udim: UDim2?, flag: boolean?)
	if key then
		local entry = dict[key]
		if flag == nil then
			flag = entry
		end

		if flag then
			return nil
		end

		return UDim.new(1, 0)
	elseif udim then
		return udim.X
	elseif flag then
		return nil
	end
	return UDim.new(1, 0)
end

local function getMaxWidth(p: string?, p2: number?): number?
	if p == nil then
		return nil
	end

	return if p2 == nil then 640 else p2
end

local function getFitContentSize(p: string, key: string?, props): Vector2?
	local key2 = if key then sizeMapping[key] else nil
	local v = if key2 then dict2[key2] else nil
	if not v then
		return nil
	end

	local entry = props.Typography["Label" .. v.typography]
	local x = GetTextSize(p, entry.FontSize, entry.Font, vector2).X

	return Vector2.new(math.ceil(x) + props.Padding[v.padding] * 2, props.Size[v.height])
end

local function getTestId(text: string?)
	if not text or #text == 0 then
		return nil
	end

	return text:match("data%-testid=([^%s]+)")
end

return {
	buttonMapping = buttonMapping,
	sizeMapping = sizeMapping,
	findIcon = findIcon,
	getSizeMapping = getSizeMapping,
	getWidth = getWidth,
	getMaxWidth = getMaxWidth,
	getFitContentSize = getFitContentSize,
	getTestId = getTestId,
}