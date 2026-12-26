local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useSectionHeaderLayout(object, p, flag: boolean, xOffset: number?, flag2: boolean?, flag3: boolean?)
	local tokens = useTokens()

	local incomingTransparency = React.useMemo(function()
		if object == nil then
			return nil
		end
		return object:map(function(value: number)
			return 1 - value
		end)
	end, { object })

	local titleSize = React.useMemo(function()
		if object == nil or p == nil then
			return nil
		end
		local size_1000 = tokens.Size.Size_1000
		return object:map(function(value: number): UDim2
			local yOffset = size_1000 * (1 - value)
			if flag and xOffset ~= nil then
				return UDim2.fromOffset(xOffset, yOffset)
			end
			return UDim2.new(1, 0, 0, yOffset)
		end)
	end, { object, p, flag, xOffset, tokens })

	local v = flag2 == nil or flag2
	local dividerRevealSize = React.useMemo(function()
		if object == nil or p == nil then
			return nil
		end

		local v2 = if v then tokens.Size.Size_200 * 2 + tokens.Stroke.Standard else tokens.Stroke.Standard
		return object:map(function(value: number)
			return UDim2.new(1, 0, 0, v2 * value)
		end)
	end, { object, v, p, tokens })

	local sectionPadding = React.useMemo(function()
		if object == nil then
			return nil
		end
		local small = if flag3 == true then tokens.Padding.Small else tokens.Padding.XXSmall
		local small2 = if flag3 == true then 0 else tokens.Padding.Small
		local bottom = object:map(function(value: number)
			return UDim.new(0, math.lerp(small, small2, value))
		end)
		return { bottom = bottom }
	end, { flag3, object, tokens })

	return {
		dividerRevealSize = dividerRevealSize,
		incomingTransparency = incomingTransparency,
		sectionPadding = sectionPadding,
		titleMinHeight = tokens.Size.Size_1000,
		titleSize = titleSize,
	}
end

return useSectionHeaderLayout