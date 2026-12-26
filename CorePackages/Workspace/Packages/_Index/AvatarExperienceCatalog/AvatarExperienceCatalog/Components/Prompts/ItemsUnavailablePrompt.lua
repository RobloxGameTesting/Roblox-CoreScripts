local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2

local Constants = require(AvatarExperienceCatalog.Constants)

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local withMappedNavigationParams = require(parent.AvatarExperienceNavigation).withMappedNavigationParams
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local UIBlox = require(parent.UIBlox)
local ModalWindow = UIBlox.App.Dialog.Modal.ModalWindow
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local FFlagAXInventoryDurablesSupport = AvatarExperienceFlags.FFlagAXInventoryDurablesSupport

local function fn(p)
	return p.ScreenSize
end

local byMessageType = {
	UnavailableItems = {
		TitleText = "Feature.Avatar.UnavailableItems.TitleText",
		BodyText = "Feature.Avatar.UnavailableItems.BodyText",
		BodyTextMultiple = "Feature.Avatar.UnavailableItems.BodyTextMultiple",
	},
	ItemsRemovedFromAvatar = {
		TitleText = "Feature.Avatar.ItemsRemovedFromAvatar.TitleText",
		BodyText = "Feature.Avatar.UnavailableItems.BodyText",
		BodyTextMultiple = "Feature.Avatar.UnavailableItems.BodyTextMultiple",
	},
	RevokedItems = {
		TitleText = "Feature.Avatar.ItemsRemovedFromAvatar.TitleText",
		BodyText = "Feature.Avatar.RevokedItems.BodyText",
		BodyTextMultiple = "Feature.Avatar.RevokedItems.BodyTextMultiple",
	},
	ItemDidNotMeetRobloxCommunityStandards = {
		TitleText = "Feature.Avatar.ItemDidNotMeetRobloxCommunityStandards.TitleText",
		BodyText = "Feature.Avatar.ItemDidNotMeetRobloxCommunityStandards.BodyText",
	},
	PartiallyExpiredItems = if FFlagAXInventoryDurablesSupport
		then {
			TitleText = "Feature.Durables.PartiallyExpiredItems.TitleText",
			BodyText = "Feature.Durables.PartiallyExpiredItems.BodyText",
		}
		else nil,
}

local function itemsUnavailablePrompt(props)
	React.useEffect(function()
		sendAXCounterV2(Constants.COUNTERS.ItemsUnavailablePromptShown, {
			messageType = props.messageType,
		})
	end, {})

	local categoryLocs = {}
	if FFlagAXInventoryDurablesSupport then
		if props.items then
			for _, item in props.items do
				if item.categoryLoc then
					categoryLocs[item.categoryLoc] = item.categoryLoc
				end
			end
		end
	else
		for _, item in props.items do
			if item.categoryLoc then
				categoryLocs[item.categoryLoc] = item.categoryLoc
			end
		end
	end

	local localization = useLocalization(categoryLocs)

	local function localizeCategory(item) -- 3 equivalent calls inferred from this helper
		if item.categoryLoc and localization[item.categoryLoc] then
			return localization[item.categoryLoc]
		end
		return item.category or ""
	end

	local function createItemListString(list)
		local itemListString = ""

		for _, item in list do
			itemListString ..= "• " .. localizeCategory(item) .. ' "' .. item.itemName .. '"' -- inferred equivalent call
				.. (item ~= list[#list] and "\n" or "")
		end
		return itemListString
	end

	local bodyText
	if FFlagAXInventoryDurablesSupport then
		bodyText = if props.items and #props.items > 0
			then (if byMessageType[props.messageType].BodyTextMultiple and #props.items > 1 then {
				byMessageType[props.messageType].BodyTextMultiple,
				items = createItemListString(props.items),
				lineBreak = "\n\n",
			} else {
				byMessageType[props.messageType].BodyText,
				item = props.items[1].itemName,
				category = localizeCategory(props.items[1]), -- inferred equivalent call
				lineBreak = "\n\n",
			})
			else byMessageType[props.messageType].BodyText
	elseif byMessageType[props.messageType].BodyTextMultiple and #props.items > 1 then
		bodyText = {
			byMessageType[props.messageType].BodyTextMultiple,
			items = createItemListString(props.items),
			lineBreak = "\n\n",
		}
	else
		bodyText = {
			byMessageType[props.messageType].BodyText,
			item = props.items[1].itemName,
			category = localizeCategory(props.items[1]), -- inferred equivalent call
			lineBreak = "\n\n",
		}
	end

	local localization2 = useLocalization({
		ConfirmText = "Feature.Avatar.UnavailableItems.ConfirmText",
		TitleText = byMessageType[props.messageType].TitleText,
		BodyText = bodyText,
		ViewInbox = "Feature.Avatar.RevokedItems.ViewInbox",
	})

	local screenSize = useSelector(fn)

	local callback = React.useCallback(function()
		props.navigation.dispatch(RoactNavigation.Actions.back(nil))
	end, { props.navigation })

	local onActivated = React.useCallback(function()
		callback()
		if props.onConfirm then
			props.onConfirm()
		end
	end, { props.onConfirm, callback })

	local onActivated2 = React.useCallback(function()
		callback()
		if props.navigateDown then
			props.navigateDown()
		end
	end, { props.navigateDown, callback })

	local function fn2()
		return React.createElement(
			View,
			{ tag = "auto-y size-full-0 padding-bottom-xxlarge col align-x-left align-y-top" },
			{
				PromptBodyTitle = React.createElement(Text, {
					tag = "auto-xy text-align-x-left text-truncate-end text-heading-small text-wrap",
					Text = localization2.TitleText,
					LayoutOrder = 1,
					padding = { bottom = UDim.new(0, 8) },
				}),
				PromptBodyText = React.createElement(Text, {
					tag = "auto-xy text-align-x-left text-body-large text-wrap",
					Text = localization2.BodyText,
					LayoutOrder = 2,
				}),
			}
		)
	end

	local function fn3()
		return React.createElement(
			View,
			{ tag = "col gap-medium auto-y size-full-0 fill-x" },
			{
				Buttons = React.createElement(Button, {
					tag = "size-full-0 auto-y",
					onActivated = onActivated,
					text = localization2.ConfirmText,
					variant = ButtonVariant.Emphasis,
					width = UDim.new(1, 0),
					fillBehavior = FillBehavior.Fill,
					size = InputSize.Medium,
					LayoutOrder = 3,
				}),
				ViewDetailButton = if props.messageType == "RevokedItems"
					then React.createElement(Button, {
						tag = "size-full-0 auto-y",
						onActivated = onActivated2,
						text = localization2.ViewInbox,
						variant = ButtonVariant.Standard,
						width = UDim.new(1, 0),
						LayoutOrder = 4,
					})
					else nil,
			}
		)
	end

	return React.createElement(ModalWindow, {
		screenSize = screenSize,
		isFullHeight = false,
	}, {
		ViewFrame = React.createElement(
			View,
			{ tag = "auto-y size-full-0 padding-xxlarge col align-x-left align-y-top" },
			{
				ContentContainer = fn2(),
				ButtonContainer = fn3(),
			}
		),
	})
end

itemsUnavailablePrompt = withMappedNavigationParams(itemsUnavailablePrompt)

return itemsUnavailablePrompt