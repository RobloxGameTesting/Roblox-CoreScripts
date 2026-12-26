local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed

local function nonEmptyString(value) -- 4 equivalent calls inferred from this helper
	return if type(value) == "string" and value ~= "" then value else nil
end

local function normalizeLookByOutfit(p)
	if type(p) ~= "table" then
		return nil, `Type table required, got {type(p)}.`
	end
	if type(p.look) ~= "table" then
		return {}, 'look normalization failed with: "look" is absent or not a table'
	end

	local look = p.look
	local lookId = look.lookId
	if type(lookId) ~= "string" then
		return nil, 'look normalization failed with: required field "lookId" is absent or not a string'
	end
	local clone

	if FFlagMomentsRenderAvatarPostsInFeed then
		clone = table.clone(look)
		clone.lookId = lookId
		clone.outfitId = if type(look.outfitId) == "number" then look.outfitId else nil
		clone.name = nonEmptyString(look.name) -- inferred equivalent call
		clone.description = nonEmptyString(look.description) -- inferred equivalent call
		clone.totalPrice = if type(look.totalPrice) == "number" then look.totalPrice else nil
		clone.items = if type(look.items) == "table" then look.items else {}
		clone.itemCount = #clone.items
	else
		clone = {
			lookId = lookId,
			outfitId = if type(look.outfitId) == "number" then look.outfitId else nil,
			name = nonEmptyString(look.name), -- inferred equivalent call
			description = nonEmptyString(look.description), -- inferred equivalent call
			totalPrice = if type(look.totalPrice) == "number" then look.totalPrice else nil,
			itemCount = if type(look.items) == "table" then #look.items else 0,
		}
	end
	return { look = clone }, nil
end

local function isLookNotFound(data): boolean
	if type(data) ~= "table" then
		return false
	end
	if data.responseCode ~= 400 then
		return false
	end

	local v
	local response = data.response
	if type(response) == "table" then
		v = response.responseBody
	elseif type(data.errorMessage) == "string" then
		local _, finish = string.find(data.errorMessage, "^http %d+: ")
		if finish then
			v = string.sub(data.errorMessage, finish + 1)
		end
	end
	if type(v) == "string" then
		local success, result = pcall(HttpService.JSONDecode, HttpService, v)
		v = if success then result else nil
	end
	return type(v) == "table" and v.errorCode == 98
end

local function fetchLookByOutfit(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or Http.Url.APIS_URL

	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "GET",
		url = baseUrl .. "look-api/v2/looks/by-outfit/" .. tostring(p),
		analyticsKey = "look-api.get-by-outfit",
		decode = function(text)
			local lookByOutfit = normalizeLookByOutfit(text)
			return lookByOutfit or {}
		end,
	})

	return HttpClient.asPromise(fetched):catch(function(data)
		if isLookNotFound(data) then
			return {}
		end
		return Promise.reject(data)
	end)
end

return fetchLookByOutfit