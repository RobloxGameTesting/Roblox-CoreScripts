local parent = script.Parent
local makeActionCreator = require(parent.makeActionCreator)
local RequestBuilder = require(parent.RequestBuilder)
local NetworkStatus = require(parent.NetworkStatus)
local Promise = require(parent.Promise)
local Types = require(parent.Types)

return function(data, p)
	local keyPath = data.keyPath
	local killRequestWithFilteredIds = data.killRequestWithFilteredIds

	local networkStatus = NetworkStatus({
		keyPath = keyPath,
		killRequestWithFilteredIds = killRequestWithFilteredIds,
	})

	return function(p2, callback)
		local actionCreator = makeActionCreator(p2)
		local mockNetworkImpl

		local function fn(callback, data)
			if data.mockNetworkImpl then
				error("Request already mocked - you may need to call `Mock.clear` between tests/uses")
			end

			if type(callback) ~= "function" and type(callback) ~= data.defaultType then
				error(data.argumentName .. " must be a " .. data.defaultType .. " or function")
			end

			mockNetworkImpl = function(...)
				local v = type(callback) == "function" and callback(...) or callback

				return Promise[data.defaultResolveMethod](v)
			end
		end

		local function api(p3, ...)
			local result = callback(function(p: string, p4)
				return RequestBuilder.new(p, p4)
			end, p3, ...)

			return function(p4)
				return networkStatus.setStatus(p4, result:getIds(), result:makeKeyMapper(), function(object, p5)
					local fn2 = mockNetworkImpl or data.networkImpl
					local options = result:makeOptions()
					local namedIds = result:getNamedIds()

					return fn2(result:makeUrl(p5), p, options):andThen(
						function(p)
							object:dispatch(actionCreator.Succeeded(
								p5,
								p.responseBody,
								namedIds,
								options,
								result:getAdditionalData()
							))
							return p
						end,
						function(err)
							object:dispatch(actionCreator.Failed(p5, err, namedIds, options, result:getAdditionalData()))

							return Promise.reject(err)
						end
					)
				end)
			end
		end

		local function getStatus(p, p3)
			local result = callback(function(p: string, p4)
				return RequestBuilder.new(p, p4)
			end, p3)

			local keyMapper = result:makeKeyMapper()
			local result2 = keyMapper(p3)

			return networkStatus.getStatus(p, result2)
		end

		return {
			Mock = {
				reply = function(callback)
					return fn(callback, {
						defaultResolveMethod = "resolve",
						argumentName = "mockResponse",
						defaultType = "table",
						mockNetworkImpl = mockNetworkImpl,
					})
				end,

				replyWithError = function(callback)
					return fn(callback, {
						defaultResolveMethod = "reject",
						argumentName = "mockError",
						defaultType = "string",
						mockNetworkImpl = mockNetworkImpl,
					})
				end,

				clear = function()
					mockNetworkImpl = nil
				end,
			},

			getStatus = getStatus,
			API = api,
			Succeeded = actionCreator.Succeeded,
			Failed = actionCreator.Failed,
		}
	end
end