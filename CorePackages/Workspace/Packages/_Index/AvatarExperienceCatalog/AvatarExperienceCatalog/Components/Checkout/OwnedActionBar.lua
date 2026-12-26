local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local useLocalization = Localization.Hooks.useLocalization

local FFlagAXShowMoreButtonOnOwnedItems = AvatarExperienceFlags.FFlagAXShowMoreButtonOnOwnedItems

local forwardRef = React.forwardRef(function(p, ref)
	local tokens = Foundation.Hooks.useTokens()
	local udim = UDim2.fromScale(1, 0)
	local udim_2 = UDim2.fromScale(0, 1)

	local localization = useLocalization({ manageInCustomize = "Feature.Catalog.Action.Checkout.ManageInCustomize" })

	return React.createElement(Foundation.View, {
		tag = {
			["row items-center gap-medium anchor-bottom-left size-full-0 auto-y padding-x-xlarge padding-y-large bg-surface-0"] = FFlagAXShowMoreButtonOnOwnedItems,
			["row items-center auto-y size-full-0 padding-y-large padding-x-xlarge bg-surface-0 anchor-bottom-left"] = not FFlagAXShowMoreButtonOnOwnedItems,
		},
		ref = ref,
		backgroundStyle = {
			Color3 = tokens.Color.Surface.Surface_0.Color3,
			Transparency = tokens.Color.Surface.Surface_0.Transparency,
		},
		Size = udim,
		Position = udim_2,
		ZIndex = 3,
	}, {
		ActionButton = React.createElement(Foundation.Button, {
			text = localization.manageInCustomize,
			onActivated = p.onActivated,
			variant = Foundation.Enums.ButtonVariant.Standard,
			size = Foundation.Enums.ButtonSize.Medium,
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			LayoutOrder = if FFlagAXShowMoreButtonOnOwnedItems then 1 else nil,
		}),
		MoreButton = if FFlagAXShowMoreButtonOnOwnedItems and p.onMoreButtonActivated
			then React.createElement(Foundation.Button, {
				icon = "circle-three-dots-horizontal",
				onActivated = p.onMoreButtonActivated,
				variant = Foundation.Enums.ButtonVariant.Standard,
				size = Foundation.Enums.ButtonSize.Medium,
				LayoutOrder = 2,
			})
			else nil,
	})
end)

return React.memo(forwardRef)