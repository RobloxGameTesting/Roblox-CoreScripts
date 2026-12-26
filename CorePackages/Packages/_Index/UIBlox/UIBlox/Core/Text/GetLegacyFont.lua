local parent = script.Parent.Parent.Parent
local Constants = require(parent.App.Style.Constants)

local enumItemsByFaceKey = {}
local family = Font.fromEnum(Enum.Font.Cartoon).Family
local ComicNeueFontFamily = Constants.ComicNeueFontFamily

local function getFaceKey(data): string -- 2 equivalent calls inferred from this helper
	return `{data.Family}|{data.Weight.Value}|{data.Style.Value}`
end

for _, enumItem in Enum.Font:GetEnumItems() do
	if enumItem ~= Enum.Font.Unknown then
		local success, result = pcall(Font.fromEnum, enumItem)
		if success then
			enumItemsByFaceKey[getFaceKey(result)] = enumItem -- inferred equivalent call
		end
	end
end

local function getBuilderSansFallback(weight)
	if weight.Value >= Enum.FontWeight.ExtraBold.Value then
		return Enum.Font.BuilderSansExtraBold
	elseif weight.Value >= Enum.FontWeight.SemiBold.Value then
		return Enum.Font.BuilderSansBold
	elseif weight.Value >= Enum.FontWeight.Medium.Value then
		return Enum.Font.BuilderSansMedium
	end
	return Enum.Font.BuilderSans
end

local function getComicNeueFallback(font) -- 1 equivalent call inferred from this helper
	if font.Family == ComicNeueFontFamily or font.Family == family then
		return Enum.Font.Cartoon
	end
	return nil
end

local function getLegacyFont(font)
	if typeof(font) == "EnumItem" then
		if font == Enum.Font.Unknown then
			return nil, false
		end
		return font, false
	end

	local enumItem = enumItemsByFaceKey[getFaceKey(font)] -- inferred equivalent call
	if enumItem then
		return enumItem, false
	end
	local comicNeueFallback = getComicNeueFallback(font) -- inferred equivalent call
	if comicNeueFallback then
		return comicNeueFallback, true
	end

	return getBuilderSansFallback(font.Weight), true
end

return getLegacyFont