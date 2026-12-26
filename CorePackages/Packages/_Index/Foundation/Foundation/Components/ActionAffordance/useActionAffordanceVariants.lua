local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)

local InputSize = require(Foundation.Enums.InputSize)

local Types = require(Foundation.Components.Types)

local IconSize = require(Foundation.Enums.IconSize)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)
local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local Constants = require(Foundation.Constants)
local getSharedVariants = require(Foundation.Components.Button.getSharedVariants)

local function fn(data)
	local common = {
		container = { tag = "row align-x-center align-y-center auto-xy clip" },
	}

	local sharedVariants = getSharedVariants(data)

	local function squareSize(key): UDim2 -- 3 equivalent calls inferred from this helper
		local height = sharedVariants.sizes[key].container.height
		return UDim2.fromOffset(height, height)
	end

	local sizes = {
		[true] = {
			[InputSize.XSmall] = {
				container = {
					size = squareSize(InputSize.XSmall), -- inferred equivalent call
					padding = UDim.new(0, data.Size.Size_100),
				},
				content = { iconSize = IconSize.Small },
			},
			[InputSize.Small] = {
				container = {
					size = squareSize(InputSize.Small), -- inferred equivalent call
					padding = UDim.new(0, data.Size.Size_150),
				},
				content = { iconSize = IconSize.Medium },
			},
			[InputSize.Medium] = {
				container = {
					size = squareSize(InputSize.Medium), -- inferred equivalent call
					padding = UDim.new(0, data.Size.Size_200),
				},
				content = { iconSize = IconSize.Large },
			},
		},
		[false] = {
			[InputSize.XSmall] = { content = { iconSize = IconSize.XSmall } },
			[InputSize.Small] = { content = { iconSize = IconSize.Small } },
			[InputSize.Medium] = { content = { iconSize = IconSize.Large } },
		},
	}

	local types = {
		[ActionAffordanceVariant.OverMedia] = Dash.map(ColorNamespace, function()
			return {
				container = { tag = "bg-over-media-0" },
				content = { style = data.Color.Content.Emphasis },
			}
		end),
	}

	local mapped = Dash.map(ColorNamespace, function(key)
		return {
			container = {
				stateLayer = { mode = Constants.COLOR_NAMESPACE_TO_STATE_LAYER_MODE[false][key] },
			},
			content = { style = data[key].Content.Emphasis },
		}
	end)
	types[ActionAffordanceVariant.Utility] = mapped
	types[ActionAffordanceVariant.UtilityCompact] = mapped

	return {
		common = common,
		types = types,
		sizes = sizes,
		padding = {
			[true] = { container = { radius = data.Radius.Medium } },
			[false] = { container = { radius = data.Radius.XSmall } },
		},

		circular = {
			[true] = { container = { radius = data.Radius.Circle } },
			[false] = {},
		},
	}
end

return function(p, key, key2, p2, flag: boolean)
	local variants = VariantsContext.useVariants("ActionAffordance", fn, p)
	local isOverMedia = key2 == ActionAffordanceVariant.OverMedia
	local flag2 = key2 ~= ActionAffordanceVariant.UtilityCompact

	return composeStyleVariant(
		variants.common,
		variants.types[key2][p2 or ColorNamespace.Color],
		variants.sizes[flag2][key],
		variants.padding[flag2],
		variants.circular[isOverMedia or flag]
	)
end