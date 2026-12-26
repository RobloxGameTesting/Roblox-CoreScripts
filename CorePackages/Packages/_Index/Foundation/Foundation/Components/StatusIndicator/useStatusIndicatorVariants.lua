local Foundation = script:FindFirstAncestor("Foundation")

local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)

local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)

local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)

local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local indexBindable = require(Foundation.Utility.indexBindable)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)
local devAssert = require(Foundation.Utility.devAssert)

local Constants = require(Foundation.Constants)
local getStatusIndicatorMaskWidth = require(script.Parent.getStatusIndicatorMaskWidth)
local getStatusIndicatorSize = require(script.Parent.getStatusIndicatorSize)

local font = Font.new(Constants.BUILDER_SANS_FONT_ASSET, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)

function variantsFactory(data)
	local common = {
		content = {
			tag = "auto-xy text-align-x-left",

			font = font,
			typography = data.Typography.LabelSmall,
		},
		stroke = { Thickness = getStatusIndicatorMaskWidth(data) },
	}

	local variants = {
		[StatusIndicatorVariant.Alert] = {
			container = { tag = "bg-system-alert" },
			content = { style = data.DarkMode.Content.Emphasis },
		},
		[StatusIndicatorVariant.Success] = {
			container = { tag = "bg-system-success" },
			content = { style = data.LightMode.Content.Emphasis },
		},
		[StatusIndicatorVariant.Warning] = {
			container = { tag = "bg-system-warning" },
			content = { style = data.LightMode.Content.Emphasis },
		},
		[StatusIndicatorVariant.Emphasis] = {
			container = { tag = "bg-system-emphasis" },
			content = { style = data.DarkMode.Content.Emphasis },
		},
		[StatusIndicatorVariant.Neutral] = {
			container = { tag = "bg-system-neutral" },
			content = { style = data.Inverse.Content.Emphasis },
		},
		[StatusIndicatorVariant.Standard] = {
			container = { tag = "bg-action-standard" },
			content = { style = data.Color.Content.Emphasis },
		},
		[StatusIndicatorVariant.Contrast_Experiment] = {
			container = { tag = "bg-system-contrast" },
			content = { style = data.Inverse.Content.Emphasis },
		},
		[StatusIndicatorVariant.Voice] = {
			container = { backgroundStyle = data.Color.Extended.Orange.Orange_600 },
		},
	}

	local hasValue = {
		[true] = {
			container = { tag = "row align-x-center align-y-center auto-x padding-xsmall" },
		},
	}

	local shape = {
		[StatusIndicatorShape.Circle] = {
			container = { tag = "radius-circle" },
			stroke = { LineJoinMode = Enum.LineJoinMode.Round },
		},
		[StatusIndicatorShape.Ring] = {
			container = { tag = "align-x-center align-y-center radius-circle" },
			ring = { tag = "radius-circle bg-surface-100" },
			stroke = { LineJoinMode = Enum.LineJoinMode.Round },
		},
		[StatusIndicatorShape.Square] = {
			container = { tag = "radius-none" },
			stroke = { LineJoinMode = Enum.LineJoinMode.Miter },
		},
	}

	local function squareSize(p, flag: boolean, value: number?): UDim2 -- 14 equivalent calls inferred from this helper
		local product = getStatusIndicatorSize(data, p, flag) * (value or 1)
		return UDim2.fromOffset(product, product)
	end

	local sizes = {
		[StatusIndicatorSize.XXSmall] = {
			container = { size = squareSize(StatusIndicatorSize.XXSmall, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.XXSmall, false, 0.5) }, -- inferred equivalent call
		},
		[StatusIndicatorSize.XSmall] = {
			container = { size = squareSize(StatusIndicatorSize.XSmall, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.XSmall, false, 0.5) }, -- inferred equivalent call
		},
		[StatusIndicatorSize.Small] = {
			container = { size = squareSize(StatusIndicatorSize.Small, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.Small, false, 0.5) }, -- inferred equivalent call
		},
		[StatusIndicatorSize.Medium] = {
			container = { size = squareSize(StatusIndicatorSize.Medium, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.Medium, false, 0.5) }, -- inferred equivalent call
		},
		[StatusIndicatorSize.Large] = {
			container = { size = squareSize(StatusIndicatorSize.Large, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.Large, false, 0.5) }, -- inferred equivalent call
		},
		[StatusIndicatorSize.Pictogram] = {
			container = { size = squareSize(StatusIndicatorSize.Pictogram, false) }, -- inferred equivalent call
			ring = { size = squareSize(StatusIndicatorSize.Pictogram, false, 0.5) }, -- inferred equivalent call
		},
	}

	local v = {
		container = { size = squareSize(StatusIndicatorSize.Small, true) }, -- inferred equivalent call
	}
	local v2 = {
		container = { size = squareSize(StatusIndicatorSize.Large, true) }, -- inferred equivalent call
		content = { typography = data.Typography.LabelMedium },
	}

	return {
		common = common,
		variants = variants,
		hasValue = hasValue,
		shape = shape,
		sizes = sizes,
		numericSizes = {
			[StatusIndicatorSize.XXSmall] = v,
			[StatusIndicatorSize.XSmall] = v,
			[StatusIndicatorSize.Small] = v,
			[StatusIndicatorSize.Medium] = v,
			[StatusIndicatorSize.Large] = v2,
			[StatusIndicatorSize.Pictogram] = v2,
		},
	}
end

return function(p, key, flag: boolean, key2, key3, p2)
	devAssert(
		key ~= StatusIndicatorVariant.Contrast_Experiment,
		"Contrast is not a supported StatusIndicator variant."
	)
	devAssert(
		not (key == StatusIndicatorVariant.Alert and flag),
		"Alert is not a supported numeric StatusIndicator variant."
	)

	local v
	if p2 then
		v = {
			stroke = {
				Color = indexBindable(p2, "Color3"),
				Transparency = indexBindable(p2, "Transparency"),
			},
		}
	end

	local variants = VariantsContext.useVariants("StatusIndicator", variantsFactory, p)

	return composeStyleVariant(
		variants.common,
		variants.variants[key],
		variants.hasValue[flag],
		variants.shape[key2],
		if flag then variants.numericSizes[key3] else variants.sizes[key3],
		v
	)
end