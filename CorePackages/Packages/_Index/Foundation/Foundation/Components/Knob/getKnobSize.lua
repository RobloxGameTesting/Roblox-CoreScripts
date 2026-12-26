local Foundation = script:FindFirstAncestor("Foundation")

local InputSize = require(Foundation.Enums.InputSize)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function getKnobSize(p, key): UDim2
	local size_s = {
		[InputSize.XSmall] = p.Size.Size_300,
		[InputSize.Small] = p.Size.Size_400,
		[InputSize.Medium] = p.Size.Size_500,
		[InputSize.Large] = p.Size.Size_600,
	}

	local size_ = size_s[key]
	return UDim2.fromOffset(size_, size_)
end

return getKnobSize