local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow

local function getTestId(p: string?, p2)
	if not FFlagLuaAppAddTestIdsForArrow then
		return nil
	end

	if not p then
		return nil
	end

	local text = `data-testid=--{p}`
	if p2 then
		text = `{text}-{tostring(p2)}`
	end

	return text
end

return { getTestId = getTestId }