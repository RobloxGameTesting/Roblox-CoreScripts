local EnumNetworkStatus = require(script.Parent.EnumNetworkStatus)
local buildActionName = require(script.Parent.buildActionName)
local Promise = require(script.Parent.Promise)

return function(p)
	local status = require(script.Parent.getStatus)(p)

	local function actionCreator(ids, keymapper, status) -- 3 equivalent calls inferred from this helper
		return {
			ids = ids,
			keymapper = keymapper,
			status = status,
			type = buildActionName(p),
		}
	end

	local function filter(state, list, callback)
		local result = {}
		for _, item in ipairs(list) do
			local status2 = status(state, callback(item))
			if status2 ~= EnumNetworkStatus.Fetching then
				table.insert(result, item)
			end
		end
		return result
	end

	return function(object, list, p2, callback)
		local result = filter(object:getState(), list, p2)

		if p.killRequestWithFilteredIds and #list > 0 and #result == 0 then
			return Promise.reject("Request with provided IDs already fetching.")
		end

		object:dispatch(actionCreator(result, p2, EnumNetworkStatus.Fetching)) -- inferred equivalent call

		return callback(object, result):andThen(function(p)
			object:dispatch(actionCreator(result, p2, EnumNetworkStatus.Done)) -- inferred equivalent call
			return p
		end, function(err)
			object:dispatch(actionCreator(result, p2, EnumNetworkStatus.Failed)) -- inferred equivalent call
			return Promise.reject(err)
		end)
	end
end