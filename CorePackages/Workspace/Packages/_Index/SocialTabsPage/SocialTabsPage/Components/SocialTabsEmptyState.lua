local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Image = Foundation.Image
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

preloadAsset("pictograms/collaborators")
local pictogramscollaborators = Assets["pictograms/collaborators"] or {}

local function SocialTabsEmptyState(props)
	local tokens = useTokens()
	local yOffset = 180 * tokens.Config.UI.Scale
	local xOffset = 320 * tokens.Config.UI.Scale

	return React.createElement(
		View,
		{ tag = "col align-x-center align-y-center size-full" },
		{
			EmptyContainer = React.createElement(
				View,
				{ tag = "col align-x-center size-full-0 auto-y" },
				{
					Illustration = React.createElement(Image, {
						LayoutOrder = 1,
						Image = pictogramscollaborators.assetId,
						imageStyle = tokens.Color.Content.Emphasis,
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.new(0, xOffset, 0, yOffset),
						tag = "position-top-center anchor-top-center",
					}),
					EmptyText = React.createElement(Text, {
						LayoutOrder = 2,
						tag = "size-full-0 auto-y text-body-medium",
						Text = props.text,
					}),
				}
			),
		}
	)
end

return SocialTabsEmptyState