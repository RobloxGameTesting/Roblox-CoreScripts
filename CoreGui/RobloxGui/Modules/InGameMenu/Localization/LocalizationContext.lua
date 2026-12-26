local function getBaseLanguage(text) -- 2 equivalent calls inferred from this helper
	return text:match("^(%w+)[-_]")
end

local LocalizationContext = {}
LocalizationContext.__index = LocalizationContext

function LocalizationContext.new(translations)
	local self = { _translations = translations }

	setmetatable(self, LocalizationContext)

	return self
end

function LocalizationContext:addTranslations(translations)
	self._translations = translations
end

function LocalizationContext.getRelevantLanguages(relevantLanguage)
	local relevantLanguages = {}

	table.insert(relevantLanguages, relevantLanguage)
	local baseLanguage = getBaseLanguage(relevantLanguage) -- inferred equivalent call
	if baseLanguage then
		table.insert(relevantLanguages, baseLanguage)
	end

	table.insert(relevantLanguages, "en-us")
	return relevantLanguages
end

function LocalizationContext:_getSourceString(key, key2)
	local translation = self._translations[key]

	if not translation then
		return nil
	end

	return translation[key2]
end

function LocalizationContext:getString(text, p, p2)
	local sourceString = self:_getSourceString(text, p)
	local baseLanguage = getBaseLanguage(text) -- inferred equivalent call

	local sourceString2
	if baseLanguage then
		sourceString2 = self:_getSourceString(baseLanguage, p)
	end

	local sourceString3 = self:_getSourceString("en-us", p)
	local v = sourceString or sourceString2 or sourceString3
	if not v then
		local message = ("Couldn't find value for translation key %q!\nTried these languages: %s, %s, %s"):format(
			p,
			text,
			baseLanguage,
			"en-us"
		)
		error(message, 2)
	end

	if p2 then
		return (v:gsub("{(.-)}", p2))
	end
	return v
end

return LocalizationContext