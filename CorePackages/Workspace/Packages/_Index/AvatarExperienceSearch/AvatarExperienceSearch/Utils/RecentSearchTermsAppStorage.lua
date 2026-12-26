local axMarketplaceRecentSearchesStorageKey = game:GetEngineFeature("AXMarketplaceRecentSearchesStorageKey")
local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")

local getLocalUserId = require(script.Parent.getLocalUserId)
local getAutocompleteQueryKey = require(script.Parent.getAutocompleteQueryKey)

local GetFIntAXMaxRecentSearchTerms = require(AvatarExperienceSearch.Flags.GetFIntAXMaxRecentSearchTerms)

local v = AppStorageService

local function getMockAppStorageService()
	return {
		storage = {},
		GetItem = function(self, key)
			return self.storage[key]
		end,
		SetItem = function(self, key, p)
			self.storage[key] = p
		end,
		Flush = function(self) end,
	}
end

if not axMarketplaceRecentSearchesStorageKey then
	v = getMockAppStorageService()
end

local function getUserId() -- 2 equivalent calls inferred from this helper
	return getLocalUserId(Players) or "defaultUserId"
end

local function getTerms()
	local userId = getUserId() -- inferred equivalent call
	local axMarketplaceRecentSearches = v:GetItem("AXMarketplaceRecentSearches") or "{}"

	local terms = {}
	pcall(function()
		local decoded = HttpService:JSONDecode(axMarketplaceRecentSearches)
		if decoded.userId == userId then
			terms = decoded.terms or {}
		end
	end)
	return terms
end

local function removeTerm(text: string)
	local terms = getTerms()
	for index, text2 in terms do
		if string.lower(text2) == string.lower(text) then
			table.remove(terms, index)
			break
		end
	end
	return terms
end

local function saveTerms(terms) -- 2 equivalent calls inferred from this helper
	local userId = getUserId() -- inferred equivalent call
	pcall(function()
		local json = HttpService:JSONEncode({ userId = userId, terms = terms })
		v:SetItem("AXMarketplaceRecentSearches", json)
		v:Flush()
	end)
end

local RecentSearchTermsAppStorage = {}

function RecentSearchTermsAppStorage.__mockAppStorageService(p)
	v = p or getMockAppStorageService()
end

function RecentSearchTermsAppStorage.clearTerms()
	v:SetItem("AXMarketplaceRecentSearches", "{}")
	v:Flush()
end

function RecentSearchTermsAppStorage.getTerms()
	return getTerms()
end

function RecentSearchTermsAppStorage.removeTerm(text: string)
	if text == nil or text == "" then
		return getTerms()
	end
	local terms = removeTerm(text)
	saveTerms(terms) -- inferred equivalent call
	return terms
end

function RecentSearchTermsAppStorage.addTerm(term: string)
	if term == nil or term == "" then
		return getTerms()
	end
	local terms = removeTerm(term)
	table.insert(terms, 1, term)

	if #terms > GetFIntAXMaxRecentSearchTerms() then
		table.remove(terms)
	end
	saveTerms(terms) -- inferred equivalent call
	return terms
end

function RecentSearchTermsAppStorage.findTermsForQuery(text: string)
	local terms = getTerms()
	if text == nil or text == "" then
		return terms
	end
	local texts = {}
	for _, text2 in terms do
		if string.lower(string.sub(text2, 1, string.len(text))) == string.lower(text) then
			table.insert(texts, text2)
		end
	end
	return texts
end

function RecentSearchTermsAppStorage.findTermsForAutocompleteKey(prefix: string)
	local terms = getTerms()
	if prefix == nil or prefix == "" then
		return terms
	end
	local terms2 = {}
	for _, term in terms do
		local autocompleteQueryKey = getAutocompleteQueryKey(term)
		if autocompleteQueryKey and string.sub(autocompleteQueryKey, 1, #prefix) == prefix then
			table.insert(terms2, term)
		end
	end
	return terms2
end

return RecentSearchTermsAppStorage