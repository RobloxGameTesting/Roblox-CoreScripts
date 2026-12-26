local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Enums = require(WhatsNew.Enums)
local Types = require(WhatsNew.Types)
local Localization = require(parent.InExperienceLocales).Localization
local ScopeActions = require(script.Parent.ScopeActions)
local validateRegistry = require(script.Parent.validateRegistry)
local buildTourTips = require(script.Parent.buildTourTips)

local LocalizationService = game:GetService("LocalizationService")

local function makeRootTourKey(screenScopeId: string, tourType): string -- 1 equivalent call inferred from this helper
	return `{screenScopeId}:{tourType}`
end

local function collectScreenScopeIds(scopeTours)
	local screenScopeIds = {}
	for screenScopeId, scopeTour in scopeTours do
		if scopeTour.parentScopeId == nil then
			table.insert(screenScopeIds, screenScopeId)
		end
	end
	table.sort(screenScopeIds)
	return screenScopeIds
end

local function getRegistryEntries(p, tourType) -- 1 equivalent call inferred from this helper
	if tourType == Enums.TourType.WhatsNew then
		return p.whatsNew
	end
	return p.onboarding
end

local function assertValidationPassed(p, options)
	local result = validateRegistry(p, {
		scopeActions = if options then options.scopeActions else nil,
	})
	assert(#result.errors == 0, `loadWhatsNewRegistry validation failed: {table.concat(result.errors, "; ")}`)
end

local function localizeOptional(localization, kind: string?) -- 4 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return kind
	end
	return localization:Format(kind)
end

local function localizeRegistry(Updates)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	local scopeTours = {}
	for k, scopeTour in Updates.scopeTours do
		local clone = table.clone(scopeTour)
		clone.onboardingTitle = localizeOptional(localization, scopeTour.onboardingTitle) -- inferred equivalent call
		clone.onboardingText = localizeOptional(localization, scopeTour.onboardingText) -- inferred equivalent call
		clone.updatesTitle = localizeOptional(localization, scopeTour.updatesTitle) -- inferred equivalent call
		clone.updatesText = localizeOptional(localization, scopeTour.updatesText) -- inferred equivalent call
		scopeTours[k] = clone
	end

	local function localizeEntries(items)
		local clones = {}
		for k, item in items do
			local clone = table.clone(item)
			clone.title = localization:Format(item.title)
			clone.text = localization:Format(item.text)
			clones[k] = clone
		end
		return clones
	end

	return {
		constants = Updates.constants,
		scopeTours = scopeTours,
		whatsNew = localizeEntries(Updates.whatsNew),
		onboarding = localizeEntries(Updates.onboarding),
	}
end

local function loadWhatsNewRegistry(p, registry, options)
	local options2 = options or {}
	assertValidationPassed(p, options2)

	local whatsNewRegistry = {}
	local screenScopeIds = collectScreenScopeIds(p.scopeTours)

	for _, screenScopeId in screenScopeIds do
		for _, tourType in Enums.TourTypeList do
			local tourTips = buildTourTips(p, registry, screenScopeId, tourType, getRegistryEntries(p, tourType), nil) -- inferred equivalent call
			whatsNewRegistry[makeRootTourKey(screenScopeId, tourType)] = { -- inferred equivalent call
				screenScopeId = screenScopeId,
				tourType = tourType,
				scopeTree = tourTips.scope,
				globalTotalSteps = tourTips.globalTotalSteps,
				truncated = tourTips.truncated,
			}
		end
	end

	return whatsNewRegistry
end

local function loadBundledRegistry(p, options)
	local Updates = require(script.Parent.Updates)
	return loadWhatsNewRegistry(localizeRegistry(Updates), p, options)
end

return {
	loadWhatsNewRegistry = loadWhatsNewRegistry,
	loadBundledRegistry = loadBundledRegistry,
	makeRootTourKey = makeRootTourKey,
}