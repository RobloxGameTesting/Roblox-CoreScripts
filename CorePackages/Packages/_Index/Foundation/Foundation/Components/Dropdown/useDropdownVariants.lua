local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)

local Types = require(Foundation.Components.Types)

local ControlState = require(Foundation.Enums.ControlState)

local InputSize = require(Foundation.Enums.InputSize)

local IconSize = require(Foundation.Enums.IconSize)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)
local getInputVariantsFactory = require(Foundation.Components.InputField.getInputVariantsFactory)

local function variantsFactory()
	local sizes = {
		[InputSize.XSmall] = {
			container = { tag = "gap-small size-full-600 padding-small radius-small" },
			text = { tag = "text-body-small" },
			arrow = { size = IconSize.XSmall },
		},
		[InputSize.Small] = {
			container = { tag = "gap-small size-full-800 padding-medium radius-medium" },
			text = { tag = "text-body-small" },
			arrow = { size = IconSize.Small },
		},
		[InputSize.Medium] = {
			container = { tag = "gap-small size-full-1000 padding-medium radius-medium" },
			text = { tag = "text-body-medium" },
			arrow = { size = IconSize.Medium },
		},
		[InputSize.Large] = {
			container = { tag = "gap-small size-full-1200 padding-medium radius-medium" },
			text = { tag = "text-body-large" },
			arrow = { size = IconSize.Large },
		},
	}

	local states = {
		[ControlState.Disabled] = {
			container = nil,
			text = { tag = "content-muted" },
		},
		[ControlState.Initialize] = {
			container = nil,
			text = { tag = "content-default" },
		},
		[ControlState.Default] = nil,
		[ControlState.Hover] = nil,
		[ControlState.Pressed] = nil,
	}

	local mapped = Dash.map(states, function(state)
		return Dash.join(state, {
			text = { tag = "content-muted" },
		})
	end)

	return {
		common = {
			container = { tag = "row flex-x-between align-y-center" },
			text = { tag = "shrink auto-xy text-truncate-split content-emphasis" },
		},

		sizes = sizes,
		states = states,
		placeholderStates = mapped,
	}
end

return function(p, key, p2, key2, flag: boolean, flag2: boolean, flag3: boolean, flag4: boolean)
	local variants = VariantsContext.useVariants("Dropdown", variantsFactory, p)
	local variants2 = VariantsContext.useVariants("InputField", getInputVariantsFactory, p)
	local variant = variants2.variants[p2 or InputVariant.Standard]

	return composeStyleVariant(
		variants2.common,
		variants.common,
		variants2.sizes[key],
		variants.sizes[key],
		if p2 ~= InputVariant.Utility then variant else {},
		variants2.hoverState[flag4],
		variants2.focusedState[flag3],
		variants2.errorState[flag2],
		if flag then variants.placeholderStates[key2] else variants.states[key2],
		if p2 == InputVariant.Utility then variant else {}
	)
end