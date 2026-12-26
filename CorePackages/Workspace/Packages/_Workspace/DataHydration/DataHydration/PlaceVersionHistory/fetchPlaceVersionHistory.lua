local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local PlaceVersionHistoryStoreTypes = require(script.Parent.PlaceVersionHistoryStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function debugRestore(text: string) -- 2 equivalent calls inferred from this helper
	print(`[PlaceVersionHistoryRestoreDebug] {text}`)
end

local function debugNote(text: string) -- 2 equivalent calls inferred from this helper
	print(`[PlaceVersionHistoryNoteDebug] {text}`)
end

local function bodyPreview(responseBody)
	if responseBody == nil then
		return "nil"
	end

	local text = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else tostring(responseBody)
	local text2 = string.gsub(text, "[\r\n]+", " ")
	if #text2 > 500 then
		return string.sub(text2, 1, 500) .. "..."
	end

	return text2
end

local function appendQuery(text: string, items): string
	local flag = false
	local texts = {}
	for k, item in items do
		if item == nil then
			continue
		end
		flag = true
		table.insert(texts, ("%s=%s"):format(k, tostring(item)))
	end
	if not flag then
		return text
	end
	local text2 = string.find(text, "?", 1, true) ~= nil and "&" or "?"
	return text .. text2 .. table.concat(texts, "&")
end

local function historyUrl(p: string, p2: number, data)
	local text = ("%s/place-version-history-api/v1/%d/history"):format(p, p2)
	if data == nil then
		return appendQuery(text, { pageSize = 100 })
	end
	return appendQuery(text, {
		cursor = data.cursor,
		pageSize = data.pageSize or data.limit,
		isPublished = data.isPublished,
	})
end

local function notesUrl(p: string, placeId: number, version: string): string -- 1 equivalent call inferred from this helper
	return ("%s/place-version-history-api/v1/%d/version/%s/notes"):format(p, placeId, version)
end

local function revertUrl(developBase: string, assetId: number, assetVersionNumber: number): string -- 1 equivalent call inferred from this helper
	return ("%s/v1/assets/%d/revert-version?assetVersionNumber=%d"):format(developBase, assetId, assetVersionNumber)
end

local function rollbackUrl(p: string, placeId: number): string -- 1 equivalent call inferred from this helper
	return ("%s/universes/v1/places/%d/rollback"):format(p, placeId)
end

local function resolveBase(options) -- 3 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network, options2.baseUrl or UrlBase.APIS
end

local function resolveDevelopBase(options) -- 1 equivalent call inferred from this helper
	local options2 = options or {}
	return options2.developBaseUrl or UrlBase.new("develop")
end

local function resolveMutatingNetwork(options) -- 3 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local function toNumber(newVersionNumber) -- 1 equivalent call inferred from this helper
	if type(newVersionNumber) == "number" then
		return newVersionNumber
	elseif type(newVersionNumber) == "string" then
		return tonumber(newVersionNumber)
	end

	return nil
end

local FetchPlaceVersionHistory = { DEFAULT_HISTORY_PAGE_SIZE = 100 }

function FetchPlaceVersionHistory.fetchHistory(p: number, options, data)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = historyUrl(v, p, data),
		analyticsKey = "place-version-history.get-history",

		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchPlaceVersionHistory.revertVersion(assetId: number, assetVersionNumber: number, options)
	local developBase = resolveDevelopBase(options) -- inferred equivalent call
	local url: string = revertUrl(developBase, assetId, assetVersionNumber) -- inferred equivalent call

	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = url,
		body = {},
		analyticsKey = "place-version-history.revert-version",
		legacy = true,
		decode = function(_)
			return {
				assetId = assetId,
				assetVersionNumber = assetVersionNumber,
			}
		end,
	})
	return asPromise(fetched)
end

function FetchPlaceVersionHistory.rollbackPlace(
	placeId: number,
	versionToRollback: number,
	message: string?,
	published: boolean?,
	options
)
	local _, v = resolveBase(options) -- inferred equivalent call
	local url: string = rollbackUrl(v, placeId) -- inferred equivalent call
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = url,
		body = {
			versionToRollback = versionToRollback,
			message = message,
			published = published,
		},
		analyticsKey = "place-version-history.rollback-place",
		analytics = function(_, p, p2, data, p3: number, kind: string)
			if data == nil then
				if kind ~= "succeeded" then
					debugRestore(`request failed method={p} url={p2} status={kind} durationMs={math.floor(p3)} response=nil`) -- inferred equivalent call
				end

				return
			end

			if kind == "succeeded" and data.statusCode >= 200 and data.statusCode < 300 then
				return
			end

			debugRestore(`request failed method={p} url={p2} status={kind} httpStatus={data.statusCode} httpError={tostring(data.httpError)} durationMs={math.floor(p3)} body="{bodyPreview(data.responseBody)}"`) -- inferred equivalent call
		end,
		decode = function(p)
			return {
				placeId = placeId,
				versionToRollback = versionToRollback,
				newVersionNumber = toNumber(p.newVersionNumber), -- inferred equivalent call
				message = message,
			}
		end,
	})
	return asPromise(fetched)
end

function FetchPlaceVersionHistory.addVersionNote(placeId: number, version: string, body, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local v2 = body.title == nil and "nil" or tostring(#body.title)
	local v3 = body.description == nil and "nil" or tostring(#body.description)
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = notesUrl(v, placeId, version), -- inferred equivalent call
		body = body,
		analyticsKey = "place-version-history.add-note",
		analytics = function(_, p, p2, data, p3: number, kind: string)
			if data == nil then
				if kind ~= "succeeded" then
					debugNote(`request failed method={p} url={p2} status={kind} durationMs={math.floor(p3)} titleLength={v2} descriptionLength={v3} response=nil`) -- inferred equivalent call
				end

				return
			end

			if kind == "succeeded" and data.statusCode >= 200 and data.statusCode < 300 then
				return
			end

			debugNote(`request failed method={p} url={p2} status={kind} httpStatus={data.statusCode} httpError={tostring(data.httpError)} durationMs={math.floor(p3)} titleLength={v2} descriptionLength={v3} body="{bodyPreview(
				data.responseBody
			)}"`) -- inferred equivalent call
		end,
		decode = function(p)
			return {
				placeId = placeId,
				version = version,
				placeVersion = p.placeVersion,
			}
		end,
	})
	return asPromise(fetched)
end

return FetchPlaceVersionHistory