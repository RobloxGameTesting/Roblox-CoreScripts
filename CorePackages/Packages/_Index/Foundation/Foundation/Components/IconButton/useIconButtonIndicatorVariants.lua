local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)

local IconButtonIndicatorType = require(Foundation.Enums.IconButtonIndicatorType)

local InputSize = require(Foundation.Enums.InputSize)

local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function fn(p)
	local function buildOffset(x: number) -- 6 equivalent calls inferred from this helper
		return { offset = x * p.Config.UI.Scale }
	end

	local function buildOffsets(p: number, p2: number, p3: number, p4: number)
		return {
			[InputSize.XSmall] = buildOffset(p), -- inferred equivalent call
			[InputSize.Small] = buildOffset(p2), -- inferred equivalent call
			[InputSize.Medium] = buildOffset(p3), -- inferred equivalent call
			[InputSize.Large] = buildOffset(p4), -- inferred equivalent call
		}
	end

	local function buildCountOffsets(a: number, b: number) -- 4 equivalent calls inferred from this helper
		return {
			[InputSize.Medium] = buildOffset(a), -- inferred equivalent call
			[InputSize.Large] = buildOffset(b), -- inferred equivalent call
		}
	end

	local function buildDots(offsets, offsets2) -- 4 equivalent calls inferred from this helper
		return {
			[IconButtonIndicatorType.Activity] = offsets,
			[IconButtonIndicatorType.Status] = offsets2,
		}
	end

	local types = {
		[IconButtonIndicatorType.Activity] = { verticalDirection = -1 },
		[IconButtonIndicatorType.Status] = { verticalDirection = 1 },
	}
	local v = { size = StatusIndicatorSize.Small }
	local v2 = { size = StatusIndicatorSize.XXSmall }
	return {
		types = types,
		sizes = {
			[IconButtonIndicatorType.Activity] = {
				[InputSize.XSmall] = { size = StatusIndicatorSize.XSmall },
				[InputSize.Small] = v,
				[InputSize.Medium] = v,
				[InputSize.Large] = v,
			},
			[IconButtonIndicatorType.Status] = {
				[InputSize.XSmall] = v2,
				[InputSize.Small] = v2,
				[InputSize.Medium] = v2,
				[InputSize.Large] = { size = StatusIndicatorSize.XSmall },
			},
		},

		utility = {
			offsets = {
				dots = buildDots(buildOffsets(7, 9, 10, 11), buildOffsets(6, 8, 10, 11)), -- inferred equivalent call
				count = buildCountOffsets(12, 16), -- inferred equivalent call
			},
			overMediaOffsets = { count = buildCountOffsets(12, 12) }, -- inferred equivalent call
		},

		rounded = {
			offsets = {
				dots = buildDots(buildOffsets(10, 13, 17, 21), buildOffsets(10, 14, 18, 21)), -- inferred equivalent call
				count = buildCountOffsets(16, 20), -- inferred equivalent call
			},

			overMediaOffsets = {
				dots = buildDots(buildOffsets(6, 8, 11, 14), buildOffsets(7, 10, 13, 15)), -- inferred equivalent call
			},
		},

		circular = {
			offsets = {
				dots = buildDots(buildOffsets(9, 12, 15, 17), buildOffsets(8, 11, 14, 16)), -- inferred equivalent call
				count = buildCountOffsets(15, 18), -- inferred equivalent call
			},
			overMediaOffsets = {},
		},
	}
end

return function(p, key, flag: boolean, flag2: boolean, key2, flag3: boolean, flag4: boolean)
	local variants = VariantsContext.useVariants("IconButtonIndicator", fn, p)

	local v
	if not flag then
		v = variants.utility
	elseif flag2 then
		v = variants.circular
	else
		v = variants.rounded
	end

	local function getOffset(offsets) -- 2 equivalent calls inferred from this helper
		local v = if flag3 then offsets.count elseif offsets.dots then offsets.dots[key2] else nil
		return if v then v[key] else {}
	end

	return Dash.join(
		variants.types[key2],
		variants.sizes[key2][key],
		getOffset(v.offsets), -- inferred equivalent call
		if flag4 then getOffset(v.overMediaOffsets) else {} -- inferred equivalent call
	)
end