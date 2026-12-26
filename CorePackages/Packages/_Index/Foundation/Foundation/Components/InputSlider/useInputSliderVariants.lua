local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local Flags = require(Foundation.Utility.Flags)
local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local getDisabledStyle = require(Foundation.Utility.getDisabledStyle)

local InputVariant = require(Foundation.Enums.InputVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(data)
	local common = {
		container = { tag = "col gap-small auto-y" },
		field = {
			tag = "size-full-600 radius-small",
			backgroundStyle = {
				Color3 = data.Color.Extended.White.White_100.Color3,
				Transparency = 0.001,
			},
			cursor = {
				radius = UDim.new(0, data.Radius.Small),
				offset = data.Stroke.Thick,
				borderWidth = data.Stroke.Thick,
			},
		},
		textBox = { tag = "text-body-small text-align-x-left text-align-y-center gui-object-defaults" },
		suffix = { tag = "auto-xy text-body-small" },
		fill = {
			filledStyle = data.Color.Shift.Shift_300,
			unfilledStyle = data.Color.Shift.Shift_200,
		},
	}

	local stroke = {
		[true] = { field = { tag = "stroke-standard stroke-position-inner stroke-system-emphasis" } },
		[false] = {},
	}

	local disabledStyle = getDisabledStyle(data.Color.Content.Default, true)

	local content = {
		[true] = {
			textBox = { tag = "content-emphasis" },
			suffix = { tag = "content-default" },
		},
		[false] = {
			textBox = { tag = "content-default" },
			suffix = { tag = "content-muted" },
		},
	}

	local disabled = {
		textBox = {
			TextColor3 = disabledStyle.Color3,
			TextTransparency = disabledStyle.Transparency,
		},
		suffix = { textStyle = getDisabledStyle(data.Color.Content.Muted, true) },
		fill = {
			filledStyle = getDisabledStyle(common.fill.filledStyle, true),
			unfilledStyle = getDisabledStyle(common.fill.unfilledStyle, true),
		},
	}

	local v = { field = { tag = "stroke-standard stroke-position-inner stroke-system-emphasis" } }
	local v2 = { field = { tag = "stroke-standard stroke-position-inner stroke-emphasis" } }
	local outline = {
		[InputVariant.Standard] = { [true] = v, [false] = v2 },
		[InputVariant.Contrast] = { [true] = v, [false] = {} },
		[InputVariant.Utility] = { [true] = {}, [false] = {} },
	}

	local function getTrackFill(filledStyle, unfilledStyle)
		return {
			[true] = {
				fill = {
					filledStyle = getDisabledStyle(filledStyle, true),
					unfilledStyle = getDisabledStyle(unfilledStyle, true),
				},
			},
			[false] = { fill = { filledStyle = filledStyle, unfilledStyle = unfilledStyle } },
		}
	end

	return {
		common = common,
		stroke = stroke,
		content = content,
		disabled = disabled,
		outline = outline,
		trackFill = {
			[InputVariant.Standard] = getTrackFill(data.Color.Shift.Shift_300, data.Color.Shift.Shift_100),
			[InputVariant.Contrast] = getTrackFill(data.Color.Shift.Shift_400, data.Color.Shift.Shift_200),
			[InputVariant.Utility] = getTrackFill(data.Color.None, data.Color.None),
		},
	}
end

return function(p, flag: boolean, flag2: boolean, key, flag3: boolean)
	local variants = VariantsContext.useVariants("InputSlider", variantsFactory, p)
	local v = if flag2 then variants.disabled else variants.content[flag]
	if Flags.FoundationInputSliderVariant then
		local key2 = if key == InputVariant.Utility and flag3 then InputVariant.Standard else key

		return composeStyleVariant(
			variants.common,
			variants.outline[key][flag],
			v,
			variants.trackFill[key2][flag2]
		)
	end
	return composeStyleVariant(variants.common, variants.stroke[flag], v)
end