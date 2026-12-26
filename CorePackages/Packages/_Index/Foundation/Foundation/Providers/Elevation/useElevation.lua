local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local ElevationProvider = require(script.Parent.ElevationProvider)
local elevation = require(script.Parent.elevation)

local useElevationManager = ElevationProvider.useElevationManager
local useOwnerToken = ElevationProvider.useOwnerToken

local function useElevation(layer, p)
	local elevationManager = useElevationManager()
	local owner = useOwnerToken()

	local result = React.useMemo(
		function()
			local reserve = owner ~= nil and owner.layer == layer

			if p.stackAboveOwner then
				if not owner then
					return elevationManager.acquire(layer, { reserve = false })
				end
				if reserve then
					return elevationManager.acquire(layer, { reserve = true, owner = owner })
				end

				return {
					layer = layer,
					index = -1,
					zIndex = owner.zIndex + 1,
				}
			end

			return elevationManager.acquire(layer, { reserve = reserve })
		end,
		{
			layer,
			owner,
			elevationManager,
			p.stackAboveOwner,
		}
	)

	React.useEffect(
		function()
			return function()
				if result.index ~= nil and result.index >= 0 then
					elevationManager.releaseIfTop(layer, result.index)
				end
			end
		end,
		{
			layer,
			result.index,
		}
	)

	return result
end

return useElevation