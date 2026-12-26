local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local SessionService = game:GetService("SessionService")
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local types = require(AvatarSwitcher.types)

local FFlagAvatarSwitcherUseAvatarInventoryEndpoint = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherUseAvatarInventoryEndpoint
local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads
local FFlagAXBackgroundsInOutfitThumbnails = require(parent.SharedFlags).FFlagAXBackgroundsInOutfitThumbnails

local function OutfitTile(props)
	local signalState = SignalsReact.useSignalState(getAvatarSwitcherStore)
	local ref = React.useRef(nil)
	local tokens = useTokens()

	local id = props.outfitInfo.id

	React.useEffect(function()
		task.delay(0, function()
			addUnifiedEventLogging(
				ref,
				{
					action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
					surface = UnifiedLoggingSurface.IN_EXPERIENCE_AVATAR_SWITCHER,
					gridPositionRow = props.gridPosition.row,
					gridPositionColumn = props.gridPosition.column,
					itemId = if FFlagAXUnifiedEventStrictPayloads then (if id then tostring(id) else nil) else id,
					elementName = "OUTFIT_TILE",
				},
				{
					sessionTagName = SessionService:GetSessionTag("level2a"),
				}
			)
		end)
	end, { props.gridPosition, id })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return id ~= nil and signalState.getSelectedOutfitId(p) == id
		end)
	end, { signalState, id })
	local strokestandardstrokesystemcontrast = SignalsReact.useSignalState(computed) and not props.disabled

	local callback = React.useCallback(function()
		signalState.selectOutfit(id)
	end, { signalState, id })

	return (React.createElement(Foundation.View, {
		tag = "col gap-small auto-y size-full-0",
		GroupTransparency = if props.disabled then 0.5 else nil,
		LayoutOrder = props.LayoutOrder,
	}, {
		Thumbnail = id and React.createElement(Foundation.Image, {
			tag = {
				[FFlagAvatarSwitcherUseAvatarInventoryEndpoint and "radius-medium bg-shift-200 padding-small" or "radius-medium bg-shift-200"] = true,

				["stroke-standard stroke-system-contrast"] = strokestandardstrokesystemcontrast,
			},
			Size = UDim2.fromScale(1, 1.5),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			Image = if FFlagAXBackgroundsInOutfitThumbnails
				then `rbxthumb://type=Outfit&id={id}&w=150&h=150&includeBackground=true`
				else `rbxthumb://type=Outfit&id={id}&w=150&h=150`,
			ScaleType = Enum.ScaleType.Crop,
			LayoutOrder = 1,
			onActivated = if props.disabled then nil else callback,
			ref = ref,
		}, {
			WarningIcon = FFlagAvatarSwitcherUseAvatarInventoryEndpoint
				and props.outfitInfo.hasWarning
				and React.createElement(Foundation.Image, {
					tag = "size-500",
					imageStyle = if not strokestandardstrokesystemcontrast then {
						Transparency = 0.5,
					} else nil,
					Image = "icons/actions/info",
				}),
		}),

		ThumbnailShimmer = not id and React.createElement(Foundation.View, {
			Size = UDim2.fromScale(1, 1.5),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			LayoutOrder = 1,
		}, {
			Shimmer = React.createElement(Foundation.Skeleton, { Size = UDim2.fromScale(1, 1) }),
		}),

		NameLabel = props.outfitInfo.name and React.createElement(Foundation.Text, {
			tag = "size-full-0 auto-y text-align-x-left text-title-small content-emphasis text-wrap",
			Text = props.outfitInfo.name,
			LayoutOrder = 2,
		}),

		NameLabelShimmer = not props.outfitInfo.name and React.createElement(Foundation.Skeleton, {
			Size = UDim2.new(1, 0, 0, tokens.FontSize.FontSize_300),
			LayoutOrder = 2,
		}),
	}))
end

return React.memo(OutfitTile)