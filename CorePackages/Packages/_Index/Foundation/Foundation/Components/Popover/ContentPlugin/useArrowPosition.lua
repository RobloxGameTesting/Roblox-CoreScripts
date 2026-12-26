local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)
local useTokens = require(Foundation.Providers.Style.useTokens)

local shadowSize = if Flags.FoundationPluginShadowSize then Constants.PLUGIN_SHADOW_SIZE else Constants.SHADOW_SIZE

local function useArrowPosition(object, to, p, p2: number, p3: number, instance)
	local tokens = useTokens()
	local result = React.useMemo(function()
		if p == Radius.XSmall then
			return tokens.Size.Size_50
		elseif p == Radius.Small then
			return tokens.Size.Size_100
		elseif p == Radius.Medium then
			return tokens.Size.Size_200
		elseif p == Radius.Large then
			return tokens.Size.Size_300
		end

		return 0
	end, { p, tokens })

	return object:map(function(vector: UDim2): UDim2
		local offset = vector.X.Offset
		local yOffset = vector.Y.Offset

		local v = result
		if p == Radius.Circle then
			v = math.min(offset, yOffset) / 2
		end

		local min = v + p3
		local isTop = to == PopoverSide.Top or to == PopoverSide.Bottom
		local offset2 = if isTop then offset else yOffset
		local value

		if instance and typeof(instance) == "Instance" then
			local absoluteSize = instance.AbsoluteSize
			local v2 = if isTop then absoluteSize.X else absoluteSize.Y

			local v3 = if p2 == 0 then 0 elseif p2 == 0.5 then (offset2 - v2) / 2 else offset2 - v2

			local clamped = math.max(0, v3)
			local min2 = math.min(offset2, v3 + v2)

			if clamped <= min2 then
				value = (clamped + min2) / 2
			elseif offset2 < v3 then
				value = offset2 - p3
			else
				value = p3
			end
		else
			value = offset2 * p2
		end

		local max = offset2 - min
		local v2 = if min <= max then math.clamp(value, min, max) else offset2 / 2

		if isTop then
			return UDim2.fromOffset(
				shadowSize + v2,
				shadowSize + (if to == PopoverSide.Top then yOffset else 0)
			)
		end
		return UDim2.fromOffset(
			shadowSize + (if to == PopoverSide.Left then offset else 0),
			shadowSize + v2
		)
	end)
end

return useArrowPosition