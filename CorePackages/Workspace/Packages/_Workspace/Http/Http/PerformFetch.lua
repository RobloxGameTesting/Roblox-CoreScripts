local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local Result = require(parent.Result)
local Promise = require(parent.Promise)

local promiseUtilities = require(parent.AppCommonLib).Utils.PromiseUtilities
local RetrievalStatus = require(Http.Enum).RetrievalStatus
local BatchUpdateFetchingStatus = require(Http.Actions).BatchUpdateFetchingStatus

local PerformFetch = {}

local promises = {}

function PerformFetch.ClearOutstandingPromiseStatus()
	promises = {}
end

local function singleFetchKeymapper(p)
	return p
end

function PerformFetch.GetStatus(p, value)
	assert(typeof(p) == "table")
	assert(typeof(value) == "string")
	assert(#value > 0)
	return p.FetchingStatus[value] or RetrievalStatus.NotStarted
end

function PerformFetch.Single(value, callback)
	assert(typeof(value) == "string")
	assert(typeof(callback) == "function")
	assert(#value > 0)

	return function(p)
		return PerformFetch.Batch({ value }, singleFetchKeymapper, function(p, list)
			assert(#list == 1)

			local result = callback(p)
			assert(Promise.is(result))

			return result:andThen(function(...)
				assert(#{ ... } <= 1)
				return Promise.resolve({ [value] = Result.new(true, (...)) })
			end, function(...)
				assert(#{ ... } <= 1)
				return Promise.resolve({ [value] = Result.new(false, (...)) })
			end)
		end)(p):andThen(function(dict)
			local unwrapped, v = dict[value]:unwrap()
			if unwrapped then
				return Promise.resolve(v)
			end
			return Promise.reject(v)
		end)
	end
end

function PerformFetch.Batch(list, callback, callback2)
	assert(typeof(list) == "table")
	assert(typeof(callback) == "function")
	assert(typeof(callback2) == "function")

	return function(object)
		local list2 = {}
		local keys = {}
		local promises2 = {}

		for _, item in ipairs(list) do
			local key = callback(item)
			local promise = promises[key]

			if promise then
				promises2[key] = promise
			else
				table.insert(list2, item)
				keys[item] = key
			end
		end

		local currentResolve
		local promise = Promise.new(function(resolve)
			currentResolve = resolve
		end)

		local v

		if #list2 > 0 then
			local list3 = {}
			for _, key in pairs(keys) do
				local v2 = {
					key = key,
					status = RetrievalStatus.Fetching,
				}
				table.insert(list3, v2)
				promises[key] = promise
			end
			if #list3 > 0 then
				object:dispatch(BatchUpdateFetchingStatus(list3))
			end

			v = callback2(object, list2)
			assert(Promise.is(v))
		else
			v = Promise.resolve({})
		end

		v:andThen(function(options)
			options = options or {}

			return promiseUtilities.Batch(promises2):andThen(function(items)
				local result = {}
				for k, item in pairs(items) do
					local _, v = item:unwrap()
					result[k] = v[k]
				end

				return options, result
			end)
		end, function()
			assert(false, "PerformFetch fetchFunctor should never reject")
		end)
			:andThen(function(dict, dict2)
				local list = {}
				for _, key in pairs(keys) do
					local entry = dict[key]
					if Result.is(entry) then
						dict2[key] = entry
					else
						dict2[key] = Result.error()
					end

					local status = dict2[key]:unwrap() and RetrievalStatus.Done or RetrievalStatus.Failed
					local v = {
						key = key,
						status = status,
					}
					table.insert(list, v)

					promises[key] = nil
				end
				if #list > 0 then
					object:dispatch(BatchUpdateFetchingStatus(list))
				end

				return dict2
			end)
			:andThen(function(p)
				currentResolve(p)
			end)

		return promise
	end
end

return PerformFetch