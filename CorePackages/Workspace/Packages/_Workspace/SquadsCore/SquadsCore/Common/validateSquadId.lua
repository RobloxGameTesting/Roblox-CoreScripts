local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent
local RegExp = require(parent.RegExp)

local regExp = RegExp("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")

local function validateSquadId(kind: string): boolean
	if kind and kind ~= "" and regExp:exec(kind) then
		return true
	end

	return false
end

return validateSquadId