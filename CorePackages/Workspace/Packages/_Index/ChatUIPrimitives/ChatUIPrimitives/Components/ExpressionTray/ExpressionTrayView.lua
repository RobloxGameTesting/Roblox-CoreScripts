local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ExpressionEntryButtonView = require(script.Parent.ExpressionEntryButtonView)
local ExpressionFlyOutView = require(script.Parent.ExpressionFlyOutView)
local ExpressionTrayFocusRoot = require(script.Parent.ExpressionTrayFocusRoot)
local ExpressionTabBar = require(script.Parent.ExpressionTabBar)
local ExpressionSheetView = require(script.Parent.ExpressionSheetView)
local ExpressionPillView = require(script.Parent.ExpressionPillView)
local expressionKey = require(script.Parent.expressionKey).expressionKey
local Types = require(ChatUIPrimitives.UniversalMessage.Types)
local useLayoutMode = require(ChatUIPrimitives.Hooks.useLayoutMode)
local getDefaultCooldownKey = require(ChatUIPrimitives.getDefaultCooldownKey)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local function expressionText(content) -- 1 equivalent call inferred from this helper
	if content.kind == "plain-text" then
		return content.text
	elseif content.kind == "preset" then
		return content.text or ""
	elseif content.kind == "emoji" then
		return content.unicode or content.name or content.altText or ""
	end
	return content.altText or ""
end

local function buildEntryButton(props, buttonRef) -- 1 equivalent call inferred from this helper
	return React.createElement(ExpressionEntryButtonView, {
		onActivated = props.onEntryActivated,
		isActive = props.isOpen,
		size = Foundation.Enums.InputSize.Medium,
		buttonRef = buttonRef,
	})
end

local function buildContent(props, p)
	local foundCategoryGroup
	for _, categoryGroup in props.categoryGroups do
		if categoryGroup.categoryGroupId == props.activeGroupId then
			foundCategoryGroup = categoryGroup
			break
		end
	end

	local tabs = {}
	for _, categoryGroup in props.categoryGroups do
		table.insert(tabs, {
			id = categoryGroup.categoryGroupId,
			text = categoryGroup.name or categoryGroup.categoryGroupId,
		})
	end

	local nextOrder = createNextOrder()
	local children = {}
	local flag = false
	if foundCategoryGroup then
		for _, category in foundCategoryGroup.categories do
			local children2 = {}
			for layoutOrder, item in category.items do
				local content = item.content

				local defaultCooldownKey = getDefaultCooldownKey(content)
				local cooldownEndsAt
				if defaultCooldownKey ~= nil and props.cooldownEndsAtByKey ~= nil then
					cooldownEndsAt = props.cooldownEndsAtByKey[defaultCooldownKey]
				end

				local flag2 = p ~= nil and not flag
				if flag2 then
					flag = true
				end
				children2[expressionKey(content)] = React.createElement(ExpressionPillView, {
					text = expressionText(content), -- inferred equivalent call
					content = content,
					layoutOrder = layoutOrder,
					cooldownDurationSeconds = props.cooldownDurationSeconds,
					cooldownEndsAt = cooldownEndsAt,
					onActivated = props.onExpressionActivated,
					buttonRef = if flag2 then p else nil,
				})
			end

			local nextOrder2 = createNextOrder()
			children["Category_" .. category.categoryId] = React.createElement(Foundation.View, {
				LayoutOrder = nextOrder(),
				tag = "col gap-small size-full-0 auto-y",
			}, {
				Header = React.createElement(Foundation.Text, {
					LayoutOrder = nextOrder2(),
					Text = category.name or category.categoryId,
					tag = "size-full-0 auto-y text-label-medium text-align-x-left content-default",
				}),
				Messages = React.createElement(Foundation.View, {
					LayoutOrder = nextOrder2(),
					tag = "size-full-0 auto-y",
					layout = {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
						Wraps = true,
					},
				}, children2),
			})
		end
	end

	local footerText
	if foundCategoryGroup and foundCategoryGroup.footerText then
		footerText = foundCategoryGroup.footerText
	else
		footerText = props.footerText
	end
	if footerText then
		children.Footer = React.createElement(Foundation.Text, {
			LayoutOrder = nextOrder(),
			Text = footerText,
			TextWrapped = true,
			tag = "size-full-0 auto-y text-body-small text-align-x-left content-muted",
			selection = if props.focusNavEnabled == true then { Selectable = true } else nil,
		})
	end

	local nextOrder2 = createNextOrder()
	return React.createElement(
		Foundation.View,
		{ tag = "col size-full" },
		{
			Header = React.createElement(ExpressionTabBar, {
				LayoutOrder = nextOrder2(),
				tabs = tabs,
				activeTabId = props.activeGroupId,
				onTabActivated = props.onGroupActivated,
				onKeyboardActivated = props.onKeyboardActivated,
				showKeyboardButton = props.layoutMode == "Tray" and props.canLocalUserChat,
				focusNavEnabled = props.focusNavEnabled == true,
			}),
			Divider = React.createElement(Foundation.Divider, { LayoutOrder = nextOrder2() }),
			Scroll = React.createElement(Foundation.ScrollView, {
				LayoutOrder = nextOrder2(),
				tag = "grow size-full-0",
				scroll = {
					scrollBarVisibility = Foundation.Enums.ScrollBarVisibility.Always,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromScale(0, 0),
				},
				selection = if props.focusNavEnabled then { Selectable = false } else nil,
			}, {
				Categories = React.createElement(
					Foundation.View,
					{ tag = "col gap-large size-full-0 auto-y padding-large" },
					children
				),
			}),
		}
	)
end

local function buildFlyOut(props, data)
	return React.createElement(ExpressionFlyOutView, {
		isOpen = props.isOpen,
		focusNavEnabled = props.focusNavEnabled,
		onPressedOutside = props.onPressedOutside,
		anchorContent = buildEntryButton(props, if data then data.entryButtonRef else nil), -- inferred equivalent call
		content = buildContent(props, if data then data.defaultFocusRef else nil),
		contentRef = if data then data.containerRef else nil,
	})
end

local function ExpressionTrayView(props)
	if not props.isVisible then
		return nil
	end

	local layoutMode = props.layoutMode or "FlyOut"
	local variant = props.variant or "entry"

	if variant == "overlay" and layoutMode ~= "Tray" then
		return nil
	end

	if variant == "entry" and layoutMode == "Tray" then
		return buildEntryButton(props, nil)
	end

	if variant == "overlay" then
		return React.createElement(ExpressionSheetView, {
			isOpen = props.isOpen,
			onPressedOutside = props.onPressedOutside,
			content = buildContent(props, nil),
		})
	end

	if props.focusNavEnabled == true then
		return React.createElement(ExpressionTrayFocusRoot, {
			isOpen = props.isOpen,
			render = function(data)
				return buildFlyOut(props, data)
			end,
		})
	end
	return buildFlyOut(props, nil)
end

return React.memo(ExpressionTrayView)