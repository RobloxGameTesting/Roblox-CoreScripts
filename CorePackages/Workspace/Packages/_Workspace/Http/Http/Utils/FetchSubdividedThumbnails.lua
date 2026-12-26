local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local Thumbnail = require(Http.Models).Thumbnail
local PerformFetch = require(Http.PerformFetch)

local ArgCheck = require(parent.ArgCheck)
local Promise = require(parent.Promise)
local Result = require(parent.Result)

local tutils = require(parent.tutils)

local luaAppNonFinalThumbnailMaxRetries = math.max(
	0,
	tonumber(settings():GetFVariable("LuaAppNonFinalThumbnailMaxRetries")) or 0
)

local luaAppThumbnailsApiRetryTimeMultiplier = math.max(
	0,
	tonumber(settings():GetFVariable("LuaAppThumbnailsApiRetryTimeMultiplier")) or 0
)

local FetchSubdividedThumbnails = {}

function FetchSubdividedThumbnails._fetchIcons(object, p, items, iconSize, keyMapper, requestName, callback, callback2)
	local function keyMapperForCurrentRequestNameAndSize(targetId) -- 2 equivalent calls inferred from this helper
		return keyMapper({
			targetId = targetId,
			requestName = requestName,
			iconSize = iconSize,
		})
	end

	local function getTableOfFailedResults(targetIds)
		local tableOfFailedResults = {}
		for _, targetId in pairs(targetIds) do
			tableOfFailedResults[keyMapperForCurrentRequestNameAndSize(targetId)] = Result.new(false, { -- inferred equivalent call
				targetId = targetId,
			})
		end
		return tableOfFailedResults
	end

	return callback(p, items, iconSize):andThen(function(p)
		local tableOfFailedResults = getTableOfFailedResults(items)
		local thumbnails = {}

		local data = p and p.responseBody and p.responseBody.data
		if typeof(data) == "table" then
			for _, v in pairs(data) do
				if Thumbnail.isCompleteThumbnailData(v) then
					local targetId = tostring(v.targetId)
					local flag = false
					if Thumbnail.checkStateIsFinal(v.state) then
						thumbnails[targetId] = Thumbnail.fromThumbnailData(v, iconSize)
						flag = true
					end
					tableOfFailedResults[keyMapperForCurrentRequestNameAndSize(targetId)] = Result.new(flag, v) -- inferred equivalent call
				end
			end
		end
		object:dispatch(callback2(thumbnails))
		return Promise.resolve(tableOfFailedResults)
	end, function(_)
		local tableOfFailedResults = getTableOfFailedResults(items)
		return Promise.resolve(tableOfFailedResults)
	end)
end

function FetchSubdividedThumbnails._fetch(object, p, targetIds, iconSize, keyMapper, requestName, callback, callback2)
	return FetchSubdividedThumbnails._fetchIcons(
		object,
		p,
		targetIds,
		iconSize,
		keyMapper,
		requestName,
		callback,
		callback2
	)
		:andThen(function(p2)
			local dict = {}
			local v = p2

			if _G.__TESTEZ_RUNNING_TEST__ then
				luaAppNonFinalThumbnailMaxRetries = 1
				luaAppThumbnailsApiRetryTimeMultiplier = 0.001
			end

			local function retry(luaAppNonFinalThumbnailMaxRetries)
				local list = {}

				for k, v2 in pairs(v) do
					local unwrapped, v3 = v2:unwrap()

					if unwrapped and Thumbnail.checkStateIsFinal(v3.state) then
						dict[k] = v2
					else
						table.insert(list, v3)
					end
				end

				if tutils.fieldCount(list) == 0 then
					return Promise.resolve(dict)
				end

				local promise = Promise.new(function(resolve, _)
					coroutine.wrap(function()
						wait(
							luaAppThumbnailsApiRetryTimeMultiplier * math.pow(2, luaAppNonFinalThumbnailMaxRetries - 1)
						)
						resolve()
					end)()
				end)

				return promise:andThen(function()
					return FetchSubdividedThumbnails._fetchIcons(
						object,
						p,
						targetIds,
						iconSize,
						keyMapper,
						requestName,
						callback,
						callback2
					)
				end)
					:andThen(function(p)
						v = p
						if luaAppNonFinalThumbnailMaxRetries > 1 then
							return retry(luaAppNonFinalThumbnailMaxRetries - 1)
						end
						return Promise.resolve(dict)
					end)
			end

			return retry(luaAppNonFinalThumbnailMaxRetries)
		end)
end

function FetchSubdividedThumbnails.Fetch(p, list, keyMapper, requestName, callback, callback2)
	ArgCheck.isType(list, "table", "requests")
	ArgCheck.isType(requestName, "string", "requestName")
	ArgCheck.isNonNegativeNumber(#list, "requests count")

	FetchSubdividedThumbnails.KeyMapper = keyMapper
	return PerformFetch.Batch(list, keyMapper, function(object, list)
		local targetIds = {}
		local iconSize

		for _, item in ipairs(list) do
			local targetId = item.targetId
			iconSize = item.iconSize
			table.insert(targetIds, targetId)
		end
		return FetchSubdividedThumbnails._fetch(
			object,
			p,
			targetIds,
			iconSize,
			keyMapper,
			requestName,
			callback,
			callback2
		)
	end)
end

return FetchSubdividedThumbnails