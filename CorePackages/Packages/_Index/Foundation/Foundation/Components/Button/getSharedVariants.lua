local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Constants = require(Foundation.Constants)
local Dash = require(parent.Dash)
local Types = require(Foundation.Components.Types)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local InputSize = require(Foundation.Enums.InputSize)

local function toStroke(border) -- 1 equivalent call inferred from this helper
	return {
		Color = border.Color3,
		Transparency = border.Transparency,
	}
end

local function createButtonVariantStyles(dict, key, flag: boolean?)
	local buttonVariantStyles = {}
	for k in ColorNamespace do
		local entry = dict[k]
		local v = if type(key) == "table" then { Foreground = Dash.get(entry, key) } else entry[key]
		buttonVariantStyles[k] = {
			container = {
				style = v.Background,
				stroke = if v.Border then toStroke(v.Border) else nil, -- inferred equivalent call
				stateLayer = {
					mode = Constants.COLOR_NAMESPACE_TO_STATE_LAYER_MODE[flag or false][k],
				},
			},
			content = { style = v.Foreground },
		}
	end
	return buttonVariantStyles
end

local function getButtonTypes(p)
	return {
		[ButtonVariant.Utility] = createButtonVariantStyles(p, "ActionUtility"),
		[ButtonVariant.Standard] = createButtonVariantStyles(p, "ActionStandard"),

		[ButtonVariant.Emphasis] = createButtonVariantStyles(p, "ActionEmphasis"),
		[ButtonVariant.Alert] = createButtonVariantStyles(p, "ActionAlert"),
		[ButtonVariant.SubEmphasis] = createButtonVariantStyles(p, "ActionSubEmphasis", true),

		[ButtonVariant.SoftEmphasis] = createButtonVariantStyles(p, "ActionSoftEmphasis"),
		[ButtonVariant.Subtle] = createButtonVariantStyles(p, "ActionSubtle"),
		[ButtonVariant.Text] = createButtonVariantStyles(p, { "Content", "Emphasis" }),
		[ButtonVariant.Link] = createButtonVariantStyles(p, { "Content", "Link" }),
		[ButtonVariant.OverMedia] = createButtonVariantStyles(p, "ActionOverMedia", true),
	}
end

local function getSizes(p)
	return {
		[InputSize.XSmall] = {
			container = { radius = p.Radius.Small, height = p.Size.Size_600 },
		},
		[InputSize.Small] = {
			container = { radius = p.Radius.Medium, height = p.Size.Size_800 },
		},
		[InputSize.Medium] = {
			container = { radius = p.Radius.Medium, height = p.Size.Size_1000 },
		},
		[InputSize.Large] = {
			container = { radius = p.Radius.Medium, height = p.Size.Size_1200 },
		},
	}
end

local function getSharedVariants(p)
	return { sizes = getSizes(p), types = getButtonTypes(p) }
end

return getSharedVariants