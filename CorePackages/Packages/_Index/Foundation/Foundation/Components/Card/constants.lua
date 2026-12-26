local Foundation = script:FindFirstAncestor("Foundation")

local CardDensity = require(Foundation.Enums.CardDensity)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)

return {
	DEFAULT_HEADER_SIZES = {
		[CardDensity.Compact] = CardHeaderSize.Small,
		[CardDensity.Default] = CardHeaderSize.Medium,
		[CardDensity.Comfortable] = CardHeaderSize.Large,
	},
}