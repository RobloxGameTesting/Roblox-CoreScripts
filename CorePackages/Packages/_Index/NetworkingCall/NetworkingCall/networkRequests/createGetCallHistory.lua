local CALL_URL = require(script.Parent.Parent.CALL_URL)
local networkingCallTypes = require(script.Parent.Parent.networkingCallTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local get = roduxNetworking.GET(
		{ Name = "GetCallHistory" },
		function(callback, data)
			return callback(CALL_URL):path("call"):path("v1"):path("get-call-history"):queryArgs({
				universeId = if data then data.universeId else nil,
				limit = if data then data.limit else nil,
				cursor = if data then data.cursor else nil,
			})
		end
	)

	return get
end