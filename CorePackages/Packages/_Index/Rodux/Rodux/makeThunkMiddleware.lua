-- 1 of 1 functions is the same as in rodux 4.0.0-rc.0 (Roblox/rodux, Apache-2.0) and takes its names from there

local function tracebackReporter(err)
	return debug.traceback(err)
end

local function makeThunkMiddleware(p)
	local function thunkMiddleware(nextDispatch, store)
		return function(action)
			if typeof(action) == "function" then
				local ok, result = xpcall(function()
					return action(store, p)
				end, tracebackReporter)

				if not ok then
					store._errorReporter.reportReducerError(store:getState(), action, {
						message = "Caught error in thunk",
						thrownValue = result,
					})
					return nil
				end

				return result
			end

			return nextDispatch(action)
		end
	end

	return thunkMiddleware
end

return makeThunkMiddleware