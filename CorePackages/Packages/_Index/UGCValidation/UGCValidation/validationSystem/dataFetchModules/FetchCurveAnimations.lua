local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)

local getFFlagUGCValidateCurveAnimSingleRoot = require(Package.flags.getFFlagUGCValidateCurveAnimSingleRoot)

local FetchCurveAnimations = {}

function FetchCurveAnimations.getData(p, p2)
	local result = {}
	local animations = {}

	for _, animation in getAllInstancesIsA(p, "Animation") do
		local animationId = animation.AnimationId
		if animationId == "" then
			continue
		end

		local preloadedCurveAnimation = p2 and p2.preloadedCurveAnimations[animationId]
		if preloadedCurveAnimation then
			table.insert(result, preloadedCurveAnimation)
			table.insert(animations, animation)
		else
			local success, result2 = pcall(function()
				return game:GetObjectsAllOrNone(animationId)
			end)

			if not success or result2 == nil then
				return nil
			end

			if getFFlagUGCValidateCurveAnimSingleRoot() then
				if #result2 ~= 1 or not result2[1]:IsA("CurveAnimation") then
					return nil
				end

				table.insert(result, result2[1])
				table.insert(animations, animation)
			else
				for _, curveAnimation in result2 do
					if curveAnimation:IsA("CurveAnimation") then
						table.insert(result, curveAnimation)
						table.insert(animations, animation)
					end
				end
			end
		end
	end
	return result, animations
end

return FetchCurveAnimations