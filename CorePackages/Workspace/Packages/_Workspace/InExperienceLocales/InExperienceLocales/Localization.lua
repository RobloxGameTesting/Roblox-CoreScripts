local InExperienceLocales = script:FindFirstAncestor("InExperienceLocales")
local parent = InExperienceLocales.Parent

local Localization = require(parent.Localization)
local LocalizationContext = Localization.LocalizationContext
local AppCommonLib = require(parent.AppCommonLib)

local Signal = AppCommonLib.Signal

local CoreGui = game:GetService("CoreGui")

local RobloxGui = CoreGui.RobloxGui
local Locales = RobloxGui.Modules.Common:FindFirstChild("Locales")

local function loadTables(locale: string)
	if not Locales then
		error("ERROR: Locales tables does not exist")
	end

	local relevantLanguages = LocalizationContext.getRelevantLanguages(locale)
	local modules = {}
	for _, childName in ipairs(relevantLanguages) do
		local locale2 = Locales:FindFirstChild(childName)
		if locale2 then
			modules[childName] = require(locale2)
		end
	end
	return modules
end

local Localization2 = {}
Localization2.__index = Localization2

function Localization2.new(locale: string)
	local self = {
		locale = locale,
		changed = Signal.new(),
		localizationContext = LocalizationContext.new(loadTables(locale)),
	}
	setmetatable(self, Localization2)
	return self
end

function Localization2:SetLocale(locale: string)
	self.locale = locale
	local tables = loadTables(locale)
	self.localizationContext:addTranslations(tables)
	self.changed:fire()
end

function Localization2:GetLocale()
	return self.locale
end

function Localization2:Format(p: string, p2)
	if not p then
		error("ERROR: NO STRING FOR KEY")
	end

	local str = self.localizationContext:getString(self.locale, p, p2)
	return str
end

return Localization2