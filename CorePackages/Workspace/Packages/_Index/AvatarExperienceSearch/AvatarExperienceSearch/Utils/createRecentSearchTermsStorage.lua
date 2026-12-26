local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")

local parent = AvatarExperienceSearch.Parent
local AXCommon = require(parent.AXCommon)

local SafeAppStorageService = AXCommon.Lib.SafeAppStorageService
local getLocalUserId = require(script.Parent.getLocalUserId)
local getAutocompleteQueryKey = require(script.Parent.getAutocompleteQueryKey)
local MarketplaceQueryNormalizer = require(script.Parent.MarketplaceQueryNormalizer)

local GetFIntAXMaxRecentSearchTerms = require(AvatarExperienceSearch.Flags.GetFIntAXMaxRecentSearchTerms)

local function getUserId() -- 2 equivalent calls inferred from this helper
	return getLocalUserId(Players) or "defaultUserId"
end

local function createRecentSearchTermsStorage(p: string, p2)
	local useMemoryStorage = if p2 then p2.useMemoryStorage == true else false

	local function getTerms()
		local userId = getUserId() -- inferred equivalent call
		local item = SafeAppStorageService.getItem(p, useMemoryStorage)
		if not item or item == "" then
			item = "{}"
		end
		local terms = {}
		local success, result = pcall(function()
			local decoded = HttpService:JSONDecode(item)
			if decoded.userId == userId then
				terms = decoded.terms or {}
			end
		end)

		if success == false then
			warn(`createRecentSearchTermsStorage({p}) getTerms JSONDecode error: {result}`)
		end
		return terms
	end

	local function getTermsWithout(p: string)
		local terms = getTerms()
		local autocompleteQueryKey = getAutocompleteQueryKey(p)
		if autocompleteQueryKey == nil then
			return terms
		end
		for index, term in terms do
			if getAutocompleteQueryKey(term) == autocompleteQueryKey then
				table.remove(terms, index)
				break
			end
		end
		return terms
	end

	local function saveTerms(terms) -- 2 equivalent calls inferred from this helper
		local userId = getUserId() -- inferred equivalent call
		local success, result = pcall(function()
			local json = HttpService:JSONEncode({ userId = userId, terms = terms })
			SafeAppStorageService.setItem(p, json, useMemoryStorage)
			SafeAppStorageService.flush()
		end)
		if success == false then
			warn(`createRecentSearchTermsStorage({p}) saveTerms JSONEncode error: {result}`)
		end
	end

	local function addTerm(kind: string)
		if kind == nil or kind == "" then
			return getTerms()
		end
		local queryWhitespace = MarketplaceQueryNormalizer.normalizeQueryWhitespace(kind)
		if queryWhitespace == nil or getAutocompleteQueryKey(queryWhitespace) == nil then
			return getTerms()
		end
		local termsWithout = getTermsWithout(queryWhitespace)
		table.insert(termsWithout, 1, queryWhitespace)
		if #termsWithout > GetFIntAXMaxRecentSearchTerms() then
			table.remove(termsWithout)
		end
		saveTerms(termsWithout) -- inferred equivalent call
		return termsWithout
	end

	local function removeTerm(kind: string)
		if kind == nil or kind == "" then
			return getTerms()
		end
		local termsWithout = getTermsWithout(kind)
		saveTerms(termsWithout) -- inferred equivalent call
		return termsWithout
	end

	local function findTermsForQuery(kind: string)
		local terms = getTerms()
		if kind == nil or kind == "" then
			return terms
		end
		local autocompleteQueryKey = getAutocompleteQueryKey(kind)
		if autocompleteQueryKey == nil then
			return terms
		end
		local terms2 = {}
		for _, term in terms do
			local autocompleteQueryKey2 = getAutocompleteQueryKey(term)
			if
				autocompleteQueryKey2
				and string.sub(autocompleteQueryKey2, 1, #autocompleteQueryKey) == autocompleteQueryKey
			then
				table.insert(terms2, term)
			end
		end
		return terms2
	end

	local function clearTerms()
		SafeAppStorageService.setItem(p, "{}", useMemoryStorage)
		SafeAppStorageService.flush()
	end

	return {
		getTerms = getTerms,
		addTerm = addTerm,
		removeTerm = removeTerm,
		findTermsForQuery = findTermsForQuery,
		clearTerms = clearTerms,
	}
end

return createRecentSearchTermsStorage