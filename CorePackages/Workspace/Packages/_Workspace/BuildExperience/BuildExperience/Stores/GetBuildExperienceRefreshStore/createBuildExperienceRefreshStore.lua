local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local function createBuildExperienceRefreshStore()
	local signal, fn = Signals.createSignal(0)

	local function bumpRefreshTick()
		fn(function(x: number)
			return x + 1
		end)
	end

	return {
		getRefreshTick = signal,
		bumpRefreshTick = bumpRefreshTick,
	}
end

return createBuildExperienceRefreshStore