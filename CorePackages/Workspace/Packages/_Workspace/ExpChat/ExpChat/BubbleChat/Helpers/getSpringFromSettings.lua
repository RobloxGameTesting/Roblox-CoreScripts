local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Otter = require(parent.Otter)

local function getSpringFromSettings(p, kind: string)
	local animation = if kind == "size" then p.SizeAnimation else p.TransparencyAnimation

	if animation.Enabled == false then
		return Otter.instant
	end

	local v = {
		dampingRatio = animation.SpringDampingRatio,
		frequency = animation.SpringFrequency,
	}

	return function(p)
		return Otter.spring(p, v)
	end
end

return getSpringFromSettings