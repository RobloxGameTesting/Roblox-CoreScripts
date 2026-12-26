local Foundation = script:FindFirstAncestor("Foundation")

local MediaScrimType = require(Foundation.Enums.MediaScrimType)
local Tokens = require(Foundation.Providers.Style.Tokens)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(_)
	return {
		scrims = {
			[MediaScrimType.RightToLeft] = {
				rotation = 0,
				transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.3),
					NumberSequenceKeypoint.new(0.787, 0),
					NumberSequenceKeypoint.new(1, 0),
				}),
			},
			[MediaScrimType.LeftToRightHeavy] = {
				rotation = 0,
				transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.79, 0.3),
					NumberSequenceKeypoint.new(1, 0.3),
				}),
			},
			[MediaScrimType.LeftToRightLight] = {
				rotation = 0,
				transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.5, 0.4),
					NumberSequenceKeypoint.new(1, 0.9),
				}),
			},
			[MediaScrimType.BottomToTop] = {
				rotation = 90,
				transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.4),
					NumberSequenceKeypoint.new(0.25, 0.4),
					NumberSequenceKeypoint.new(1, 0),
				}),
			},
		},
	}
end

local function useScrimGradientVariants(p, key)
	return VariantsContext.useVariants("CardMediaScrim", variantsFactory, p).scrims[key]
end

return useScrimGradientVariants