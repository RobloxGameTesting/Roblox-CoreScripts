local RoduxNetworking = require(script.RoduxNetworking)
local NetworkStatus = require(script.NetworkStatus)
local mockRoduxNetworking = require(script.mockRoduxNetworking)
local Types = require(script.Types)

return {
	config = function(p)
		local roduxNetworking = RoduxNetworking(p)
		local networkStatus = NetworkStatus(p)

		return {
			GET = function(a, b)
				return roduxNetworking.GET(a, b)
			end,
			POST = function(a, b)
				return roduxNetworking.POST(a, b)
			end,
			PATCH = function(a, b)
				return roduxNetworking.PATCH(a, b)
			end,
			DELETE = function(a, b)
				return roduxNetworking.DELETE(a, b)
			end,
			getNetworkImpl = function()
				return roduxNetworking.getNetworkImpl()
			end,
			setNetworkImpl = function(...)
				roduxNetworking.setNetworkImpl(...)
			end,

			installReducer = networkStatus.installReducer,
			Enum = { NetworkStatus = networkStatus.Enum.Status },
		}
	end,

	mock = mockRoduxNetworking,
}