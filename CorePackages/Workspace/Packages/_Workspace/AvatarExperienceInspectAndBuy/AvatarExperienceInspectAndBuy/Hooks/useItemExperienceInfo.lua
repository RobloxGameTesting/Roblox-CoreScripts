local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local tutils = require(parent.tutils)

local function useItemExperienceInfo(p)
	local result = useSelector(function(p2)
		if not p then
			return nil
		end

		return p2.creatingExperiences[tostring(p)]
	end, tutils.deepEqual)

	return result
end

return useItemExperienceInfo