local NetworkingVirtualEvents = script:FindFirstAncestor("NetworkingVirtualEvents")

local Http = require(NetworkingVirtualEvents.Parent.Http)
local types = require(NetworkingVirtualEvents.types)

return function(p)
	local post = p.POST(script.Name, function(callback, p: string, data)
		local eventTime = data.eventTime

		return callback(Http.Url.APIS_URL)
			:path("virtual-events")
			:path("v1")
			:path("virtual-events")
			:id(p)
			:body({
				title = data.title,
				description = data.description,
				eventTime = if eventTime
					then {
						startTime = eventTime.startTime:ToIsoDate(),
						endTime = eventTime.endTime:ToIsoDate(),
					}
					else nil,

				universeId = data.universeId,
			})
	end)

	return post
end