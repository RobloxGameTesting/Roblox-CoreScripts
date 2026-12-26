local LocalizationService = game:GetService("LocalizationService")
local GuiService = game:GetService("GuiService")

local parent = script.Parent
local Constants = require(parent.Constants)
local GeneratedTranslations = require(parent.GeneratedTranslations)

local function createUIBloxLocalizationTable(parent) -- 1 equivalent call inferred from this helper
	if GuiService:FindFirstChild(Constants.LOCALIZATION_TABLE_NAME) then
		return
	end

	local localizationTable = Instance.new("LocalizationTable")
	localizationTable.Name = Constants.LOCALIZATION_TABLE_NAME
	localizationTable.Archivable = false
	localizationTable.SourceLocaleId = "en-us"
	localizationTable:SetEntries(GeneratedTranslations)
	localizationTable.Parent = parent
end

createUIBloxLocalizationTable(GuiService) -- inferred equivalent call

local translator = GuiService.UIBloxLocalization:GetTranslator("en-us")

local translators = {}

local function getTranslatorForLocale(key) -- 2 equivalent calls inferred from this helper
	local translator = translators[key]
	if translator then
		return translator
	end

	local translator2 = GuiService.UIBloxLocalization:GetTranslator(key)
	translators[key] = translator2

	return translator2
end

local function getTranslator() -- 1 equivalent call inferred from this helper
	return getTranslatorForLocale(LocalizationService.RobloxLocaleId) -- inferred equivalent call
end

local function formatByKeyWithFallback(p, p2, translator2)
	local success, result = pcall(function()
		return translator2:FormatByKey(p, p2)
	end)

	if success then
		return result
	elseif translator2.LocaleId == "zh-cjv" then
		return ""
	end
	return translator:FormatByKey(p, p2)
end

local Translator = {}

function Translator:FormatByKey(p, p2)
	return formatByKeyWithFallback(p, p2, getTranslator()) -- inferred equivalent call
end

function Translator:FormatByKeyForLocale(p, p2, p3)
	return formatByKeyWithFallback(p, p3, getTranslatorForLocale(p2)) -- inferred equivalent call
end

return Translator