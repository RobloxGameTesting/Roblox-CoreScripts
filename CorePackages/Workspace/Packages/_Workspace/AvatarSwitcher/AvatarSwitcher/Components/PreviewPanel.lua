local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")

local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SignalsReact = require(parent.SignalsReact)
local AvatarExperienceSlotBasedEditor = require(parent.AvatarExperienceSlotBasedEditor)
local InventoryItemAvailability = AvatarExperienceSlotBasedEditor.Enums.InventoryItemAvailability

local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local SwitchAvatarButton = require(AvatarSwitcher.Components.SwitchAvatarButton)
local AvatarPreview = require(AvatarSwitcher.Components.AvatarPreview)
local AvatarCompatibilityWarning = require(AvatarSwitcher.Components.AvatarCompatibilityWarning)
local OutfitViewportUtils = require(AvatarSwitcher.Components.OutfitViewport.OutfitViewportUtils)
local ExperienceAvatarSupportType = require(AvatarSwitcher.Enums.ExperienceAvatarSupportType)

local FFlagAvatarSwitcherAccurateAvatarWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherAccurateAvatarWarning
local FFlagAvatarSwitcherWarningLayoutFix = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherWarningLayoutFix

local FFlagAvatarSwitcherExpiredItemsWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherExpiredItemsWarning

local function PreviewPanel(props)
	local signalState = SignalsReact.useSignalState(getAvatarSwitcherStore)
	local outfitId = SignalsReact.useSignalState(signalState.getSelectedOutfitId)
	local signalState2 = SignalsReact.useSignalState(signalState.getSelectedOutfitDetails)
	local signalState3 = SignalsReact.useSignalState(signalState.getExperienceAvatarSupportType)
	local signalState4 = SignalsReact.useSignalState(signalState.getExperienceAvatarType)
	local tokens = useTokens()

	local onActivated = React.useCallback(function()
		signalState.toggleRespawnPrompt(true)
	end, {})

	local state, callback
	if FFlagAvatarSwitcherAccurateAvatarWarning then
		local setState
		state, setState = React.useState(false)
		callback = React.useCallback(function(p, p2)
			local assetIds
			if signalState2 and signalState2.assetIds then
				assetIds = signalState2.assetIds
			else
				assetIds = {}
			end

			local missingAssetsInDescription = OutfitViewportUtils.hasMissingAssetsInDescription(p2, assetIds)

			local missingAccessoriesInHumanoid = OutfitViewportUtils.hasMissingAccessoriesInHumanoid(p, p2)
			setState(missingAssetsInDescription or missingAccessoriesInHumanoid)
		end, { signalState2 })
		React.useEffect(function()
			setState(false)
		end, { outfitId })
	end

	local rigType
	if signalState4 == Enum.HumanoidRigType.R6 then
		rigType = Enum.HumanoidRigType.R6
	elseif signalState2 then
		rigType = signalState2.rigType
	end

	local v = signalState2 ~= nil
		and (signalState2.rigType ~= rigType or FFlagAvatarSwitcherAccurateAvatarWarning and state)

	local text
	if FFlagAvatarSwitcherExpiredItemsWarning then
		local v2 = signalState2
			and signalState2.availabilityStatus == InventoryItemAvailability.PartiallyAvailableWithExpiredSubitems
		if v then
			text = "Feature.AvatarSwitcher.Message.PartiallyUnsupported"
		elseif v2 then
			text = "Feature.AvatarSwitcher.Message.ExpiredItems"
		else
			text = nil
		end
	end

	return (React.createElement(
		Foundation.View,
		{
			tag = FFlagAvatarSwitcherWarningLayoutFix
				and "size-full-full padding-x-xlarge padding-y-medium col gap-small"
				or "size-full-full padding-x-xlarge padding-y-medium col",
		},
		{
			Content = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 fill", LayoutOrder = 1 },
				{
					AvatarPreview = React.createElement(AvatarPreview, {
						outfitId = outfitId,
						rigType = rigType,
						imageScaleType = if props.compactLayout then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
						showAvatarSupportWarning = signalState3 == ExperienceAvatarSupportType.UnknownSupport,
						showAvatarTypeCompatibilityWarning = if not FFlagAvatarSwitcherWarningLayoutFix then v else nil,

						messageBottomPadding =
							if props.compactLayout then tokens.Size.Size_800 + tokens.Gap.Medium else tokens.Gap.Medium,
						onAvatarPreviewLoaded = if FFlagAvatarSwitcherAccurateAvatarWarning then callback else nil,
					}),

					FloatingButtonContainer = not FFlagAvatarSwitcherWarningLayoutFix
						and props.compactLayout
						and React.createElement(
							Foundation.View,
							{ tag = "auto-xy position-bottom-right anchor-bottom-right", LayoutOrder = 2 },
							{
								SizeConstraint = React.createElement("UISizeConstraint", {
									MinSize = Vector2.new(100, 0),
								}),

								SwitchButton = React.createElement(SwitchAvatarButton, {
									onActivated = onActivated,
								}),
							}
						),

					FloatingBottomContainer = FFlagAvatarSwitcherWarningLayoutFix
						and props.compactLayout
						and React.createElement(
							Foundation.View,
							{
								tag = "size-full-0 auto-y position-bottom-left anchor-bottom-left row gap-small align-x-right align-y-bottom",
							},
							{
								AvatarCompatibilityWarningContainer = (if FFlagAvatarSwitcherExpiredItemsWarning then text else v)
									and React.createElement(
										Foundation.View,
										{ tag = "grow auto-y", LayoutOrder = 1 },
										{
											AvatarCompatibilityWarning = React.createElement(AvatarCompatibilityWarning, {
												message = if FFlagAvatarSwitcherExpiredItemsWarning then text else nil,
											}),
										}
									),

								FloatingButtonContainer = React.createElement(
									Foundation.View,
									{ tag = "auto-xy position-bottom-right anchor-bottom-right", LayoutOrder = 2 },
									{
										SizeConstraint = React.createElement("UISizeConstraint", {
											MinSize = Vector2.new(100, 0),
										}),

										SwitchButton = React.createElement(SwitchAvatarButton, {
											onActivated = onActivated,
										}),
									}
								),
							}
						),
				}
			),

			AvatarCompatibilityWarning = FFlagAvatarSwitcherWarningLayoutFix
				and not props.compactLayout
				and (if FFlagAvatarSwitcherExpiredItemsWarning then text else v)
				and React.createElement(AvatarCompatibilityWarning, {
					LayoutOrder = 2,
					message = if FFlagAvatarSwitcherExpiredItemsWarning then text else nil,
				}),

			BottomButtonContainer = not props.compactLayout and React.createElement(Foundation.View, {
				tag = "size-full-0 auto-y",
				LayoutOrder = if FFlagAvatarSwitcherWarningLayoutFix then 3 else 2,
			}, {
				SwitchButton = React.createElement(SwitchAvatarButton, { onActivated = onActivated }),
			}),
		}
	))
end

return PreviewPanel