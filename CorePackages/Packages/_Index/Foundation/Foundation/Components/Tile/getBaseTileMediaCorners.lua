local Foundation = script:FindFirstAncestor("Foundation")

local Tokens = require(Foundation.Providers.Style.Tokens)

local udim = UDim.new(0, 0)

local function getBaseTileMediaCorners(p, flag: boolean?)
	local udim_2 = UDim.new(0, p.Radius.Medium)
	local udim_3 = if flag then udim else udim_2
	return {
		TopLeftRadius = udim_2,
		TopRightRadius = udim_2,
		BottomLeftRadius = udim_3,
		BottomRightRadius = udim_3,
	}
end

return getBaseTileMediaCorners