local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local InputType = require(parent3.Enums.InputType)
local parent4 = parent3.Parent
local Cryo = require(parent4.Cryo)
local Types = require(parent.ShortcutBar.Types)

local Utilities = {}
local function fn(key) -- 1 equivalent call inferred from this helper
	return function(p, _)
		local icon = p.icon
		if typeof(icon) == "string" or typeof(icon) == "table" and icon.Image then
			return
		end

		if
			typeof(icon) == "EnumItem"
			or #icon > 0 and typeof(icon[1]) == "EnumItem" and key == InputType.MouseAndKeyboard
		then
			return p
		end

		if icon[key] then
			return Cryo.Dictionary.join(p, { icon = icon[key] })
		end
	end
end

function Utilities.filterItems(p, p2)
	local filtered = Cryo.List.filter(p, function(p, _)
		local icon = p.icon

		return typeof(icon) == "string" or typeof(icon) == "table" and icon.Image
	end)

	if not p2 then
		return filtered
	end

	assert(p2, "Assert inputType not nil at this point to silence type checker")
	filtered = Cryo.List.join(filtered, Cryo.List.filterMap(p, fn(p2))) -- inferred equivalent call

	return filtered
end

return Utilities