local parent = script.Parent
local Package = script.Parent.Parent.Parent

local Wrappers = require(Package.Utility.Wrappers)
local LocalizationService = Wrappers.Services.LocalizationService

local Constants = require(parent.Constants)
local GeneratedTranslations = require(Package.Generated.Translations.GeneratedTranslations)
local devAssert = require(Package.Utility.devAssert)
local getMainGui = require(Package.Utility.getMainGui)
local mainGui = getMainGui()
devAssert(mainGui ~= nil, "MainGui not found")

local HttpService = game:GetService("HttpService")
local name = Constants.LOCALIZATION_TABLE_NAME .. HttpService:GenerateGUID(false)

local function createFoundationLocalizationTable(parent): Instance?
	local localizationTable = parent:FindFirstChild(name)
	if localizationTable ~= nil and localizationTable:IsA("LocalizationTable") then
		localizationTable:SetEntries(GeneratedTranslations)
		return localizationTable
	end

	local localizationTable2 = Instance.new("LocalizationTable")
	localizationTable2.Name = name
	localizationTable2.Archivable = false
	localizationTable2.SourceLocaleId = "en-us"
	localizationTable2:SetEntries(GeneratedTranslations)
	localizationTable2.Parent = parent
	return localizationTable2
end

local foundationLocalizationTable = createFoundationLocalizationTable(mainGui)

local translators = {}

local function getTranslatorForLocale(key)
	if foundationLocalizationTable == nil or foundationLocalizationTable.Parent == nil then
		foundationLocalizationTable = createFoundationLocalizationTable(mainGui)
		translators = {}
	end

	local translator = translators[key]
	if translator then
		return translator
	end

	local translator2 = mainGui:FindFirstChild(name):GetTranslator(key)

	translators[key] = translator2

	return translator2
end

local function getTranslator() -- 1 equivalent call inferred from this helper
	return getTranslatorForLocale(LocalizationService.RobloxLocaleId)
end

local function formatByKeyWithFallback(p, p2, translator)
	local success, result = pcall(function()
		return translator:FormatByKey(p, p2)
	end)

	if success then
		return result
	elseif translator.LocaleId == "zh-cjv" then
		return ""
	end
	return getTranslatorForLocale("en-us"):FormatByKey(p, p2)
end

local Translator = {}

function Translator:FormatByKey(p, p2)
	return formatByKeyWithFallback(p, p2, getTranslator()) -- inferred equivalent call
end

function Translator:FormatByKeyForLocale(p, p2, p3)
	return formatByKeyWithFallback(p, p3, getTranslatorForLocale(p2))
end

return Translator