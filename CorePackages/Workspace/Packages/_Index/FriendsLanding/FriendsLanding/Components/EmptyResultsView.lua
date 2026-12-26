local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact

local withLocalization = dependencies.withLocalization

local UIBlox = dependencies.UIBlox
local withStyle = UIBlox.Style.withStyle
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local TextKeys = require(FriendsLanding.Common.TextKeys)
local Constants = require(FriendsLanding.Common.Constants)
local AppFonts = require(parent.Style).AppFonts
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

local defineFastFlag = game:DefineFastFlag("MigrateEmptyResultsViewToFoundation", false)

local EmptyResultsView = Roact.PureComponent:extend("EmptyResultsView")

EmptyResultsView.defaultProps = {
	layoutOrder = 0,
	pageLoadingTimeReport = nil,
}

local function loadFoundationCloudAsset(key: string) -- 1 equivalent call inferred from this helper
	preloadAsset(key)
	local asset = Assets[key]
	return asset.assetId, asset.size
end

function EmptyResultsView:render()
	return withStyle(function(p)
		return withLocalization({
			noResultsText = "CommonUI.Messages.Response.NoResults",
			addFriendsBtn = TextKeys.ADD_FRIENDS_BTN,
		})(function(p2)
			return Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, -(Constants.TOP_BAR_HEIGHT + 45)),
				LayoutOrder = self.props.layoutOrder,
				BackgroundTransparency = 1,
			}, {
				IndicatorInner = Roact.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.XY,
					Size = UDim2.new(0, 0, 0, 0),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.4, 0),
					AnchorPoint = Vector2.new(0.5, 0.4),
				}, {
					UIList = Roact.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 0),
					}),
					Imagelabel = if defineFastFlag
						then Roact.createElement(Image, {
							Image = self.props.assetId,
							imageStyle = self.props.tokens.Color.Content.Emphasis,
							Size = UDim2.fromOffset(self.props.assetSize.X, self.props.assetSize.Y),
							LayoutOrder = 1,
						})
						else Roact.createElement(ImageSetLabel, {
							BackgroundTransparency = 1,
							Image = Images["icons/status/oof_xlarge"],
							ImageColor3 = p.Theme.TextMuted.Color,
							ImageTransparency = p.Theme.TextMuted.Transparency,
							LayoutOrder = 1,
							Size = UDim2.new(0, 96, 0, 96),
						}),
					Textlabel = Roact.createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						Font = AppFonts.default:getDefault(),
						LayoutOrder = 2,
						Size = UDim2.new(0, 0, 0, 0),
						Text = p2.noResultsText,
						TextColor3 = p.Theme.TextMuted.Color,
						TextSize = p.Font.Header2.RelativeSize * p.Font.BaseSize,
						TextTransparency = p.Theme.TextMuted.Transparency,
					}),
				}),
			})
		end)
	end)
end

local function EmptyResultsViewContainer(p)
	local assetId, size = loadFoundationCloudAsset("pictograms/collaborators") -- inferred equivalent call
	local tokens = useTokens()

	local assetSize = size / 3

	return Roact.createElement(
		EmptyResultsView,
		Cryo.Dictionary.join(p, {
			assetSize = assetSize,
			assetId = assetId,
			tokens = tokens,
		})
	)
end

return if defineFastFlag then EmptyResultsViewContainer else EmptyResultsView