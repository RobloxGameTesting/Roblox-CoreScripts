local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)

local Button = Foundation.Button
local Image = Foundation.Image
local Loading = Foundation.Loading
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens

local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

preloadAsset("pictograms/collaborators")
preloadAsset("pictograms/alert")

local GiftStateEnum = require(script.Parent.GiftStateEnum)

local function GiftStateView(props)
	local hasOnRetry = props.retryLabel ~= nil and props.onRetry ~= nil
	local tokens = useTokens()
	local state = props.state
	local v
	if state == GiftStateEnum.Empty then
		v = Assets["pictograms/collaborators"]
	elseif state == GiftStateEnum.Error or state == GiftStateEnum.Blocked then
		v = Assets["pictograms/alert"]
	end

	return React.createElement(View, {
		tag = "col align-x-center gap-medium size-full-0 auto-y padding-y-xxlarge",
		testId = `gift-state-{string.lower(state)}`,
	}, {
		Loading = if state == GiftStateEnum.Loading
			then React.createElement(Loading, {
				testId = "gift-state-loading-indicator",
				LayoutOrder = 1,
			})
			else nil,

		Illustration = if v
			then React.createElement(Image, {
				Image = v.assetId,
				imageStyle = tokens.Color.Content.Emphasis,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(320 * tokens.Config.UI.Scale, 180 * tokens.Config.UI.Scale),
				testId = "gift-state-illustration",
				LayoutOrder = 1,
			})
			else nil,

		Title = if props.titleText
			then React.createElement(Text, {
				tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-center content-emphasis",
				Text = props.titleText,
				testId = "gift-state-title",
				LayoutOrder = 2,
			})
			else nil,

		Body = if props.bodyText
			then React.createElement(Text, {
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
				Text = props.bodyText,
				testId = "gift-state-body",
				LayoutOrder = 3,
			})
			else nil,

		Retry = if hasOnRetry
			then React.createElement(Button, {
				text = props.retryLabel,
				variant = ButtonVariant.Standard,
				onActivated = props.onRetry,
				testId = "gift-state-retry",
				LayoutOrder = 4,
			})
			else nil,
	})
end

return React.memo(GiftStateView)