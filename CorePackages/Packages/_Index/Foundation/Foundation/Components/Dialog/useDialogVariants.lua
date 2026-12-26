local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local DialogSize = require(Foundation.Enums.DialogSize)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local useTokens = require(Foundation.Providers.Style.useTokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local useDialog = require(script.Parent.useDialog)

local maxWidths = {
	[DialogSize.Small] = 320,
	[DialogSize.Medium] = 480,
	[DialogSize.Large] = 640,
}

local function variantsFactory(props)
	return {
		common = {
			backdrop = { backgroundStyle = props.Color.Common.Backdrop },
			shadow = {
				tag = "auto-xy",
				imageStyle = props.Color.Extended.Black.Black_15,
			},
			container = { tag = "col align-x-center align-y-center size-full-full" },
			inner = { tag = "shrink-1 size-full-0 auto-y clip bg-surface-100 stroke-default" },

			body = { tag = "col size-full auto-y padding-bottom-xlarge" },
			heroMediaWrapper = { tag = "position-top-center size-full-full auto-y" },
			title = { tag = "size-full-0 auto-y" },
			titleText = { tag = "size-full-0 auto-y text-wrap text-align-x-left content-emphasis" },
			content = { tag = "fill size-full auto-y" },
			contentText = { tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top" },
			actionsLabel = { tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left text-align-y-top" },
		},

		size = {
			[DialogSize.Small] = {
				shadow = { tag = "padding-large" },
				inner = {
					maxWidth = maxWidths[DialogSize.Small],
					tag = "radius-large",
				},
				body = { tag = "gap-large padding-x-large" },
				closeAffordance = { offset = props.Size.Size_300 },
				heroMedia = {
					tag = "radius-top-large",
					offsetX = props.Padding.Large,
				},
				titleText = { tag = "text-heading-small" },
				contentText = { tag = "text-body-medium" },
				actionsLabel = { tag = "padding-top-large" },
			},

			[DialogSize.Medium] = {
				shadow = { tag = "padding-xlarge" },
				inner = {
					maxWidth = maxWidths[DialogSize.Medium],
					tag = "radius-large",
				},
				body = { tag = "gap-xlarge padding-x-xlarge" },
				closeAffordance = { offset = props.Size.Size_400 },
				heroMedia = {
					tag = "radius-top-large",
					offsetX = props.Padding.XLarge,
				},
				titleText = { tag = "text-heading-medium" },
				contentText = { tag = "text-body-medium" },
				actionsLabel = { tag = "padding-top-xlarge" },
			},

			[DialogSize.Large] = {
				shadow = { tag = "padding-xlarge" },
				inner = {
					maxWidth = maxWidths[DialogSize.Large],
					tag = "radius-large",
				},
				body = { tag = "gap-xlarge padding-x-xlarge" },
				closeAffordance = { offset = props.Size.Size_400 },
				heroMedia = {
					tag = "radius-top-large",
					offsetX = props.Padding.XLarge,
				},
				titleText = { tag = "text-heading-large" },
				contentText = { tag = "text-body-large" },
				actionsLabel = { tag = "padding-top-xlarge" },
			},
		},
	}
end

function useDialogVariants()
	local tokens = useTokens()
	local variants = VariantsContext.useVariants("Dialog", variantsFactory, tokens)
	local dialog = useDialog()

	return composeStyleVariant(variants.common, variants.size[dialog.responsiveSize])
end

return {
	useDialogVariants = useDialogVariants,
	DIALOG_SIZES = maxWidths,
}