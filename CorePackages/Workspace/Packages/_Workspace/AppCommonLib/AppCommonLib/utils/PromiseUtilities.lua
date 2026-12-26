local AppCommonLib = script:FindFirstAncestor("AppCommonLib")
local parent = AppCommonLib.Parent

local Result = require(parent.Result)
local Promise = require(parent.Promise)

local PromiseUtilities = {}

function PromiseUtilities.Batch(items, callback)
	assert(type(items) == "table", "PromiseUtilities expects a list of Promises!")

	local count = 0

	for _, item in pairs(items) do
		assert(Promise.is(item), "PromiseUtilities expects a list of Promises!")
		count += 1
	end

	return Promise.new(function(resolve, _)
		local count2 = 0
		local dict = {}

		local function promiseCompleted(key, p, p2) -- 2 equivalent calls inferred from this helper
			dict[key] = Result.new(p, p2)
			count2 += 1

			if count2 == count then
				resolve(dict)
			end
		end

		if next(items) == nil then
			resolve(dict)
		end

		for k, item in pairs(items) do
			item:andThen(function(p, ...)
				if select("#", ...) > 0 then
					warn("Promises in PromiseUtilities.Batch should not return tuple")
				end
				promiseCompleted(k, true, p) -- inferred equivalent call
			end, function(err)
				promiseCompleted(k, false, err) -- inferred equivalent call
				if callback then
					callback(err)
				end
			end)
		end
	end)
end

function PromiseUtilities.CountResults(items)
	local totalCount = 0
	local failureCount = 0

	for _, item in pairs(items) do
		local unwrapped = item:unwrap()
		if not unwrapped then
			failureCount += 1
		end
		totalCount += 1
	end

	return {
		successCount = totalCount - failureCount,
		failureCount = failureCount,
		totalCount = totalCount,
	}
end

return PromiseUtilities