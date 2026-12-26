local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local StatusCodes = require(parent.Http).StatusCodes
local creatorApiHttp = require(DataHydration.creatorApiHttp)
local GamePassConfigTypes = require(script.Parent.GamePassConfigTypes)
local incompleteListCode = require(script.Parent.incompleteListCode)

local FFlagDataHydrationPreserveIncompleteCatalogResults = require(DataHydration.Flags.FFlagDataHydrationPreserveIncompleteCatalogResults)

local function collectionUrl(baseUrl: string, p: number): string -- 2 equivalent calls inferred from this helper
	return ("%s/game-passes/v1/universes/%d/game-passes"):format(baseUrl, p)
end

local function passUrl(baseUrl: string, p: number, gamePassId: number): string -- 2 equivalent calls inferred from this helper
	return ("%s/%d"):format(collectionUrl(baseUrl, p), gamePassId) -- inferred equivalent call
end

local function requestParts(data)
	local parts = {}
	if data.name ~= nil then
		table.insert(parts, { name = "name", value = data.name })
	end
	if data.description ~= nil then
		table.insert(parts, { name = "description", value = data.description })
	end
	if data.priceInRobux ~= nil then
		table.insert(parts, { name = "price", value = tostring(data.priceInRobux) })
	end
	if data.isForSale ~= nil then
		table.insert(parts, { name = "isForSale", value = tostring(data.isForSale) })
	end
	if data.isManagedPricingEnabled ~= nil then
		table.insert(parts, { name = "isManagedPricingEnabled", value = tostring(data.isManagedPricingEnabled) })
	end
	if data.imageFile ~= nil then
		table.insert(parts, creatorApiHttp.imagePart(data.imageFile))
	end
	return parts
end

local FetchGamePassConfig = {}

local function listPage(p: number, pageToken: string?, p2)
	local result = creatorApiHttp.withQuery(
		("%s/creator"):format(collectionUrl(creatorApiHttp.baseUrl(p2), p)),
		{ pageToken = pageToken }
	)
	return creatorApiHttp.get(p2, result, "game-pass.list", function(p)
		return p
	end)
end

function FetchGamePassConfig.list(p: number, p2)
	local gamePasses = {}
	local nextPageTokenSet = {}
	local gamePassIdSet = {}

	local function fetchNext(pageToken: string?, depth: number)
		return listPage(p, pageToken, p2):andThen(function(p)
			local gamePasses2 = p.gamePasses
			for _, gamePass in gamePasses2 do
				if FFlagDataHydrationPreserveIncompleteCatalogResults then
					assert(not gamePassIdSet[gamePass.gamePassId], "Game Pass list contains a duplicate ID")
					gamePassIdSet[gamePass.gamePassId] = true
				end
				table.insert(gamePasses, gamePass)
			end

			local nextPageToken = p.nextPageToken
			if nextPageToken ~= nil and nextPageToken ~= "" then
				if nextPageTokenSet[nextPageToken] or depth >= 50 then
					return Promise.reject({
						code = incompleteListCode,
						message = nextPageTokenSet[nextPageToken] and "Repeated page token" or "Page limit reached",
						gamePasses = gamePasses,
						nextPageToken = nextPageToken,
					})
				end
				nextPageTokenSet[nextPageToken] = true
				return fetchNext(nextPageToken, depth + 1)
			end

			return { gamePasses = gamePasses }
		end)
	end

	return fetchNext(nil, 1)
end

function FetchGamePassConfig.get(p: number, gamePassId: number, p2)
	return creatorApiHttp.get(
		p2,
		("%s/creator"):format(passUrl(creatorApiHttp.baseUrl(p2), p, gamePassId)),
		"game-pass.get",
		function(p)
			assert(p.gamePassId == gamePassId, "Game Pass response ID does not match the requested ID")
			return p
		end
	)
end

function FetchGamePassConfig.batchGet(p: number, gamePassIds, p2)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		("%s/creator:batchGet"):format(collectionUrl(creatorApiHttp.baseUrl(p2), p)),
		{ gamePassIds = gamePassIds },
		"game-pass.batch-get",
		creatorApiHttp.jsonDecoder(function(p)
			local gamePassIdSet = {}
			for _, gamePassId in gamePassIds do
				gamePassIdSet[gamePassId] = true
			end
			for _, gamePass in p.gamePasses do
				assert(gamePassIdSet[gamePass.gamePassId], "Game Pass batch contains an unexpected or duplicate ID")
				gamePassIdSet[gamePass.gamePassId] = nil
			end
			return p
		end)
	)
end

function FetchGamePassConfig.create(p: number, options, p2)
	local parts = requestParts({
		name = options.name,
		description = options.description,
		priceInRobux = options.priceInRobux,
		isForSale = options.isForSale ~= nil and options.isForSale,
		isManagedPricingEnabled = options.isManagedPricingEnabled,
		imageFile = options.imageFile,
	})
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		collectionUrl(creatorApiHttp.baseUrl(p2), p), -- inferred equivalent call
		parts,
		"game-pass.create",
		creatorApiHttp.jsonDecoder(function(p)
			assert(
				type(p.gamePassId) == "number" and p.gamePassId % 1 == 0 and p.gamePassId > 0,
				"Created Game Pass response has an invalid ID"
			)

			return p
		end)
	)
end

function FetchGamePassConfig.update(p: number, gamePassId: number, data, p2)
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"PATCH",
		passUrl(creatorApiHttp.baseUrl(p2), p, gamePassId), -- inferred equivalent call
		requestParts(data),
		"game-pass.update",
		creatorApiHttp.noContentDecoder(function()
			return { gamePassId = gamePassId }
		end)
	)
end

function FetchGamePassConfig.setArchived(p: number, gamePassId: number, value: boolean, p2)
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"PATCH",
		passUrl(creatorApiHttp.baseUrl(p2), p, gamePassId), -- inferred equivalent call
		{ { name = "isArchived", value = tostring(value) } },
		"game-pass.set-archived",
		creatorApiHttp.noContentDecoder(function()
			return nil
		end)
	)
end

function FetchGamePassConfig.removeFromInventory(gamePassId: number, p)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p),
		"POST",
		("%s/game-passes/v1/game-passes/%d:revokeOwnership"):format(creatorApiHttp.baseUrl(p), gamePassId),
		nil,
		"game-pass.remove-from-inventory",
		function(p)
			if p.statusCode == StatusCodes.CONFLICT then
				return { gamePassId = gamePassId, wasOwned = false }, nil, nil
			end
			return creatorApiHttp.noContentDecoder(function()
				return { gamePassId = gamePassId, wasOwned = true }
			end)(p)
		end
	)
end

function FetchGamePassConfig.getSalesLimit(count: number, p)
	return creatorApiHttp.get(
		p,
		("%s/game-passes/v1/game-passes/universes/%d/sales-limit"):format(creatorApiHttp.baseUrl(p), count),
		"game-pass.sales-limit",
		function(p)
			return p
		end
	)
end

return FetchGamePassConfig