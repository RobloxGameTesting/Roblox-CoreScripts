local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local Rodux = require(VirtualEventsState.Parent.Rodux)
local Cryo = require(VirtualEventsState.Parent.Cryo)
local NetworkingVirtualEvents = require(VirtualEventsState.Parent.NetworkingVirtualEvents)

return function(data, p)
	local reducer = Rodux.createReducer(
		{ nextPageCursor = nil, prevPageCursor = nil },
		{
			[data.GetVirtualEventRsvps.Succeeded.name] = function(_, p)
				return {
					nextPageCursor = p.responseBody.nextPageCursor,
					prevPageCursor = p.responseBody.prevPageCursor,
				}
			end,
		}
	)

	local reducer2 = Rodux.createReducer({}, {
		[data.GetVirtualEventRsvpCounts.Succeeded.name] = function(p, p2)
			local id = p2.ids[1]

			return Cryo.Dictionary.join(p, { [id] = p2.responseBody.counters })
		end,

		[data.GetVirtualEventRsvpCounts.Failed.name] = function(p, _)
			return p
		end,

		[data.UpdateMyRsvpStatus.Succeeded.name] = function(byId, p)
			local id = p.ids[1]
			local entry = byId[id]

			if entry then
				local rsvpStatus = p.postBody.rsvpStatus
				local v = 0
				if rsvpStatus == "going" then
					v = 1
				elseif rsvpStatus == "notGoing" then
					v = -1
				end

				return Cryo.Dictionary.join(byId, {
					[id] = Cryo.Dictionary.join(entry, {
						going = math.clamp(entry.going + v, 0, math.huge),
					}),
				})
			end
			return byId
		end,

		[data.UpdateMyRsvpStatus.Failed.name] = function(p, _)
			return p
		end,
	})

	local reducer3 = Rodux.createReducer({}, {
		[data.GetVirtualEventRsvps.Succeeded.name] = function(byId, p)
			local id = p.ids[1]

			local dict = {}
			for _, v in p.responseBody.data do
				dict[tostring(v.userId)] = v
			end

			return Cryo.Dictionary.join(byId, {
				[id] = Cryo.Dictionary.join(byId[id] or {}, dict),
			})
		end,

		[data.GetVirtualEventRsvps.Failed.name] = function(p, _)
			return p
		end,

		[data.UpdateMyRsvpStatus.Succeeded.name] = function(byId, p2)
			local id = p2.ids[1]
			local userId = if p.LocalPlayer then p.LocalPlayer.UserId else -1

			local v = {
				[tostring(userId)] = {
					userId = userId,
					rsvpStatus = p2.postBody.rsvpStatus,
				},
			}

			return Cryo.Dictionary.join(byId, {
				[id] = Cryo.Dictionary.join(byId[id] or {}, v),
			})
		end,

		[data.UpdateMyRsvpStatus.Failed.name] = function(p, _)
			return p
		end,
	})

	local combinedReducers = Rodux.combineReducers({
		page = reducer,
		counters = reducer2,
		byVirtualEventId = reducer3,
	})

	return combinedReducers
end