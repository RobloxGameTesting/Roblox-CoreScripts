local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents
local ItemCardBadge = ItemCardComponents.ItemCardBadge
local ItemCardIndicatorStack = ItemCardComponents.ItemCardIndicatorStack
local ItemCardStatus = ItemCardComponents.ItemCardStatus
local ItemCardIcon = ItemCardComponents.ItemCardIcon

local shouldRenderIndicatorStack = require(AvatarExperienceCommon.Utils.shouldRenderIndicatorStack)

local function renderStatusContent(props)
	if props.type == "text" then
		return React.createElement(ItemCardStatus, { text = props.text })
	elseif props.type == "badge" then
		return React.createElement(ItemCardBadge, {
			content = props.content,
			displayBorder = props.displayBorder,
		})
	end
	return React.createElement(ItemCardIcon, { icon = props.icon })
end

local function IndicatorStack(props)
	return React.createElement(ItemCardIndicatorStack, {
		statusSlot = if props.statusContent then renderStatusContent(props.statusContent) else nil,
		itemTypeSlot = if props.itemTypeContent
			then React.createElement(ItemCardBadge, { content = props.itemTypeContent })
			else nil,
	})
end

return IndicatorStack