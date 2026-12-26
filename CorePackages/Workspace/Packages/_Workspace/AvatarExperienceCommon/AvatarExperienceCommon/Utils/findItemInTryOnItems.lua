local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local Dash = require(parent.Dash)

local getTryOnItemReducerKey = require(script.Parent.getTryOnItemReducerKey)

local function findItemInTryOnItems(dict, p, p2: string?)
	if p2 then
		local tryOnItemReducerKey = getTryOnItemReducerKey(tostring(p), p2)
		return dict[tryOnItemReducerKey]
	end

	return Dash.find(dict, function(p3)
		return tostring(p3.itemId) == tostring(p)
	end)
end

return findItemInTryOnItems