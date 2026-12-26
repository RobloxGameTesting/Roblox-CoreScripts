local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local Cryo = require(VirtualEventsState.Parent.Cryo)
local Rodux = require(VirtualEventsState.Parent.Rodux)
local ExperienceMediaModel = require(VirtualEventsState.Models.ExperienceMediaModel)

return function(p)
	local reducer = Rodux.createReducer({}, {
		[p.GetExperienceMedia.Succeeded.name] = function(p, p2)
			local id = p2.ids[1]

			return Cryo.Dictionary.join(p, { [id] = p2.responseBody.data })
		end,

		[p.GetExperienceMedia.Failed.name] = function(p, _)
			return p
		end,
	})

	return reducer
end