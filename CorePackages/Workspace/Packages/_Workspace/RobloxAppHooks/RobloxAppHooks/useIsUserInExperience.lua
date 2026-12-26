local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent

local ExperienceService = require(parent.ExperienceService).ExperienceService
local React = require(parent.React)

local function useIsUserInExperience(flag: boolean?)
	local state, setState = React.useState(flag or false)
	React.useEffect(function()
		local connections = {
			ExperienceService:RegisterForExperienceJoin(function()
				setState(true)
			end),
			ExperienceService:RegisterForExperienceLeave(function()
				setState(false)
			end),
		}

		return function()
			for _, connection in connections do
				if connection and connection.Disconnect then
					connection:Disconnect()
				end
			end
		end
	end, {})
	return state
end

return useIsUserInExperience