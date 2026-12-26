local Types = require(script.Parent.Parent.Types)

local function createStaticModelSource(instance)
	return function(_)
		local clone = instance:Clone()
		local humanoid = clone:FindFirstChildOfClass("Humanoid")
		local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
		return {
			model = clone,
			humanoid = humanoid,
			animator = animator,
		}
	end
end

return createStaticModelSource