local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local formatNumber = require(parent2.Utility.formatNumber)
local logger = require(parent2.Utility.logger)

local React = require(parent3.React)

local UIBlox = require(parent3.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(parent3.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View

local VirtualItemBadgeType = require(parent2.Enums.VirtualItemBadgeType)

local ModelViewport = require(parent2.Generic.ModelViewport)
local YellowBadge = require(parent2.Generic.YellowBadge)

local FFlagLuaAppAddTestIdsForArrow = require(parent3.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local getTestId = require(parent3.RoactUtils).getTestId

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization

local default = require(parent3.LoggingProtocol).default
local VirtualItemBadgeCounter = require(parent2.Generic.Events.VirtualItemBadgeCounter)
local VirtualItemBadgeShownCounter = VirtualItemBadgeCounter.VirtualItemBadgeShownCounter

local iconsstatusimageunavailable = Images["icons/status/imageunavailable"]

local function withMaxLength(itemName: string): string -- 1 equivalent call inferred from this helper
	if #itemName > 50 then
		return itemName:sub(1, 50) .. "..."
	end
	return itemName
end

return function(props)
	local localization = useLocalization({ Popular = "IAPExperience.RobuxUpsell.Text.PopularItem" })

	local tokens = useTokens()
	local v = if props.isPortrait then 128 else 80

	local state, setState = React.useState(0)
	local function updateComponentWidth(guiObject)
		if not guiObject then
			return
		end
		local x = guiObject.AbsoluteSize.X - v - 6
		if x ~= state then
			setState(x)
		end
	end

	local itemIcon
	if props.model ~= nil then
		itemIcon = React.createElement(ModelViewport, {
			model = props.model,
			Position = UDim2.fromOffset(5, 5),
			Size = UDim2.fromOffset(v, v),
		})
	else
		itemIcon = React.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 5, 0, 5),
			Size = UDim2.new(0, v, 0, v),
			ScaleType = Enum.ScaleType.Stretch,
			[React.Tag] = getTestId("iap-product-details-icon"),
			Image = if props.itemIcon then props.itemIcon else iconsstatusimageunavailable,
			ImageColor3 = if props.itemIcon then nil else tokens.Color.Content.Default.Color3,
			ImageTransparency = if props.itemIcon then nil else tokens.Color.Content.Default.Transparency,
		})
	end

	local itemBadge = if props.badgeType and props.badgeType == VirtualItemBadgeType.Popular
		then React.createElement(YellowBadge, {
			LayoutOrder = 2,
			Text = localization.Popular,
			Icon = "icons/menu/fire_fill",
		})
		else nil

	React.useEffect(function()
		if not itemBadge then
			return
		end
		logger.debug({
			message = "Virtual Item Badge Shown",
			badgeType = props.badgeType,
		})
		default:logRobloxTelemetryCounter(VirtualItemBadgeShownCounter, 1, {
			badgeType = props.badgeType,
		})
	end, {})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		tag = "auto-y row gap-small align-y-center align-x-left",
	}, {
		ItemIcon = itemIcon,
		ItemDetailsFrame = React.createElement(View, {
			LayoutOrder = 2,
			onAbsoluteSizeChanged = updateComponentWidth,
			Size = UDim2.new(1, 0, 0, 0),
			tag = "col auto-y gap-small",
		}, {
			ItemName = React.createElement(Text, {
				LayoutOrder = 1,
				Size = UDim2.new(0, state, 0, 0),
				Text = withMaxLength(props.itemName), -- inferred equivalent call
				testId = FFlagLuaAppAddTestIdsForArrow and "--iap-product-details-name" or nil,
				tag = "auto-y text-align-x-left text-wrap text-title-medium content-emphasis",
			}),
			ItemDetails = React.createElement(
				View,
				{
					LayoutOrder = 2,
					tag = props.isPortrait and "auto-xy col gap-small align-y-center"
						or "auto-xy row gap-small align-y-center",
				},
				{
					ItemCost = if props.itemRobuxCost
						then React.createElement(Text, {
							LayoutOrder = 1,
							Text = utf8.char(57346) .. " "
								.. formatNumber(LocalizationService.RobloxLocaleId, props.itemRobuxCost),
							testId = FFlagLuaAppAddTestIdsForArrow and "--iap-product-details-price" or nil,
							tag = "auto-xy text-align-x-left text-wrap text-title-medium content-emphasis",
						})
						else nil,

					ItemBadge = itemBadge,
				}
			),
		}),
	})
end