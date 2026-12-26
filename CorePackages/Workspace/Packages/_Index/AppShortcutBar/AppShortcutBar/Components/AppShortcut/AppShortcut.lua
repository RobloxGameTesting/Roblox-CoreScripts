local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local GetTextSize = require(parent.Style).GetTextSize

local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local Icon = Foundation.Icon
local Image = Foundation.Image
local KeyLabel = UIBlox.App.Menu.KeyLabel
local KeyLabelUtilities = UIBlox.App.Menu.KeyLabelUtilities
local StateLayer = UIBlox.Core.Control.StateLayer
local Shortcut = UIBlox.App.Navigation.Shortcut

local IconWithHoldAnimation = require(script.Parent.IconWithHoldAnimation)

local FFlagShortcutBarPlatformGamepadIcons = require(AppShortcutBar.Flags).FFlagShortcutBarPlatformGamepadIcons
local defineFastFlag = game:DefineFastFlag("ShortcutUseDispatchSyntheticEvent", false)

local function getKeyLabelsWidth(icon, font) -- 1 equivalent call inferred from this helper
	local keyLabelsWidth = 0
	for _, item in icon do
		keyLabelsWidth += KeyLabelUtilities.getKeyLabelWidth(item, font)
	end
	return keyLabelsWidth
end

local function useOnShortcutActivated(publicProps)
	if defineFastFlag then
		local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
		local dispatchSyntheticEvent = ReactFocusNavigation.useDispatchSyntheticEvent()

		local callback = React.useCallback(function()
			if publicProps.hasProgress then
				dispatchSyntheticEvent(publicProps.eventName, focusNavigation.focusedGuiObject:getValue(), {
					UserInputState = Enum.UserInputState.Begin,
					KeyCode = publicProps.inputKeyCode,
					UserInputType = Enum.UserInputType.None,
					immediateDispatch = true,
				})
			else
				dispatchSyntheticEvent(publicProps.eventName, focusNavigation.focusedGuiObject:getValue(), {
					UserInputState = Enum.UserInputState.End,
					KeyCode = publicProps.inputKeyCode,
					UserInputType = Enum.UserInputType.None,
					immediateDispatch = true,
				})
			end
		end, {
			publicProps.hasProgress,
			publicProps.eventName,
			publicProps.inputKeyCode,
			focusNavigation,
			dispatchSyntheticEvent,
		})
		return callback
	end

	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	local result = React.useMemo(function()
		return function()
			local selection = focusNavigation._engineInterface.getSelection()
			if not selection then
				return
			end
			local eventName = focusNavigation.activeEventMap:getValue()[publicProps.inputKeyCode]
			if eventName ~= publicProps.eventName then
				return
			end
			focusNavigation._eventPropagationService:propagateEvent(selection, eventName, {
				KeyCode = publicProps.inputKeyCode,
				UserInputState = Enum.UserInputState.Begin,
			}, false)
			task.wait(0.1)
			focusNavigation._eventPropagationService:propagateEvent(selection, eventName, {
				KeyCode = publicProps.inputKeyCode,
				UserInputState = Enum.UserInputState.End,
			}, false)
		end
	end, { focusNavigation, publicProps.inputKeyCode, publicProps.eventName })
	return result
end

function AppShortcut(props)
	local layoutOrder = props.layoutOrder
	local publicProps = props.item

	local style = useStyle()
	local tokens = useTokens()

	local isTable = typeof(publicProps.icon) == "table"
	local xOffset, yOffset

	if publicProps.hasProgress then
		xOffset = tokens.Size.Size_1300 / 2
		yOffset = tokens.Size.Size_1300 / 2
	elseif isTable then
		xOffset = getKeyLabelsWidth(publicProps.icon, style.Font) -- inferred equivalent call
		yOffset = tokens.Size.Size_900
	else
		xOffset = tokens.Size.Size_600
		yOffset = tokens.Size.Size_600
	end

	local udim = React.useMemo(function(): UDim2
		local xSmall = tokens.Gap.XSmall
		local labelMedium = tokens.Typography.LabelMedium
		local vector2 = Vector2.new(math.huge, math.huge)

		local textSize = GetTextSize(publicProps.text, math.floor(labelMedium.FontSize), labelMedium.Font, vector2, {
			addTemporaryPadding = false,
		})
		local xOffset2 = xOffset + xSmall + textSize.X
		return UDim2.new(0, xOffset2, 1, 0)
	end, { tokens, xOffset, publicProps.text })

	local size = React.useMemo(function()
		return udim + UDim2.fromOffset(tokens.Size.Size_100 * 2, 0)
	end, { udim, tokens })

	local children = React.useMemo(function()
		if isTable then
			local children = {
				ListLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			}
			for layoutOrder, keyCode in publicProps.icon do
				children["KeyLabel_" .. tostring(layoutOrder)] = React.createElement(KeyLabel, {
					LayoutOrder = layoutOrder,
					keyCode = keyCode,
					iconThemeKey = "IconEmphasis",
				})
			end
			return children
		end
		return nil
	end, { isTable, publicProps.icon, tokens })

	local renderIcon = React.useCallback(function(p)
		if publicProps.hasProgress then
			return React.createElement(IconWithHoldAnimation, {
				layoutOrder = p.layoutOrder,
				size = UDim2.fromOffset(xOffset, yOffset),
				progress = publicProps.progress,
				icon = publicProps.icon,
				iconSize = tokens.Size.Size_900 / 2,
			})
		end
		return React.createElement(
			"Frame",
			{
				LayoutOrder = p.layoutOrder,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(xOffset, yOffset),
			},
			if isTable then children elseif FFlagShortcutBarPlatformGamepadIcons and publicProps.isPlatformIcon then {
				Icon = React.createElement(Image, {
					Image = publicProps.icon,
					imageStyle = tokens.Color.Content.Default,
					tag = "size-full",
				}),
			} else {
				Icon = React.createElement(Icon, {
					name = publicProps.icon,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
			}
		)
	end, {
		publicProps.hasProgress,
		publicProps.progress,
		publicProps.icon,
		if FFlagShortcutBarPlatformGamepadIcons then publicProps.isPlatformIcon else nil,
		if FFlagShortcutBarPlatformGamepadIcons then tokens else nil,
		xOffset,
		yOffset,
		isTable,
		children,
		tokens.Size.Size_900,
	})

	local onActivated = useOnShortcutActivated(publicProps)

	return React.createElement("Frame", {
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
		Size = udim,
	}, {
		ShortcutFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, {
			Shortcut = React.createElement(Shortcut, {
				size = UDim2.fromScale(1, 1),
				automaticSize = Enum.AutomaticSize.None,
				iconLabelGap = tokens.Gap.XSmall,
				publicProps = publicProps,
				labelTextSize = tokens.Typography.LabelMedium.FontSize,
				labelColorStyle = tokens.Color.Label,
				labelFontStyle = tokens.Typography.LabelMedium,
				renderIcon = renderIcon,
			}),
		}),
		StateLayer = React.createElement(StateLayer, {
			selectable = false,
			cornerRadius = UDim.new(0, tokens.Radius.Medium),
			size = size,
			zIndex = 1,
			onActivated = onActivated,
		}),
	})
end

return React.memo(AppShortcut)