-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

exports.NetworkStatus = {
	loading = 1,
	setVariables = 2,
	fetchMore = 3,
	refetch = 4,
	poll = 6,
	ready = 7,
	error = 8,
}

function exports.isNetworkRequestInFlight(networkStatus: number?): boolean
	if networkStatus then
		return networkStatus < 7
	end
	return false
end

return exports