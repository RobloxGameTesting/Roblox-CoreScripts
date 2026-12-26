local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local CatalogOffersBannerView = require(script.Parent.CatalogOffersBannerView)
local useCatalogOffersBannerViewModel = require(script.Parent.useCatalogOffersBannerViewModel)

local function CatalogOffersBanner(props)
	local catalogOffersBannerViewModel = useCatalogOffersBannerViewModel({
		Size = props.Size,
		Position = props.Position,
		onBannerVisibleChanged = props.onOffersBannerVisibleChanged,
	})
	if catalogOffersBannerViewModel.status == "hidden" then
		return nil
	end
	if catalogOffersBannerViewModel.modals then
		return React.createElement(React.Fragment, nil, {
			Banner = React.createElement(CatalogOffersBannerView, catalogOffersBannerViewModel.viewProps),
			Modals = catalogOffersBannerViewModel.modals,
		})
	end
	return React.createElement(CatalogOffersBannerView, catalogOffersBannerViewModel.viewProps)
end

return CatalogOffersBanner