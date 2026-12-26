local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Cryo = require(parent5.Cryo)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Constants = require(parent2.Constants)
local StyleTypes = require(parent2.StyleTypes)

local _ = {
	BASE_SIZE = 16,
	FACTOR = 1.26,
}

local function getOverrideFontFace(font, fontFace) -- 1 equivalent call inferred from this helper
	if typeof(font) == "Font" then
		return font
	elseif font == Enum.Font.Cartoon then
		return Font.new(Constants.ComicNeueFontFamily, fontFace.Weight, fontFace.Style)
	end
	return Font.fromEnum(font)
end

local FontLoader = {}
FontLoader.__index = FontLoader

function FontLoader.new(tokens)
	local self = { _tokens = tokens }
	setmetatable(self, FontLoader)
	return self
end

function FontLoader:loadFont(font)
	local tokens = self._tokens

	local data = {
		BaseSize = 20.16,
		HeadingLarge = {
			Font = Enum.Font.BuilderSansBold,
			FontFace = normalizeFontFace(tokens.Typography.HeadingLarge.Font),
			RelativeSize = tokens.Size.Size_700 / 16,
			RelativeMinSize = tokens.Size.Size_600 / 16,
		},
		HeadingSmall = {
			Font = Enum.Font.BuilderSansBold,
			FontFace = normalizeFontFace(tokens.Typography.HeadingSmall.Font),
			RelativeSize = tokens.Size.Size_500 / 16,
			RelativeMinSize = tokens.Size.Size_400 / 16,
		},
		TitleLarge = {
			Font = Enum.Font.BuilderSansBold,
			FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
			RelativeSize = tokens.Size.Size_400 / 16,
			RelativeMinSize = tokens.Size.Size_300 / 16,
		},
		BodyLarge = {
			Font = Enum.Font.BuilderSans,
			FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
			RelativeSize = tokens.Size.Size_400 / 16,
			RelativeMinSize = tokens.Size.Size_300 / 16,
		},
		CaptionLarge = {
			Font = Enum.Font.BuilderSansMedium,
			FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
			RelativeSize = tokens.Size.Size_300 / 16,
			RelativeMinSize = tokens.Size.Size_200 / 16,
		},
		BodySmall = {
			Font = Enum.Font.BuilderSans,
			FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
			RelativeSize = tokens.Size.Size_300 / 16,
			RelativeMinSize = tokens.Size.Size_200 / 16,
		},
		CaptionSmall = {
			Font = Enum.Font.BuilderSansMedium,
			FontFace = normalizeFontFace(tokens.Typography.CaptionSmall.Font),
			RelativeSize = tokens.Size.Size_250 / 16,
			RelativeMinSize = tokens.Size.Size_200 / 16,
		},
	}

	if font ~= nil then
		for _, v in data do
			if type(v) == "table" and v.Font ~= nil then
				v.Font = font
				v.FontFace = getOverrideFontFace(font, v.FontFace) -- inferred equivalent call
			end
		end
	end

	local mappedLegacyFont = self:mapLegacyFont(data, 16)
	return Cryo.Dictionary.join(mappedLegacyFont, data)
end

function FontLoader:mapLegacyFont(data, _)
	return {
		Title = data.HeadingLarge,
		Header1 = data.HeadingSmall,
		Header2 = data.TitleLarge,
		SubHeader1 = data.TitleLarge,
		Body = data.BodyLarge,
		CaptionHeader = data.CaptionLarge,
		CaptionSubHeader = data.CaptionLarge,
		CaptionBody = data.BodySmall,
		Footer = data.CaptionSmall,
	}
end

return FontLoader