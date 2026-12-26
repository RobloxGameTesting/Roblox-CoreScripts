local RoduxNetworking = require(script.Parent.RoduxNetworking)

return function(networkImpl)
	local networkImpl2 = RoduxNetworking.getNetworkImpl()
	RoduxNetworking.setNetworkImpl(networkImpl)

	return function()
		RoduxNetworking.setNetworkImpl(networkImpl2)
	end
end