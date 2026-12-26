local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local StatusCodes = require(parent.Http).StatusCodes

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local Promise = require(parent.Promise)

local FFlagAssetUserAuthPollUntilDoneOptions = require(script.Parent.FFlagAssetUserAuthPollUntilDoneOptions)

local fetchAssetUserAuth = require(script.Parent.fetchAssetUserAuth)
local AssetUserAuthStoreTypes = require(script.Parent.AssetUserAuthStoreTypes)

local function ALWAYS_REFRESH(): boolean
	return true
end

local function resolvePollSchedule(options)
	local options2 = options or {}
	local intervalSeconds = options2.intervalSeconds or 2
	local timeoutSeconds = options2.timeoutSeconds or 60
	if intervalSeconds <= 0 then
		error(`PollOptions.intervalSeconds must be greater than 0, got {intervalSeconds}`)
	end
	if timeoutSeconds <= 0 then
		error(`PollOptions.timeoutSeconds must be greater than 0, got {timeoutSeconds}`)
	end
	return intervalSeconds, timeoutSeconds
end

local function isPermanentFailure(statusCode: number): boolean -- 1 equivalent call inferred from this helper
	return statusCode >= StatusCodes.BAD_REQUEST
		and statusCode < StatusCodes.INTERNAL_SERVER_ERROR
		and statusCode ~= StatusCodes.REQUEST_TIMEOUT
		and statusCode ~= StatusCodes.TOO_MANY_REQUESTS
end

local function createAssetUserAuthStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local v2 = { network = options2.network, baseUrl = options2.baseUrl, retry = false }

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(p: string, _)
			return fetchAssetUserAuth.fetchOperation(p, v)
		end,
	})

	local function patchAssetIcon(p: string, p2)
		return fetchAssetUserAuth.patchAssetIcon(p, p2, v):andThen(function(p)
			local path = p.path
			if typeof(path) == "string" and #path > 0 then
				local v = string.match(path, "operations/(.+)$") or path
				dataCache.updateItem(v, p)
			end
			return p
		end)
	end

	local function refreshOperation(operationId: string) -- 1 equivalent call inferred from this helper
		return fetchAssetUserAuth.fetchOperation(operationId, v):andThen(function(p)
			dataCache.updateItem(operationId, p)
			return p
		end)
	end

	local function seedAndReturn(p)
		local path = p.path
		if typeof(path) == "string" and #path > 0 then
			local v = string.match(path, "operations/(.+)$") or path
			dataCache.updateItem(v, p)
		end
		return p
	end

	local function updateIcon(a: string, b: string)
		return fetchAssetUserAuth.updateIcon(a, b, v):andThen(seedAndReturn)
	end

	local function getAsset(p: string, p2: string?)
		return fetchAssetUserAuth.getAsset(p, p2, v)
	end

	local function getPreviews(p: string)
		return fetchAssetUserAuth.getPreviews(p, v)
	end

	local function updatePreviews(p: string, p2)
		return fetchAssetUserAuth.updatePreviews(p, p2, v):andThen(seedAndReturn)
	end

	local function createImageAsset(p: string, p2: string, p3)
		return fetchAssetUserAuth.createImageAsset(p, p2, p3, v):andThen(seedAndReturn)
	end

	local function pollUntilDone(predicate, options)
		local pollSchedule, v

		if FFlagAssetUserAuthPollUntilDoneOptions then
			local timeoutSeconds
			pollSchedule, timeoutSeconds = resolvePollSchedule(options)

			v = math.max(1, math.ceil(timeoutSeconds / pollSchedule))
		else
			pollSchedule = 2
			v = 30
		end
		local operationId

		if typeof(predicate) == "string" then
			operationId = predicate
		else
			local path = predicate.path or ""
			operationId = string.match(path, "operations/(.+)$") or predicate.operationId or path
		end
		return Promise.new(function(resolve, reject)
			local count = 0
			local count2 = 0

			local function poll()
				count += 1

				refreshOperation(operationId):andThen(function(operation) -- inferred equivalent call
					count2 = 0
					if operation.done then
						if operation.error then
							reject(operation.error.message or "Operation failed")
						else
							resolve({ status = "done", operation = operation })
						end
					elseif count >= v then
						resolve({ status = "timed_out", operationId = operationId })
					else
						task.delay(pollSchedule, poll)
					end
				end)
					:catch(function(err)
						count2 += 1
						if count2 <= 3 then
							local duration = pollSchedule * math.pow(2, count2 - 1)
							task.delay(duration, poll)
						else
							reject(err)
						end
					end)
			end

			poll()
		end)
	end

	local function pollModeration(assetId: string, options)
		local pollSchedule, timeoutSeconds = resolvePollSchedule(options)

		return Promise.new(function(resolve, _, onCancel)
			local flag = false
			local currentAsset
			local thread
			local sum = 0
			local count = 0

			onCancel(function()
				flag = true
				if currentAsset ~= nil then
					currentAsset:cancel()
				end
				if thread ~= nil then
					task.cancel(thread)
				end
			end)

			local callback

			local function pollAfter(duration: number) -- 2 equivalent calls inferred from this helper
				if sum + duration >= timeoutSeconds then
					resolve({ status = "timed_out", assetId = assetId })
					return
				end
				sum += duration
				thread = task.delay(duration, callback)
			end

			local function retryAfterFailure() -- 2 equivalent calls inferred from this helper
				count += 1
				pollAfter(pollSchedule * math.pow(2, math.min(count, 3) - 1)) -- inferred equivalent call
			end

			callback = function()
				thread = nil
				if flag then
					return
				end

				local asset = fetchAssetUserAuth.getAsset(assetId, "moderationResult", v2)
				currentAsset = asset
				asset:andThen(function(asset)
					if flag then
						return
					end

					if typeof(asset) ~= "table" then
						retryAfterFailure() -- inferred equivalent call
						return
					end
					count = 0
					local moderationResult = asset.moderationResult
					local moderationState = if moderationResult then moderationResult.moderationState else nil
					if moderationState == "Approved" then
						resolve({ status = "approved", asset = asset })
					elseif moderationState == nil or moderationState == "Reviewing" then
						pollAfter(pollSchedule) -- inferred equivalent call
					else
						resolve({ status = "rejected", asset = asset })
					end
				end, function(err)
					if flag then
						return
					end
					local response = if typeof(err) == "table" then err.response else nil
					if response ~= nil and isPermanentFailure(response.statusCode) then -- inferred equivalent call
						resolve({
							status = "failed",
							assetId = assetId,
							statusCode = response.statusCode,
						})
						return
					end
					retryAfterFailure() -- inferred equivalent call
				end)
			end

			callback()
		end)
	end

	return {
		patchAssetIcon = patchAssetIcon,
		updateIcon = updateIcon,
		getAsset = getAsset,
		getPreviews = getPreviews,
		updatePreviews = updatePreviews,
		createImageAsset = createImageAsset,
		pollUntilDone = pollUntilDone,
		pollModeration = pollModeration,
		getOperation = dataResolver.getCachedItem,
		fetchOperation = dataResolver.fetchItem,
		getAndFetchOperation = function(p: string)
			return dataResolver.getAndFetchItem(p, ALWAYS_REFRESH)
		end,
		refreshOperation = refreshOperation,
		updateOperation = dataCache.updateItem,

		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createAssetUserAuthStore