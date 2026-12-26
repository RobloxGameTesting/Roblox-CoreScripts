local Foundation = script:FindFirstAncestor("Foundation")

local useScreenSize = require(Foundation.Components.Sheet.useScreenSize)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useSurfaceWidth(p: number, p2: number, value: number?): (number, number)
	local tokens = useTokens()
	local screenSize = useScreenSize()
	local x = math.max(screenSize.X - tokens.Size.Size_1200 - p2, 0)
	local min = math.min(p, x)
	local sum = min + p2 + (value or 0)
	return min, sum
end

return useSurfaceWidth