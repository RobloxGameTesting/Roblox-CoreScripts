local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local React = require(parent.React)

local Image = Foundation.Image
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

preloadAsset("pictograms/find_people")
local pictogramsfind_people = Assets["pictograms/find_people"] or {}

local function PeoplePickerEmptyState(props)
	local tokens = useTokens()
	local testId = props.testId or "people-picker-empty-state"

	return React.createElement(View, {
		tag = "col align-x-center size-full-0 auto-y padding-y-large",
		testId = testId,
	}, {
		Image = React.createElement(Image, {
			Image = pictogramsfind_people.assetId,
			imageStyle = tokens.Color.Content.Emphasis,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(320 * tokens.Config.UI.Scale, 180 * tokens.Config.UI.Scale),
			testId = `{testId}--image`,
		}),
	})
end

return PeoplePickerEmptyState