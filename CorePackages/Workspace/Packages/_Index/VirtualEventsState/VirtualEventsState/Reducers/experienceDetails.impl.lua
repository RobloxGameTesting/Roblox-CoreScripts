local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local Cryo = require(VirtualEventsState.Parent.Cryo)
local Rodux = require(VirtualEventsState.Parent.Rodux)
local ExperienceDetailsModel = require(VirtualEventsState.Models.ExperienceDetailsModel)

return function(p)
	local reducer = Rodux.createReducer({}, {
		[p.GetExperiencesDetails.Succeeded.name] = function(p, p2)
			local id = p2.ids[1]
			local entry = p2.responseBody.data[1]

			return Cryo.Dictionary.join(p, { [id] = entry })
		end,

		[p.GetExperiencesDetails.Failed.name] = function(p, _)
			return p
		end,
	})

	return reducer
end