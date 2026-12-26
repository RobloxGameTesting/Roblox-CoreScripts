local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)

local Types = require(Foundation.Components.Types)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local IconSize = require(Foundation.Enums.IconSize)

local Radius = require(Foundation.Enums.Radius)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function getInputVariantsFactory(input)
	local common = {
		container = {
			fgStyle = input.Color.Shift.Shift_200,
			strokeStyle = input.Color.Stroke.Emphasis,
			strokeThickness = input.Stroke.Standard,
		},
	}

	local sizes = {
		[InputSize.XSmall] = { container = { tag = "size-full-600" } },
		[InputSize.Small] = { container = { tag = "size-full-800" } },
		[InputSize.Medium] = { container = { tag = "size-full-1000" } },
		[InputSize.Large] = { container = { tag = "size-full-1200" } },
	}
	local variants = {
		[InputVariant.Standard] = {},
		[InputVariant.Contrast] = {
			container = {
				fgStyle = input.Color.Shift.Shift_300,
				bgStyle = input.Color.Shift.Shift_200,
				strokeStyle = Dash.None,
			},
		},
		[InputVariant.Utility] = {
			container = {
				fgStyle = Dash.None,
				bgStyle = Dash.None,
				strokeStyle = Dash.None,
			},
		},
	}

	local errorState = {
		[true] = { container = { strokeStyle = input.Color.System.Alert } },
		[false] = {},
	}

	local focusedState = {
		[true] = {
			container = {
				strokeStyle = input.Color.System.Emphasis,
				strokeThickness = input.Stroke.Standard * 2,
			},
		},
		[false] = {},
	}

	local hoverState = {
		[true] = { container = { strokeThickness = input.Stroke.Standard * 2 } },
		[false] = {},
	}

	return {
		common = common,
		sizes = sizes,
		variants = variants,
		defaultRadius = {
			[InputSize.XSmall] = { container = { tag = { ["radius-small"] = true } } },
			[InputSize.Small] = { container = { tag = { ["radius-medium"] = true } } },
			[InputSize.Medium] = { container = { tag = { ["radius-medium"] = true } } },
			[InputSize.Large] = { container = { tag = { ["radius-medium"] = true } } },
		},

		radius = {
			[Radius.None] = { container = { tag = { ["radius-none"] = true } } },
			[Radius.XSmall] = { container = { tag = { ["radius-xsmall"] = true } } },
			[Radius.Small] = { container = { tag = { ["radius-small"] = true } } },
			[Radius.Medium] = { container = { tag = { ["radius-medium"] = true } } },
			[Radius.Large] = { container = { tag = { ["radius-large"] = true } } },
		},

		errorState = errorState,
		focusedState = focusedState,
		hoverState = hoverState,
	}
end

return getInputVariantsFactory