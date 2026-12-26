local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local HttpService = game:GetService("HttpService")

local DataStatus = require(parent.DataHydration).DataStatus
local Url = require(parent.Http).Url
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore

local getSearchAutocompleteConfigKey = require(script.Parent.getSearchAutocompleteConfigKey)
local prewarmSearchAutocompleteTemplates = require(script.Parent.prewarmSearchAutocompleteTemplates)
local SearchAutocompleteInputDataIdentifier = require(script.Parent.SearchAutocompleteInputDataIdentifier)
local SearchAutocompleteSurface = require(script.Parent.SearchAutocompleteSurface)

local function getSearchAutocompleteUrl(p: string): string -- 1 equivalent call inferred from this helper
	return string.format("%sgames-autocomplete/v2/get-suggestion/%s", Url.APIS_URL, HttpService:UrlEncode(p))
end

local function fetchSearchAutocompleteIfNeeded(p: string, loadTimer, callback)
	local searchAutocompleteConfigKey = getSearchAutocompleteConfigKey(p)
	return prewarmSearchAutocompleteTemplates():andThen(function()
		if callback and not callback() then
			return nil
		end
		local ServiceContractsProto = require(parent.ServiceContractsProto)
		local search_autocomplete = ServiceContractsProto.apppageplatform.search.search_autocomplete
		local sduiApiStore = getSduiApiStore()
		local data, v = sduiApiStore.getData(searchAutocompleteConfigKey)
		local isFailed = data.status(false) == DataStatus.Failed

		local hasInputData = not isFailed
			and not v
			and not sduiApiStore.isInFlight(searchAutocompleteConfigKey)
			and sduiApiStore.getInputData(searchAutocompleteConfigKey, SearchAutocompleteInputDataIdentifier) ~= nil

		return sduiApiStore.fetchIfNeeded({
			responseType = SduiResponseType.Protobuf,
			url = getSearchAutocompleteUrl(p), -- inferred equivalent call
			surfaceKey = SearchAutocompleteSurface,
			configKey = searchAutocompleteConfigKey,
			loadTimer = loadTimer,
			apiProto = search_autocomplete.GetSearchAutocompleteResponse,
			parseTemplateEntriesFromResponse = function()
				return {}, {}, {}
			end,
			parseLocalizedLiteralsFromResponse = function()
				return getSduiTemplateStore().getLocalizedLiterals()
			end,
			enableTemplateCache = true,
			isResponseCurrent = function(): boolean
				return getSearchAutocompleteConfigKey(p) == searchAutocompleteConfigKey
			end,
		}, isFailed)
			:andThen(function()
				return hasInputData
			end)
	end)
end

return fetchSearchAutocompleteIfNeeded