local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)
local normalizeScreenSizeForWire = require(parent.AvatarExperienceCommon).Utils.normalizeScreenSizeForWire
local sendAXCounterV2 = require(parent.AvatarExperienceAnalytics).sendAXCounterV2
local Constants = require(AvatarExperienceCatalog.Constants)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSduiBracedPageRequestId = AvatarExperienceFlags.FFlagAXSduiBracedPageRequestId
local FFlagAXSduiPageVariantRequestId = AvatarExperienceFlags.FFlagAXSduiPageVariantRequestId
local FFlagAXSduiPublishRequestIdWithResponse = AvatarExperienceFlags.FFlagAXSduiPublishRequestIdWithResponse

local function getVariantKey(p: string, p2: string): string -- 8 equivalent calls inferred from this helper
	return `{p}|{normalizeScreenSizeForWire(p2)}`
end

local function createCatalogPageRequestIdStore()
	local signal, fn = Signals.createSignal({})

	local dict = {}
	local variantKeys = {}
	local byIdentifier = {}
	local requestIdsByVariantKey = {}

	local function generateRequestId(): string -- 4 equivalent calls inferred from this helper
		if FFlagAXSduiBracedPageRequestId then
			return HttpService:GenerateGUID(true)
		end
		return HttpService:GenerateGUID(false)
	end

	local function setIdentifierRequestId(key: string, identifierRequestId: string) -- 3 equivalent calls inferred from this helper
		local result = signal(false)
		if result[key] == identifierRequestId then
			return
		end
		local clone = table.clone(result)
		clone[key] = identifierRequestId
		fn(clone)
	end

	local function recordFetchedVariant(identifier: string, variantKey: string, p: string)
		local v = byIdentifier[identifier]
		if v == nil then
			v = {}
			byIdentifier[identifier] = v
		end
		if v[variantKey] then
			return
		end
		if next(v) ~= nil then
			sendAXCounterV2(Constants.COUNTERS.CatalogPageSecondVariantFetched, {
				identifier = identifier,
				screenSize = normalizeScreenSizeForWire(p),
			})
		end
		v[variantKey] = true
	end

	local function getOrCreateVariantRequestIdForKey(identifier: string, variantKey: string, p: string)
		local entry = dict[variantKey]
		if entry ~= nil then
			return entry
		end

		recordFetchedVariant(identifier, variantKey, p)

		local v

		if variantKeys[identifier] == nil then
			variantKeys[identifier] = variantKey

			v = signal(false)[identifier] or generateRequestId() -- inferred equivalent call
		else
			v = generateRequestId() -- inferred equivalent call
		end
		dict[variantKey] = v

		if variantKeys[identifier] == variantKey then
			setIdentifierRequestId(identifier, v) -- inferred equivalent call
		end
		return v
	end

	local function getOrCreatePageRequestId(key: string)
		local variantKey
		if FFlagAXSduiPageVariantRequestId then
			variantKey = variantKeys[key]
			if variantKey ~= nil then
				local entry = dict[variantKey]
				if entry ~= nil then
					return entry
				end
			end
		end

		local result = signal(false)
		local entry = result[key]
		if entry ~= nil then
			return entry
		end

		local v = if FFlagAXSduiBracedPageRequestId then generateRequestId() else HttpService:GenerateGUID(false) -- inferred equivalent call
		if FFlagAXSduiPageVariantRequestId and variantKey ~= nil then
			dict[variantKey] = v
		end
		local clone = table.clone(result)
		clone[key] = v
		fn(clone)
		return v
	end

	local function resetPageRequestId(key: string)
		if FFlagAXSduiPageVariantRequestId then
			local variantKey = variantKeys[key]
			if variantKey ~= nil then
				dict[variantKey] = nil
			end
		end

		local result = signal(false)
		if result[key] == nil then
			return
		end

		local dict2 = {}
		for k, v in result do
			if k ~= key then
				dict2[k] = v
			end
		end
		fn(dict2)
	end

	local function getOrCreatePageVariantRequestId(identifier: string, p: string)
		return getOrCreateVariantRequestIdForKey(identifier, getVariantKey(identifier, p), p) -- inferred equivalent call
	end

	local function activatePageVariant(identifier: string, p: string)
		local variantKey = getVariantKey(identifier, p) -- inferred equivalent call
		local variantRequestId = getOrCreateVariantRequestIdForKey(identifier, variantKey, p)
		variantKeys[identifier] = variantKey
		setIdentifierRequestId(identifier, variantRequestId) -- inferred equivalent call
		return variantRequestId
	end

	local function resetPageVariantRequestId(key: string, p: string)
		local variantKey = getVariantKey(key, p) -- inferred equivalent call
		local variantKey2 = variantKeys[key]
		dict[variantKey] = nil
		if FFlagAXSduiPublishRequestIdWithResponse then
			requestIdsByVariantKey[variantKey] = nil
		end

		if variantKey2 == nil or variantKey2 == variantKey then
			resetPageRequestId(key)
		end
	end

	local function beginPageVariantRefresh(identifier: string, p: string)
		local variantKey = getVariantKey(identifier, p) -- inferred equivalent call
		if dict[variantKey] == nil then
			return getOrCreateVariantRequestIdForKey(identifier, variantKey, p)
		end
		local requestId = generateRequestId() -- inferred equivalent call
		requestIdsByVariantKey[variantKey] = requestId
		return requestId
	end

	local function getPageVariantRequestIdToSend(identifier: string, p: string)
		local variantKey = getVariantKey(identifier, p) -- inferred equivalent call
		return requestIdsByVariantKey[variantKey] or getOrCreateVariantRequestIdForKey(identifier, variantKey, p)
	end

	local function commitPageVariantRequestId(key: string, p: string, identifierRequestId: string)
		local variantKey = getVariantKey(key, p) -- inferred equivalent call
		if requestIdsByVariantKey[variantKey] ~= identifierRequestId then
			return
		end
		requestIdsByVariantKey[variantKey] = nil
		dict[variantKey] = identifierRequestId
		if variantKeys[key] == variantKey then
			setIdentifierRequestId(key, identifierRequestId) -- inferred equivalent call
		end
	end

	local function discardPageVariantRequestId(p: string, p2: string, p3: string)
		local variantKey = getVariantKey(p, p2) -- inferred equivalent call
		if requestIdsByVariantKey[variantKey] == p3 then
			requestIdsByVariantKey[variantKey] = nil
		end
	end

	local function getPageVariantRequestId(a: string, b: string)
		return dict[getVariantKey(a, b)] -- inferred equivalent call
	end

	return {
		getPageRequestIdMap = signal,
		getOrCreatePageRequestId = getOrCreatePageRequestId,
		resetPageRequestId = resetPageRequestId,
		getOrCreatePageVariantRequestId = getOrCreatePageVariantRequestId,
		activatePageVariant = activatePageVariant,
		resetPageVariantRequestId = resetPageVariantRequestId,
		beginPageVariantRefresh = beginPageVariantRefresh,
		getPageVariantRequestIdToSend = getPageVariantRequestIdToSend,
		commitPageVariantRequestId = commitPageVariantRequestId,
		discardPageVariantRequestId = discardPageVariantRequestId,
		getPageVariantRequestId = getPageVariantRequestId,
	}
end

return createCatalogPageRequestIdStore