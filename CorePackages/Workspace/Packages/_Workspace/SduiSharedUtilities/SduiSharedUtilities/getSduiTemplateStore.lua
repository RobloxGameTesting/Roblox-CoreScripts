local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local Cryo = require(parent.Cryo)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local function createSduiTemplateStore()
	local v = {}

	local dict = {}
	local localizedLiterals = {}

	local function getTemplate(key: string)
		return v[key]
	end

	local function addTemplates(p)
		v = Cryo.Dictionary.join(v, p)
	end

	local function recordSurfaceTemplates(key: string, items)
		if items == nil then
			return
		end
		local v = dict[key]
		if v == nil then
			v = {}
			dict[key] = v
		end
		for k, item in items do
			v[k] = item
		end
	end

	local function getCachedRobloxComponentToTemplateId(key: string)
		local entry = dict[key]
		if entry == nil then
			return {}
		end
		return entry
	end

	local function getTemplateForRobloxComponent(a: string, b: string)
		local entry = dict[a]
		if entry == nil then
			return nil
		end
		local entry2 = entry[b]
		if entry2 == nil then
			return nil
		end
		return v[entry2]
	end

	local function getSurfaceTemplateMaps(key: string)
		local result = {}
		local result2 = {}
		local keys = dict[key]
		if keys == nil then
			return result, result2
		end
		for k, key2 in keys do
			local entry = v[key2]
			if entry then
				result2[k] = entry
				result[key2] = entry
			end
		end
		return result, result2
	end

	local function addLocalizedLiterals(localizedLiterals2)
		localizedLiterals = localizedLiterals or {}
		assert(localizedLiterals, "localizedLiterals is nil")
		for k, localizedLiteral in localizedLiterals2 do
			localizedLiterals[k] = localizedLiteral
		end
	end

	local function getLocalizedLiterals()
		return localizedLiterals or {}
	end

	local function clear()
		v = {}
		dict = {}
		localizedLiterals = {}
	end

	return {
		getTemplate = getTemplate,
		addTemplates = addTemplates,
		recordSurfaceTemplates = recordSurfaceTemplates,
		getCachedRobloxComponentToTemplateId = getCachedRobloxComponentToTemplateId,
		getTemplateForRobloxComponent = getTemplateForRobloxComponent,
		getSurfaceTemplateMaps = getSurfaceTemplateMaps,
		addLocalizedLiterals = addLocalizedLiterals,
		getLocalizedLiterals = getLocalizedLiterals,
		clear = clear,
	}
end

local sduiTemplateStore

local function getSduiTemplateStore()
	if sduiTemplateStore == nil then
		sduiTemplateStore = createSduiTemplateStore()
	end
	return sduiTemplateStore
end

return getSduiTemplateStore