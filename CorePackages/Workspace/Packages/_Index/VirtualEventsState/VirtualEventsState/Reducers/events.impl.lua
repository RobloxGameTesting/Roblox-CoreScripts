local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local Rodux = require(VirtualEventsState.Parent.Rodux)
local Cryo = require(VirtualEventsState.Parent.Cryo)
local types = require(VirtualEventsState.types)
local network = require(VirtualEventsState.network)
local virtualEventModel = network.NetworkingVirtualEvents.VirtualEventModel
local logger = require(VirtualEventsState.logger)

return function(data)
	local reducer = Rodux.createReducer({}, {
		[data.GetActiveVirtualEvents.Succeeded.name] = function(_, p)
			local result = {}

			for _, v in p.responseBody.data do
				local result2 = virtualEventModel.fromResponse(v)

				if result2 then
					if result2.eventTime.startTime and result2.eventTime.endTime then
						result[v.id] = result2
					else
						logger:debug("Discarding VirtualEvent with ID {} (malformed start or end time)", v.id)
					end
				end
			end

			return result
		end,

		[data.GetActiveVirtualEvents.Failed.name] = function(_, _)
			return {}
		end,

		[data.GetVirtualEvent.Succeeded.name] = function(p, p2)
			local byId = {}
			local result = virtualEventModel.fromResponse(p2.responseBody)

			if result then
				byId[result.id] = result
			end

			return Cryo.Dictionary.join(p, byId)
		end,

		[data.GetVirtualEvent.Failed.name] = function(p, _)
			return p
		end,

		[data.UpdateMyRsvpStatus.Succeeded.name] = function(byId, p)
			local id = p.ids[1]
			local entry = byId[id]

			if entry then
				return Cryo.Dictionary.join(byId, {
					[id] = Cryo.Dictionary.join(entry, { userRsvpStatus = p.postBody.rsvpStatus }),
				})
			end
			return byId
		end,
	})

	return reducer
end