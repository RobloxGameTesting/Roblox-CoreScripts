local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local function calculateScaled(item: number, item2: number): number -- 1 equivalent call inferred from this helper
	return item + item2 * (1 - item)
end

local function mergeBindableScalar(value, p)
	return React.joinBindings(if typeof(value) == "number" then { p } else { p, value })
		:map(function(list)
			local item = list[1]
			local item2 = list[2] or value

			if item2 == nil then return 1 end
			return calculateScaled(item2, item) -- inferred equivalent call
		end)
end
return mergeBindableScalar