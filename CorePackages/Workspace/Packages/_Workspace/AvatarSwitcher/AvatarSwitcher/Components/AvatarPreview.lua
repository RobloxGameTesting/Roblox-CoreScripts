local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")

local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2

local OutfitViewport = require(AvatarSwitcher.Components.OutfitViewport.OutfitViewport)
local Constants = require(AvatarSwitcher.Constants)

local defineFastFlag = game:DefineFastFlag("AvatarSwitcher3DPreview", false)

local FFlagAvatarSwitcherAccurateAvatarWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherAccurateAvatarWarning
local FFlagAvatarSwitcherWarningLayoutFix = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherWarningLayoutFix
local FFlagAvatarSwitcherCounters = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherCounters
local FFlagAXBackgroundsInOutfitThumbnails = require(parent.SharedFlags).FFlagAXBackgroundsInOutfitThumbnails

local v = {
	AVATAR = FoundationCloudAssets.Assets["pictograms/avatar"],
	AVATAR_ISSUE = FoundationCloudAssets.Assets["pictograms/avatar_issue"],
}

local function AvatarPreview(props)
	local state, setState = React.useState(false)
	React.useEffect(function()
		setState(false)
	end, { props.outfitId })

	local localization = useLocalization({
		selectAvatar = "Feature.AvatarSwitcher.Message.SelectAvatar",
		unkownSupportHeader = "Feature.AvatarSwitcher.Heading.UnknownSupport",
		unkownSupportContent = "Feature.AvatarSwitcher.Message.UnknownSupport",
		partiallyUnsupported = "Feature.AvatarSwitcher.Message.PartiallyUnsupported",
	})

	local tokens = useTokens()

	local element

	if props.outfitId == nil then
		element = React.createElement(Foundation.View, {
			tag = "size-full col align-x-center align-y-center",
			padding = { bottom = UDim.new(0, props.messageBottomPadding or tokens.Padding.Medium) },
		}, {
			Image = React.createElement(Foundation.Image, {
				Image = v.AVATAR.assetId,
				Size = UDim2.fromOffset(v.AVATAR.size.X / 3, v.AVATAR.size.Y / 3),
				LayoutOrder = 1,
			}),
			Text = React.createElement(Foundation.Text, {
				tag = "auto-xy text-title-medium",
				Text = localization.selectAvatar,
				LayoutOrder = 2,
			}),
		})
	elseif props.showAvatarSupportWarning then
		element = React.createElement(Foundation.View, {
			tag = "size-full",
			padding = { bottom = UDim.new(0, props.messageBottomPadding or tokens.Padding.Medium) },
		}, {
			ScrollView = React.createElement(Foundation.ScrollView, {
				tag = "size-full",
				scroll = {
					CanvasSize = UDim2.fromScale(0, 1),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					scrollBarVisibility = Foundation.Enums.ScrollBarVisibility.None,
				},
			}, {
				ScrollingContent = React.createElement(
					Foundation.View,
					{ tag = "size-full col align-x-center align-y-center" },
					{
						Image = React.createElement(Foundation.Image, {
							Image = v.AVATAR_ISSUE.assetId,
							Size = UDim2.fromOffset(v.AVATAR_ISSUE.size.X / 3, v.AVATAR_ISSUE.size.Y / 3),
							LayoutOrder = 1,
						}),
						Header = React.createElement(Foundation.Text, {
							tag = "auto-y size-full-0 text-title-medium text-wrap padding-bottom-small",
							Text = localization.unkownSupportHeader,
							LayoutOrder = 2,
						}),
						Content = React.createElement(Foundation.Text, {
							tag = "auto-y size-full-0 text-body-small text-wrap",
							Text = localization.unkownSupportContent,
							LayoutOrder = 3,
						}),
					}
				),
			}),
		})
	else
		if defineFastFlag and not state then
			return React.createElement(
				Foundation.View,
				{ tag = "size-full col" },
				{
					OutfitViewportContainer = React.createElement(
						Foundation.View,
						{ tag = "size-full-0 grow", LayoutOrder = 1 },
						{
							OutfitViewport = React.createElement(OutfitViewport, {
								outfitId = props.outfitId,
								rigType = props.rigType,
								onLoadingFailed = function()
									if FFlagAvatarSwitcherCounters then
										sendAXCounterV2(Constants.Counters.AvatarPreviewLoadFailed)
									end
									setState(true)
								end,
								onLoaded = if FFlagAvatarSwitcherAccurateAvatarWarning
									then props.onAvatarPreviewLoaded
									else nil,
							}),
						}
					),
					CompatibilityWarningContainer = not FFlagAvatarSwitcherWarningLayoutFix
						and props.showAvatarTypeCompatibilityWarning
						and React.createElement(
							Foundation.View,
							{ tag = "size-full-0 auto-y padding-y-medium", LayoutOrder = 2 },
							{
								InfoIcon = React.createElement(Foundation.Image, {
									Image = "icons/actions/info",
									Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
									LayoutOrder = 1,
								}),

								CompatibilityWarning = React.createElement(Foundation.Text, {
									tag = "auto-y position-top-right anchor-top-right text-caption-small text-wrap text-align-x-left padding-top-xsmall",
									Size = UDim2.new(1, -tokens.Size.Size_500 - tokens.Gap.Small, 0, 0),
									Text = localization.partiallyUnsupported,
									LayoutOrder = 2,
								}),
							}
						),
				}
			)
		end

		element = React.createElement(Foundation.Image, {
			tag = "size-full",
			Image = if FFlagAXBackgroundsInOutfitThumbnails
				then `rbxthumb://type=Outfit&id={props.outfitId}&w=420&h=420&includeBackground=true`
				else `rbxthumb://type=Outfit&id={props.outfitId}&w=420&h=420`,
			ScaleType = props.imageScaleType,
		}, {})
	end

	return element
end

return AvatarPreview