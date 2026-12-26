local Http = script:FindFirstAncestor("Http")
local UpdateFetchingStatus = require(Http.Actions).UpdateFetchingStatus
local BatchUpdateFetchingStatus = require(Http.Actions).BatchUpdateFetchingStatus

local function createPerformFetchMiddleware(value: number?)
	local list = {}
	local debounce = false
	local duration = value or 0

	return function(callback, object)
		local function runBatchDispatcher() -- 2 equivalent calls inferred from this helper
			if debounce then
				return
			end

			debounce = true
			task.delay(duration, function()
				local v = list
				list = {}
				debounce = false

				object:dispatch(BatchUpdateFetchingStatus(v, true))
			end)
		end

		return function(data)
			if data.type == UpdateFetchingStatus.name then
				table.insert(list, data)
				runBatchDispatcher() -- inferred equivalent call
			elseif data.type == BatchUpdateFetchingStatus.name and not data.shouldImmediatelyDispatch then
				for _, fetchingStatus in pairs(data.fetchingStatuses) do
					table.insert(list, fetchingStatus)
				end
				runBatchDispatcher() -- inferred equivalent call
			else
				return callback(data)
			end

			return nil
		end
	end
end

return createPerformFetchMiddleware