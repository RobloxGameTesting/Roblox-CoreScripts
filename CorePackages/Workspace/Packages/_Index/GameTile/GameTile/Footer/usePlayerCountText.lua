local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local useAbbreviatedNumberLocalization = require(parent.Localization).Hooks.useAbbreviatedNumberLocalization

local function usePlayerCountText(p: number?)
	local abbreviatedNumberLocalization = useAbbreviatedNumberLocalization(p)
	if abbreviatedNumberLocalization == nil or p == -1 then
		return "--"
	end

	return abbreviatedNumberLocalization
end

return usePlayerCountText