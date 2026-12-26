local Package = script.Parent.Parent

local ItemType = require(Package.Enums.ItemType)
local PurchaseError = require(Package.Enums.PurchaseError)
local Symbol = require(Package.Symbols.Symbol)

local KeyMappings = require(script.Parent.KeyMappings)

local _ = {
	["en-us"] = ",",
	["en-gb"] = ",",
	["es-mx"] = ",",
	["es-es"] = ".",
	["fr-fr"] = " ",
	["de-de"] = " ",
	["pt-br"] = ".",
	["zh-cn"] = ",",
	["zh-cjv"] = ",",
	["zh-tw"] = ",",
	["ko-kr"] = ",",
	["ja-jp"] = ",",
	["it-it"] = " ",
	["ru-ru"] = ".",
	["id-id"] = ".",
	["vi-vn"] = ".",
	["th-th"] = ",",
	["tr-tr"] = ".",
}

local FormattedParam = Symbol.named("FormattedParam")

local function isFormattedParam(p): boolean
	return typeof(p) == "table" and p[FormattedParam] == true
end

local function createFormattedParam(format)
	return {
		[FormattedParam] = true,
		format = format,
	}
end

local function getLocalizedString(p, key)
	local translations = p.translations
	local fallbackTranslations = p.fallbackTranslations

	if fallbackTranslations ~= nil and translations[key] == nil then
		return fallbackTranslations[key]
	end

	return translations[key]
end

local function addGroupDelimiters(text, p)
	local replacement = string.format("%%1%s%%2", p)

	repeat
		local count
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", replacement)
	until count == 0

	return text
end

local LocalizationService = {}

function LocalizationService.getKeyFromItemType(value)
	assert(
		ItemType.isMember(value) or typeof(value) == "number" or typeof(value) == "string",
		"provided item type " .. tostring(value) .. " must be a number, string, or ItemType enum"
	)

	return value == ItemType.Bundle and "CoreScripts.PurchasePrompt.ItemType.Bundle"
		or KeyMappings.AssetTypeById[tostring(value)]
end

function LocalizationService.getErrorKey(key)
	assert(
		PurchaseError.isMember(key),
		"provided value " .. tostring(key) .. " is not a member of PurchaseError enum"
	)

	return KeyMappings.PurchaseErrorKey[key]
end

return LocalizationService