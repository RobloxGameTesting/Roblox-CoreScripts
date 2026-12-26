local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local React = require(parent.React)

local Image = Foundation.Image
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

preloadAsset("pictograms/find_people")
local pictogramsfind_people = Assets["pictograms/find_people"] or {}

local function SearchEmptyState(props)
	local tokens = useTokens()
	local testId = props.testId or "SearchEmptyState"

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center align-y-center size-full",
		testId = testId,
	}, {
		Image = React.createElement(Image, {
			Image = pictogramsfind_people.assetId,
			imageStyle = tokens.Color.Content.Emphasis,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(320 * tokens.Config.UI.Scale, 180 * tokens.Config.UI.Scale),
			testId = `{testId}.Image`,
		}),
	})
end

return SearchEmptyState