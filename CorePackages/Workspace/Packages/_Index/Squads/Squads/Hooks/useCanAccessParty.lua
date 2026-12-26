local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local function useCanAccessParty()
	return useAppPolicy(function(p)
		return p.getCanAccessParty()
	end)
end

return useCanAccessParty