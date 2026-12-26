local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local MomentsTypes = require(parent.MomentsTypes)

local function makeTextOverlayEditsForEditor(list, p, p2: number)
	local v = if p2 > 0 then p2 else 1

	if not list or #list == 0 then
		return { Dash.joinDeep(p, {
				scale = 1 / v,
			}) }
	end

	return Dash.map(list, function(item)
		local product = item.scale * v

		return Dash.joinDeep(item, {
			scale = 1 / v,
			textOverlayStyle = {
				fontSize = item.textOverlayStyle.fontSize * product,
			},
		})
	end)
end

return makeTextOverlayEditsForEditor